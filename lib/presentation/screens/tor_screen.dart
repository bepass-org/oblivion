import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';

String torRelaysTitle(L10n l10n, TorRelays value) => switch (value) {
  TorRelays.auto => l10n.torRelaysAuto,
  TorRelays.only => l10n.torRelaysOnly,
  TorRelays.off => l10n.torRelaysOff,
};

String torBridgesTitle(L10n l10n, TorBridges value) => switch (value) {
  TorBridges.auto => l10n.torBridgesAuto,
  TorBridges.first => l10n.torBridgesFirst,
  TorBridges.never => l10n.torBridgesNever,
  TorBridges.own => l10n.torBridgesOwn,
};

String torRelayPortsTitle(L10n l10n, TorRelayPorts value) => switch (value) {
  TorRelayPorts.web => l10n.torRelayPortsWeb,
  TorRelayPorts.any => l10n.torRelayPortsAny,
};

String torRelayPortsDesc(L10n l10n, TorRelayPorts value) => switch (value) {
  TorRelayPorts.web => l10n.torRelayPortsWebDesc,
  TorRelayPorts.any => l10n.torRelayPortsAnyDesc,
};

class TorScreen extends ConsumerWidget {
  const TorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);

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
                ScreenHeader(title: l10n.coreTor),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  children: <Widget>[
                    if (settings.usesTor)
                      SettingsRow(
                        title: l10n.torBridges,
                        subtitle: l10n.torBridgesDesc,
                        value: torBridgesTitle(l10n, settings.torBridges),
                        onTap: () => showChoiceSheet<TorBridges>(
                          context: context,
                          title: l10n.torBridges,
                          selected: settings.torBridges,
                          options: TorBridges.values
                              .map(
                                (v) => PickerOption<TorBridges>(
                                  value: v,
                                  title: torBridgesTitle(l10n, v),
                                ),
                              )
                              .toList(),
                          onSelected: (v) => controller.update(
                            (s) => s.copyWith(torBridges: v),
                          ),
                        ),
                      ),
                    if (settings.usesTor &&
                        (settings.torBridges == TorBridges.auto ||
                            settings.torBridges == TorBridges.first))
                      SettingsRow(
                        title: l10n.torRelaysTitle,
                        subtitle: l10n.torRelaysDesc,
                        value: torRelaysTitle(l10n, settings.torRelays),
                        onTap: () => showChoiceSheet<TorRelays>(
                          context: context,
                          title: l10n.torRelaysTitle,
                          selected: settings.torRelays,
                          options: TorRelays.values
                              .map(
                                (v) => PickerOption<TorRelays>(
                                  value: v,
                                  title: torRelaysTitle(l10n, v),
                                ),
                              )
                              .toList(),
                          onSelected: (v) => controller.update(
                            (s) => s.copyWith(torRelays: v),
                          ),
                        ),
                      ),
                    if (settings.usesTor &&
                        settings.torRelays != TorRelays.off &&
                        (settings.torBridges == TorBridges.auto ||
                            settings.torBridges == TorBridges.first))
                      SettingsRow(
                        title: l10n.torRelayPorts,
                        subtitle: torRelayPortsDesc(
                          l10n,
                          settings.torRelayPorts,
                        ),
                        value: torRelayPortsTitle(l10n, settings.torRelayPorts),
                        onTap: () => showChoiceSheet<TorRelayPorts>(
                          context: context,
                          title: l10n.torRelayPorts,
                          selected: settings.torRelayPorts,
                          options: TorRelayPorts.values
                              .map(
                                (v) => PickerOption<TorRelayPorts>(
                                  value: v,
                                  title: torRelayPortsTitle(l10n, v),
                                  subtitle: torRelayPortsDesc(l10n, v),
                                ),
                              )
                              .toList(),
                          onSelected: (v) => controller.update(
                            (s) => s.copyWith(torRelayPorts: v),
                          ),
                        ),
                      ),
                    if (settings.usesTor &&
                        settings.torBridges == TorBridges.own)
                      SettingsRow(
                        title: l10n.torBridgeLines,
                        subtitle: settings.torBridgesMissing
                            ? l10n.torBridgeLinesRefusal
                            : null,
                        destructive: settings.torBridgesMissing,
                        value: '${settings.torBridgeLineList.length}',
                        onTap: () => showTextEditorSheet(
                          context: context,
                          title: l10n.torBridgeLines,
                          description: l10n.torBridgeLinesDesc,
                          initial: settings.torBridgeLines,
                          placeholder: 'obfs4 1.2.3.4:443 FINGERPRINT cert=... iat-mode=0',
                          multiline: true,
                          cancelLabel: l10n.cancel,
                          saveLabel: l10n.save,
                          validator: (v) =>
                              TunnelSettings.bridgeLines(v).isEmpty
                              ? l10n.torBridgeLinesRefusal
                              : null,
                          onSaved: (v) => controller.update(
                            (s) => s.copyWith(torBridgeLines: v.trim()),
                          ),
                        ),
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
