import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/mtu_plan.dart';
import '../../data/models/tunnel_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/mtu_optimizer_sheet.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';
import 'core_command_screen.dart';
import 'settings_screen.dart';
import 'tls_details_screen.dart';

String fingerprintTitle(L10n l10n, TlsFingerprint value) => switch (value) {
  TlsFingerprint.chrome => l10n.fingerprintChrome,
  TlsFingerprint.chrome120 => l10n.fingerprintChrome120,
  TlsFingerprint.firefox => l10n.fingerprintFirefox,
  TlsFingerprint.semiPython => l10n.fingerprintSemiPython,
  TlsFingerprint.go => l10n.fingerprintGo,
  TlsFingerprint.custom => l10n.fingerprintCustom,
};

String fingerprintDesc(L10n l10n, TlsFingerprint value) => switch (value) {
  TlsFingerprint.chrome => l10n.fingerprintChromeDesc,
  TlsFingerprint.chrome120 => l10n.fingerprintChrome120Desc,
  TlsFingerprint.firefox => l10n.fingerprintFirefoxDesc,
  TlsFingerprint.semiPython => l10n.fingerprintSemiPythonDesc,
  TlsFingerprint.go => l10n.fingerprintGoDesc,
  TlsFingerprint.custom => l10n.fingerprintCustomDesc,
};

List<PickerOption<String>> _presets(
  Iterable<String> values,
) => <PickerOption<String>>[
  for (final value in values) PickerOption<String>(value: value, title: value),
];

String quicOpenerTitle(L10n l10n, QuicOpener value) => switch (value) {
  QuicOpener.auto => l10n.quicOpenerAuto,
  QuicOpener.stun => l10n.quicOpenerStun,
  QuicOpener.quicV2 => l10n.quicOpenerQuicV2,
  QuicOpener.off => l10n.quicOpenerOff,
};

String quicOpenerDesc(L10n l10n, QuicOpener value) => switch (value) {
  QuicOpener.auto => l10n.quicOpenerAutoDesc,
  QuicOpener.stun => l10n.quicOpenerStunDesc,
  QuicOpener.quicV2 => l10n.quicOpenerQuicV2Desc,
  QuicOpener.off => l10n.quicOpenerOffDesc,
};

class AdvancedScreen extends ConsumerWidget {
  const AdvancedScreen({super.key});

  String _logTitle(L10n l10n, CoreLogLevel value) => switch (value) {
    CoreLogLevel.error => l10n.logLevelError,
    CoreLogLevel.warn => l10n.logLevelWarn,
    CoreLogLevel.info => l10n.logLevelInfo,
    CoreLogLevel.debug => l10n.logLevelDebug,
    CoreLogLevel.trace => l10n.logLevelTrace,
  };

  String _logDesc(L10n l10n, CoreLogLevel value) => switch (value) {
    CoreLogLevel.error => l10n.logLevelErrorDesc,
    CoreLogLevel.warn => l10n.logLevelWarnDesc,
    CoreLogLevel.info => l10n.logLevelInfoDesc,
    CoreLogLevel.debug => l10n.logLevelDebugDesc,
    CoreLogLevel.trace => l10n.logLevelTraceDesc,
  };

  String _perfTitle(L10n l10n, PerfProfile value) => switch (value) {
    PerfProfile.auto => l10n.perfAuto,
    PerfProfile.low => l10n.perfLow,
    PerfProfile.medium => l10n.perfMedium,
    PerfProfile.high => l10n.perfHigh,
  };

  String _perfDesc(L10n l10n, PerfProfile value) => switch (value) {
    PerfProfile.auto => l10n.perfAutoDesc,
    PerfProfile.low => l10n.perfLowDesc,
    PerfProfile.medium => l10n.perfMediumDesc,
    PerfProfile.high => l10n.perfHighDesc,
  };

  String _ruleSummary(L10n l10n, String raw) {
    final count = TunnelSettings.routeRules(raw).length;
    return count == 0 ? l10n.ruleNone : '$count';
  }

  String? _outOfRange(L10n l10n, String raw, int low, int high) {
    final parsed = int.tryParse(raw.trim());
    if (parsed != null && parsed >= low && parsed <= high) return null;
    return l10n.mtuRangeRefusal('$low', '$high');
  }

  String? _badPort(L10n l10n, String raw, int low, int high) {
    final parsed = int.tryParse(raw.trim());
    if (parsed != null && parsed >= low && parsed <= high) return null;
    return l10n.portRangeRefusal('$low', '$high');
  }

  String? _badSeconds(L10n l10n, String raw, int low, int high) {
    final parsed = int.tryParse(raw.trim());
    if (parsed != null && parsed >= low && parsed <= high) return null;
    return l10n.secondsRangeRefusal('$low', '$high');
  }

  List<String> _resolvers(String raw) => raw
      .split(RegExp(r'[,\s]+'))
      .map((part) => part.trim())
      .where(isIpAddress)
      .toList();

  bool _measurementBypassesTunnel() => Platform.isAndroid;

  Future<void> _optimiseMtu({
    required BuildContext context,
    required L10n l10n,
    required TunnelSettingsController controller,
    required TunnelSettings settings,
    required bool tunnelBusy,
  }) async {
    if (tunnelBusy && !_measurementBypassesTunnel()) {
      await showNoticeDialog(
        context: context,
        title: l10n.mtuOptimizeTitle,
        message: l10n.mtuOptimizeBusy,
        dismissLabel: l10n.confirm,
      );
      return;
    }

    final plan = await showMtuOptimizerSheet(
      context: context,
      settings: settings,
    );
    if (plan == null) return;

    await controller.update(
      (s) => s.copyWith(
        tunnelMtu: plan.tunnelMtu,
        coreMtu: plan.coreMtu,
        pathMtu: plan.pathMtu,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;

    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);
    final aether = settings.usesAether;

    final String capabilityLabel;
    if (isMobilePlatform) {
      capabilityLabel = '';
    } else {
      final capability = ref.watch(tunnelCapabilityProvider).value;
      if (capability == null) {
        capabilityLabel = '';
      } else if (!capability.embedded) {
        capabilityLabel = l10n.tunnelDeviceMissing;
      } else if (!capability.privileged) {
        capabilityLabel = l10n.tunnelNeedsPrivileges;
      } else {
        capabilityLabel = l10n.tunnelReady;
      }
    }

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
                ScreenHeader(title: l10n.sectionAdvanced),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),

                SettingsGroup(
                  header: l10n.sectionRules,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.ruleBlock,
                      subtitle: l10n.ruleBlockDesc,
                      value: _ruleSummary(l10n, settings.routeBlock),
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.ruleBlock,
                        description: l10n.ruleHint,
                        initial: settings.routeBlock,
                        placeholder: 'ads.example.com\nkeyword:tracker',
                        multiline: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(routeBlock: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.ruleDirect,
                      subtitle: l10n.ruleDirectDesc,
                      value: _ruleSummary(l10n, settings.routeDirect),
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.ruleDirect,
                        description: l10n.ruleHint,
                        initial: settings.routeDirect,
                        placeholder: 'private\nip:192.168.0.0/16',
                        multiline: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(routeDirect: v),
                        ),
                      ),
                    ),
                  ],
                ),

                SettingsGroup(
                  header: l10n.sectionNetwork,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.socksPort,
                      subtitle: l10n.proxyPortsDesc(
                        '${settings.httpProxyPort}',
                      ),
                      value: '${settings.socksPort}',
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.socksPort,
                        description: l10n.socksPortDesc,
                        initial: '${settings.socksPort}',
                        digitsOnly: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => _badPort(l10n, v, 1024, 65535),
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(socksPort: int.parse(v.trim())),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.allowLan,
                      subtitle: l10n.allowLanDesc,
                      trailing: AppSwitch(
                        value: settings.allowLan,
                        onChanged: (v) =>
                            controller.update((s) => s.copyWith(allowLan: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.dnsOverride,
                      subtitle: l10n.dnsOverrideDesc,
                      trailing: AppSwitch(
                        value: settings.overrideDns,
                        onChanged: (v) => controller.update(
                          (s) => s.copyWith(overrideDns: v),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.dnsServers,
                      value: '${settings.dnsPrimary}, ${settings.dnsSecondary}',
                      enabled: settings.overrideDns,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.dnsServers,
                        description: l10n.dnsServersDesc,
                        initial:
                            '${settings.dnsPrimary}, ${settings.dnsSecondary}',
                        placeholder: '1.1.1.1, 1.0.0.1',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) =>
                            _resolvers(v).isEmpty ? l10n.dnsRefusal : null,
                        onSaved: (v) {
                          final parts = _resolvers(v);
                          controller.update(
                            (s) => s.copyWith(
                              dnsPrimary: parts.first,
                              dnsSecondary: parts.length > 1 ? parts[1] : '',
                            ),
                          );
                        },
                      ),
                    ),
                    SettingsRow(
                      title: l10n.apiAddress,
                      value: settings.apiAddress.trim().isEmpty
                          ? l10n.endpointAuto
                          : settings.apiAddress.trim(),
                      enabled: aether,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.apiAddress,
                        message: l10n.apiAddressDesc,
                        current: settings.apiAddress,
                        automaticTitle: l10n.endpointAuto,
                        presets: _presets(TunnelSettings.apiNamePresets),
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.apiAddressDesc,
                        placeholder: '188.114.97.6:443',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isApiAddress(v)
                            ? null
                            : l10n.apiAddressRefusal,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(apiAddress: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.apiSni,
                      value: settings.apiSni.trim().isEmpty
                          ? l10n.endpointAuto
                          : settings.apiSni.trim(),
                      enabled: aether,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.apiSni,
                        message: l10n.apiSniDesc,
                        current: settings.apiSni,
                        automaticTitle: l10n.endpointAuto,
                        presets: _presets(TunnelSettings.apiNamePresets),
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.apiSniDesc,
                        placeholder: 'api.cloudflareclient.com',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isServerName(v)
                            ? null
                            : l10n.serverNameRefusal,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(apiSni: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.apiHost,
                      value: settings.apiHost.trim().isEmpty
                          ? l10n.endpointAuto
                          : settings.apiHost.trim(),
                      enabled: aether,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.apiHost,
                        message: l10n.apiHostDesc,
                        current: settings.apiHost,
                        automaticTitle: l10n.endpointAuto,
                        presets: _presets(TunnelSettings.apiNamePresets),
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.apiHostDesc,
                        placeholder: 'api.devices.cloudflare.com',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isServerName(v)
                            ? null
                            : l10n.serverNameRefusal,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(apiHost: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.upstream,
                      value: settings.upstreamValue.isEmpty
                          ? l10n.valueOff
                          : proxyLabel(settings.upstreamValue),
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.upstream,
                        description: l10n.upstreamDesc,
                        initial: settings.upstream,
                        placeholder: 'socks5://127.0.0.1:1080',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) =>
                            v.trim().isEmpty || TunnelSettings.isProxyUrl(v)
                            ? null
                            : l10n.proxyUrlRefusal,
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(upstream: v.trim()),
                        ),
                      ),
                    ),
                  ],
                ),

                SettingsGroup(
                  header: l10n.sectionTls,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.quicOpener,
                      subtitle: quicOpenerDesc(l10n, settings.quicOpener),
                      value: quicOpenerTitle(l10n, settings.quicOpener),
                      enabled: aether && settings.usesHttp3,
                      onTap: aether && settings.usesHttp3
                          ? () => showChoiceSheet<QuicOpener>(
                              context: context,
                              title: l10n.quicOpener,
                              message: l10n.quicOpenerDesc,
                              selected: settings.quicOpener,
                              options: QuicOpener.values
                                  .map(
                                    (v) => PickerOption<QuicOpener>(
                                      value: v,
                                      title: quicOpenerTitle(l10n, v),
                                      subtitle: quicOpenerDesc(l10n, v),
                                    ),
                                  )
                                  .toList(),
                              onSelected: (v) => controller.update(
                                (s) => s.copyWith(quicOpener: v),
                              ),
                            )
                          : null,
                    ),
                    SettingsRow(
                      title: l10n.ech,
                      subtitle: l10n.echDesc,
                      enabled: aether,
                      trailing: AppSwitch(
                        value: settings.usesEch,
                        onChanged: aether
                            ? (v) => controller.update(
                                (s) => s.copyWith(
                                  echMode: v ? EchMode.auto : EchMode.off,
                                ),
                              )
                            : null,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.echDns,
                      value: settings.echDns.trim().isEmpty
                          ? TunnelSettings.defaultEchResolver
                          : settings.echDns.trim(),
                      enabled: aether && settings.usesEch,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.echDns,
                        message: l10n.echDnsDesc,
                        current: settings.echDns,
                        automaticTitle: TunnelSettings.defaultEchResolver,
                        automaticSubtitle: l10n.valueDefault,
                        presets: _presets(
                          TunnelSettings.echResolverPresets.skip(1),
                        ),
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.echDnsDesc,
                        placeholder: 'https://dns.example/dns-query',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isEchResolver(v)
                            ? null
                            : l10n.echDnsRefusal,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(echDns: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.echDomain,
                      value: settings.echDomain.trim().isEmpty
                          ? TunnelSettings.defaultEchDomain
                          : settings.echDomain.trim(),
                      enabled: aether && settings.usesEch,
                      onTap: () => showPresetPicker(
                        context: context,
                        title: l10n.echDomain,
                        message: l10n.echDomainDesc,
                        current: settings.echDomain,
                        automaticTitle: TunnelSettings.defaultEchDomain,
                        automaticSubtitle: l10n.valueDefault,
                        presets: _presets(
                          TunnelSettings.echDomainPresets.skip(1),
                        ),
                        ownTitle: l10n.ownValue,
                        ownDescription: l10n.echDomainDesc,
                        placeholder: 'example.com',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isServerName(v)
                            ? null
                            : l10n.domainRefusal,
                        onSaved: (v) =>
                            controller.update((s) => s.copyWith(echDomain: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.fragment,
                      subtitle: l10n.fragmentDesc,
                      enabled: aether,
                      trailing: AppSwitch(
                        value: settings.fragment,
                        onChanged: aether
                            ? (v) => controller.update(
                                (s) => s.copyWith(fragment: v),
                              )
                            : null,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.fragmentSize,
                      subtitle: l10n.fragmentSizeDesc,
                      value: settings.fragmentSizeValue.isEmpty
                          ? l10n.valueDefault
                          : settings.fragmentSizeValue,
                      enabled: aether && settings.fragment,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.fragmentSize,
                        description: l10n.fragmentSizeDesc,
                        initial: settings.fragmentSizeValue,
                        placeholder: '8-16',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isFragmentSize(v)
                            ? null
                            : l10n.fragmentSizeRefusal,
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(
                            fragmentSize:
                                TunnelSettings.rangeWithin(
                                  v,
                                  TunnelSettings.fragmentSizeMin,
                                  TunnelSettings.fragmentSizeMax,
                                ) ??
                                '',
                          ),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.fragmentDelay,
                      subtitle: l10n.fragmentDelayDesc,
                      value: settings.fragmentDelayValue.isEmpty
                          ? l10n.valueDefault
                          : settings.fragmentDelayValue,
                      enabled: aether && settings.fragment,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.fragmentDelay,
                        description: l10n.fragmentDelayDesc,
                        initial: settings.fragmentDelayValue,
                        placeholder: '2-10',
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isFragmentDelay(v)
                            ? null
                            : l10n.fragmentDelayRefusal,
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(
                            fragmentDelay:
                                TunnelSettings.rangeWithin(
                                  v,
                                  TunnelSettings.fragmentDelayMin,
                                  TunnelSettings.fragmentDelayMax,
                                ) ??
                                '',
                          ),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.tlsFingerprint,
                      subtitle: l10n.tlsFingerprintDesc,
                      value: fingerprintTitle(l10n, settings.tlsFingerprint),
                      enabled: aether,
                      onTap: () => showChoiceSheet<TlsFingerprint>(
                        context: context,
                        title: l10n.tlsFingerprint,
                        message: l10n.tlsFingerprintDesc,
                        selected: settings.tlsFingerprint,
                        options: TlsFingerprint.values
                            .map(
                              (v) => PickerOption<TlsFingerprint>(
                                value: v,
                                title: fingerprintTitle(l10n, v),
                                subtitle: fingerprintDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) => controller.update(
                          (s) => v == TlsFingerprint.custom
                              ? s.withCustomTls()
                              : s.copyWith(tlsFingerprint: v),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.tlsDetails,
                      subtitle: l10n.tlsDetailsDesc,
                      enabled: aether,
                      onTap: aether
                          ? () => Navigator.of(context).push(
                              CupertinoPageRoute<void>(
                                builder: (_) => const TlsDetailsScreen(),
                              ),
                            )
                          : null,
                    ),
                    SettingsRow(
                      title: l10n.tlsVerify,
                      subtitle: l10n.tlsVerifyDesc,
                      enabled: aether && !settings.usesZeroTrust,
                      trailing: AppSwitch(
                        value: settings.tlsVerify || settings.usesZeroTrust,
                        onChanged: aether && !settings.usesZeroTrust
                            ? (v) => controller.update(
                                (s) => s.copyWith(
                                  tlsVerify: v,
                                  tlsInsecure: v ? false : s.tlsInsecure,
                                ),
                              )
                            : null,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.tlsInsecure,
                      subtitle: l10n.tlsInsecureDesc,
                      destructive: settings.tlsInsecure,
                      trailing: AppSwitch(
                        value: settings.tlsInsecure,
                        onChanged: (v) => controller.update(
                          (s) => s.copyWith(
                            tlsInsecure: v,
                            tlsVerify: v ? false : s.tlsVerify,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SettingsGroup(
                  header: l10n.sectionReliability,
                  children: <Widget>[
                    if (settings.usesAether)
                      SettingsRow(
                        title: l10n.fastFirstConnect,
                        subtitle: l10n.fastFirstConnectDesc,
                        trailing: AppSwitch(
                          value: settings.fastFirstConnect,
                          onChanged: (v) => controller.update(
                            (s) => s.copyWith(fastFirstConnect: v),
                          ),
                        ),
                      ),
                    SettingsRow(
                      title: l10n.quickReconnect,
                      subtitle: l10n.quickReconnectDesc,
                      trailing: AppSwitch(
                        value: settings.quickReconnect,
                        onChanged: (v) => controller.update(
                          (s) => s.copyWith(quickReconnect: v),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.dataCheck,
                      subtitle: l10n.dataCheckDesc,
                      trailing: AppSwitch(
                        value: settings.dataCheck,
                        onChanged: (v) =>
                            controller.update((s) => s.copyWith(dataCheck: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.validateSeconds,
                      value: l10n.secondsValue(settings.validateSeconds),
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.validateSeconds,
                        description: l10n.validateSecondsDesc,
                        initial: '${settings.validateSeconds}',
                        digitsOnly: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => _badSeconds(l10n, v, 1, 120),
                        onSaved: (v) => controller.update(
                          (s) =>
                              s.copyWith(validateSeconds: int.parse(v.trim())),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.reconnectSeconds,
                      value: l10n.secondsValue(settings.reconnectSeconds),
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.reconnectSeconds,
                        description: l10n.reconnectSecondsDesc,
                        initial: '${settings.reconnectSeconds}',
                        digitsOnly: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => _badSeconds(l10n, v, 1, 60),
                        onSaved: (v) => controller.update(
                          (s) =>
                              s.copyWith(reconnectSeconds: int.parse(v.trim())),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.wgKeepalive,
                      value: l10n.secondsValue(settings.wgKeepalive),
                      enabled: settings.usesWireGuard,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.wgKeepalive,
                        description: l10n.wgKeepaliveDesc,
                        initial: '${settings.wgKeepalive}',
                        digitsOnly: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => _badSeconds(l10n, v, 1, 120),
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(wgKeepalive: int.parse(v.trim())),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.wgProfileRetry,
                      subtitle: l10n.wgProfileRetryDesc,
                      enabled: settings.usesWireGuard,
                      trailing: AppSwitch(
                        value: settings.wgProfileRetry,
                        onChanged: settings.usesWireGuard
                            ? (v) => controller.update(
                                (s) => s.copyWith(wgProfileRetry: v),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),

                SettingsGroup(
                  header: l10n.sectionDevice,
                  children: <Widget>[
                    if (!isMobilePlatform)
                      SettingsRow(
                        title: l10n.tunnelDeviceState,
                        value: capabilityLabel.isEmpty ? null : capabilityLabel,
                      ),
                    SettingsRow(
                      title: l10n.tunnelMtu,
                      subtitle: settings.pathMtu > 0
                          ? l10n.tunnelMtuMeasured('${settings.pathMtu}')
                          : l10n.tunnelMtuDesc,
                      value: '${settings.tunnelMtu}',
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.tunnelMtu,
                        description:
                            '${l10n.tunnelMtuDesc}\n${l10n.settingsNeedReconnect}',
                        initial: '${settings.tunnelMtu}',
                        digitsOnly: true,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) =>
                            _outOfRange(l10n, v, kTunnelMtuMin, kTunnelMtuMax),
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(
                            tunnelMtu: int.parse(v.trim()),
                            coreMtu: 0,
                          ),
                        ),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.mtuOptimize,
                      subtitle: l10n.mtuOptimizeDesc,
                      onTap: () => _optimiseMtu(
                        context: context,
                        l10n: l10n,
                        controller: controller,
                        settings: settings,
                        tunnelBusy: !ref.read(tunnelProvider).stage.isIdle,
                      ),
                    ),
                    SettingsRow(
                      title: l10n.logLevel,
                      value: _logTitle(l10n, settings.logLevel),
                      onTap: () => showChoiceSheet<CoreLogLevel>(
                        context: context,
                        title: l10n.logLevel,
                        selected: settings.logLevel,
                        options: CoreLogLevel.values
                            .map(
                              (v) => PickerOption<CoreLogLevel>(
                                value: v,
                                title: _logTitle(l10n, v),
                                subtitle: _logDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) =>
                            controller.update((s) => s.copyWith(logLevel: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.perfProfile,
                      subtitle: l10n.perfProfileDesc,
                      value: _perfTitle(l10n, settings.perfProfile),
                      onTap: () => showChoiceSheet<PerfProfile>(
                        context: context,
                        title: l10n.perfProfile,
                        selected: settings.perfProfile,
                        options: PerfProfile.values
                            .map(
                              (v) => PickerOption<PerfProfile>(
                                value: v,
                                title: _perfTitle(l10n, v),
                                subtitle: _perfDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) => controller.update(
                          (s) => s.copyWith(perfProfile: v),
                        ),
                      ),
                    ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionCore,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.coreCommand,
                      subtitle: settings.usesCoreCommand
                          ? l10n.coreCommandEdited
                          : (settings.coreCommand.trim().isNotEmpty
                                ? l10n.coreCommandStale
                                : l10n.coreCommandRowDesc),
                      destructive: settings.coreCommand.trim().isNotEmpty,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => const CoreCommandScreen(),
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
