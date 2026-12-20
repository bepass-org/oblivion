import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/platform/desktop_shell.dart';
import 'core/theme/app_theme.dart';
import 'data/services/desktop_tunnel_backend.dart';
import 'data/services/settings_store.dart';
import 'l10n/generated/app_localizations.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/providers/log_providers.dart';
import 'presentation/providers/tunnel_providers.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/developer_note.dart';

class OblivionApp extends ConsumerWidget {
  const OblivionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPreferencesProvider);
    final locale = prefs.locale;

    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final brightness = switch (prefs.appearance) {
      Appearance.dark || Appearance.black => Brightness.dark,
      Appearance.light => Brightness.light,
      Appearance.system => platformBrightness,
    };
    final black = prefs.appearance == Appearance.black;

    return CupertinoApp(
      title: 'Oblivion',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        L10n.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: AppTheme.build(brightness, black: black),
      builder: (context, child) =>
          BlackTheme(enabled: black, child: child ?? const SizedBox.shrink()),
      home: const _Entry(),
    );
  }
}

class _Entry extends ConsumerStatefulWidget {
  const _Entry();

  @override
  ConsumerState<_Entry> createState() => _EntryState();
}

class _EntryState extends ConsumerState<_Entry> {
  bool _splashDone = false;
  bool _noteRaised = false;

  @override
  void initState() {
    super.initState();
    ref.read(logBookProvider);
  }

  String? _trayLocale;

  void _raiseDeveloperNote() {
    if (_noteRaised) return;
    if (ref.read(appPreferencesProvider).devNoteSeen) return;
    _noteRaised = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showDeveloperNote(context);
      if (!mounted) return;
      await ref.read(appPreferencesProvider.notifier).markDevNoteSeen();
    });
  }

  void _syncTray(L10n l10n, Locale locale) {
    if (!DesktopShell.isSupported) return;
    final tag = locale.toLanguageTag();
    if (_trayLocale == tag) return;
    _trayLocale = tag;

    DesktopShell.instance.attachTray(
      labels: DesktopShellLabels(
        show: l10n.trayShow,
        hide: l10n.trayHide,
        quit: l10n.trayQuit,
        stageIdle: l10n.trayStageIdle,
        stageBusy: l10n.trayStageBusy,
        stageActive: l10n.trayStageActive,
      ),
      onQuit: () async {
        await ref.read(tunnelProvider.notifier).disconnect();
        DesktopTunnelBackend.current?.shutdown();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (DesktopShell.isSupported) {
      _syncTray(L10n.of(context), Localizations.localeOf(context));
      ref.listen(tunnelProvider, (previous, next) {
        if (previous?.stage != next.stage) {
          DesktopShell.instance.syncStage(next.stage);
        }
      });
    }

    if (_splashDone) {
      _raiseDeveloperNote();
      return const HomeScreen();
    }

    return SplashScreen(onDone: () => setState(() => _splashDone = true));
  }
}
