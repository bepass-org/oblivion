import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../data/services/core_jobs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/core_job_sheet.dart';
import '../widgets/pickers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';
import 'psiphon_screen.dart';
import 'settings_screen.dart';
import 'tor_screen.dart';
import 'zero_trust_screen.dart';

String carrierTitle(L10n l10n, CarrierMode value, {required bool tor}) =>
    switch (value) {
      CarrierMode.off => l10n.placeOff,
      CarrierMode.chain => tor ? l10n.placeTorChain : l10n.placePsiphonChain,
      CarrierMode.reverse =>
        tor ? l10n.placeTorReverse : l10n.placePsiphonReverse,
      CarrierMode.only => tor ? l10n.placeTorOnly : l10n.placePsiphonOnly,
    };

String carrierDesc(L10n l10n, CarrierMode value, {required bool tor}) =>
    switch (value) {
      CarrierMode.off => tor ? l10n.placeTorOffDesc : l10n.placePsiphonOffDesc,
      CarrierMode.chain => tor ? l10n.coreTorChainDesc : l10n.coreChainDesc,
      CarrierMode.reverse =>
        tor ? l10n.coreTorReverseDesc : l10n.corePsiphonReverseDesc,
      CarrierMode.only => tor ? l10n.coreTorDesc : l10n.corePsiphonDesc,
    };

String reverseCarrierName(L10n l10n, TunnelSettings settings) =>
    settings.torReverse ? l10n.coreTor : l10n.corePsiphon;

Future<void> pickCarrier({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
  required bool tor,
}) {
  final other = tor ? settings.psiphon : settings.tor;
  final otherName = tor ? l10n.corePsiphon : l10n.coreTor;

  return showChoiceSheet<CarrierMode>(
    context: context,
    title: tor ? l10n.coreTor : l10n.corePsiphon,
    selected: tor ? settings.tor : settings.psiphon,
    options: CarrierMode.values.where((value) => value != CarrierMode.only).map(
      (value) {
        final fits = tor
            ? TunnelSettings.carriersFit(other, value)
            : TunnelSettings.carriersFit(value, other);
        final desc = carrierDesc(l10n, value, tor: tor);
        return PickerOption<CarrierMode>(
          value: value,
          title: carrierTitle(l10n, value, tor: tor),
          subtitle: fits ? desc : '$desc\n${l10n.placeTurnsOff(otherName)}',
        );
      },
    ).toList(),
    onSelected: (value) =>
        controller.update((s) => tor ? s.withTor(value) : s.withPsiphon(value)),
  );
}

String ipTitle(L10n l10n, IpVersion value) => switch (value) {
  IpVersion.v4 => l10n.ipV4,
  IpVersion.v6 => l10n.ipV6,
  IpVersion.dual => l10n.ipDual,
};

String ipDesc(L10n l10n, IpVersion value) => switch (value) {
  IpVersion.v4 => l10n.ipV4Desc,
  IpVersion.v6 => l10n.ipV6Desc,
  IpVersion.dual => l10n.ipDualDesc,
};

String endpointValue(String raw) =>
    TunnelSettings.canonicalEndpoint(raw) ?? raw.trim();

Future<void> editWiwHop({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
  required bool outer,
}) {
  final title = outer ? l10n.wiwOuter : l10n.wiwInner;

  return showTextEditorSheet(
    context: context,
    title: title,
    description:
        '${outer ? l10n.wiwOuterDesc : l10n.wiwInnerDesc}\n\n'
        '${l10n.wiwHint}',
    initial: outer ? settings.wiwOuter : settings.wiwInner,
    placeholder: outer ? '162.159.192.1:2408' : '188.114.96.1:2408',
    cancelLabel: l10n.cancel,
    saveLabel: l10n.save,
    validator: (raw) {
      final value = raw.trim();
      if (value.isEmpty) return null;
      if (!TunnelSettings.isValidEndpoint(value)) {
        return l10n.wiwInvalidEndpoint;
      }
      final next = outer
          ? settings.copyWith(wiwOuter: value)
          : settings.copyWith(wiwInner: value);
      return next.wiwHopsCollide ? l10n.wiwSameEdge : null;
    },
    onSaved: (raw) => controller.update(
      (s) => outer
          ? s.copyWith(wiwOuter: endpointValue(raw))
          : s.copyWith(wiwInner: endpointValue(raw)),
    ),
  );
}

List<Widget> endpointRows({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
}) {
  if (settings.usesGoolClassic) {
    return <Widget>[
      for (final outer in <bool>[true, false])
        SettingsRow(
          title: outer ? l10n.wiwOuter : l10n.wiwInner,
          subtitle: outer ? l10n.wiwOuterDesc : l10n.wiwInnerDesc,
          value: switch (outer
              ? settings.wiwOuterPeer
              : settings.wiwInnerPeer) {
            '' => l10n.wiwScanned,
            final hop => hop,
          },
          onTap: () => editWiwHop(
            context: context,
            l10n: l10n,
            controller: controller,
            settings: settings,
            outer: outer,
          ),
        ),
    ];
  }

  final endpointTitle = settings.usesMim
      ? l10n.wiwOuter
      : settings.usesGool
      ? l10n.masqueServer
      : l10n.endpoint;

  return <Widget>[
    SettingsRow(
      title: endpointTitle,
      subtitle: settings.scannerBypassed
          ? l10n.scannerOff
          : l10n.endpointManualHint,
      value: settings.endpoint.isEmpty ? l10n.endpointAuto : settings.endpoint,
      onTap: () => showTextEditorSheet(
        context: context,
        title: endpointTitle,
        description: l10n.endpointDesc,
        initial: settings.endpoint,
        placeholder: settings.usesWireGuard
            ? '162.159.192.1:2408'
            : '162.159.198.1:443',
        cancelLabel: l10n.cancel,
        saveLabel: l10n.save,
        validator: (v) {
          if (v.trim().isEmpty) return null;
          if (!TunnelSettings.isValidEndpoint(v)) {
            return l10n.wiwInvalidEndpoint;
          }
          return settings.usesMim &&
                  settings.copyWith(endpoint: v.trim()).mimHopsCollide
              ? l10n.wiwSameEdge
              : null;
        },
        onSaved: (v) =>
            controller.update((s) => s.copyWith(endpoint: endpointValue(v))),
      ),
    ),
    if (settings.usesMim)
      SettingsRow(
        title: l10n.wiwInner,
        subtitle: l10n.mimInnerDesc,
        value: settings.mimInnerValue.isEmpty
            ? l10n.endpointAuto
            : settings.mimInnerValue,
        onTap: () => showTextEditorSheet(
          context: context,
          title: l10n.wiwInner,
          description: '${l10n.mimInnerDesc}\n\n${l10n.wiwHint}',
          initial: settings.mimInner,
          placeholder: '162.159.198.2:443',
          cancelLabel: l10n.cancel,
          saveLabel: l10n.save,
          validator: (v) {
            if (v.trim().isEmpty) return null;
            if (!TunnelSettings.isValidEndpoint(v)) {
              return l10n.wiwInvalidEndpoint;
            }
            return settings.copyWith(mimInner: v).mimHopsCollide
                ? l10n.wiwSameEdge
                : null;
          },
          onSaved: (v) =>
              controller.update((s) => s.copyWith(mimInner: endpointValue(v))),
        ),
      ),
    if (settings.usesGool)
      SettingsRow(
        title: l10n.goolPeer,
        subtitle: l10n.goolPeerDesc,
        value: settings.goolPeerValue.isEmpty
            ? l10n.endpointAuto
            : settings.goolPeerValue,
        onTap: () => showTextEditorSheet(
          context: context,
          title: l10n.goolPeer,
          description: l10n.goolPeerDesc,
          initial: settings.goolPeer,
          placeholder: '162.159.192.1:2408',
          cancelLabel: l10n.cancel,
          saveLabel: l10n.save,
          validator: (v) =>
              v.trim().isEmpty || TunnelSettings.isValidEndpoint(v)
              ? null
              : l10n.wiwInvalidEndpoint,
          onSaved: (v) =>
              controller.update((s) => s.copyWith(goolPeer: endpointValue(v))),
        ),
      ),
  ];
}

String protocolTitle(L10n l10n, CoreProtocol value) => switch (value) {
  CoreProtocol.masque => l10n.protocolMasque,
  CoreProtocol.wireguard => l10n.protocolWireGuard,
  CoreProtocol.gool => l10n.protocolGool,
  CoreProtocol.goolClassic => l10n.protocolGoolClassic,
  CoreProtocol.mim => l10n.protocolMim,
};

String protocolShortTitle(L10n l10n, CoreProtocol value) => switch (value) {
  CoreProtocol.gool => l10n.protocolGoolShort,
  CoreProtocol.goolClassic => l10n.protocolGoolClassicShort,
  _ => protocolTitle(l10n, value),
};

String protocolDesc(L10n l10n, CoreProtocol value) => switch (value) {
  CoreProtocol.masque => l10n.protocolMasqueDesc,
  CoreProtocol.wireguard => l10n.protocolWireGuardDesc,
  CoreProtocol.gool => l10n.protocolGoolDesc,
  CoreProtocol.goolClassic => l10n.protocolGoolClassicDesc,
  CoreProtocol.mim => l10n.protocolMimDesc,
};

String scanTitle(L10n l10n, ScanMode value) => switch (value) {
  ScanMode.turbo => l10n.scanTurbo,
  ScanMode.balanced => l10n.scanBalanced,
  ScanMode.thorough => l10n.scanThorough,
  ScanMode.verified => l10n.scanVerified,
  ScanMode.ironclad => l10n.scanIronclad,
};

String scanDesc(L10n l10n, ScanMode value) => switch (value) {
  ScanMode.turbo => l10n.scanTurboDesc,
  ScanMode.balanced => l10n.scanBalancedDesc,
  ScanMode.thorough => l10n.scanThoroughDesc,
  ScanMode.verified => l10n.scanVerifiedDesc,
  ScanMode.ironclad => l10n.scanIroncladDesc,
};

String obfuscationTitle(L10n l10n, ObfuscationProfile value) => switch (value) {
  ObfuscationProfile.auto => l10n.obfuscationAuto,
  ObfuscationProfile.off => l10n.obfuscationOff,
  ObfuscationProfile.light => l10n.obfuscationLight,
  ObfuscationProfile.firewall => l10n.obfuscationFirewall,
  ObfuscationProfile.balanced => l10n.obfuscationBalanced,
  ObfuscationProfile.gfw => l10n.obfuscationGfw,
  ObfuscationProfile.aggressive => l10n.obfuscationAggressive,
};

String obfuscationDesc(L10n l10n, ObfuscationProfile value) => switch (value) {
  ObfuscationProfile.auto => l10n.obfuscationAutoDesc,
  ObfuscationProfile.off => l10n.obfuscationOffDesc,
  ObfuscationProfile.light => l10n.obfuscationLightDesc,
  ObfuscationProfile.firewall => l10n.obfuscationFirewallDesc,
  ObfuscationProfile.balanced => l10n.obfuscationBalancedDesc,
  ObfuscationProfile.gfw => l10n.obfuscationGfwDesc,
  ObfuscationProfile.aggressive => l10n.obfuscationAggressiveDesc,
};

String masqueServerNameLabel(L10n l10n, TunnelSettings settings) =>
    settings.masqueSniAuto ? l10n.masqueSniAuto : settings.masqueServerName;

Future<void> pickMasqueServerName({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
}) {
  return showPresetPicker(
    context: context,
    title: l10n.masqueSni,
    message: l10n.masqueSniDesc,
    current: settings.masqueServerName,
    automaticTitle: l10n.masqueSniAuto,
    automaticSubtitle: l10n.masqueSniAutoDesc,
    presets: <PickerOption<String>>[
      PickerOption(
        value: TunnelSettings.defaultMasqueSni,
        title: TunnelSettings.defaultMasqueSni,
        subtitle: l10n.masqueSniDefaultDesc,
      ),
      PickerOption(
        value: TunnelSettings.warpMasqueSni,
        title: TunnelSettings.warpMasqueSni,
        subtitle: l10n.masqueSniWarpDesc,
      ),
    ],
    ownTitle: l10n.masqueSniCustom,
    ownDescription: l10n.masqueSniCustomDesc,
    placeholder: 'www.example.com, www.example.org',
    cancelLabel: l10n.cancel,
    saveLabel: l10n.save,
    validator: (v) => v.trim().isNotEmpty && TunnelSettings.isMasqueSniSpec(v)
        ? null
        : l10n.masqueSniRefusal,
    onSaved: (v) => controller.update(
      (s) => s.copyWith(masqueSni: TunnelSettings.serverNameList(v).join(',')),
    ),
  );
}

String handshakeViaLabel(L10n l10n, TunnelSettings settings) {
  final value = settings.handshakeViaValue;
  if (value.isEmpty) return l10n.valueOff;
  return settings.handshakeViaRegion ? value : proxyLabel(value);
}

String? handshakeViaProblem(L10n l10n, TunnelSettings settings) {
  if (!settings.handshakeViaIdle) return null;
  if (!settings.handshakeViaRegion && settings.upstreamValue.isNotEmpty) {
    return l10n.handshakeViaUpstream;
  }
  return l10n.handshakeViaIdle;
}

const String _choiceOff = '\u0000off';
const String _choiceAuto = '\u0000auto';
const String _choiceCountry = '\u0000country';
const String _choiceOwn = '\u0000own';

Future<void> pickHandshakeHelper({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
  required List<String> countries,
}) {
  final current = settings.handshakeViaValue;
  final region = settings.handshakeViaRegion;

  return showChoiceSheet<String>(
    context: context,
    title: l10n.handshakeVia,
    message: l10n.handshakeViaDesc,
    selected: current.isEmpty
        ? _choiceOff
        : (region ? _choiceCountry : _choiceOwn),
    reportReselect: true,
    options: <PickerOption<String>>[
      PickerOption(
        value: _choiceOff,
        title: l10n.valueOff,
        subtitle: l10n.handshakeViaOffDesc,
      ),
      PickerOption(
        value: _choiceCountry,
        title: region
            ? '${l10n.handshakeViaCountry} · $current'
            : l10n.handshakeViaCountry,
        subtitle: l10n.handshakeViaCountryDesc,
      ),
      PickerOption(
        value: _choiceOwn,
        title: l10n.handshakeViaProxy,
        subtitle: region || current.isEmpty
            ? l10n.handshakeViaProxyDesc
            : proxyLabel(current),
      ),
    ],
    onSelected: (value) {
      switch (value) {
        case _choiceOff:
          controller.update((s) => s.copyWith(handshakeVia: ''));
        case _choiceCountry:
          showCountrySheet(
            context: context,
            title: l10n.handshakeViaCountry,
            selected: region ? current : '',
            autoLabel: l10n.valueOff,
            countryCodes: countries,
            onSelected: (code) =>
                controller.update((s) => s.copyWith(handshakeVia: code)),
          );
        case _choiceOwn:
          showTextEditorSheet(
            context: context,
            title: l10n.handshakeViaProxy,
            description: l10n.handshakeViaProxyDesc,
            initial: region ? '' : current,
            placeholder: 'socks5://127.0.0.1:1080',
            cancelLabel: l10n.cancel,
            saveLabel: l10n.save,
            validator: (v) =>
                TunnelSettings.isProxyUrl(v) ? null : l10n.proxyUrlRefusal,
            onSaved: (v) =>
                controller.update((s) => s.copyWith(handshakeVia: v.trim())),
          );
      }
    },
  );
}

String nat64Label(L10n l10n, TunnelSettings settings) {
  if (settings.nat64Auto) return l10n.endpointAuto;
  if (settings.nat64Off) return l10n.valueOff;
  return settings.nat64Value.toUpperCase();
}

Future<void> pickNat64({
  required BuildContext context,
  required L10n l10n,
  required TunnelSettingsController controller,
  required TunnelSettings settings,
}) {
  final value = settings.nat64Value.toUpperCase();
  final country = TunnelSettings.nat64Countries.contains(value);

  return showChoiceSheet<String>(
    context: context,
    title: l10n.nat64,
    message: l10n.nat64Desc,
    selected: settings.nat64Auto
        ? _choiceAuto
        : settings.nat64Off
        ? _choiceOff
        : (country ? _choiceCountry : _choiceOwn),
    reportReselect: true,
    options: <PickerOption<String>>[
      PickerOption(
        value: _choiceAuto,
        title: l10n.endpointAuto,
        subtitle: l10n.nat64AutoDesc,
      ),
      PickerOption(
        value: _choiceOff,
        title: l10n.valueOff,
        subtitle: l10n.nat64OffDesc,
      ),
      PickerOption(
        value: _choiceCountry,
        title: country ? '${l10n.nat64Country} · $value' : l10n.nat64Country,
        subtitle: l10n.nat64CountryDesc,
      ),
      PickerOption(
        value: _choiceOwn,
        title: l10n.customList,
        subtitle: l10n.nat64CustomDesc,
      ),
    ],
    onSelected: (choice) {
      switch (choice) {
        case _choiceAuto:
          controller.update((s) => s.copyWith(nat64: ''));
        case _choiceOff:
          controller.update((s) => s.copyWith(nat64: 'off'));
        case _choiceCountry:
          showCountrySheet(
            context: context,
            title: l10n.nat64Country,
            selected: country ? value : '',
            autoLabel: l10n.endpointAuto,
            countryCodes: TunnelSettings.nat64Countries,
            onSelected: (code) =>
                controller.update((s) => s.copyWith(nat64: code)),
          );
        case _choiceOwn:
          showTextEditorSheet(
            context: context,
            title: l10n.customList,
            description: l10n.nat64CustomDesc,
            initial: country || settings.nat64Auto || settings.nat64Off
                ? ''
                : settings.nat64Value,
            placeholder: 'NL, 2a00:1098:2b::1:0:0/96',
            cancelLabel: l10n.cancel,
            saveLabel: l10n.save,
            validator: (v) =>
                TunnelSettings.isNat64Spec(v) ? null : l10n.nat64Refusal,
            onSaved: (v) => controller.update(
              (s) => s.copyWith(
                nat64: v
                    .split(',')
                    .map((entry) => entry.trim())
                    .where((entry) => entry.isNotEmpty)
                    .join(','),
              ),
            ),
          );
      }
    },
  );
}

String keyKindTitle(L10n l10n, WarpKeyKind value) => switch (value) {
  WarpKeyKind.all => l10n.keyKindAll,
  WarpKeyKind.masque => l10n.protocolMasque,
  WarpKeyKind.wireguard => l10n.protocolWireGuard,
  WarpKeyKind.gool => l10n.protocolGool,
  WarpKeyKind.goolClassic => l10n.protocolGoolClassic,
  WarpKeyKind.mim => l10n.protocolMim,
};

String keyFileTitle(L10n l10n, String file) {
  if (file.contains('gool')) return l10n.keyGoolHop;
  final kind = file.contains('masque')
      ? l10n.protocolMasque
      : l10n.protocolWireGuard;
  return file.contains('secondary') ? l10n.keyInnerHop(kind) : kind;
}

Future<void> findGateway(BuildContext context, WidgetRef ref, L10n l10n) async {
  final settings = ref.read(tunnelSettingsProvider);
  final jobs = ref.read(coreJobsProvider);
  final entries = settings.configuresPsiphon && settings.psiphonBundledList
      ? await ref.read(psiphonDataProvider).serverEntries()
      : null;
  if (!context.mounted) return;
  final result = await showCoreJobSheet<GatewayScan>(
    context: context,
    title: l10n.findGateway,
    message: l10n.findGatewayRunning,
    cancelLabel: l10n.cancel,
    start: (onLine, cancel) => jobs.findGateway(
      settings,
      psiphonServerEntries: entries,
      onLine: onLine,
      cancel: cancel,
    ),
  );
  if (result == null || result.cancelled) return;

  final found = result.value;
  if (found != null) {
    await ref
        .read(tunnelSettingsProvider.notifier)
        .update((s) => s.withFoundGateway(found));
  }
  if (!context.mounted) return;
  await showNoticeDialog(
    context: context,
    title: l10n.findGateway,
    message: switch (found) {
      null => l10n.gatewayNotFound(readableCoreLine(result.problem ?? '')),
      GatewayScan(:final serverName?) when settings.isMasque =>
        '${l10n.gatewayFound(found.toString())}\n\n'
            '${l10n.gatewayServerNameMoved(serverName)}',
      _ => l10n.gatewayFound(found.toString()),
    },
    dismissLabel: l10n.confirm,
  );
}

Future<void> renewKeys(BuildContext context, WidgetRef ref, L10n l10n) async {
  final settings = ref.read(tunnelSettingsProvider);
  WarpKeyKind? chosen;
  await showChoiceSheet<WarpKeyKind>(
    context: context,
    title: l10n.renewKeys,
    message: l10n.renewKeysWhich,
    selected: WarpKeyKind.of(settings.effectiveProtocol),
    reportReselect: true,
    options: WarpKeyKind.values
        .map(
          (value) => PickerOption<WarpKeyKind>(
            value: value,
            title: keyKindTitle(l10n, value),
          ),
        )
        .toList(),
    onSelected: (value) => chosen = value,
  );
  final kind = chosen;
  if (kind == null || !context.mounted) return;

  final jobs = ref.read(coreJobsProvider);
  final result = await showCoreJobSheet<List<String>>(
    context: context,
    title: l10n.renewKeys,
    message: l10n.renewKeysRunning,
    cancelLabel: l10n.cancel,
    start: (onLine, cancel) =>
        jobs.renewKeys(settings, kind, onLine: onLine, cancel: cancel),
  );
  if (result == null || result.cancelled || !context.mounted) return;
  final identities = result.succeeded
      ? await jobs.keyIdentities(kind)
      : const <KeyIdentity>[];
  if (!context.mounted) return;
  await showNoticeDialog(
    context: context,
    title: l10n.renewKeys,
    message: result.succeeded
        ? <String>[
            l10n.keysRenewed,
            for (final identity in identities)
              if (identity.exists)
                l10n.keyIdentityLine(
                  keyFileTitle(l10n, identity.file),
                  identity.shortDevice,
                  identity.ipv4.isEmpty ? '—' : identity.ipv4,
                  identity.ipv6.isEmpty ? '—' : identity.ipv6,
                ),
          ].join('\n\n')
        : l10n.keysNotRenewed(readableCoreLine(result.problem ?? '')),
    dismissLabel: l10n.confirm,
  );
}

class WarpScreen extends ConsumerWidget {
  const WarpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final controller = ref.read(tunnelSettingsProvider.notifier);
    final tunnelIdle = ref.watch(tunnelProvider).stage.isIdle;
    final handshakeCountries = <String>{
      ...psiphonCountries,
      ...ref.watch(psiphonRegionsProvider),
    }.toList()..sort();
    final handshakeProblem = handshakeViaProblem(l10n, settings);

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
                ScreenHeader(title: l10n.sectionWarp),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.protocol,
                      subtitle: settings.protocolRunsAsMasque
                          ? l10n.protocolRunsAsMasque(
                              reverseCarrierName(l10n, settings),
                            )
                          : protocolDesc(l10n, settings.protocol),
                      destructive: settings.protocolRunsAsMasque,
                      value: protocolShortTitle(l10n, settings.protocol),
                      onTap: () => showChoiceSheet<CoreProtocol>(
                        context: context,
                        title: l10n.protocol,
                        selected: settings.protocol,
                        options: CoreProtocol.values
                            .map(
                              (v) => PickerOption<CoreProtocol>(
                                value: v,
                                title: protocolTitle(l10n, v),
                                subtitle: protocolDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) =>
                            controller.update((s) => s.copyWith(protocol: v)),
                      ),
                    ),
                    if (settings.isMasque)
                      SettingsRow(
                        title: l10n.transport,
                        value: settings.usesHttp2 ? 'HTTP/2' : 'HTTP/3',
                        enabled: !settings.dialsThrough,
                        onTap: () => showChoiceSheet<MasqueTransport>(
                          context: context,
                          title: l10n.transport,
                          selected: settings.transport,
                          options: <PickerOption<MasqueTransport>>[
                            PickerOption(
                              value: MasqueTransport.http3,
                              title: l10n.transportH3,
                              subtitle: l10n.transportH3Desc,
                            ),
                            PickerOption(
                              value: MasqueTransport.http2,
                              title: l10n.transportH2,
                              subtitle: l10n.transportH2Desc,
                            ),
                          ],
                          onSelected: (v) => controller.update(
                            (s) => s.copyWith(transport: v),
                          ),
                        ),
                      ),
                    if (settings.isMasque)
                      SettingsRow(
                        title: l10n.masqueSni,
                        subtitle: l10n.masqueSniDesc,
                        value: masqueServerNameLabel(l10n, settings),
                        onTap: () => pickMasqueServerName(
                          context: context,
                          l10n: l10n,
                          controller: controller,
                          settings: settings,
                        ),
                      ),
                    if (settings.isMasque)
                      SettingsRow(
                        title: l10n.handshakeVia,
                        subtitle: handshakeProblem ?? l10n.handshakeViaDesc,
                        destructive: handshakeProblem != null,
                        value: handshakeViaLabel(l10n, settings),
                        onTap: () => pickHandshakeHelper(
                          context: context,
                          l10n: l10n,
                          controller: controller,
                          settings: settings,
                          countries: handshakeCountries,
                        ),
                      ),
                    if (settings.usesGool)
                      SettingsRow(
                        title: l10n.nat64,
                        subtitle: l10n.nat64Desc,
                        value: nat64Label(l10n, settings),
                        onTap: () => pickNat64(
                          context: context,
                          l10n: l10n,
                          controller: controller,
                          settings: settings,
                        ),
                      ),
                    ...endpointRows(
                      context: context,
                      l10n: l10n,
                      controller: controller,
                      settings: settings,
                    ),
                    if (CoreJobs.supported && settings.canFindGateway)
                      SettingsRow(
                        title: l10n.findGateway,
                        subtitle: tunnelIdle
                            ? l10n.findGatewayDesc
                            : l10n.jobsNeedDisconnect,
                        enabled: tunnelIdle,
                        onTap: tunnelIdle
                            ? () => findGateway(context, ref, l10n)
                            : null,
                      ),
                    SettingsRow(
                      title: l10n.ipVersion,
                      subtitle: ipDesc(l10n, settings.ipVersion),
                      value: ipTitle(l10n, settings.ipVersion),
                      onTap: () => showChoiceSheet<IpVersion>(
                        context: context,
                        title: l10n.ipVersion,
                        selected: settings.ipVersion,
                        options: IpVersion.values
                            .map(
                              (v) => PickerOption<IpVersion>(
                                value: v,
                                title: ipTitle(l10n, v),
                                subtitle: ipDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) =>
                            controller.update((s) => s.copyWith(ipVersion: v)),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.scanMode,
                      subtitle: scanDesc(l10n, settings.scanMode),
                      value: scanTitle(l10n, settings.scanMode),
                      onTap: () => showChoiceSheet<ScanMode>(
                        context: context,
                        title: l10n.scanMode,
                        selected: settings.scanMode,
                        options: ScanMode.values
                            .map(
                              (v) => PickerOption<ScanMode>(
                                value: v,
                                title: scanTitle(l10n, v),
                                subtitle: scanDesc(l10n, v),
                              ),
                            )
                            .toList(),
                        onSelected: (v) =>
                            controller.update((s) => s.copyWith(scanMode: v)),
                      ),
                    ),
                    if (!settings.usesHttp2)
                      SettingsRow(
                        title: l10n.obfuscation,
                        value: obfuscationTitle(l10n, settings.obfuscation),
                        onTap: () => showChoiceSheet<ObfuscationProfile>(
                          context: context,
                          title: l10n.obfuscation,
                          selected: settings.obfuscation,
                          options: ObfuscationProfile.values
                              .map(
                                (v) => PickerOption<ObfuscationProfile>(
                                  value: v,
                                  title: obfuscationTitle(l10n, v),
                                  subtitle: obfuscationDesc(l10n, v),
                                ),
                              )
                              .toList(),
                          onSelected: (v) => controller.update(
                            (s) => s.copyWith(obfuscation: v),
                          ),
                        ),
                      ),
                    SettingsRow(
                      title: l10n.exitLocTitle,
                      subtitle: l10n.exitLocDesc,
                      value: settings.exitLoc.isEmpty
                          ? l10n.endpointAuto
                          : settings.exitLoc,
                      onTap: () => showTextEditorSheet(
                        context: context,
                        title: l10n.exitLocTitle,
                        description: l10n.exitLocDesc,
                        initial: settings.exitLoc,
                        placeholder: l10n.exitLocHint,
                        cancelLabel: l10n.cancel,
                        saveLabel: l10n.save,
                        validator: (v) => TunnelSettings.isExitRule(v)
                            ? null
                            : l10n.exitLocRefusal,
                        onSaved: (v) => controller.update(
                          (s) => s.copyWith(
                            exitLoc: TunnelSettings.normalizeExitRule(v),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionChain,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.corePsiphon,
                      subtitle: carrierDesc(l10n, settings.psiphon, tor: false),
                      value: carrierTitle(l10n, settings.psiphon, tor: false),
                      onTap: () => pickCarrier(
                        context: context,
                        l10n: l10n,
                        controller: controller,
                        settings: settings,
                        tor: false,
                      ),
                    ),
                    if (settings.configuresPsiphon)
                      SettingsRow(
                        title: l10n.psiphonDetails,
                        subtitle: psiphonModeDesc(l10n, settings.psiphonMode),
                        value: psiphonModeTitle(l10n, settings.psiphonMode),
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => const PsiphonScreen(),
                          ),
                        ),
                      ),
                    SettingsRow(
                      title: l10n.coreTor,
                      subtitle: carrierDesc(l10n, settings.tor, tor: true),
                      value: carrierTitle(l10n, settings.tor, tor: true),
                      onTap: () => pickCarrier(
                        context: context,
                        l10n: l10n,
                        controller: controller,
                        settings: settings,
                        tor: true,
                      ),
                    ),
                    if (settings.usesTor)
                      SettingsRow(
                        title: l10n.torSettings,
                        value: torBridgesTitle(l10n, settings.torBridges),
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => const TorScreen(),
                          ),
                        ),
                      ),
                  ],
                ),
                SettingsGroup(
                  header: l10n.sectionAccount,
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.zeroTrust,
                      subtitle: l10n.zeroTrustDesc,
                      value: settings.usesZeroTrust
                          ? settings.teamName
                          : l10n.zeroTrustOff,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => const ZeroTrustScreen(),
                        ),
                      ),
                    ),
                    if (CoreJobs.supported && settings.canRenewKeys)
                      SettingsRow(
                        title: l10n.renewKeys,
                        subtitle: tunnelIdle
                            ? l10n.renewKeysDesc
                            : l10n.jobsNeedDisconnect,
                        enabled: tunnelIdle,
                        onTap: tunnelIdle
                            ? () => renewKeys(context, ref, l10n)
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
}
