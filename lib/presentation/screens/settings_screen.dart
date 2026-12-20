import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../data/services/settings_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/developer_note.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';
import 'advanced_screen.dart';
import 'psiphon_screen.dart';
import 'split_tunnel_screen.dart';
import 'tor_screen.dart';
import 'warp_screen.dart';
import 'xray_screen.dart';

String methodTitle(L10n l10n, ConnectionMethod value) => switch (value) {
  ConnectionMethod.warp => l10n.sectionWarp,
  ConnectionMethod.psiphon => l10n.corePsiphon,
  ConnectionMethod.tor => l10n.coreTor,
  ConnectionMethod.xray => l10n.sectionXray,
};

String methodDesc(L10n l10n, ConnectionMethod value) => switch (value) {
  ConnectionMethod.warp => l10n.methodWarpDesc,
  ConnectionMethod.psiphon => l10n.corePsiphonDesc,
  ConnectionMethod.tor => l10n.coreTorDesc,
  ConnectionMethod.xray => l10n.methodXrayDesc,
};

String methodSettingsTitle(L10n l10n, ConnectionMethod value) =>
    switch (value) {
      ConnectionMethod.warp => l10n.warpSettings,
      ConnectionMethod.psiphon => l10n.psiphonDetails,
      ConnectionMethod.tor => l10n.torSettings,
      ConnectionMethod.xray => l10n.xraySettings,
    };

String methodSummary(L10n l10n, TunnelSettings settings) =>
    switch (settings.method) {
      ConnectionMethod.warp => protocolShortTitle(l10n, settings.protocol),
      ConnectionMethod.psiphon => psiphonModeTitle(l10n, settings.psiphonMode),
      ConnectionMethod.tor => torBridgesTitle(l10n, settings.torBridges),
      ConnectionMethod.xray => xrayServerValue(l10n, settings),
    };

Widget methodScreen(ConnectionMethod value) => switch (value) {
  ConnectionMethod.warp => const WarpScreen(),
  ConnectionMethod.psiphon => const PsiphonScreen(),
  ConnectionMethod.tor => const TorScreen(),
  ConnectionMethod.xray => const XrayScreen(),
};

List<ConnectionMethod> get offeredMethods => <ConnectionMethod>[
  for (final value in ConnectionMethod.values)
    if (value != ConnectionMethod.xray || Platform.isAndroid) value,
];

String routingTitle(L10n l10n, RoutingMode value) => switch (value) {
  RoutingMode.socksOnly => l10n.routingSocks,
  RoutingMode.systemProxy => l10n.routingSystem,
  RoutingMode.fullTunnel => l10n.tunnelModeActive,
};

bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;

String routingDesc(L10n l10n, RoutingMode value) => switch (value) {
  RoutingMode.socksOnly => l10n.routingSocksDesc,
  RoutingMode.systemProxy => l10n.routingSystemDesc,
  RoutingMode.fullTunnel =>
    isMobilePlatform ? l10n.routingTunnelDescMobile : l10n.routingTunnelDesc,
};

String appearanceLabel(L10n l10n, Appearance appearance) =>
    switch (appearance) {
      Appearance.dark => l10n.themeDark,
      Appearance.black => l10n.themeBlack,
      Appearance.light => l10n.themeLight,
      Appearance.system => l10n.themeSystem,
    };

String proxyLabel(String url) {
  var rest = url.trim();
  final scheme = rest.indexOf('://');
  if (scheme >= 0) rest = rest.substring(scheme + 3);
  final credentials = rest.lastIndexOf('@');
  if (credentials >= 0) rest = rest.substring(credentials + 1);
  return rest;
}

bool isIpAddress(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;
  return InternetAddress.tryParse(trimmed) != null;
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;

    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);
    final prefs = ref.watch(appPreferencesProvider);
    final prefsController = ref.read(appPreferencesProvider.notifier);
    final tunnelIdle = ref.watch(tunnelProvider).stage.isIdle;
    final method = settings.method;
    if (Platform.isAndroid) ref.listen(installedAppsProvider, (_, _) {});

    return CupertinoPageScaffold(
      backgroundColor: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                ScreenHeader(title: l10n.settings),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  header: l10n.sectionConnection,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.connectionMethod,
                      subtitle: tunnelIdle
                          ? methodDesc(l10n, method)
                          : l10n.methodNeedsDisconnect,
                      value: methodTitle(l10n, method),
                      enabled: tunnelIdle,
                      onTap: () => showChoiceSheet<ConnectionMethod>(
                        context: context,
                        title: l10n.connectionMethod,
                        selected: method,
                        options: <PickerOption<ConnectionMethod>>[
                          for (final value in offeredMethods)
                            PickerOption(
                              value: value,
                              title: methodTitle(l10n, value),
                              subtitle: methodDesc(l10n, value),
                            ),
                        ],
                        onSelected: (v) =>
                            controller.update((s) => s.withMethod(v)),
                      ),
                    ),
                    SettingsRow(
                      title: methodSettingsTitle(l10n, method),
                      value: methodSummary(l10n, settings),
                      destructive:
                          settings.usesXray &&
                          settings.xrayLink.isNotEmpty &&
                          settings.xrayServer == null,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => methodScreen(method),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.devNote,
                      subtitle: l10n.devNoteDesc,
                      onTap: () => showDeveloperNote(context),
                    ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionRouting,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.routingMode,
                      subtitle: routingDesc(l10n, settings.routingMode),
                      value: routingTitle(l10n, settings.routingMode),
                      onTap: () => showChoiceSheet<RoutingMode>(
                        context: context,
                        title: l10n.routingMode,
                        selected: settings.routingMode,
                        options: RoutingMode.values
                            .where(
                              (v) =>
                                  !isMobilePlatform ||
                                  v != RoutingMode.systemProxy,
                            )
                            .map(
                              (v) => PickerOption<RoutingMode>(
                                value: v,
                                title: routingTitle(l10n, v),
                                subtitle: routingDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) => controller.update(
                          (s) => s.copyWith(routingMode: v),
                        ),
                      ),
                    ),
                    if (Platform.isAndroid)
                      SettingsRow(
                        title: l10n.splitTunnel,
                        subtitle: l10n.splitTunnelDesc,
                        value: settings.splitTunnelActive
                            ? '${splitModeTitle(l10n, settings.splitTunnelMode)}'
                                  ' · ${settings.bypassedApps.length}'
                            : l10n.splitTunnelDisabled,
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => const SplitTunnelScreen(),
                          ),
                        ),
                      ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionApp,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.language,
                      value: prefs.localeCode == 'fa' ? 'فارسی' : 'English',
                      onTap: () => showChoiceSheet<String>(
                        context: context,
                        title: l10n.language,
                        selected: prefs.localeCode,
                        options: const <PickerOption<String>>[
                          PickerOption(value: 'fa', title: 'فارسی'),
                          PickerOption(value: 'en', title: 'English'),
                        ],
                        onSelected: prefsController.setLocale,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.theme,
                      value: appearanceLabel(l10n, prefs.appearance),
                      onTap: () => showChoiceSheet<Appearance>(
                        context: context,
                        title: l10n.theme,
                        selected: prefs.appearance,
                        options: <PickerOption<Appearance>>[
                          for (final appearance in Appearance.values)
                            PickerOption(
                              value: appearance,
                              title: appearanceLabel(l10n, appearance),
                              subtitle: appearance == Appearance.black
                                  ? l10n.themeBlackDesc
                                  : null,
                            ),
                        ],
                        onSelected: prefsController.setAppearance,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.sectionAdvanced,
                      subtitle: l10n.advancedDesc,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => const AdvancedScreen(),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.resetSettings,
                      subtitle: l10n.resetSettingsDesc,
                      destructive: true,
                      onTap: () async {
                        final confirmed = await showConfirmDialog(
                          context: context,
                          title: l10n.resetConfirmTitle,
                          message: l10n.resetConfirmBody,
                          confirmLabel: l10n.confirm,
                          cancelLabel: l10n.cancel,
                        );
                        if (confirmed) await controller.reset();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
