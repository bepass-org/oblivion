import 'dart:ui' show AppExitResponse, PlatformDispatcher;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/platform/desktop_shell.dart';
import 'data/services/crash_book.dart';
import 'data/services/desktop_tunnel_backend.dart';
import 'data/services/settings_store.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/providers/log_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      systemNavigationBarColor: Color(0x00000000),
    ),
  );

  DesktopShell.instance.prepareWindow();

  final store = await SettingsStore.open();
  final crashes = await CrashBook.open();
  _recordCrashes(crashes);

  _installShutdownGuard();

  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(store),
        crashBookProvider.overrideWithValue(crashes),
      ],
      child: const OblivionApp(),
    ),
  );
}

void _recordCrashes(CrashBook crashes) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    crashes.record(
      CrashKind.app,
      details.exceptionAsString(),
      <String>[
        if (details.context != null) '${details.context}',
        if (details.stack != null) '${details.stack}',
      ].join('\n'),
    );
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crashes.record(CrashKind.app, '$error', '$stack');
    return false;
  };
}

void _installShutdownGuard() {
  AppLifecycleListener(
    onExitRequested: () async {
      DesktopTunnelBackend.current?.shutdown();
      return AppExitResponse.exit;
    },
    onDetach: () => DesktopTunnelBackend.current?.shutdown(),
  );
}
