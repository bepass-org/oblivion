import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/kernel_version.dart';
import '../../data/models/log_entry.dart';
import '../../data/services/core_jobs.dart';
import '../../data/services/geo_service.dart';
import '../../data/services/psiphon_data.dart';
import '../../data/services/settings_store.dart';
import '../../data/services/tunnel_channel.dart';

final settingsStoreProvider = Provider<SettingsStore>((ref) {
  throw UnimplementedError('SettingsStore must be overridden at startup');
});

final tunnelChannelProvider = Provider<TunnelChannel>(
  (ref) => TunnelChannel.instance,
);

final psiphonDataProvider = Provider<PsiphonData>((ref) => PsiphonData());

final coreJobsProvider = Provider<CoreJobs>(
  (ref) => CoreJobs(ref.watch(tunnelChannelProvider)),
);

final geoServiceProvider = Provider<GeoService>((ref) {
  final service = GeoService();
  ref.onDispose(service.dispose);
  return service;
});

class Flag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

class AppPreferencesController extends Notifier<AppPreferences> {
  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  AppPreferences build() =>
      ref.watch(settingsStoreProvider).readAppPreferences();

  Future<void> setAppearance(Appearance appearance) async {
    state = state.copyWith(appearance: appearance);
    await _store.writeAppPreferences(state);
  }

  Future<void> setLogOptions({
    int? limit,
    TimestampStyle? timestamps,
    bool? hideAddresses,
  }) async {
    state = state.copyWith(
      logLimit: limit,
      logTimestamps: timestamps,
      logHideAddresses: hideAddresses,
    );
    await _store.writeAppPreferences(state);
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _store.writeLocaleOverride(code);
  }

  Future<void> markIntroSeen() async {
    if (state.introSeen) return;
    state = state.copyWith(introSeen: true);
    await _store.writeAppPreferences(state);
  }

  Future<void> markDevNoteSeen() async {
    if (state.devNoteSeen) return;
    state = state.copyWith(devNoteSeen: true);
    await _store.writeAppPreferences(state);
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesController, AppPreferences>(
      AppPreferencesController.new,
    );

final coreVersionProvider = FutureProvider<String>((ref) async {
  try {
    return await ref.watch(tunnelChannelProvider).coreVersion();
  } catch (_) {
    return 'unavailable';
  }
});

final psiphonVersionProvider = FutureProvider<String>((ref) async {
  try {
    return await ref.watch(tunnelChannelProvider).psiphonVersion();
  } catch (_) {
    return 'unavailable';
  }
});

final kernelVersionProvider = Provider<KernelVersion?>(
  (ref) => KernelVersion.device(),
);
