import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/kernel_version.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../data/models/xray_config.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';

String xrayServerValue(L10n l10n, TunnelSettings settings) {
  if (settings.xrayLink.isEmpty) return l10n.xrayServerUnset;
  final server = settings.xrayServer;
  return server == null ? l10n.xrayLinkInvalid : server.label;
}

String kernelNote(L10n l10n, KernelVersion kernel) => kernel.carriesDecoy222
    ? l10n.kernelDecoySupported(kernel.toString())
    : l10n.kernelDecoyUnsupported(kernel.toString());

String dialModePresetDesc(L10n l10n, String preset, KernelVersion? kernel) {
  final desc = switch (preset) {
    'oob.0' => l10n.dialModeOobDesc,
    'oob.0,0' => l10n.dialModeOobTwoDesc,
    'ttl.10' => l10n.dialModeTtlDesc,
    _ => l10n.dialModeDecoyDesc(preset.split('.').skip(2).join('.')),
  };
  if (!usesDecoy222(preset) || kernel == null || kernel.carriesDecoy222) {
    return desc;
  }
  return '$desc\n${l10n.kernelDecoyUnsupported(kernel.toString())}';
}

class XrayScreen extends ConsumerWidget {
  const XrayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);
    final kernel = ref.watch(kernelVersionProvider);
    final dialMode = settings.xrayDialMode;
    final decoyBlocked =
        usesDecoy222(dialMode) && kernel != null && !kernel.carriesDecoy222;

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
                ScreenHeader(title: l10n.sectionXray),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.xrayServer,
                      subtitle: l10n.xrayServerDesc,
                      value: xrayServerValue(l10n, settings),
                      destructive:
                          settings.xrayLink.isNotEmpty &&
                          settings.xrayServer == null,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.xrayLinkTitle,
                        description: l10n.xrayLinkHint,
                        initial: settings.xrayLink,
                        placeholder: 'vless://…',
                        multiline: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (value) {
                          final raw = value.trim();
                          if (raw.isEmpty) return null;
                          try {
                            XrayLink.parse(raw);
                            return null;
                          } catch (_) {
                            return l10n.xrayLinkInvalid;
                          }
                        },
                        onSaved: (value) => controller.update(
                          (s) => s.copyWith(xrayLink: value.trim()),
                        ),
                      ),
                    ),
                  ],
                ),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.dialMode,
                      subtitle: decoyBlocked
                          ? kernelNote(l10n, kernel)
                          : l10n.dialModeDesc,
                      value: dialMode.isEmpty ? l10n.valueOff : dialMode,
                      destructive: decoyBlocked,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.dialMode,
                        message: kernel == null
                            ? l10n.dialModeDesc
                            : kernelNote(l10n, kernel),
                        current: dialMode,
                        automaticTitle: l10n.valueOff,
                        automaticSubtitle: l10n.dialModeOffDesc,
                        presets: <PickerOption<String>>[
                          for (final preset in dialModePresets)
                            PickerOption(
                              value: preset,
                              title: preset,
                              subtitle: dialModePresetDesc(
                                l10n,
                                preset,
                                kernel,
                              ),
                            ),
                        ],
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.dialModeOwnDesc,
                        placeholder: dialModePresets[3],
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (value) =>
                            isDialMode(value) ? null : l10n.dialModeRefusal,
                        onSaved: (value) => controller.update(
                          (s) => s.copyWith(xrayDialMode: value),
                        ),
                      ),
                    ),
                    if (kernel != null)
                      SettingsRow(
                        title: l10n.kernelTitle,
                        subtitle: kernelNote(l10n, kernel),
                        value: kernel.toString(),
                        destructive: !kernel.carriesDecoy222,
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
