import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/flag_icon.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';

String psiphonModeTitle(L10n l10n, PsiphonMode value) => switch (value) {
  PsiphonMode.auto => l10n.psiphonModeAuto,
  PsiphonMode.cdn => l10n.psiphonModeCdn,
  PsiphonMode.direct => l10n.psiphonModeDirect,
};

String psiphonModeDesc(L10n l10n, PsiphonMode value) => switch (value) {
  PsiphonMode.auto => l10n.psiphonModeAutoDesc,
  PsiphonMode.cdn => l10n.psiphonModeCdnDesc,
  PsiphonMode.direct => l10n.psiphonModeDirectDesc,
};

class PsiphonScreen extends ConsumerWidget {
  const PsiphonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);

    final country = settings.psiphonCountry.trim().toUpperCase();
    final countries = <String>{
      ...psiphonCountries,
      ...ref.watch(psiphonRegionsProvider),
      if (country.isNotEmpty) country,
    }.toList()..sort();
    final tunnelIdle = ref.watch(tunnelProvider).stage.isIdle;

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
                ScreenHeader(title: l10n.psiphonSettings),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  children: <Widget>[
                    if (settings.usesChain)
                      SettingsRow(
                        title: l10n.placePsiphonChain,
                        subtitle: l10n.chainNeedsTcp,
                      ),
                    if (settings.usesPsiphonHelper)
                      SettingsRow(
                        title: l10n.psiphonHelperTitle,
                        subtitle: l10n.psiphonHelperDesc(
                          settings.handshakeViaValue,
                        ),
                      ),
                    if (settings.usesPsiphon)
                      SettingsRow(
                        title: l10n.psiphonCountry,
                        subtitle: l10n.psiphonCountryDesc,
                        value: country.isEmpty
                            ? l10n.psiphonCountryAuto
                            : country,
                        trailing: country.isEmpty
                            ? null
                            : FlagIcon(countryCode: country),
                        onTap: () => showCountrySheet(
                          context: context,
                          title: l10n.psiphonCountry,
                          selected: country,
                          autoLabel: l10n.psiphonCountryAuto,
                          countryCodes: countries,
                          onSelected: (value) => controller.update(
                            (s) => s.copyWith(psiphonCountry: value),
                          ),
                        ),
                      ),
                    SettingsRow(
                      title: l10n.psiphonMode,
                      subtitle: psiphonModeDesc(l10n, settings.psiphonMode),
                      value: psiphonModeTitle(l10n, settings.psiphonMode),
                      onTap: () => showChoiceSheet<PsiphonMode>(
                        context: context,
                        title: l10n.psiphonMode,
                        selected: settings.psiphonMode,
                        options: PsiphonMode.values
                            .map(
                              (value) => PickerOption<PsiphonMode>(
                                value: value,
                                title: psiphonModeTitle(l10n, value),
                                subtitle: psiphonModeDesc(l10n, value),
                              ),
                            )
                            .toList(),
                        onSelected: (value) => controller.update(
                          (s) => s.copyWith(psiphonMode: value),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.psiphonTactics,
                      subtitle: psiphonTacticsDesc(
                        l10n,
                        settings.psiphonTactics,
                      ),
                      value: psiphonTacticsTitle(l10n, settings.psiphonTactics),
                      onTap: () => showChoiceSheet<PsiphonTactics>(
                        context: context,
                        title: l10n.psiphonTactics,
                        message: l10n.psiphonTacticsDesc,
                        selected: settings.psiphonTactics,
                        options: PsiphonTactics.values
                            .map(
                              (value) => PickerOption<PsiphonTactics>(
                                value: value,
                                title: psiphonTacticsTitle(l10n, value),
                                subtitle: psiphonTacticsDesc(l10n, value),
                              ),
                            )
                            .toList(),
                        onSelected: (value) => controller.update(
                          (s) => s.copyWith(psiphonTactics: value),
                        ),
                      ),
                    ),
                  ],
                ),
                if (settings.psiphonUsesCdnFronting)
                  SettingsGroup(
                    header: l10n.psiphonCdnFronting,
                    children: <Widget>[
                      SettingsRow(
                        title: l10n.psiphonCdnIps,
                        subtitle: l10n.psiphonCdnIpsDesc,
                        value: describeList(settings.psiphonCdnIps),
                        onTap: () => showTextEditorSheet(
                          context: context,
                          title: l10n.psiphonCdnIps,
                          description: l10n.psiphonCdnIpsDesc,
                          initial: settings.psiphonCdnIps,
                          multiline: true,
                          placeholder: '23.215.0.206\n104.16.0.0/13',
                          cancelLabel: l10n.cancel,
                          saveLabel: l10n.save,
                          onSaved: (value) => controller.update(
                            (s) => s.copyWith(psiphonCdnIps: value.trim()),
                          ),
                        ),
                      ),
                      if (settings.psiphonCdnIps.trim().isNotEmpty)
                        SettingsRow(
                          title: l10n.psiphonCdnSni,
                          subtitle: l10n.psiphonCdnSniDesc,
                          value: describeList(settings.psiphonCdnSni),
                          onTap: () => showTextEditorSheet(
                            context: context,
                            title: l10n.psiphonCdnSni,
                            description: l10n.psiphonCdnSniDesc,
                            initial: settings.psiphonCdnSni,
                            multiline: true,
                            placeholder: 'www.example.com',
                            cancelLabel: l10n.cancel,
                            saveLabel: l10n.save,
                            onSaved: (value) => controller.update(
                              (s) => s.copyWith(psiphonCdnSni: value.trim()),
                            ),
                          ),
                        ),
                      SettingsRow(
                        title: l10n.psiphonCdnSets,
                        subtitle: l10n.psiphonCdnSetsDesc,
                        value: cdnSetsSummary(l10n, settings),
                        onTap: () => showMultiChoiceSheet<String>(
                          context: context,
                          title: l10n.psiphonCdnSets,
                          message: l10n.psiphonCdnSetsDesc,
                          selected: settings.psiphonCdnSets,
                          options: psiphonCdnSetNames
                              .map(
                                (name) => PickerOption<String>(
                                  value: name,
                                  title: name,
                                ),
                              )
                              .toList(),
                          cancelLabel: l10n.cancel,
                          saveLabel: l10n.save,
                          onSaved: (value) => controller.update(
                            (s) => s.copyWith(psiphonCdnSets: value),
                          ),
                        ),
                      ),
                    ],
                  ),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.psiphonBundledList,
                      subtitle: l10n.psiphonBundledListDesc,
                      trailing: AppSwitch(
                        value: settings.psiphonBundledList,
                        onChanged: (value) => controller.update(
                          (s) => s.copyWith(psiphonBundledList: value),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.psiphonClearData,
                      subtitle: tunnelIdle
                          ? l10n.psiphonClearDataDesc
                          : l10n.psiphonClearDataBusy,
                      destructive: true,
                      enabled: tunnelIdle,
                      onTap: tunnelIdle
                          ? () => _clearData(context, ref, l10n)
                          : null,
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

  Future<void> _clearData(
    BuildContext context,
    WidgetRef ref,
    L10n l10n,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.psiphonClearData,
      message: l10n.psiphonClearDataConfirm,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
    if (!ref.read(tunnelProvider).stage.isIdle) return;

    final cleared = await ref.read(psiphonDataProvider).clear();
    if (cleared) await ref.read(psiphonRegionsProvider.notifier).forget();
    if (!context.mounted) return;
    await showNoticeDialog(
      context: context,
      title: l10n.psiphonClearData,
      message: cleared ? l10n.psiphonDataCleared : l10n.psiphonDataNotCleared,
      dismissLabel: l10n.confirm,
    );
  }
}

String psiphonTacticsTitle(L10n l10n, PsiphonTactics value) => switch (value) {
  PsiphonTactics.auto => l10n.endpointAuto,
  PsiphonTactics.off => l10n.valueOff,
  PsiphonTactics.on => l10n.valueOn,
};

String psiphonTacticsDesc(L10n l10n, PsiphonTactics value) => switch (value) {
  PsiphonTactics.auto => l10n.psiphonTacticsAutoDesc,
  PsiphonTactics.off => l10n.psiphonTacticsOffDesc,
  PsiphonTactics.on => l10n.psiphonTacticsOnDesc,
};

String cdnSetsSummary(L10n l10n, TunnelSettings settings) {
  final sets = settings.psiphonCdnSetList;
  if (sets.isNotEmpty) return describeList(sets.join(' '));
  return settings.psiphonCdnIps.trim().isEmpty
      ? l10n.psiphonCdnSetsAll
      : l10n.psiphonCdnSetsNone;
}

String describeList(String raw) {
  final entries = raw
      .split(RegExp(r'[\s,;]+'))
      .map((entry) => entry.trim())
      .where((entry) => entry.isNotEmpty)
      .toList();
  if (entries.isEmpty) return '—';
  if (entries.length == 1) return entries.first;
  return '${entries.first} +${entries.length - 1}';
}
