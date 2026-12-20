import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/geo_endpoint.dart';
import '../../data/models/log_entry.dart';
import '../../data/models/tunnel_settings.dart';
import '../../data/models/tunnel_status.dart';
import '../../data/services/crash_book.dart';
import '../../data/services/geo_service.dart';
import '../../data/services/psiphon_data.dart';
import '../../data/services/settings_store.dart';
import '../../data/services/tunnel_channel.dart';
import 'app_providers.dart';
import 'log_providers.dart';

class TunnelSettingsController extends Notifier<TunnelSettings> {
  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  TunnelSettings build() =>
      ref.watch(settingsStoreProvider).readTunnelSettings();

  Future<void> update(TunnelSettings Function(TunnelSettings) transform) async {
    state = transform(state);
    await _store.writeTunnelSettings(state);
  }

  Future<void> reset() async {
    await _store.resetTunnelSettings();
    state = _store.readTunnelSettings();
  }

  Future<void> toggleBypassedApp(String packageName) async {
    final next = state.bypassedApps.toSet();
    if (!next.remove(packageName)) next.add(packageName);
    await update((s) => s.copyWith(bypassedApps: next));
  }
}

final tunnelSettingsProvider =
    NotifierProvider<TunnelSettingsController, TunnelSettings>(
      TunnelSettingsController.new,
    );

class SessionSettings extends Notifier<TunnelSettings?> {
  @override
  TunnelSettings? build() => null;

  void set(TunnelSettings? settings) => state = settings;
}

final sessionSettingsProvider =
    NotifierProvider<SessionSettings, TunnelSettings?>(SessionSettings.new);

class GeoSnapshot {
  const GeoSnapshot({
    this.origin,
    this.exit,
    this.loadingExit = false,
    this.refreshing = false,
  });

  final GeoEndpoint? origin;
  final GeoEndpoint? exit;
  final bool loadingExit;
  final bool refreshing;

  GeoEndpoint? get active => exit ?? origin;

  GeoSnapshot copyWith({
    GeoEndpoint? origin,
    GeoEndpoint? exit,
    bool? loadingExit,
    bool? refreshing,
    bool clearExit = false,
  }) {
    return GeoSnapshot(
      origin: origin ?? this.origin,
      exit: clearExit ? null : (exit ?? this.exit),
      loadingExit: loadingExit ?? this.loadingExit,
      refreshing: refreshing ?? this.refreshing,
    );
  }
}

class GeoController extends Notifier<GeoSnapshot> {
  int _generation = 0;

  static const int _exitAttempts = 3;
  static const Duration _exitRetryDelay = Duration(seconds: 5);

  late GeoService _geo;

  @override
  GeoSnapshot build() {
    _geo = ref.watch(geoServiceProvider);
    unawaited(Future<void>.microtask(refreshOrigin));
    return const GeoSnapshot();
  }

  Future<void> refreshOrigin() async {
    final endpoint = await _geo.lookupDirect();
    if (!ref.mounted || endpoint == null) return;
    state = state.copyWith(origin: endpoint);
  }

  Future<void> resolveExit(int httpProxyPort) async {
    final generation = ++_generation;
    state = state.copyWith(loadingExit: true, clearExit: true);

    for (var attempt = 0; attempt < _exitAttempts; attempt++) {
      final endpoint = await _geo.lookupThroughProxy(httpProxyPort);
      if (!ref.mounted || generation != _generation) return;

      if (endpoint != null) {
        state = GeoSnapshot(
          origin: state.origin,
          exit: endpoint,
          loadingExit: false,
        );
        return;
      }

      if (attempt == _exitAttempts - 1) break;
      await Future<void>.delayed(_exitRetryDelay);
      if (!ref.mounted || generation != _generation) return;
    }

    state = GeoSnapshot(origin: state.origin, loadingExit: false);
  }

  Future<void> refreshAll({
    required int httpProxyPort,
    required bool tunnelActive,
  }) async {
    if (state.refreshing) return;
    state = state.copyWith(refreshing: true);

    await refreshOrigin();
    if (tunnelActive) {
      await resolveExit(httpProxyPort);
    }

    if (!ref.mounted) return;
    state = state.copyWith(refreshing: false);
  }

  void clearExit() {
    _generation++;
    state = state.copyWith(loadingExit: false, clearExit: true);
  }
}

final geoProvider = NotifierProvider<GeoController, GeoSnapshot>(
  GeoController.new,
);

class TunnelController extends Notifier<TunnelStatus> {
  static final RegExp _noEchKey = RegExp(
    r'ECH is on but there is no ECH key to offer',
  );

  Timer? _ticker;
  bool _connecting = false;
  Completer<void>? _idle;

  late TunnelChannel _channel;

  @override
  TunnelStatus build() {
    final channel = _channel = ref.watch(tunnelChannelProvider);
    final statuses = channel.statusStream.listen(_onStatus);
    final lines = channel.logStream.listen(_onLog);
    ref.onDispose(() {
      statuses.cancel();
      lines.cancel();
      _stopTicker();
    });
    unawaited(Future<void>.microtask(_syncInitialStatus));
    return TunnelStatus.initial;
  }

  void _onLog(String line) {
    if (_noEchKey.hasMatch(line)) {
      ref.read(echKeyMissingProvider.notifier).set(true);
    }
    final regions = PsiphonServerList.reportedRegions(line);
    if (regions != null) {
      unawaited(ref.read(psiphonRegionsProvider.notifier).remember(regions));
    }
  }

  Future<void> _syncInitialStatus() async {
    try {
      final status = await _channel.currentStatus();
      if (ref.mounted) _onStatus(status);
    } catch (_) {}
  }

  void _log(String message, {LogLevel level = LogLevel.info}) =>
      ref.read(logBookProvider.notifier).app(message, level: level);

  void _onStatus(TunnelStatus status) {
    final previous = state;
    state = status;

    final fromSession = previous.stage.isBusy || previous.stage.isActive;
    if (status.stage != previous.stage &&
        (fromSession || status.stage.isBusy || status.stage.isActive)) {
      final failed = status.stage == TunnelStage.failed;
      final message = status.message;
      _log(
        message == null || message.isEmpty
            ? 'state: ${status.stage.name}'
            : 'state: ${status.stage.name} ($message)',
        level: failed ? LogLevel.error : LogLevel.info,
      );
      if (failed && fromSession) {
        final reason = message == null || message.isEmpty
            ? 'the tunnel stopped'
            : message;
        unawaited(
          Future<void>(() {
            if (!ref.mounted) return;
            ref
                .read(crashBookProvider)
                .record(
                  CrashKind.tunnel,
                  reason,
                  ref.read(logBookProvider.notifier).tail(80),
                );
          }),
        );
      }
    }

    if (status.stage == TunnelStage.connected &&
        previous.stage != TunnelStage.connected) {
      _startTicker();
      final TunnelSettings running =
          ref.read(sessionSettingsProvider) ?? ref.read(tunnelSettingsProvider);
      ref.read(geoProvider.notifier).resolveExit(running.httpProxyPort);
    }

    if (status.stage != TunnelStage.connected &&
        previous.stage == TunnelStage.connected) {
      _stopTicker();
      ref.read(geoProvider.notifier).clearExit();
    }

    if (status.stage.isIdle) {
      _stopTicker();
      ref.read(geoProvider.notifier).clearExit();
      if (previous.stage.isActive || previous.stage.isBusy) {
        ref.read(sessionSettingsProvider.notifier).set(null);
      }
      final idle = _idle;
      if (idle != null && !idle.isCompleted) idle.complete();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.mounted) return;
      state = state.copyWith();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<bool> connect() async {
    if (_connecting) return false;
    _connecting = true;

    try {
      final settings = ref.read(tunnelSettingsProvider);

      if (!settings.proxyOnly) {
        final granted = await _channel.prepare();
        if (!granted) {
          _log('the VPN permission was not granted', level: LogLevel.warn);
          return false;
        }
      }

      _log('connecting: ${settings.modeLabel}');

      ref.read(sessionSettingsProvider.notifier).set(settings);
      ref.read(echKeyMissingProvider.notifier).set(false);
      state = state.copyWith(stage: TunnelStage.connecting, clearMessage: true);
      final startsPsiphon =
          settings.usesPsiphon ||
          (settings.usesHandshakeVia && settings.handshakeViaRegion);
      final entries = startsPsiphon && settings.psiphonBundledList
          ? await ref.read(psiphonDataProvider).serverEntries()
          : null;
      await _channel.connect(settings, psiphonServerEntries: entries);

      unawaited(_channel.requestNotifications());
      return true;
    } finally {
      _connecting = false;
    }
  }

  Future<void> disconnect() async {
    _log('disconnecting');
    state = state.copyWith(
      stage: TunnelStage.disconnecting,
      clearMessage: true,
    );
    await _channel.disconnect();
  }

  Future<bool> reconnect() async {
    if (state.stage.isIdle) return connect();
    _log('reconnecting to apply the changed settings');
    final idle = _idle = Completer<void>();
    await disconnect();
    try {
      await idle.future.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      return false;
    } finally {
      if (identical(_idle, idle)) _idle = null;
    }
    if (!ref.mounted) return false;
    return connect();
  }

  Future<bool> toggle() async {
    if (state.stage.isActive || state.stage.isBusy) {
      await disconnect();
      return true;
    }
    return connect();
  }
}

final echKeyMissingProvider = NotifierProvider<Flag, bool>(Flag.new);

final reconnectNeededProvider = Provider<bool>((ref) {
  final stage = ref.watch(tunnelProvider.select((status) => status.stage));
  if (stage.isIdle || stage == TunnelStage.disconnecting) return false;
  final running = ref.watch(sessionSettingsProvider);
  if (running == null) return false;
  return ref.watch(tunnelSettingsProvider).needsReconnectFrom(running);
});

class PsiphonRegionsController extends Notifier<Set<String>> {
  Set<String> _reported = const <String>{};
  Set<String> _bundled = const <String>{};

  late SettingsStore _store;

  @override
  Set<String> build() {
    _store = ref.watch(settingsStoreProvider);
    _reported = _store.readPsiphonRegions();
    unawaited(_loadBundled(ref.watch(psiphonDataProvider)));
    return SplayTreeSet<String>.of(_reported);
  }

  Future<void> _loadBundled(PsiphonData data) async {
    final regions = await data.bundledRegions();
    if (!ref.mounted) return;
    _bundled = regions;
    _publish();
  }

  Future<void> remember(List<String> regions) async {
    _reported = regions.where(PsiphonServerList.isCountryCode).toSet();
    _publish();
    await _store.writePsiphonRegions(_reported);
  }

  Future<void> forget() async {
    _reported = <String>{};
    _publish();
    await _store.writePsiphonRegions(_reported);
  }

  void _publish() {
    if (!ref.mounted) return;
    state = SplayTreeSet<String>.of(<String>{..._reported, ..._bundled});
  }
}

final psiphonRegionsProvider =
    NotifierProvider<PsiphonRegionsController, Set<String>>(
      PsiphonRegionsController.new,
    );

final tunnelProvider = NotifierProvider<TunnelController, TunnelStatus>(
  TunnelController.new,
);

final tunnelLogsProvider = StreamProvider<String>((ref) {
  return ref.watch(tunnelChannelProvider).logStream;
});

class LoginCodeRequest {
  const LoginCodeRequest({required this.email, required this.attempt});

  final String email;
  final int attempt;

  bool get isRetry => attempt > 1;
}

class LoginCodeController extends Notifier<LoginCodeRequest?> {
  static final RegExp _marker = RegExp(
    r'login-code-needed\s+attempt=(\d+)\s+email=(\S+)',
  );

  @override
  LoginCodeRequest? build() {
    final lines = ref.watch(tunnelChannelProvider).logStream.listen(_onLine);
    ref.onDispose(lines.cancel);
    return null;
  }

  void _onLine(String line) {
    final match = _marker.firstMatch(line);
    if (match == null) return;

    state = LoginCodeRequest(
      email: match.group(2) ?? '',
      attempt: int.tryParse(match.group(1) ?? '') ?? 1,
    );
  }

  Future<bool> submit(String code) async {
    final accepted = await ref
        .read(tunnelChannelProvider)
        .submitLoginCode(code);
    if (accepted && ref.mounted) state = null;
    return accepted;
  }

  void dismiss() => state = null;
}

final loginCodeProvider =
    NotifierProvider<LoginCodeController, LoginCodeRequest?>(
      LoginCodeController.new,
    );

final tunnelCapabilityProvider = FutureProvider<TunnelCapability>((ref) {
  return ref.watch(tunnelChannelProvider).capability();
});
