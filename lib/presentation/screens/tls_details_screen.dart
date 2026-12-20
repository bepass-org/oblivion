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
import 'advanced_screen.dart' show fingerprintTitle;

const String _chromeCompression = 'brotli';
const String _firefoxCompression = 'zlib:brotli:zstd';
const String _ownCompression = '\u0000own';

String tlsAlpsTitle(L10n l10n, TlsAlps value) => switch (value) {
  TlsAlps.off => l10n.valueOff,
  TlsAlps.current => l10n.tlsAlpsNew,
  TlsAlps.previous => l10n.tlsAlpsOld,
};

String tlsAlpsDesc(L10n l10n, TlsAlps value) => switch (value) {
  TlsAlps.off => l10n.tlsAlpsOffDesc,
  TlsAlps.current => l10n.tlsAlpsNewDesc,
  TlsAlps.previous => l10n.tlsAlpsOldDesc,
};

class TlsDetailsScreen extends ConsumerWidget {
  const TlsDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);
    final profile = settings.tlsProfile;
    final custom = settings.withCustomTls();
    final preset = settings.tlsFingerprint.profile != null;

    void change(TunnelSettings Function(TunnelSettings) apply) =>
        controller.update((s) => apply(s.withCustomTls()));

    String shown(String value) =>
        value.trim().isEmpty ? l10n.valueDefault : value.trim();

    Widget textRow({
      required String title,
      required String description,
      required String value,
      required String placeholder,
      required String? Function(String) check,
      required TunnelSettings Function(TunnelSettings, String) apply,
      bool digitsOnly = false,
    }) {
      return SettingsRow(
        title: title,
        value: shown(value),
        onTap: () => showTextEditorSheet(
          context: context,
          title: title,
          description: description,
          initial: value,
          placeholder: placeholder,
          digitsOnly: digitsOnly,
          cancelLabel: l10n.cancel,
          saveLabel: l10n.save,
          validator: (v) => v.trim().isEmpty ? null : check(v),
          onSaved: (v) => change((s) => apply(s, v.trim())),
        ),
      );
    }

    Widget switchRow({
      required String title,
      required String description,
      required bool value,
      required TunnelSettings Function(TunnelSettings, bool) apply,
    }) {
      return SettingsRow(
        title: title,
        subtitle: description,
        trailing: AppSwitch(
          value: value,
          onChanged: (v) => change((s) => apply(s, v)),
        ),
      );
    }

    final compression = profile.certCompression;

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
                ScreenHeader(title: l10n.tlsDetails),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  header: l10n.sectionTlsSuites,
                  footer: preset
                      ? l10n.tlsDetailsPresetNote(
                          fingerprintTitle(l10n, settings.tlsFingerprint),
                        )
                      : null,
                  children: <Widget>[
                    textRow(
                      title: l10n.tlsCiphers,
                      description: l10n.tlsCiphersDesc,
                      value: profile.ciphers,
                      placeholder: 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256',
                      check: (v) => TunnelSettings.isCipherList(v)
                          ? null
                          : l10n.tlsCiphersRefusal,
                      apply: (s, v) => s.copyWith(tlsCiphers: v),
                    ),
                    textRow(
                      title: l10n.tls13Ciphers,
                      description: l10n.tls13CiphersDesc,
                      value: profile.tls13Ciphers,
                      placeholder:
                          'TLS_AES_128_GCM_SHA256:TLS_CHACHA20_POLY1305_SHA256',
                      check: (v) => TunnelSettings.isTls13CipherList(v)
                          ? null
                          : l10n.tls13CiphersRefusal,
                      apply: (s, v) => s.copyWith(tls13Ciphers: v),
                    ),
                    textRow(
                      title: l10n.tlsGroups,
                      description: l10n.tlsGroupsDesc,
                      value: profile.groups,
                      placeholder: 'X25519MLKEM768:X25519:P-256:P-384',
                      check: (v) => TunnelSettings.isGroupList(v)
                          ? null
                          : l10n.tlsGroupsRefusal,
                      apply: (s, v) => s.copyWith(tlsGroups: v),
                    ),
                    textRow(
                      title: l10n.tlsKeyShares,
                      description: l10n.tlsKeySharesDesc,
                      value: profile.keyShares,
                      placeholder: custom.effectiveTlsGroups.take(2).join(':'),
                      check: (v) => custom.keySharesFit(v)
                          ? null
                          : l10n.tlsKeySharesRefusal,
                      apply: (s, v) => s.copyWith(tlsKeyShares: v),
                    ),
                    textRow(
                      title: l10n.tlsSigalgs,
                      description: l10n.tlsSigalgsDesc,
                      value: profile.sigalgs,
                      placeholder: 'ecdsa_secp256r1_sha256:rsa_pss_rsae_sha256',
                      check: (v) => TunnelSettings.isSigalgList(v)
                          ? null
                          : l10n.tlsSigalgsRefusal,
                      apply: (s, v) => s.copyWith(tlsSigalgs: v),
                    ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionTlsExtensions,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.tlsCertCompression,
                      value: compression.isEmpty ? l10n.valueOff : compression,
                      onTap: () => showChoiceSheet<String>(
                        context: context,
                        title: l10n.tlsCertCompression,
                        selected: switch (compression) {
                          '' ||
                          _chromeCompression ||
                          _firefoxCompression => compression,
                          _ => _ownCompression,
                        },
                        reportReselect: true,
                        options: <PickerOption<String>>[
                          PickerOption(
                            value: '',
                            title: l10n.valueOff,
                            subtitle: l10n.tlsCertCompressionNoneDesc,
                          ),
                          PickerOption(
                            value: _chromeCompression,
                            title: _chromeCompression,
                            subtitle: l10n.tlsCertCompressionChromeDesc,
                          ),
                          PickerOption(
                            value: _firefoxCompression,
                            title: _firefoxCompression,
                            subtitle: l10n.tlsCertCompressionFirefoxDesc,
                          ),
                          PickerOption(
                            value: _ownCompression,
                            title: l10n.customList,
                          ),
                        ],
                        onSelected: (choice) {
                          if (choice != _ownCompression) {
                            change(
                              (s) => s.copyWith(tlsCertCompression: choice),
                            );
                            return;
                          }
                          showTextEditorSheet(
                            context: context,
                            title: l10n.tlsCertCompression,
                            initial: compression,
                            placeholder: 'zstd:brotli',
                            cancelLabel: l10n.cancel,
                            saveLabel: l10n.save,
                            validator: (v) =>
                                TunnelSettings.isCertCompressionList(v)
                                ? null
                                : l10n.tlsCertCompressionRefusal,
                            onSaved: (v) => change(
                              (s) => s.copyWith(tlsCertCompression: v.trim()),
                            ),
                          );
                        },
                      ),
                    ),
                    SettingsRow(
                      title: l10n.tlsAlps,
                      value: tlsAlpsTitle(l10n, profile.alps),
                      onTap: () => showChoiceSheet<TlsAlps>(
                        context: context,
                        title: l10n.tlsAlps,
                        selected: profile.alps,
                        options: TlsAlps.values
                            .map(
                              (v) => PickerOption<TlsAlps>(
                                value: v,
                                title: tlsAlpsTitle(l10n, v),
                                subtitle: tlsAlpsDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) =>
                            change((s) => s.copyWith(tlsAlps: v)),
                      ),
                    ),
                    textRow(
                      title: l10n.tlsServerPadding,
                      description: l10n.tlsServerPaddingDesc,
                      value: profile.serverPadding,
                      placeholder: '6000',
                      digitsOnly: true,
                      check: (v) => TunnelSettings.isServerPadding(v)
                          ? null
                          : l10n.numberRangeRefusal('0', '65535'),
                      apply: (s, v) => s.copyWith(tlsServerPadding: v),
                    ),
                    textRow(
                      title: l10n.tlsTrustAnchors,
                      description: l10n.tlsTrustAnchorsDesc,
                      value: profile.trustAnchors,
                      placeholder: '11129.9.1:11129.9.4',
                      check: (v) => TunnelSettings.isTrustAnchorList(v)
                          ? null
                          : l10n.tlsTrustAnchorsRefusal,
                      apply: (s, v) => s.copyWith(tlsTrustAnchors: v),
                    ),
                    switchRow(
                      title: l10n.grease,
                      description: l10n.greaseDesc,
                      value: profile.grease,
                      apply: (s, v) => s.copyWith(grease: v),
                    ),
                    switchRow(
                      title: l10n.greaseSigalgs,
                      description: l10n.greaseSigalgsDesc,
                      value: profile.greaseSigalgs,
                      apply: (s, v) => s.copyWith(greaseSigalgs: v),
                    ),
                    switchRow(
                      title: l10n.echGrease,
                      description: l10n.echGreaseDesc,
                      value: profile.echGrease,
                      apply: (s, v) => s.copyWith(echGrease: v),
                    ),
                    switchRow(
                      title: l10n.ocspStapling,
                      description: l10n.ocspStaplingDesc,
                      value: profile.ocspStapling,
                      apply: (s, v) => s.copyWith(ocspStapling: v),
                    ),
                    switchRow(
                      title: l10n.signedTimestamps,
                      description: l10n.signedTimestampsDesc,
                      value: profile.signedTimestamps,
                      apply: (s, v) => s.copyWith(signedTimestamps: v),
                    ),
                    switchRow(
                      title: l10n.sessionTicket,
                      description: l10n.sessionTicketDesc,
                      value: profile.sessionTicket,
                      apply: (s, v) => s.copyWith(sessionTicket: v),
                    ),
                    switchRow(
                      title: l10n.shuffleExtensions,
                      description: l10n.shuffleExtensionsDesc,
                      value: profile.shuffleExtensions,
                      apply: (s, v) => s.copyWith(shuffleExtensions: v),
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
