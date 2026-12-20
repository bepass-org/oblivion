import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../models/tunnel_settings.dart';
import '../models/tunnel_status.dart';
import 'desktop_tunnel_backend.dart';

class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
    required this.isSystem,
  });

  final String packageName;
  final String label;
  final bool isSystem;

  static InstalledApp? tryFromMap(Map<dynamic, dynamic> map) {
    final packageName = map['packageName'];
    if (packageName is! String || packageName.isEmpty) return null;

    final label = map['label'];
    return InstalledApp(
      packageName: packageName,
      label: label is String && label.isNotEmpty ? label : packageName,
      isSystem: map['isSystem'] as bool? ?? false,
    );
  }
}

class TunnelChannel {
  TunnelChannel._();

  static final TunnelChannel instance = TunnelChannel._();

  static const MethodChannel _methods = MethodChannel(
    'org.bepass.oblivion/tunnel',
  );
  static const EventChannel _statusEvents = EventChannel(
    'org.bepass.oblivion/tunnel_status',
  );
  static const EventChannel _logEvents = EventChannel(
    'org.bepass.oblivion/tunnel_logs',
  );

  Stream<TunnelStatus>? _statusStream;
  Stream<String>? _logStream;
  Future<DesktopTunnelBackend?>? _desktop;

  static bool get _usesNativeChannels {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  Future<DesktopTunnelBackend?> _desktopBackend() {
    if (_usesNativeChannels) return Future<DesktopTunnelBackend?>.value();
    return _desktop ??= DesktopTunnelBackend.open();
  }

  Stream<TunnelStatus> get statusStream {
    return _statusStream ??= _buildStatusStream().asBroadcastStream();
  }

  Stream<TunnelStatus> _buildStatusStream() {
    if (_usesNativeChannels) {
      return _statusEvents
          .receiveBroadcastStream()
          .where((event) => event is Map)
          .map((event) => TunnelStatus.fromMap(event as Map));
    }

    return Stream<TunnelStatus>.multi((controller) async {
      final backend = await _desktopBackend();
      if (backend == null) {
        await controller.close();
        return;
      }
      final subscription = backend.statusStream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  Stream<String> get logStream {
    return _logStream ??= _buildLogStream().asBroadcastStream();
  }

  Stream<String> _buildLogStream() {
    if (_usesNativeChannels) {
      return _logEvents
          .receiveBroadcastStream()
          .where((event) => event is String)
          .cast<String>();
    }

    return Stream<String>.multi((controller) async {
      final backend = await _desktopBackend();
      if (backend == null) {
        await controller.close();
        return;
      }
      final subscription = backend.logStream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  Future<bool> prepare() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.prepare() ?? false;
    }
    final granted = await _methods.invokeMethod<bool>('prepare');
    return granted ?? false;
  }

  Future<void> connect(
    TunnelSettings settings, {
    String? psiphonServerEntries,
  }) async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.connect(
        settings,
        psiphonServerEntries: psiphonServerEntries,
      );
    }
    return _methods.invokeMethod<void>('connect', <String, dynamic>{
      'settings': <String, dynamic>{
        ...settings.toPlatformPayload(),
        'psiphonServerEntries': ?psiphonServerEntries,
      },
      'arguments': settings.toCoreArguments(),
    });
  }

  Future<void> disconnect() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.disconnect();
    }
    return _methods.invokeMethod<void>('disconnect');
  }

  Future<TunnelStatus> currentStatus() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.currentStatus() ?? TunnelStatus.initial;
    }
    final raw = await _methods.invokeMethod<Map<dynamic, dynamic>>('status');
    if (raw == null) return TunnelStatus.initial;
    return TunnelStatus.fromMap(raw);
  }

  Future<String> readLogs() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.readLogs() ?? '';
    }
    final logs = await _methods.invokeMethod<String>('readLogs');
    return logs ?? '';
  }

  Future<void> clearLogs() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.clearLogs();
    }
    return _methods.invokeMethod<void>('clearLogs');
  }

  Future<int?> deviceMemoryMb() async {
    if (Platform.isAndroid) {
      final raw = await _methods.invokeMethod<Map<dynamic, dynamic>>(
        'deviceMemory',
      );
      final total = (raw?['totalMb'] as num?)?.toInt();
      return raw?['lowRam'] == true ? 1024 : total;
    }
    if (Platform.isLinux) {
      final meminfo = await File('/proc/meminfo').readAsString();
      final match = RegExp(
        r'^MemTotal:\s+(\d+)\s+kB',
        multiLine: true,
      ).firstMatch(meminfo);
      final kilobytes = int.tryParse(match?.group(1) ?? '');
      return kilobytes == null ? null : kilobytes ~/ 1024;
    }
    return null;
  }

  static bool get canExportText =>
      Platform.isAndroid ||
      Platform.isLinux ||
      Platform.isWindows ||
      Platform.isMacOS;

  Future<String?> exportText(String name, String text) async {
    if (Platform.isAndroid) {
      final shared = await _methods.invokeMethod<bool>(
        'shareText',
        <String, String>{'name': name, 'text': text},
      );
      return shared == true ? '' : null;
    }
    final directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    await file.writeAsString(text);
    return file.path;
  }

  Future<String> coreVersion() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.coreVersion() ?? 'unavailable';
    }
    final version = await _methods.invokeMethod<String>('coreVersion');
    return version ?? 'unknown';
  }

  Future<String?> coreBinary() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.corePath;
    }
    if (!Platform.isAndroid) return null;
    return _methods.invokeMethod<String>('coreBinary');
  }

  Future<String> psiphonVersion() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.psiphonVersion() ?? 'unavailable';
    }
    final version = await _methods.invokeMethod<String>('psiphonVersion');
    return version ?? 'unknown';
  }

  Future<TunnelCapability> capability() async {
    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      if (backend == null) {
        return const TunnelCapability(embedded: false, privileged: false);
      }
      return TunnelCapability(
        embedded: backend.tunnelDeviceAvailable,
        privileged: backend.isPrivileged,
      );
    }

    final raw = await _methods.invokeMethod<Map<dynamic, dynamic>>(
      'capabilities',
    );
    if (raw == null) {
      return const TunnelCapability(embedded: true, privileged: true);
    }
    return TunnelCapability.fromMap(raw);
  }

  Future<bool> submitLoginCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;

    if (!_usesNativeChannels) {
      final backend = await _desktopBackend();
      return backend?.submitLoginCode(trimmed) ?? false;
    }

    final accepted = await _methods.invokeMethod<bool>(
      'submitLoginCode',
      <String, dynamic>{'code': trimmed},
    );
    return accepted ?? false;
  }

  Future<bool> requestNotifications() async {
    if (!_usesNativeChannels) return true;
    final granted = await _methods.invokeMethod<bool>('requestNotifications');
    return granted ?? false;
  }

  Future<List<InstalledApp>> installedApps({bool includeSystem = false}) async {
    if (!_usesNativeChannels) return const <InstalledApp>[];

    final raw = await _methods.invokeListMethod<Map<dynamic, dynamic>>(
      'installedApps',
      <String, dynamic>{'includeSystem': includeSystem},
    );
    if (raw == null) return const <InstalledApp>[];

    return <InstalledApp>[
      for (final entry in raw) ?InstalledApp.tryFromMap(entry),
    ];
  }

  Future<Uint8List?> appIcon(String packageName) async {
    if (!_usesNativeChannels) return null;
    return _methods.invokeMethod<Uint8List>('appIcon', <String, dynamic>{
      'packageName': packageName,
    });
  }
}
