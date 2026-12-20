import 'dart:convert';
import 'dart:io';

import '../../core/text/latin_digits.dart';
import 'xray_config.dart';

enum ConnectionMethod { warp, psiphon, tor, xray }

enum CarrierMode {
  off('off'),
  chain('chain'),
  reverse('reverse'),
  only('only');

  const CarrierMode(this.wire);

  final String wire;

  static CarrierMode fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => off);

  static (CarrierMode, CarrierMode) fromLegacyCore(
    String? core,
    String? legacyTorMode,
  ) {
    switch (legacyTorMode?.trim().toLowerCase()) {
      case 'only':
        return (off, only);
      case 'chain':
        return (off, chain);
      case 'reverse':
        return (off, reverse);
    }
    return switch (core?.trim().toLowerCase()) {
      'psiphon' => (only, off),
      'chain' => (chain, off),
      'psiphon-reverse' => (reverse, off),
      'tor' => (off, only),
      'tor-chain' => (off, chain),
      'tor-reverse' => (off, reverse),
      _ => (off, off),
    };
  }
}

enum PsiphonMode {
  auto('auto'),
  cdn('cdn'),
  direct('direct');

  const PsiphonMode(this.wire);

  final String wire;

  static PsiphonMode fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

const psiphonCdnSetNames = <String>[
  'cloudflare',
  'fastly',
  'cloudfront',
  'psiphon-akamai',
  'psiphon-bunny',
  'vercel',
  'github',
  'curated-fronting',
  'legacy-android-overrides',
];

const psiphonCountries = <String>[
  'AT',
  'AU',
  'BE',
  'BG',
  'CA',
  'CH',
  'CZ',
  'DE',
  'DK',
  'EE',
  'ES',
  'FI',
  'FR',
  'GB',
  'HR',
  'HU',
  'IE',
  'IN',
  'IT',
  'JP',
  'LV',
  'NL',
  'NO',
  'PL',
  'PT',
  'RO',
  'RS',
  'SE',
  'SG',
  'SK',
  'US',
];

enum TorRelays {
  auto('auto'),
  only('only'),
  off('off');

  const TorRelays(this.wire);

  final String wire;

  static TorRelays fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum TorBridges {
  auto('auto'),
  first('first'),
  never('never'),
  own('own');

  const TorBridges(this.wire);

  final String wire;

  static TorBridges fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum TorRelayPorts {
  web('web'),
  any('any');

  const TorRelayPorts(this.wire);

  final String wire;

  static TorRelayPorts fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => web);
}

enum TlsAlps {
  off(''),
  current('new'),
  previous('old');

  const TlsAlps(this.wire);

  final String wire;

  static TlsAlps fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => off);
}

class TlsProfile {
  const TlsProfile({
    this.ciphers = '',
    this.tls13Ciphers = '',
    this.groups = '',
    this.keyShares = '',
    this.sigalgs = '',
    this.certCompression = '',
    this.alps = TlsAlps.off,
    this.trustAnchors = '',
    this.serverPadding = '',
    this.grease = true,
    this.greaseSigalgs = false,
    this.echGrease = false,
    this.ocspStapling = true,
    this.signedTimestamps = true,
    this.sessionTicket = true,
    this.shuffleExtensions = true,
  });

  final String ciphers;
  final String tls13Ciphers;
  final String groups;
  final String keyShares;
  final String sigalgs;
  final String certCompression;
  final TlsAlps alps;
  final String trustAnchors;
  final String serverPadding;
  final bool grease;
  final bool greaseSigalgs;
  final bool echGrease;
  final bool ocspStapling;
  final bool signedTimestamps;
  final bool sessionTicket;
  final bool shuffleExtensions;

  List<String> get arguments => <String>[
    if (ciphers.isNotEmpty) ...<String>['--tls-ciphers', ciphers],
    if (tls13Ciphers.isNotEmpty) ...<String>['--tls13-ciphers', tls13Ciphers],
    if (groups.isNotEmpty) ...<String>['--tls-groups', groups],
    if (keyShares.isNotEmpty) ...<String>['--tls-key-shares', keyShares],
    if (sigalgs.isNotEmpty) ...<String>['--tls-sigalgs', sigalgs],
    if (certCompression.isNotEmpty) ...<String>[
      '--tls-cert-compression',
      certCompression,
    ],
    if (alps != TlsAlps.off) ...<String>['--tls-alps', alps.wire],
    if (trustAnchors.isNotEmpty) ...<String>[
      '--tls-trust-anchors',
      trustAnchors,
    ],
    if (serverPadding.isNotEmpty) ...<String>[
      '--tls-server-padding',
      serverPadding,
    ],
    if (!grease) '--disable-grease',
    if (greaseSigalgs) '--enable-grease-sigalgs',
    if (echGrease) '--enable-ech-grease',
    if (!ocspStapling) '--disable-ocsp-stapling',
    if (!signedTimestamps) '--disable-sct',
    if (!sessionTicket) '--disable-session-ticket',
    if (!shuffleExtensions) '--disable-extension-permutation',
  ];
}

const String _chromeCiphers = 'ALL:!aPSK:!ECDSA+SHA1:!3DES';

const String _chromeSigalgs =
    'ecdsa_secp256r1_sha256:rsa_pss_rsae_sha256:rsa_pkcs1_sha256:'
    'ecdsa_secp384r1_sha384:rsa_pss_rsae_sha384:rsa_pkcs1_sha384:'
    'rsa_pss_rsae_sha512:rsa_pkcs1_sha512';

const String _modernGroups = 'X25519MLKEM768:X25519:P-256:P-384:P-521';

enum TlsFingerprint {
  chrome(
    'chrome',
    TlsProfile(
      ciphers: _chromeCiphers,
      groups: 'X25519MLKEM768:X25519:P-256:P-384',
      sigalgs: 'mldsa44:mldsa65:mldsa87:$_chromeSigalgs',
      certCompression: 'brotli',
      alps: TlsAlps.current,
      trustAnchors:
          '44947.2.1:44947.2.6:44947.2.13:44947.2.14:44947.2.15:44947.2.18:'
          '44947.2.19:44947.2.20:52580.200109.1.7:52580.200109.1.8:'
          '52580.200109.1.9:52580.200109.1.10:52580.200109.1.11:'
          '52580.200109.1.12:52580.200109.1.13:52580.200109.1.18:'
          '52580.200109.1.19:11129.9.1:11129.9.4:11129.9.5:11129.9.6:'
          '11129.9.7:11129.9.8:11129.9.10:11129.9.11:11129.9.12:'
          '11129.9.13:11129.9.15',
      serverPadding: '6000',
      greaseSigalgs: true,
      echGrease: true,
    ),
  ),
  chrome120(
    'chrome-120',
    TlsProfile(
      ciphers: _chromeCiphers,
      groups: 'X25519:P-256:P-384',
      sigalgs: _chromeSigalgs,
      certCompression: 'brotli',
      alps: TlsAlps.previous,
      echGrease: true,
    ),
  ),
  firefox(
    'firefox',
    TlsProfile(
      ciphers:
          'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:'
          'ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:'
          'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:'
          'ECDHE-RSA-AES128-SHA:ECDHE-RSA-AES256-SHA:'
          'AES128-GCM-SHA256:AES256-GCM-SHA384:AES128-SHA:AES256-SHA',
      tls13Ciphers:
          'TLS_AES_128_GCM_SHA256:TLS_CHACHA20_POLY1305_SHA256:'
          'TLS_AES_256_GCM_SHA384',
      groups: _modernGroups,
      keyShares: 'X25519MLKEM768:X25519:P-256',
      sigalgs:
          'ecdsa_secp256r1_sha256:ecdsa_secp384r1_sha384:'
          'ecdsa_secp521r1_sha512:rsa_pss_rsae_sha256:rsa_pss_rsae_sha384:'
          'rsa_pss_rsae_sha512:rsa_pkcs1_sha256:rsa_pkcs1_sha384:'
          'rsa_pkcs1_sha512:ecdsa_sha1:rsa_pkcs1_sha1',
      certCompression: 'zlib:brotli:zstd',
      grease: false,
      echGrease: true,
      sessionTicket: false,
      shuffleExtensions: false,
    ),
  ),
  semiPython(
    'semi-python',
    TlsProfile(
      ciphers:
          'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:'
          'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:'
          'ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:'
          'ECDHE-ECDSA-AES256-SHA:ECDHE-RSA-AES256-SHA:'
          'ECDHE-ECDSA-AES128-SHA256:ECDHE-RSA-AES128-SHA256',
      tls13Ciphers:
          'TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:'
          'TLS_AES_128_GCM_SHA256',
      groups: _modernGroups,
      sigalgs:
          'mldsa65:mldsa87:mldsa44:ecdsa_secp256r1_sha256:'
          'ecdsa_secp384r1_sha384:ecdsa_secp521r1_sha512:ed25519:'
          'rsa_pss_rsae_sha256:rsa_pss_rsae_sha384:rsa_pss_rsae_sha512:'
          'rsa_pkcs1_sha256:rsa_pkcs1_sha384:rsa_pkcs1_sha512',
      grease: false,
      ocspStapling: false,
      signedTimestamps: false,
      shuffleExtensions: false,
    ),
  ),
  go(
    'go',
    TlsProfile(
      ciphers:
          'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:'
          'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:'
          'ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:'
          'ECDHE-ECDSA-AES128-SHA:ECDHE-RSA-AES128-SHA:'
          'ECDHE-ECDSA-AES256-SHA:ECDHE-RSA-AES256-SHA',
      groups: _modernGroups,
      sigalgs:
          'mldsa44:mldsa65:mldsa87:rsa_pss_rsae_sha256:'
          'ecdsa_secp256r1_sha256:ed25519:rsa_pss_rsae_sha384:'
          'rsa_pss_rsae_sha512:rsa_pkcs1_sha256:rsa_pkcs1_sha384:'
          'rsa_pkcs1_sha512:ecdsa_secp384r1_sha384:ecdsa_secp521r1_sha512',
      grease: false,
      sessionTicket: false,
      shuffleExtensions: false,
    ),
  ),
  custom('custom', null);

  const TlsFingerprint(this.wire, this.profile);

  final String wire;
  final TlsProfile? profile;

  static TlsFingerprint fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => chrome);
}

enum PsiphonTactics {
  auto('auto'),
  off('off'),
  on('on');

  const PsiphonTactics(this.wire);

  final String wire;

  static PsiphonTactics fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum CoreProtocol {
  masque('masque'),
  wireguard('wg'),
  gool('gool'),
  goolClassic('gool-classic'),
  mim('mim');

  const CoreProtocol(this.wire);

  final String wire;

  static CoreProtocol fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => masque);
}

enum WarpKeyKind {
  all('all'),
  masque('masque'),
  wireguard('wg'),
  gool('gool'),
  goolClassic('gool-classic'),
  mim('mim');

  const WarpKeyKind(this.wire);

  final String wire;

  static WarpKeyKind of(CoreProtocol protocol) => switch (protocol) {
    CoreProtocol.masque => masque,
    CoreProtocol.wireguard => wireguard,
    CoreProtocol.gool => gool,
    CoreProtocol.goolClassic => goolClassic,
    CoreProtocol.mim => mim,
  };
}

enum CoreCommandProblem { quotes, empty, listener, httpProxy }

class GatewayScan {
  const GatewayScan(this.endpoint, [this.inner, this.serverName]);

  final String endpoint;
  final String? inner;
  final String? serverName;

  GatewayScan named(String serverName) =>
      GatewayScan(endpoint, inner, serverName);

  @override
  bool operator ==(Object other) =>
      other is GatewayScan &&
      other.endpoint == endpoint &&
      other.inner == inner &&
      other.serverName == serverName;

  @override
  int get hashCode => Object.hash(endpoint, inner, serverName);

  @override
  String toString() => inner == null ? endpoint : '$endpoint → $inner';
}

enum MasqueTransport {
  http3('h3'),
  http2('h2');

  const MasqueTransport(this.wire);

  final String wire;

  static MasqueTransport fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => http3);
}

enum QuicOpener {
  auto('auto'),
  stun('stun'),
  quicV2('quic-v2'),
  off('off');

  const QuicOpener(this.wire);

  final String wire;

  static QuicOpener fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum ScanMode {
  turbo('turbo'),
  balanced('balanced'),
  thorough('thorough'),
  verified('verified'),
  ironclad('ironclad');

  const ScanMode(this.wire);

  final String wire;

  static ScanMode fromWire(String? value) {
    if (value == 'stealth') return verified;
    return values.firstWhere((e) => e.wire == value, orElse: () => balanced);
  }
}

enum ObfuscationProfile {
  auto('auto'),
  off('off'),
  light('light'),
  firewall('firewall'),
  balanced('balanced'),
  gfw('gfw'),
  aggressive('aggressive');

  const ObfuscationProfile(this.wire);

  final String wire;

  static ObfuscationProfile fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum IpVersion {
  v4('v4'),
  v6('v6'),
  dual('both');

  const IpVersion(this.wire);

  final String wire;

  static IpVersion fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => dual);
}

enum CoreLogLevel {
  error('error'),
  warn('warn'),
  info('info'),
  debug('debug'),
  trace('trace');

  const CoreLogLevel(this.wire);

  final String wire;

  static CoreLogLevel fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => info);
}

enum PerfProfile {
  auto(''),
  low('low'),
  medium('medium'),
  high('high');

  const PerfProfile(this.wire);

  final String wire;

  static PerfProfile fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => auto);
}

enum EchMode {
  off(''),
  auto('auto');

  const EchMode(this.wire);

  final String wire;

  static EchMode fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => off);
}

enum RoutingMode {
  socksOnly('socks'),
  systemProxy('system'),
  fullTunnel('tunnel');

  const RoutingMode(this.wire);

  final String wire;

  bool get needsPrivileges => this == fullTunnel;

  static RoutingMode fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => fullTunnel);
}

enum SplitTunnelMode {
  disabled,
  bypassSelected,
  onlySelected;

  bool get picksApps => this != disabled;

  static SplitTunnelMode fromName(String? value) =>
      values.firstWhere((e) => e.name == value, orElse: () => disabled);
}

class TunnelSettings {
  const TunnelSettings({
    this.psiphon = CarrierMode.off,
    this.tor = CarrierMode.off,
    this.psiphonCountry = '',
    this.psiphonMode = PsiphonMode.auto,
    this.psiphonCdnIps = '',
    this.psiphonCdnSni = '',
    this.psiphonCdnSets = const <String>{},
    this.psiphonBundledList = true,
    this.psiphonTactics = PsiphonTactics.auto,
    this.torRelays = TorRelays.auto,
    this.torRelayPorts = TorRelayPorts.web,
    this.torBridges = TorBridges.auto,
    this.torBridgeLines = '',
    this.exitLoc = '',
    this.engine = CoreEngine.aether,
    this.xrayLink = '',
    this.xrayDialMode = '',
    this.protocol = CoreProtocol.masque,
    this.transport = MasqueTransport.http3,
    this.quicOpener = QuicOpener.auto,
    this.handshakeVia = '',
    this.nat64 = '',
    this.scanMode = ScanMode.balanced,
    this.obfuscation = ObfuscationProfile.auto,
    this.ipVersion = IpVersion.dual,
    this.logLevel = CoreLogLevel.info,
    this.perfProfile = PerfProfile.auto,
    this.echMode = EchMode.off,
    this.splitTunnelMode = SplitTunnelMode.disabled,
    this.bypassedApps = const <String>{},
    this.endpoint = '',
    this.wiwOuter = '',
    this.wiwInner = '',
    this.goolPeer = '',
    this.mimInner = '',
    this.masqueSni = '',
    this.echDns = '',
    this.echDomain = '',
    this.tlsGroups = '',
    this.tlsFingerprint = TlsFingerprint.chrome,
    this.tlsCiphers = '',
    this.grease = true,
    this.apiAddress = '',
    this.apiSni = '',
    this.apiHost = '',
    this.tlsVerify = false,
    this.tlsInsecure = false,
    this.tls13Ciphers = '',
    this.tlsKeyShares = '',
    this.tlsSigalgs = '',
    this.tlsCertCompression = '',
    this.tlsAlps = TlsAlps.off,
    this.tlsTrustAnchors = '',
    this.tlsServerPadding = '',
    this.greaseSigalgs = false,
    this.echGrease = false,
    this.ocspStapling = true,
    this.signedTimestamps = true,
    this.sessionTicket = true,
    this.shuffleExtensions = true,
    this.upstream = '',
    this.socksPort = 1819,
    this.allowLan = false,
    this.routingMode = RoutingMode.fullTunnel,
    this.tunnelInterface = 'oblivion0',
    this.tunnelMtu = 1500,
    this.coreMtu = 0,
    this.pathMtu = 0,
    this.overrideDns = true,
    this.dnsPrimary = '1.1.1.1',
    this.dnsSecondary = '1.0.0.1',
    this.fragment = false,
    this.fragmentSize = '',
    this.fragmentDelay = '',
    this.quickReconnect = true,
    this.fastFirstConnect = true,
    this.dataCheck = true,
    this.validateSeconds = 10,
    this.reconnectSeconds = 2,
    this.wgKeepalive = 5,
    this.wgProfileRetry = true,
    this.routeBlock = '',
    this.routeDirect = '',
    this.team = '',
    this.accessToken = '',
    this.accessId = '',
    this.accessSecret = '',
    this.accessEmail = '',
    this.gatewayProxy = false,
    this.coreCommand = '',
  });

  final CarrierMode psiphon;
  final CarrierMode tor;
  final String psiphonCountry;
  final PsiphonMode psiphonMode;
  final String psiphonCdnIps;
  final String psiphonCdnSni;
  final Set<String> psiphonCdnSets;
  final bool psiphonBundledList;
  final PsiphonTactics psiphonTactics;

  final TorRelays torRelays;
  final TorRelayPorts torRelayPorts;
  final TorBridges torBridges;
  final String torBridgeLines;
  final String exitLoc;

  final CoreEngine engine;
  final String xrayLink;
  final String xrayDialMode;

  final CoreProtocol protocol;
  final MasqueTransport transport;
  final QuicOpener quicOpener;
  final String handshakeVia;
  final String nat64;
  final ScanMode scanMode;
  final ObfuscationProfile obfuscation;
  final IpVersion ipVersion;
  final CoreLogLevel logLevel;
  final PerfProfile perfProfile;
  final EchMode echMode;
  final SplitTunnelMode splitTunnelMode;
  final Set<String> bypassedApps;

  final String endpoint;
  final String wiwOuter;
  final String wiwInner;
  final String goolPeer;
  final String mimInner;

  final String masqueSni;
  final String echDns;
  final String echDomain;
  final String tlsGroups;
  final TlsFingerprint tlsFingerprint;
  final String tlsCiphers;
  final bool grease;
  final String apiAddress;
  final String apiSni;
  final String apiHost;
  final bool tlsVerify;
  final bool tlsInsecure;
  final String tls13Ciphers;
  final String tlsKeyShares;
  final String tlsSigalgs;
  final String tlsCertCompression;
  final TlsAlps tlsAlps;
  final String tlsTrustAnchors;
  final String tlsServerPadding;
  final bool greaseSigalgs;
  final bool echGrease;
  final bool ocspStapling;
  final bool signedTimestamps;
  final bool sessionTicket;
  final bool shuffleExtensions;
  final String upstream;

  final int socksPort;
  final bool allowLan;
  final RoutingMode routingMode;
  final String tunnelInterface;
  final int tunnelMtu;
  final int coreMtu;
  final int pathMtu;
  final bool overrideDns;
  final String dnsPrimary;
  final String dnsSecondary;

  final bool fragment;
  final String fragmentSize;
  final String fragmentDelay;

  final bool quickReconnect;
  final bool fastFirstConnect;
  final bool dataCheck;
  final int validateSeconds;
  final int reconnectSeconds;

  final int wgKeepalive;
  final bool wgProfileRetry;

  final String routeBlock;
  final String routeDirect;

  final String team;
  final String accessToken;
  final String accessId;
  final String accessSecret;
  final String accessEmail;
  final bool gatewayProxy;

  final String coreCommand;

  bool get splitTunnelActive => splitTunnelMode.picksApps;

  bool get splitTunnelStarved =>
      splitTunnelMode == SplitTunnelMode.onlySelected && bypassedApps.isEmpty;

  bool get usesChain => psiphon == CarrierMode.chain;

  bool get psiphonReverse => psiphon == CarrierMode.reverse;

  bool get psiphonOnly => psiphon == CarrierMode.only;

  bool get usesPsiphon => psiphon != CarrierMode.off;

  bool get torOnly => tor == CarrierMode.only;

  bool get torChain => tor == CarrierMode.chain;

  bool get torReverse => tor == CarrierMode.reverse;

  bool get usesTor => tor != CarrierMode.off;

  static bool carriersFit(CarrierMode psiphon, CarrierMode tor) =>
      psiphon == CarrierMode.off ||
      tor == CarrierMode.off ||
      (psiphon == CarrierMode.chain && tor == CarrierMode.reverse) ||
      (psiphon == CarrierMode.reverse && tor == CarrierMode.chain);

  TunnelSettings withPsiphon(CarrierMode mode) => copyWith(
    psiphon: mode,
    tor: carriersFit(mode, tor) ? tor : CarrierMode.off,
  );

  TunnelSettings withTor(CarrierMode mode) => copyWith(
    tor: mode,
    psiphon: carriersFit(psiphon, mode) ? psiphon : CarrierMode.off,
  );

  ConnectionMethod get method => usesXray
      ? ConnectionMethod.xray
      : psiphonOnly
      ? ConnectionMethod.psiphon
      : torOnly
      ? ConnectionMethod.tor
      : ConnectionMethod.warp;

  TunnelSettings withMethod(ConnectionMethod value) {
    CarrierMode beside(CarrierMode mode) =>
        mode == CarrierMode.only ? CarrierMode.off : mode;
    return switch (value) {
      ConnectionMethod.warp => copyWith(
        engine: CoreEngine.aether,
        psiphon: beside(psiphon),
        tor: beside(tor),
      ),
      ConnectionMethod.psiphon => copyWith(
        engine: CoreEngine.aether,
      ).withPsiphon(CarrierMode.only),
      ConnectionMethod.tor => copyWith(
        engine: CoreEngine.aether,
      ).withTor(CarrierMode.only),
      ConnectionMethod.xray => copyWith(
        engine: CoreEngine.xray,
        psiphon: beside(psiphon),
        tor: beside(tor),
      ),
    };
  }

  bool get protocolRunsAsMasque => dialsThrough && needsUdpToWarp(protocol);

  bool get usesAether => !psiphonOnly && !torOnly && !usesXray;

  bool get runsAlone => psiphonOnly || torOnly;

  bool get carriesInside => usesChain || torChain;

  bool get dialsThrough => psiphonReverse || torReverse;

  bool get exitIsWarp => usesAether && !carriesInside;

  bool get servedByCarrier => runsAlone || carriesInside;

  String get _publicHost => allowLan ? '0.0.0.0' : '127.0.0.1';

  int get _chainPortShift => socksPort + 11 <= 65535 ? 10 : -10;

  int get aetherSocksPort =>
      carriesInside ? socksPort + _chainPortShift : socksPort;

  int get aetherHttpProxyPort => aetherSocksPort + 1;

  String get _aetherHost =>
      allowLan && !carriesInside ? '0.0.0.0' : '127.0.0.1';

  String get aetherBindAddress => '$_aetherHost:$aetherSocksPort';

  String get aetherHttpProxyAddress => '$_aetherHost:$aetherHttpProxyPort';

  String get chainUpstreamUrl => 'socks5://127.0.0.1:$aetherSocksPort';

  int get carrierSidePort => aetherHttpProxyPort + 1;

  bool get psiphonUsesCdnFronting => psiphonMode != PsiphonMode.direct;

  static bool needsUdpToWarp(CoreProtocol value) =>
      value == CoreProtocol.wireguard || value == CoreProtocol.goolClassic;

  CoreProtocol get effectiveProtocol =>
      dialsThrough && needsUdpToWarp(protocol) ? CoreProtocol.masque : protocol;

  bool get isMasque =>
      effectiveProtocol == CoreProtocol.masque ||
      effectiveProtocol == CoreProtocol.mim ||
      effectiveProtocol == CoreProtocol.gool;

  bool get usesMim => effectiveProtocol == CoreProtocol.mim;

  String get modeLabel {
    if (usesXray) {
      final server = xrayServer;
      final dial = xrayDialMode.trim();
      return <String>[
        server == null ? 'XRAY' : 'XRAY ${server.protocol.toUpperCase()}',
        if (dial.isNotEmpty)
          usesDecoy222(dial) ? 'DECOY222' : dial.split('.').first.toUpperCase(),
      ].join(' + ');
    }
    final String carrier = switch (effectiveProtocol) {
      CoreProtocol.masque => usesHttp2 ? 'MASQUE H2' : 'MASQUE H3',
      CoreProtocol.mim => usesHttp2 ? 'MIM H2' : 'MIM H3',
      CoreProtocol.gool => usesHttp2 ? 'GOOL H2' : 'GOOL H3',
      CoreProtocol.goolClassic => 'GOOL CLASSIC',
      CoreProtocol.wireguard => 'WARP',
    };

    if (psiphonOnly) return 'PSIPHON';
    if (torOnly) return 'TOR';
    return <String>[
      if (psiphonReverse) 'PSIPHON',
      if (torReverse) 'TOR',
      carrier,
      if (usesChain) 'PSIPHON',
      if (torChain) 'TOR',
    ].join(' + ');
  }

  String get teamName => team.trim();

  bool get usesZeroTrust => teamName.isNotEmpty;

  bool get hasServiceToken =>
      accessId.trim().isNotEmpty && accessSecret.trim().isNotEmpty;

  bool get hasAccessToken => accessToken.trim().isNotEmpty;

  bool get hasAccessEmail => accessEmail.trim().isNotEmpty;

  bool get signsInByEmail =>
      usesZeroTrust && hasAccessEmail && !hasAccessToken && !hasServiceToken;

  bool get zeroTrustReady =>
      usesZeroTrust && (hasAccessToken || hasServiceToken || hasAccessEmail);

  bool get usesHttp2 =>
      isMasque && (dialsThrough || transport == MasqueTransport.http2);

  bool get usesHttp3 => isMasque && !usesHttp2;

  bool get usesWireGuard =>
      effectiveProtocol == CoreProtocol.wireguard ||
      effectiveProtocol == CoreProtocol.goolClassic;

  bool get usesGool => effectiveProtocol == CoreProtocol.gool;

  bool get usesGoolClassic => effectiveProtocol == CoreProtocol.goolClassic;

  String get goolPeerValue => goolPeer.trim();

  String get mimInnerValue => mimInner.trim();

  bool get mimHopsCollide {
    final outer = endpointHost(manualGateway);
    final inner = endpointHost(mimInnerValue);
    if (outer == null || inner == null) return false;
    return outer == inner;
  }

  bool get obfuscationAuto => obfuscation == ObfuscationProfile.auto;

  TlsProfile get tlsProfile =>
      tlsFingerprint.profile ??
      TlsProfile(
        ciphers: tlsCiphers.trim(),
        tls13Ciphers: tls13Ciphers.trim(),
        groups: tlsGroups.trim(),
        keyShares: tlsKeyShares.trim(),
        sigalgs: tlsSigalgs.trim(),
        certCompression: tlsCertCompression.trim(),
        alps: tlsAlps,
        trustAnchors: tlsTrustAnchors.trim(),
        serverPadding: isServerPadding(tlsServerPadding)
            ? '${int.parse(tlsServerPadding.trim())}'
            : '',
        grease: grease,
        greaseSigalgs: greaseSigalgs,
        echGrease: echGrease,
        ocspStapling: ocspStapling,
        signedTimestamps: signedTimestamps,
        sessionTicket: sessionTicket,
        shuffleExtensions: shuffleExtensions,
      );

  TunnelSettings withCustomTls() {
    final preset = tlsFingerprint.profile;
    if (preset == null) return this;
    return copyWith(
      tlsFingerprint: TlsFingerprint.custom,
      tlsCiphers: preset.ciphers,
      tls13Ciphers: preset.tls13Ciphers,
      tlsGroups: preset.groups,
      tlsKeyShares: preset.keyShares,
      tlsSigalgs: preset.sigalgs,
      tlsCertCompression: preset.certCompression,
      tlsAlps: preset.alps,
      tlsTrustAnchors: preset.trustAnchors,
      tlsServerPadding: preset.serverPadding,
      grease: preset.grease,
      greaseSigalgs: preset.greaseSigalgs,
      echGrease: preset.echGrease,
      ocspStapling: preset.ocspStapling,
      signedTimestamps: preset.signedTimestamps,
      sessionTicket: preset.sessionTicket,
      shuffleExtensions: preset.shuffleExtensions,
    );
  }

  List<String> get torBridgeLineList => bridgeLines(torBridgeLines);

  bool get torBridgesMissing =>
      torBridges == TorBridges.own && torBridgeLineList.isEmpty;

  String get torBridgesValue => switch (torBridges) {
    TorBridges.auto => '',
    TorBridges.first => 'auto',
    TorBridges.never => 'off',
    TorBridges.own => torBridgeLineList.join(';'),
  };

  static List<String> bridgeLines(String raw) => raw
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('#'))
      .map(
        (line) => line.startsWith('Bridge ') || line.startsWith('bridge ')
            ? line.substring('Bridge '.length).trim()
            : line,
      )
      .where(
        (line) =>
            line.isNotEmpty && !line.startsWith('-') && !line.contains(';'),
      )
      .toList();

  bool get torUsesRelays =>
      torBridges == TorBridges.auto || torBridges == TorBridges.first;

  static final RegExp _exitRule = RegExp(r'^!?[A-Z]{2}(,[A-Z]{2})*$');

  static String normalizeExitRule(String value) =>
      value.replaceAll(RegExp(r'\s'), '').toUpperCase();

  static bool isExitRule(String value) {
    final rule = normalizeExitRule(value);
    return rule.isEmpty || _exitRule.hasMatch(rule);
  }

  static const String defaultMasqueSni = 'www.cloudflare.com';

  static const String warpMasqueSni = 'consumer-masque.cloudflareclient.com';

  static const List<String> masqueSniPresets = <String>[
    defaultMasqueSni,
    warpMasqueSni,
  ];

  static const String autoServerName = 'auto';

  static List<String> serverNameList(String value) {
    final names = <String>[];
    final seen = <String>{};
    for (final entry in value.split(',')) {
      final name = entry.trim();
      if (name.isEmpty) continue;
      if (seen.add(_stripTrailingDot(name).toLowerCase())) names.add(name);
    }
    return names;
  }

  static bool isMasqueSniSpec(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == autoServerName) return true;
    final names = trimmed.split(',').map((name) => name.trim()).toList();
    if (names.any(
      (name) => name.isEmpty || name.toLowerCase() == autoServerName,
    )) {
      return false;
    }
    return names.every(isServerName);
  }

  bool get masqueSniAuto {
    final trimmed = masqueSni.trim();
    return trimmed.isEmpty ||
        trimmed.toLowerCase() == autoServerName ||
        !isMasqueSniSpec(trimmed);
  }

  String get masqueSniValue =>
      masqueSniAuto ? autoServerName : serverNameList(masqueSni).join(',');

  String get masqueServerName => masqueSniAuto ? '' : masqueSniValue;

  bool get masqueSniCustom =>
      !masqueSniAuto && !masqueSniPresets.contains(masqueSniValue);

  TunnelSettings withServerNameFirst(String name) {
    final first = name.trim();
    if (!isServerName(first)) return this;
    final rest = masqueSniAuto ? const <String>[] : serverNameList(masqueSni);
    return copyWith(
      masqueSni: serverNameList(<String>[first, ...rest].join(',')).join(','),
    );
  }

  static const String defaultEchResolver = 'udp://1.1.1.1';

  static const List<String> echResolverPresets = <String>[
    defaultEchResolver,
    'udp://8.8.8.8',
    'https://1.1.1.1/dns-query@sni=www.microsoft.com',
    'https://doq.dns4all.eu/dns-query@address=194.0.5.3',
    'tcp://1.1.1.1',
    'tcp://8.8.8.8',
  ];

  static const String defaultEchDomain = 'cloudflare-ech.com';

  static const List<String> echDomainPresets = <String>[
    defaultEchDomain,
    'crypto.cloudflare.com',
    'ip.gs',
    'api.cloudflareclient.com',
    'consumer-masque.cloudflareclient.com',
    'consumer-masque-proxy.cloudflareclient.com',
  ];

  static const List<String> apiNamePresets = <String>[
    'api.devices.cloudflare.com',
    'api.cloudflareclient.com',
  ];

  bool get usesEch => echMode != EchMode.off;

  List<String> get psiphonCdnSetList => <String>[
    for (final name in psiphonCdnSetNames)
      if (psiphonCdnSets.contains(name)) name,
  ];

  String get wiwOuterPeer => wiwOuter.trim();

  String get wiwInnerPeer => wiwInner.trim();

  bool get wiwHopsCollide {
    final outer = endpointHost(wiwOuterPeer);
    final inner = endpointHost(wiwInnerPeer);
    if (outer == null || inner == null) return false;
    return outer == inner;
  }

  bool get wiwPinned => wiwOuterPeer.isNotEmpty || wiwInnerPeer.isNotEmpty;

  String get upstreamValue => upstream.trim();

  bool get usesPsiphonHelper =>
      !usesPsiphon && usesHandshakeVia && handshakeViaRegion;

  bool get configuresPsiphon => usesPsiphon || usesPsiphonHelper;

  String get handshakeViaValue {
    final value = handshakeVia.trim();
    return isRegionCode(value) ? value.toUpperCase() : value;
  }

  bool get handshakeViaRegion => isRegionCode(handshakeViaValue);

  bool get _gatewayIsIpv6 =>
      endpointHost(manualGateway)?.contains(':') ?? false;

  bool get handshakeViaFits =>
      usesHttp3 &&
      !dialsThrough &&
      ipVersion != IpVersion.v6 &&
      !_gatewayIsIpv6 &&
      (handshakeViaRegion || upstreamValue.isEmpty);

  bool get usesHandshakeVia => handshakeViaValue.isNotEmpty && handshakeViaFits;

  bool get handshakeViaIdle =>
      handshakeViaValue.isNotEmpty && !handshakeViaFits;

  String get nat64Value => nat64.trim();

  bool get nat64Auto =>
      nat64Value.isEmpty || nat64Value.toLowerCase() == 'auto';

  bool get nat64Off => nat64Value.toLowerCase() == 'off';

  static String normalizeDigits(String value) => latinDigits(value);

  static String? canonicalEndpoint(String value) {
    final text = normalizeDigits(value.trim());
    final host = endpointHost(text);
    if (host == null) return null;
    final port = int.parse(text.substring(text.lastIndexOf(':') + 1));
    return host.contains(':') ? '[$host]:$port' : '$host:$port';
  }

  static String? endpointHost(String value) {
    final trimmed = normalizeDigits(value.trim());
    if (trimmed.isEmpty) return null;

    String host;
    String port;

    if (trimmed.startsWith('[')) {
      final close = trimmed.indexOf(']');
      if (close < 0 || !trimmed.startsWith(':', close + 1)) return null;
      host = trimmed.substring(1, close);
      port = trimmed.substring(close + 2);
    } else {
      final separator = trimmed.lastIndexOf(':');
      if (separator <= 0) return null;
      host = trimmed.substring(0, separator);
      port = trimmed.substring(separator + 1);
      if (host.contains(':')) return null;
    }

    if (port.isEmpty ||
        port.length > 5 ||
        !port.codeUnits.every((unit) => unit >= 0x30 && unit <= 0x39)) {
      return null;
    }

    final parsedPort = int.parse(port);
    if (parsedPort < 1 || parsedPort > 65535) return null;

    final address = InternetAddress.tryParse(host);
    if (address == null) return null;
    return canonicalHost(address);
  }

  static String canonicalHost(InternetAddress address) {
    if (address.type != InternetAddressType.IPv6) return address.address;
    final bytes = address.rawAddress;
    final groups = <int>[
      for (var i = 0; i < 16; i += 2) (bytes[i] << 8) | bytes[i + 1],
    ];
    var bestStart = -1;
    var bestLength = 1;
    for (var i = 0; i < groups.length;) {
      if (groups[i] != 0) {
        i++;
        continue;
      }
      var end = i;
      while (end < groups.length && groups[end] == 0) {
        end++;
      }
      if (end - i > bestLength) {
        bestStart = i;
        bestLength = end - i;
      }
      i = end;
    }
    String hex(Iterable<int> part) =>
        part.map((group) => group.toRadixString(16)).join(':');
    if (bestStart < 0) return hex(groups);
    return '${hex(groups.take(bestStart))}::'
        '${hex(groups.skip(bestStart + bestLength))}';
  }

  static bool isValidEndpoint(String value) => endpointHost(value) != null;

  static final RegExp rangePattern = RegExp(r'^\d{1,5}(-\d{1,5})?$');

  static bool isValidRange(String value) {
    final trimmed = value.trim();
    if (!rangePattern.hasMatch(trimmed)) return false;
    final parts = trimmed.split('-').map(int.parse).toList();
    if (parts.any((part) => part <= 0)) return false;
    if (parts.length == 2 && parts[1] < parts[0]) return false;
    return true;
  }

  static const int fragmentSizeMin = 1;
  static const int fragmentSizeMax = 4096;
  static const int fragmentDelayMin = 0;
  static const int fragmentDelayMax = 1000;

  static final RegExp _range = RegExp(r'^(\d{1,5})(?:-(\d{1,5}))?$');

  static String? rangeWithin(String value, int min, int max) {
    final text = normalizeDigits(value).replaceAll(RegExp(r'\s'), '');
    if (text.isEmpty) return '';
    final match = _range.firstMatch(text);
    if (match == null) return null;
    final first = int.parse(match.group(1)!);
    final second = match.group(2) == null ? first : int.parse(match.group(2)!);
    if (first < min || first > max || second < min || second > max) {
      return null;
    }
    final low = first < second ? first : second;
    final high = first < second ? second : first;
    return low == high ? '$low' : '$low-$high';
  }

  static bool isFragmentSize(String value) =>
      rangeWithin(value, fragmentSizeMin, fragmentSizeMax) != null;

  static bool isFragmentDelay(String value) =>
      rangeWithin(value, fragmentDelayMin, fragmentDelayMax) != null;

  String get fragmentSizeValue =>
      rangeWithin(fragmentSize, fragmentSizeMin, fragmentSizeMax) ?? '';

  String get fragmentDelayValue =>
      rangeWithin(fragmentDelay, fragmentDelayMin, fragmentDelayMax) ?? '';

  static final RegExp _domainLabel = RegExp(
    r'^[A-Za-z0-9_](?:[A-Za-z0-9_-]{0,61}[A-Za-z0-9_])?$',
  );

  static final RegExp _cipherList = RegExp(r'^[A-Za-z0-9_+!:,.=@ -]+$');

  static final RegExp _groupList = RegExp(
    r'^[A-Za-z0-9_+-]+(:[A-Za-z0-9_+-]+)*$',
  );

  static String _stripTrailingDot(String value) =>
      value.endsWith('.') ? value.substring(0, value.length - 1) : value;

  static String _stripBrackets(String value) =>
      value.length > 1 && value.startsWith('[') && value.endsWith(']')
      ? value.substring(1, value.length - 1)
      : value;

  static bool _isIpAddress(String value) =>
      InternetAddress.tryParse(value) != null;

  static int? _digitsPort(String text) {
    if (text.isEmpty ||
        text.length > 5 ||
        !text.codeUnits.every((unit) => unit >= 0x30 && unit <= 0x39)) {
      return null;
    }
    final port = int.parse(text);
    return port >= 1 && port <= 65535 ? port : null;
  }

  static bool isDomainName(String value) {
    final name = _stripTrailingDot(value);
    if (name.isEmpty || name.length > 253) return false;
    return name.split('.').every(_domainLabel.hasMatch);
  }

  static bool isServerName(String value) {
    final name = _stripTrailingDot(value.trim());
    if (name.isEmpty || name.endsWith('.') || _isIpAddress(name)) return false;
    return isDomainName(name);
  }

  static bool _isHostAddress(String value) =>
      _isIpAddress(_stripBrackets(value)) || isDomainName(value);

  static bool isApiAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (_isHostAddress(trimmed)) return true;

    final separator = trimmed.lastIndexOf(':');
    if (separator <= 0) return false;
    final host = trimmed.substring(0, separator);
    final port = trimmed.substring(separator + 1);
    if (host.contains(':') && !host.startsWith('[')) return false;
    final digits = port.startsWith('+') ? port.substring(1) : port;
    if (_digitsPort(digits) == null) return false;
    return _isHostAddress(host);
  }

  static bool _isSocketAddress(String text) {
    if (_isIpAddress(text)) return true;

    if (text.startsWith('[') && text.endsWith(']')) {
      return InternetAddress.tryParse(_stripBrackets(text))?.type ==
          InternetAddressType.IPv6;
    }

    final separator = text.lastIndexOf(':');
    if (separator <= 0) return false;
    final host = text.substring(0, separator);
    if (_digitsPort(text.substring(separator + 1)) == null) return false;

    if (host.startsWith('[') && host.endsWith(']')) {
      return InternetAddress.tryParse(_stripBrackets(host))?.type ==
          InternetAddressType.IPv6;
    }
    return InternetAddress.tryParse(host)?.type == InternetAddressType.IPv4;
  }

  static bool _isDohEndpoint(String value) {
    final pieces = value.split('@');
    final url = pieces.first.trim();
    final host = url.substring('https://'.length).split(RegExp('[/?#]')).first;
    if (host.isEmpty) return false;

    final named = <String>{};
    for (final piece in pieces.skip(1)) {
      final split = piece.indexOf('=');
      if (split < 0) return false;
      final name = piece.substring(0, split).trim().toLowerCase();
      final setting = piece.substring(split + 1).trim();
      if (!named.add(name)) return false;

      switch (name) {
        case 'address':
          if (!_isHostAddress(setting)) return false;
        case 'sni':
          if (_isIpAddress(_stripBrackets(setting)) || !isDomainName(setting)) {
            return false;
          }
        default:
          return false;
      }
    }
    return true;
  }

  static bool isEchResolver(String value) {
    final trimmed = value.trim();
    final lower = trimmed.toLowerCase();

    if (lower.startsWith('https://')) return _isDohEndpoint(trimmed);
    if (!lower.startsWith('udp://') && !lower.startsWith('tcp://')) {
      return false;
    }

    var rest = trimmed.substring('udp://'.length);
    while (rest.endsWith('/')) {
      rest = rest.substring(0, rest.length - 1);
    }
    return rest.isNotEmpty && _isSocketAddress(rest);
  }

  static bool isCipherList(String value) {
    final trimmed = value.trim();
    if (!_cipherList.hasMatch(trimmed)) return false;
    return trimmed
        .split(RegExp('[:, ]+'))
        .any((entry) => entry.trim().isNotEmpty);
  }

  static bool isGroupList(String value) => _groupList.hasMatch(value.trim());

  static const List<String> chromeGroups = <String>['P-256', 'X25519', 'P-384'];

  static const List<String> tls13CipherNames = <String>[
    'TLS_AES_128_GCM_SHA256',
    'TLS_AES_256_GCM_SHA384',
    'TLS_CHACHA20_POLY1305_SHA256',
  ];

  static const List<String> certCompressionNames = <String>[
    'zlib',
    'brotli',
    'zstd',
  ];

  static const List<String> nat64Countries = <String>['NL', 'GB', 'FI', 'US'];

  static final RegExp _regionCode = RegExp(r'^[A-Za-z]{2}$');

  static final RegExp _sigalgName = RegExp(r'^[A-Za-z0-9_]+$');

  static final RegExp _trustAnchor = RegExp(r'^\d+(\.\d+)*$');

  static final RegExp _proxyUrl = RegExp(
    r'^(socks5h?|socks|https?)://(?:([^@/\s]+)@)?([^@/\s]+)$',
    caseSensitive: false,
  );

  static List<String> _colonList(String value) =>
      value.trim().split(':').map((entry) => entry.trim()).toList();

  static bool _uniqueNamesFrom(String value, Iterable<String> allowed) {
    final names = _colonList(value);
    if (names.any((name) => name.isEmpty)) return false;
    if (names.toSet().length != names.length) return false;
    return names.every(allowed.contains);
  }

  static bool isRegionCode(String value) => _regionCode.hasMatch(value.trim());

  static bool isProxyUrl(String value) {
    final match = _proxyUrl.firstMatch(value.trim());
    if (match == null) return false;
    if (match.group(1)!.toLowerCase() == 'https' && match.group(2) != null) {
      return false;
    }
    final address = match.group(3)!;
    final separator = address.lastIndexOf(':');
    if (separator <= 0) return false;
    if (_digitsPort(address.substring(separator + 1)) == null) return false;
    final host = address.substring(0, separator);
    if (host.startsWith('[')) {
      return InternetAddress.tryParse(_stripBrackets(host))?.type ==
          InternetAddressType.IPv6;
    }
    if (host.contains(':')) return false;
    return _isIpAddress(host) || isDomainName(host);
  }

  static bool isHandshakeHelper(String value) =>
      isRegionCode(value) || isProxyUrl(value);

  static bool isNat64Spec(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    if (lower == 'auto' || lower == 'off') return true;
    for (final item in trimmed.split(',').map((entry) => entry.trim())) {
      if (isRegionCode(item)) {
        if (!nat64Countries.contains(item.toUpperCase())) return false;
        continue;
      }
      final pieces = item.split('/');
      if (pieces.length > 2) return false;
      if (pieces.length == 2 && pieces[1].trim() != '96') return false;
      final address = InternetAddress.tryParse(
        _stripBrackets(pieces[0].trim()),
      );
      if (address?.type != InternetAddressType.IPv6) return false;
    }
    return true;
  }

  static bool isTls13CipherList(String value) =>
      _uniqueNamesFrom(value, tls13CipherNames);

  static bool isCertCompressionList(String value) =>
      _uniqueNamesFrom(value, certCompressionNames);

  static bool isSigalgList(String value) {
    final names = _colonList(value);
    if (names.any((name) => !_sigalgName.hasMatch(name))) return false;
    return names.toSet().length == names.length;
  }

  static bool isTrustAnchorList(String value) {
    final names = _colonList(value);
    if (names.any((name) => !_trustAnchor.hasMatch(name))) return false;
    return names.toSet().length == names.length;
  }

  static bool isServerPadding(String value) {
    final parsed = int.tryParse(value.trim());
    return parsed != null && parsed >= 0 && parsed <= 65535;
  }

  List<String> get effectiveTlsGroups {
    final groups = tlsProfile.groups;
    return groups.isEmpty ? chromeGroups : _colonList(groups);
  }

  bool keySharesFit(String value) {
    final shares = _colonList(value);
    if (shares.any((share) => share.isEmpty)) return false;
    if (shares.toSet().length != shares.length) return false;
    final groups = effectiveTlsGroups;
    var last = -1;
    for (final share in shares) {
      final at = groups.indexOf(share);
      if (at <= last) return false;
      last = at;
    }
    return true;
  }

  String get noizeProfile => obfuscation.wire;

  CoreLogLevel get coreLogLevel =>
      logLevel == CoreLogLevel.error ? CoreLogLevel.warn : logLevel;

  String get bindAddress => '$_publicHost:$socksPort';

  int get httpProxyPort => socksPort + 1;

  String get httpProxyAddress => '$_publicHost:$httpProxyPort';

  int get effectiveCoreMtu => coreMtu >= 576 && coreMtu <= 1500 ? coreMtu : 0;

  bool get proxyOnly => routingMode != RoutingMode.fullTunnel;

  bool get tunnelMode => routingMode == RoutingMode.fullTunnel;

  bool get systemProxy => routingMode == RoutingMode.systemProxy;

  String get manualGateway => endpoint.trim();

  bool get scannerBypassed => manualGateway.isNotEmpty;

  List<String> get dnsServers {
    final servers = <String>[];
    for (final entry in <String>[dnsPrimary.trim(), dnsSecondary.trim()]) {
      if (entry.isNotEmpty && !servers.contains(entry)) servers.add(entry);
    }
    return servers.isEmpty ? const <String>['1.1.1.1', '1.0.0.1'] : servers;
  }

  int? get bypassUid {
    if (!Platform.isLinux && !Platform.isMacOS) return null;
    final override = int.tryParse(
      Platform.environment['OBLIVION_BYPASS_UID'] ?? '',
    );
    if (override != null && override >= 0) return override;
    return null;
  }

  TunnelSettings copyWith({
    CarrierMode? psiphon,
    CarrierMode? tor,
    String? psiphonCountry,
    PsiphonMode? psiphonMode,
    String? psiphonCdnIps,
    String? psiphonCdnSni,
    Set<String>? psiphonCdnSets,
    bool? psiphonBundledList,
    PsiphonTactics? psiphonTactics,
    TorRelays? torRelays,
    TorRelayPorts? torRelayPorts,
    TorBridges? torBridges,
    String? torBridgeLines,
    String? exitLoc,
    CoreEngine? engine,
    String? xrayLink,
    String? xrayDialMode,
    CoreProtocol? protocol,
    MasqueTransport? transport,
    QuicOpener? quicOpener,
    String? handshakeVia,
    String? nat64,
    ScanMode? scanMode,
    ObfuscationProfile? obfuscation,
    IpVersion? ipVersion,
    CoreLogLevel? logLevel,
    PerfProfile? perfProfile,
    EchMode? echMode,
    SplitTunnelMode? splitTunnelMode,
    Set<String>? bypassedApps,
    String? endpoint,
    String? wiwOuter,
    String? wiwInner,
    String? goolPeer,
    String? mimInner,
    String? masqueSni,
    String? echDns,
    String? echDomain,
    String? tlsGroups,
    TlsFingerprint? tlsFingerprint,
    String? tlsCiphers,
    bool? grease,
    String? apiAddress,
    String? apiSni,
    String? apiHost,
    bool? tlsVerify,
    bool? tlsInsecure,
    String? tls13Ciphers,
    String? tlsKeyShares,
    String? tlsSigalgs,
    String? tlsCertCompression,
    TlsAlps? tlsAlps,
    String? tlsTrustAnchors,
    String? tlsServerPadding,
    bool? greaseSigalgs,
    bool? echGrease,
    bool? ocspStapling,
    bool? signedTimestamps,
    bool? sessionTicket,
    bool? shuffleExtensions,
    String? upstream,
    int? socksPort,
    bool? allowLan,
    RoutingMode? routingMode,
    String? tunnelInterface,
    int? tunnelMtu,
    int? coreMtu,
    int? pathMtu,
    bool? overrideDns,
    String? dnsPrimary,
    String? dnsSecondary,
    bool? fragment,
    String? fragmentSize,
    String? fragmentDelay,
    bool? quickReconnect,
    bool? fastFirstConnect,
    bool? dataCheck,
    int? validateSeconds,
    int? reconnectSeconds,
    int? wgKeepalive,
    bool? wgProfileRetry,
    String? routeBlock,
    String? routeDirect,
    String? team,
    String? accessToken,
    String? accessId,
    String? accessSecret,
    String? accessEmail,
    bool? gatewayProxy,
    String? coreCommand,
  }) {
    return TunnelSettings(
      psiphon: psiphon ?? this.psiphon,
      tor: tor ?? this.tor,
      psiphonCountry: psiphonCountry ?? this.psiphonCountry,
      psiphonMode: psiphonMode ?? this.psiphonMode,
      psiphonCdnIps: psiphonCdnIps ?? this.psiphonCdnIps,
      psiphonCdnSni: psiphonCdnSni ?? this.psiphonCdnSni,
      psiphonCdnSets: psiphonCdnSets ?? this.psiphonCdnSets,
      psiphonBundledList: psiphonBundledList ?? this.psiphonBundledList,
      psiphonTactics: psiphonTactics ?? this.psiphonTactics,
      torRelays: torRelays ?? this.torRelays,
      torRelayPorts: torRelayPorts ?? this.torRelayPorts,
      torBridges: torBridges ?? this.torBridges,
      torBridgeLines: torBridgeLines ?? this.torBridgeLines,
      exitLoc: exitLoc ?? this.exitLoc,
      engine: engine ?? this.engine,
      xrayLink: xrayLink ?? this.xrayLink,
      xrayDialMode: xrayDialMode ?? this.xrayDialMode,
      protocol: protocol ?? this.protocol,
      transport: transport ?? this.transport,
      quicOpener: quicOpener ?? this.quicOpener,
      handshakeVia: handshakeVia ?? this.handshakeVia,
      nat64: nat64 ?? this.nat64,
      scanMode: scanMode ?? this.scanMode,
      obfuscation: obfuscation ?? this.obfuscation,
      ipVersion: ipVersion ?? this.ipVersion,
      logLevel: logLevel ?? this.logLevel,
      perfProfile: perfProfile ?? this.perfProfile,
      echMode: echMode ?? this.echMode,
      splitTunnelMode: splitTunnelMode ?? this.splitTunnelMode,
      bypassedApps: bypassedApps ?? this.bypassedApps,
      endpoint: endpoint ?? this.endpoint,
      wiwOuter: wiwOuter ?? this.wiwOuter,
      wiwInner: wiwInner ?? this.wiwInner,
      goolPeer: goolPeer ?? this.goolPeer,
      mimInner: mimInner ?? this.mimInner,
      masqueSni: masqueSni ?? this.masqueSni,
      echDns: echDns ?? this.echDns,
      echDomain: echDomain ?? this.echDomain,
      tlsGroups: tlsGroups ?? this.tlsGroups,
      tlsFingerprint: tlsFingerprint ?? this.tlsFingerprint,
      tlsCiphers: tlsCiphers ?? this.tlsCiphers,
      grease: grease ?? this.grease,
      apiAddress: apiAddress ?? this.apiAddress,
      apiSni: apiSni ?? this.apiSni,
      apiHost: apiHost ?? this.apiHost,
      tlsVerify: tlsVerify ?? this.tlsVerify,
      tlsInsecure: tlsInsecure ?? this.tlsInsecure,
      tls13Ciphers: tls13Ciphers ?? this.tls13Ciphers,
      tlsKeyShares: tlsKeyShares ?? this.tlsKeyShares,
      tlsSigalgs: tlsSigalgs ?? this.tlsSigalgs,
      tlsCertCompression: tlsCertCompression ?? this.tlsCertCompression,
      tlsAlps: tlsAlps ?? this.tlsAlps,
      tlsTrustAnchors: tlsTrustAnchors ?? this.tlsTrustAnchors,
      tlsServerPadding: tlsServerPadding ?? this.tlsServerPadding,
      greaseSigalgs: greaseSigalgs ?? this.greaseSigalgs,
      echGrease: echGrease ?? this.echGrease,
      ocspStapling: ocspStapling ?? this.ocspStapling,
      signedTimestamps: signedTimestamps ?? this.signedTimestamps,
      sessionTicket: sessionTicket ?? this.sessionTicket,
      shuffleExtensions: shuffleExtensions ?? this.shuffleExtensions,
      upstream: upstream ?? this.upstream,
      socksPort: socksPort ?? this.socksPort,
      allowLan: allowLan ?? this.allowLan,
      routingMode: routingMode ?? this.routingMode,
      tunnelInterface: tunnelInterface ?? this.tunnelInterface,
      tunnelMtu: tunnelMtu ?? this.tunnelMtu,
      coreMtu: coreMtu ?? this.coreMtu,
      pathMtu: pathMtu ?? this.pathMtu,
      overrideDns: overrideDns ?? this.overrideDns,
      dnsPrimary: dnsPrimary ?? this.dnsPrimary,
      dnsSecondary: dnsSecondary ?? this.dnsSecondary,
      fragment: fragment ?? this.fragment,
      fragmentSize: fragmentSize ?? this.fragmentSize,
      fragmentDelay: fragmentDelay ?? this.fragmentDelay,
      quickReconnect: quickReconnect ?? this.quickReconnect,
      fastFirstConnect: fastFirstConnect ?? this.fastFirstConnect,
      dataCheck: dataCheck ?? this.dataCheck,
      validateSeconds: validateSeconds ?? this.validateSeconds,
      reconnectSeconds: reconnectSeconds ?? this.reconnectSeconds,
      wgKeepalive: wgKeepalive ?? this.wgKeepalive,
      wgProfileRetry: wgProfileRetry ?? this.wgProfileRetry,
      routeBlock: routeBlock ?? this.routeBlock,
      routeDirect: routeDirect ?? this.routeDirect,
      team: team ?? this.team,
      accessToken: accessToken ?? this.accessToken,
      accessId: accessId ?? this.accessId,
      accessSecret: accessSecret ?? this.accessSecret,
      accessEmail: accessEmail ?? this.accessEmail,
      gatewayProxy: gatewayProxy ?? this.gatewayProxy,
      coreCommand: coreCommand ?? this.coreCommand,
    );
  }

  Map<String, Object> toStore() => <String, Object>{
    'psiphon': psiphon.wire,
    'tor': tor.wire,
    'psiphonCountry': psiphonCountry,
    'psiphonMode': psiphonMode.wire,
    'psiphonCdnIps': psiphonCdnIps,
    'psiphonCdnSni': psiphonCdnSni,
    'psiphonCdnSets': psiphonCdnSetList,
    'psiphonBundledList': psiphonBundledList,
    'psiphonTactics': psiphonTactics.wire,
    'torRelays': torRelays.wire,
    'torRelayPorts': torRelayPorts.wire,
    'torBridges': torBridges.wire,
    'torBridgeLines': torBridgeLines,
    'exitLoc': exitLoc,
    'engine': engine.wire,
    'xrayLink': xrayLink,
    'xrayDialMode': xrayDialMode,
    'protocol': protocol.wire,
    'transport': transport.wire,
    'quicOpener': quicOpener.wire,
    'handshakeVia': handshakeVia,
    'nat64': nat64,
    'scanMode': scanMode.wire,
    'obfuscation': obfuscation.wire,
    'ipVersion': ipVersion.wire,
    'logLevel': logLevel.wire,
    'perfProfile': perfProfile.wire,
    'echMode': echMode.wire,
    'splitTunnelMode': splitTunnelMode.name,
    'bypassedApps': bypassedApps.toList()..sort(),
    'endpoint': endpoint,
    'wiwOuter': wiwOuter,
    'wiwInner': wiwInner,
    'goolPeer': goolPeer,
    'mimInner': mimInner,
    'masqueSni': masqueSni,
    'echDns': echDns,
    'echDomain': echDomain,
    'tlsGroups': tlsGroups,
    'tlsFingerprint': tlsFingerprint.wire,
    'tlsCiphers': tlsCiphers,
    'grease': grease,
    'apiAddress': apiAddress,
    'apiSni': apiSni,
    'apiHost': apiHost,
    'tlsVerify': tlsVerify,
    'tlsInsecure': tlsInsecure,
    'tls13Ciphers': tls13Ciphers,
    'tlsKeyShares': tlsKeyShares,
    'tlsSigalgs': tlsSigalgs,
    'tlsCertCompression': tlsCertCompression,
    'tlsAlps': tlsAlps.wire,
    'tlsTrustAnchors': tlsTrustAnchors,
    'tlsServerPadding': tlsServerPadding,
    'greaseSigalgs': greaseSigalgs,
    'echGrease': echGrease,
    'ocspStapling': ocspStapling,
    'signedTimestamps': signedTimestamps,
    'sessionTicket': sessionTicket,
    'shuffleExtensions': shuffleExtensions,
    'upstream': upstream,
    'socksPort': socksPort,
    'allowLan': allowLan,
    'routingMode': routingMode.wire,
    'tunnelInterface': tunnelInterface,
    'tunnelMtu': tunnelMtu,
    'coreMtu': coreMtu,
    'pathMtu': pathMtu,
    'overrideDns': overrideDns,
    'dnsPrimary': dnsPrimary,
    'dnsSecondary': dnsSecondary,
    'fragment': fragment,
    'fragmentSize': fragmentSize,
    'fragmentDelay': fragmentDelay,
    'quickReconnect': quickReconnect,
    'fastFirstConnect': fastFirstConnect,
    'dataCheck': dataCheck,
    'validateSeconds': validateSeconds,
    'reconnectSeconds': reconnectSeconds,
    'wgKeepalive': wgKeepalive,
    'wgProfileRetry': wgProfileRetry,
    'routeBlock': routeBlock,
    'routeDirect': routeDirect,
    'team': team,
    'accessToken': accessToken,
    'accessId': accessId,
    'accessSecret': accessSecret,
    'accessEmail': accessEmail,
    'gatewayProxy': gatewayProxy,
    'coreCommand': coreCommand,
  };

  static final Set<String> storeKeys = const TunnelSettings()
      .toStore()
      .keys
      .toSet();

  factory TunnelSettings.fromStore(Map<String, Object?> stored) {
    const fallback = TunnelSettings();

    String text(String key, String otherwise) {
      final value = stored[key];
      return value is String ? value : otherwise;
    }

    String? wire(String key) {
      final value = stored[key];
      return value is String ? value : null;
    }

    int number(String key, int otherwise) {
      final value = stored[key];
      return value is int ? value : otherwise;
    }

    bool flag(String key, bool otherwise) {
      final value = stored[key];
      return value is bool ? value : otherwise;
    }

    Set<String> names(String key) {
      final value = stored[key];
      if (value is! List) return const <String>{};
      return <String>{
        for (final entry in value)
          if (entry is String && entry.isNotEmpty) entry,
      };
    }

    return TunnelSettings(
      psiphon: CarrierMode.fromWire(wire('psiphon')),
      tor: CarrierMode.fromWire(wire('tor')),
      psiphonCountry: text('psiphonCountry', fallback.psiphonCountry),
      psiphonMode: PsiphonMode.fromWire(wire('psiphonMode')),
      psiphonCdnIps: text('psiphonCdnIps', fallback.psiphonCdnIps),
      psiphonCdnSni: text('psiphonCdnSni', fallback.psiphonCdnSni),
      psiphonCdnSets: names('psiphonCdnSets')
          .where(psiphonCdnSetNames.contains)
          .toSet(),
      psiphonBundledList: flag(
        'psiphonBundledList',
        fallback.psiphonBundledList,
      ),
      psiphonTactics: PsiphonTactics.fromWire(wire('psiphonTactics')),
      torRelays: TorRelays.fromWire(wire('torRelays')),
      torRelayPorts: TorRelayPorts.fromWire(wire('torRelayPorts')),
      torBridges: TorBridges.fromWire(wire('torBridges')),
      torBridgeLines: text('torBridgeLines', fallback.torBridgeLines),
      exitLoc: text('exitLoc', fallback.exitLoc),
      engine: CoreEngine.fromWire(wire('engine')),
      xrayLink: text('xrayLink', fallback.xrayLink),
      xrayDialMode: text('xrayDialMode', fallback.xrayDialMode),
      protocol: CoreProtocol.fromWire(wire('protocol')),
      transport: MasqueTransport.fromWire(wire('transport')),
      quicOpener: QuicOpener.fromWire(wire('quicOpener')),
      handshakeVia: text('handshakeVia', fallback.handshakeVia),
      nat64: text('nat64', fallback.nat64),
      scanMode: ScanMode.fromWire(wire('scanMode')),
      obfuscation: ObfuscationProfile.fromWire(wire('obfuscation')),
      ipVersion: IpVersion.fromWire(wire('ipVersion')),
      logLevel: CoreLogLevel.fromWire(wire('logLevel')),
      perfProfile: PerfProfile.fromWire(wire('perfProfile')),
      echMode: EchMode.fromWire(wire('echMode')),
      splitTunnelMode: SplitTunnelMode.fromName(wire('splitTunnelMode')),
      bypassedApps: names('bypassedApps'),
      endpoint: text('endpoint', fallback.endpoint),
      wiwOuter: text('wiwOuter', fallback.wiwOuter),
      wiwInner: text('wiwInner', fallback.wiwInner),
      goolPeer: text('goolPeer', fallback.goolPeer),
      mimInner: text('mimInner', fallback.mimInner),
      masqueSni: text('masqueSni', fallback.masqueSni),
      echDns: text('echDns', fallback.echDns),
      echDomain: text('echDomain', fallback.echDomain),
      tlsGroups: text('tlsGroups', fallback.tlsGroups),
      tlsFingerprint: TlsFingerprint.fromWire(wire('tlsFingerprint')),
      tlsCiphers: text('tlsCiphers', fallback.tlsCiphers),
      grease: flag('grease', fallback.grease),
      apiAddress: text('apiAddress', fallback.apiAddress),
      apiSni: text('apiSni', fallback.apiSni),
      apiHost: text('apiHost', fallback.apiHost),
      tlsVerify: flag('tlsVerify', fallback.tlsVerify),
      tlsInsecure: flag('tlsInsecure', fallback.tlsInsecure),
      tls13Ciphers: text('tls13Ciphers', fallback.tls13Ciphers),
      tlsKeyShares: text('tlsKeyShares', fallback.tlsKeyShares),
      tlsSigalgs: text('tlsSigalgs', fallback.tlsSigalgs),
      tlsCertCompression: text(
        'tlsCertCompression',
        fallback.tlsCertCompression,
      ),
      tlsAlps: TlsAlps.fromWire(wire('tlsAlps')),
      tlsTrustAnchors: text('tlsTrustAnchors', fallback.tlsTrustAnchors),
      tlsServerPadding: text('tlsServerPadding', fallback.tlsServerPadding),
      greaseSigalgs: flag('greaseSigalgs', fallback.greaseSigalgs),
      echGrease: flag('echGrease', fallback.echGrease),
      ocspStapling: flag('ocspStapling', fallback.ocspStapling),
      signedTimestamps: flag('signedTimestamps', fallback.signedTimestamps),
      sessionTicket: flag('sessionTicket', fallback.sessionTicket),
      shuffleExtensions: flag('shuffleExtensions', fallback.shuffleExtensions),
      upstream: text('upstream', fallback.upstream),
      socksPort: number('socksPort', fallback.socksPort),
      allowLan: flag('allowLan', fallback.allowLan),
      routingMode: RoutingMode.fromWire(wire('routingMode')),
      tunnelInterface: text('tunnelInterface', fallback.tunnelInterface),
      tunnelMtu: number('tunnelMtu', fallback.tunnelMtu),
      coreMtu: number('coreMtu', fallback.coreMtu),
      pathMtu: number('pathMtu', fallback.pathMtu),
      overrideDns: flag('overrideDns', fallback.overrideDns),
      dnsPrimary: text('dnsPrimary', fallback.dnsPrimary),
      dnsSecondary: text('dnsSecondary', fallback.dnsSecondary),
      fragment: flag('fragment', fallback.fragment),
      fragmentSize: text('fragmentSize', fallback.fragmentSize),
      fragmentDelay: text('fragmentDelay', fallback.fragmentDelay),
      quickReconnect: flag('quickReconnect', fallback.quickReconnect),
      fastFirstConnect: flag('fastFirstConnect', fallback.fastFirstConnect),
      dataCheck: flag('dataCheck', fallback.dataCheck),
      validateSeconds: number('validateSeconds', fallback.validateSeconds),
      reconnectSeconds: number('reconnectSeconds', fallback.reconnectSeconds),
      wgKeepalive: number('wgKeepalive', fallback.wgKeepalive),
      wgProfileRetry: flag('wgProfileRetry', fallback.wgProfileRetry),
      routeBlock: text('routeBlock', fallback.routeBlock),
      routeDirect: text('routeDirect', fallback.routeDirect),
      team: text('team', fallback.team),
      accessToken: text('accessToken', fallback.accessToken),
      accessId: text('accessId', fallback.accessId),
      accessSecret: text('accessSecret', fallback.accessSecret),
      accessEmail: text('accessEmail', fallback.accessEmail),
      gatewayProxy: flag('gatewayProxy', fallback.gatewayProxy),
      coreCommand: text('coreCommand', fallback.coreCommand),
    );
  }

  static const int storeVersion = 4;

  static const String storeVersionKey = 'defaults';

  static Map<String, Object?> migrateStore(Map<String, Object?> stored) {
    final next = Map<String, Object?>.of(stored);

    final legacyTorMode = next.remove('torMode');
    final legacyCore = next.remove('core');
    if (legacyTorMode is String || legacyCore is String) {
      final (psiphon, tor) = CarrierMode.fromLegacyCore(
        legacyCore is String ? legacyCore : null,
        legacyTorMode is String ? legacyTorMode : null,
      );
      next['psiphon'] = psiphon.wire;
      next['tor'] = tor.wire;
    }

    if (!next.containsKey('tlsFingerprint') &&
        ((next['tlsCiphers'] is String &&
                (next['tlsCiphers'] as String).trim().isNotEmpty) ||
            next['grease'] == false)) {
      next['tlsFingerprint'] = TlsFingerprint.custom.wire;
    }

    final version = next[storeVersionKey];
    final from = version is int ? version : 1;
    if (from >= storeVersion) return next;

    if (from < 2) {
      if (next['tunnelMtu'] == 8500) next.remove('tunnelMtu');
      if (next['ipVersion'] == IpVersion.v4.wire) next.remove('ipVersion');
    }

    if (from < 3) {
      final protocol = CoreProtocol.fromWire(next['protocol'] as String?);
      final transport = MasqueTransport.fromWire(next['transport'] as String?);
      final wireguardServer = next.remove('wgEndpoint');
      final http2Server = next.remove('h2Endpoint');
      final gateway = next['endpoint'];
      final gatewayEmpty = gateway is! String || gateway.trim().isEmpty;

      if (gatewayEmpty) {
        if (protocol == CoreProtocol.wireguard &&
            wireguardServer is String &&
            isValidEndpoint(wireguardServer)) {
          next['endpoint'] = wireguardServer.trim();
        } else if (protocol != CoreProtocol.wireguard &&
            protocol != CoreProtocol.goolClassic &&
            transport == MasqueTransport.http2 &&
            http2Server is String &&
            isValidEndpoint(http2Server)) {
          next['endpoint'] = http2Server.trim();
        }
      }

      next.remove('psiphonConduitPeers');
      next.remove('psiphonRejectCensoredPeers');
      if (next['psiphonMode'] == 'conduit') next.remove('psiphonMode');
    }

    if (from < 4) {
      final preset = TlsFingerprint.fromWire(next['tlsFingerprint'] as String?);
      final groups = next['tlsGroups'];
      final profile = preset.profile;
      if (profile != null && groups is String && groups.trim().isNotEmpty) {
        next['tlsFingerprint'] = TlsFingerprint.custom.wire;
        next['tlsCiphers'] = profile.ciphers;
        next['grease'] = profile.grease;
      }
    }

    next[storeVersionKey] = storeVersion;
    return next;
  }

  Map<String, dynamic> toPlatformPayload() => <String, dynamic>{
    'psiphon': psiphon.wire,
    'tor': tor.wire,
    'protocol': protocol.wire,
    'effectiveProtocol': effectiveProtocol.wire,
    'modeLabel': modeLabel,
    'transport': transport.wire,
    'usesHttp2': usesHttp2,
    'usesMasque': isMasque,
    'scanMode': scanMode.wire,
    'obfuscation': obfuscation.wire,
    'noizeProfile': noizeProfile,
    'ipVersion': ipVersion.wire,
    'logLevel': logLevel.wire,
    'perfProfile': perfProfile.wire,
    'endpoint': manualGateway,
    'wiwOuter': usesGoolClassic ? wiwOuterPeer : '',
    'wiwInner': usesGoolClassic ? wiwInnerPeer : '',
    'socksPort': socksPort,
    'bindAddress': bindAddress,
    'httpProxyPort': httpProxyPort,
    'httpProxyAddress': httpProxyAddress,
    'aetherSocksPort': aetherSocksPort,
    'aetherBindAddress': aetherBindAddress,
    'allowLan': allowLan,
    'proxyOnly': proxyOnly,
    'systemProxy': systemProxy,
    'routingMode': routingMode.wire,
    'tunnelInterface': tunnelInterface,
    'tunnelMtu': tunnelMtu,
    'coreMtu': effectiveCoreMtu,
    'overrideDns': overrideDns,
    'dnsPrimary': dnsPrimary.trim(),
    'dnsSecondary': dnsSecondary.trim(),
    'dnsServers': dnsServers,
    'mapDns': servedByCarrier,
    if (bypassUid != null) 'bypassUid': bypassUid,
    'fragment': fragment,
    'quickReconnect': quickReconnect,
    'fastFirstConnect': fastFirstConnect && !usesCoreCommand,
    'psiphonTactics': psiphonTactics.wire,
    'splitTunnelMode': splitTunnelMode.name,
    'bypassedApps': bypassedApps.toList()..sort(),
    'engine': engine.wire,
    if (usesXray) 'xrayConfig': xrayConfigJson,
  };

  bool get usesXray => engine == CoreEngine.xray;

  XrayLink? get xrayServer {
    final raw = xrayLink.trim();
    if (raw.isEmpty) return null;
    try {
      return XrayLink.parse(raw);
    } on XrayLinkError {
      return null;
    } catch (_) {
      return null;
    }
  }

  String get xrayConfigJson {
    final server = xrayServer;
    if (server == null) return '';
    return jsonEncode(
      buildXrayConfig(
        server,
        socksPort: socksPort,
        bindHost: '127.0.0.1',
        dnsServers: dnsServers,
        logLevel:
            logLevel == CoreLogLevel.trace || logLevel == CoreLogLevel.debug
            ? 'info'
            : 'warning',
        dialMode: xrayDialMode,
      ),
    );
  }

  static List<String> routeRules(String raw) => raw
      .split(RegExp(r'[\n,;]+'))
      .map((entry) => entry.trim())
      .where((entry) => entry.isNotEmpty && !entry.startsWith('#'))
      .toList();

  static String _listValue(String raw) => raw
      .split(RegExp(r'[\s,;]+'))
      .map((entry) => entry.trim())
      .where((entry) => entry.isNotEmpty)
      .join(',');

  List<String> toCoreArguments() => handWrittenArguments ?? builtArguments();

  List<String> builtArguments() {
    final args = <String>[
      '--bind',
      usesAether ? aetherBindAddress : bindAddress,
      if (usesAether) ...<String>['--http-proxy', aetherHttpProxyAddress],
      '--log-level',
      coreLogLevel.wire,
    ];

    _addCarrierArguments(args);

    if (upstreamValue.isNotEmpty) {
      args.addAll(<String>['--upstream', upstreamValue]);
    }

    final exitRule = normalizeExitRule(exitLoc);
    if (exitRule.isNotEmpty && isExitRule(exitRule)) {
      args.addAll(<String>['--exit-loc', exitRule]);
    }

    final blocked = routeRules(routeBlock);
    if (blocked.isNotEmpty) {
      args.addAll(<String>['--route-block', blocked.join(',')]);
    }
    final direct = routeRules(routeDirect);
    if (direct.isNotEmpty) {
      args.addAll(<String>['--route-direct', direct.join(',')]);
    }

    if (!usesAether) return args;

    args.addAll(<String>[
      '--scan',
      scanMode.wire,
      '--ip',
      ipVersion.wire,
      '--validate-secs',
      '$validateSeconds',
      '--reconnect-secs',
      '$reconnectSeconds',
    ]);

    if (!obfuscationAuto && !usesHttp2) {
      args.addAll(<String>['--noize', noizeProfile]);
    }

    switch (effectiveProtocol) {
      case CoreProtocol.masque:
        args.add('--masque');
      case CoreProtocol.wireguard:
        args.add('--wg');
      case CoreProtocol.gool:
        args.add('--gool');
      case CoreProtocol.goolClassic:
        args.add('--gool-classic');
      case CoreProtocol.mim:
        args.add('--mim');
    }

    if (usesHttp2) args.add('--h2');
    if (usesHttp3 && quicOpener != QuicOpener.auto) {
      args.addAll(<String>['--opener', quicOpener.wire]);
    }
    if (usesHandshakeVia) {
      args.addAll(<String>['--handshake-via', handshakeViaValue]);
    }
    if (usesGool && !nat64Auto) {
      args.addAll(<String>['--nat64', nat64Off ? 'off' : nat64Value]);
    }

    _addFragmentArguments(args);

    if (isMasque) args.addAll(<String>['--masque-sni', masqueSniValue]);

    _addEchArguments(args);

    if (usesWireGuard) {
      args.addAll(<String>['--keepalive', '$wgKeepalive']);
      if (!wgProfileRetry) args.add('--no-profile-retry');
    }

    if (usesGoolClassic) {
      if (wiwOuterPeer.isNotEmpty) {
        args.addAll(<String>['--wiw-outer', wiwOuterPeer]);
      }
      if (wiwInnerPeer.isNotEmpty) {
        args.addAll(<String>['--wiw-inner', wiwInnerPeer]);
      }
      if (!wiwPinned) args.add('--wiw-scan');
    } else if (usesMim) {
      if (manualGateway.isNotEmpty) {
        args.addAll(<String>['--mim-outer', manualGateway]);
      }
      if (mimInnerValue.isNotEmpty) {
        args.addAll(<String>['--mim-inner', mimInnerValue]);
      }
      if (manualGateway.isEmpty && mimInnerValue.isEmpty) {
        args.add('--mim-scan');
      }
    } else if (effectiveProtocol == CoreProtocol.wireguard) {
      if (manualGateway.isNotEmpty) {
        args.addAll(<String>['--wg-peer', manualGateway]);
      }
    } else {
      if (manualGateway.isNotEmpty) {
        args.addAll(<String>['--peer', manualGateway]);
      }
      if (usesGool && goolPeerValue.isNotEmpty) {
        args.addAll(<String>['--gool-peer', goolPeerValue]);
      }
    }
    if (overrideDns) {
      final resolvers = <String>[
        dnsPrimary.trim(),
        dnsSecondary.trim(),
      ].where((entry) => entry.isNotEmpty).toList();
      if (resolvers.isNotEmpty) {
        args.addAll(<String>['--dns', resolvers.join(',')]);
      }
    }
    _addTlsArguments(args);
    if (perfProfile != PerfProfile.auto) {
      args.addAll(<String>['--perf', perfProfile.wire]);
    }
    if (!dataCheck) args.add('--no-data-check');
    args.add(quickReconnect ? '--quick-reconnect' : '--no-quick-reconnect');

    if (usesZeroTrust) {
      args.addAll(<String>['--team', teamName]);

      if (hasAccessToken) {
        args.addAll(<String>['--access-token', accessToken.trim()]);
      } else if (hasServiceToken) {
        args.addAll(<String>[
          '--access-id',
          accessId.trim(),
          '--access-secret',
          accessSecret.trim(),
        ]);
      } else if (hasAccessEmail) {
        args.addAll(<String>['--access-email', accessEmail.trim()]);
      }

      if (gatewayProxy) args.add('--gateway');
    }

    return args;
  }

  void _addCarrierArguments(List<String> args) {
    switch (psiphon) {
      case CarrierMode.off:
        break;
      case CarrierMode.chain:
        args.addAll(<String>[
          '--psiphon',
          '--psiphon-bind',
          bindAddress,
          '--psiphon-http',
          httpProxyAddress,
        ]);
      case CarrierMode.reverse:
        args.addAll(<String>[
          '--psiphon-reverse',
          '--psiphon-bind',
          '127.0.0.1:$carrierSidePort',
        ]);
      case CarrierMode.only:
        args.addAll(<String>[
          '--psiphon-only',
          '--psiphon-http',
          httpProxyAddress,
        ]);
    }

    if (configuresPsiphon) {
      args.addAll(<String>['--psiphon-mode', psiphonMode.wire]);
      final region = psiphonCountry.trim().toUpperCase();
      if (usesPsiphon && isRegionCode(region)) {
        args.addAll(<String>['--psiphon-region', region]);
      }
      if (psiphonUsesCdnFronting) {
        final edges = _listValue(psiphonCdnIps);
        if (edges.isNotEmpty) {
          args.addAll(<String>['--psiphon-cdn-ips', edges]);
          final names = _listValue(psiphonCdnSni);
          if (names.isNotEmpty) {
            args.addAll(<String>['--psiphon-cdn-sni', names]);
          }
        }
        final sets = psiphonCdnSetList;
        if (sets.isNotEmpty) {
          args.addAll(<String>['--psiphon-cdn-sets', sets.join(',')]);
        }
      }
    }

    switch (tor) {
      case CarrierMode.off:
        break;
      case CarrierMode.chain:
        args.addAll(<String>[
          '--tor',
          '--tor-bind',
          bindAddress,
          '--tor-http',
          httpProxyAddress,
        ]);
      case CarrierMode.reverse:
        args.addAll(<String>[
          '--tor-reverse',
          '--tor-bind',
          '127.0.0.1:$carrierSidePort',
        ]);
      case CarrierMode.only:
        args.addAll(<String>['--tor-only', '--tor-http', httpProxyAddress]);
    }

    if (usesTor) {
      if (torUsesRelays && torRelays != TorRelays.auto) {
        args.addAll(<String>['--tor-relays', torRelays.wire]);
      }
      if (torUsesRelays &&
          torRelays != TorRelays.off &&
          torRelayPorts == TorRelayPorts.any) {
        args.addAll(<String>['--tor-relay-ports', torRelayPorts.wire]);
      }
      switch (torBridges) {
        case TorBridges.auto:
          break;
        case TorBridges.first:
          args.add('--tor-bridges');
        case TorBridges.never:
          args.add('--no-tor-bridges');
        case TorBridges.own:
          for (final line in torBridgeLineList) {
            args.addAll(<String>['--tor-bridge', line]);
          }
      }
    }
  }

  void _addFragmentArguments(List<String> args) {
    if (!fragment) return;
    args.add('--fragment');
    final size = fragmentSizeValue;
    if (size.isNotEmpty) args.addAll(<String>['--fragment-size', size]);
    final delay = fragmentDelayValue;
    if (delay.isNotEmpty) args.addAll(<String>['--fragment-delay', delay]);
  }

  void _addEchArguments(List<String> args) {
    if (!usesEch) return;
    args.addAll(<String>['--ech', echMode.wire]);
    final resolver = echDns.trim();
    if (isEchResolver(resolver)) {
      args.addAll(<String>['--ech-dns', resolver]);
    }
    final domain = echDomain.trim();
    if (isDomainName(domain) && !_isIpAddress(domain)) {
      args.addAll(<String>['--ech-domain', domain]);
    }
  }

  void _addTlsArguments(List<String> args) {
    args.addAll(tlsProfile.arguments);
    if (tlsVerify) args.add('--tls-verify');
    if (tlsInsecure) args.add('--insecure');
    final address = apiAddress.trim();
    if (isApiAddress(address)) args.addAll(<String>['--api-address', address]);
    final serverName = apiSni.trim();
    if (isServerName(serverName)) {
      args.addAll(<String>['--api-sni', serverName]);
    }
    final host = apiHost.trim();
    if (isServerName(host)) args.addAll(<String>['--api-host', host]);
  }

  bool get canFindGateway => usesAether;

  bool get canRenewKeys => !usesZeroTrust;

  List<String> toRegistrationArguments(WarpKeyKind kind) {
    final args = <String>[
      '--register',
      kind.wire,
      '--log-level',
      'info',
      '--ip',
      ipVersion.wire,
      if (upstreamValue.isNotEmpty) ...<String>['--upstream', upstreamValue],
    ];

    _addFragmentArguments(args);
    _addEchArguments(args);
    _addTlsArguments(args);
    return args;
  }

  List<String> toScanArguments({
    required String bindAddress,
    required String httpProxyAddress,
    required String carrierBindAddress,
  }) {
    final args = copyWith(
      endpoint: '',
      mimInner: '',
      wiwOuter: '',
      wiwInner: '',
      psiphon: psiphonReverse ? CarrierMode.reverse : CarrierMode.off,
      tor: torReverse ? CarrierMode.reverse : CarrierMode.off,
      exitLoc: '',
      quickReconnect: false,
    ).builtArguments();
    for (final (flag, value) in <(String, String)>[
      ('--bind', bindAddress),
      ('--http-proxy', httpProxyAddress),
      ('--log-level', 'info'),
      ('--psiphon-bind', carrierBindAddress),
      ('--tor-bind', carrierBindAddress),
    ]) {
      final index = args.indexOf(flag);
      if (index >= 0 && index + 1 < args.length) args[index + 1] = value;
    }
    return args;
  }

  TunnelSettings withFoundGateway(GatewayScan found) {
    final pinned = switch (effectiveProtocol) {
      CoreProtocol.goolClassic => copyWith(
        wiwOuter: found.endpoint,
        wiwInner: found.inner ?? '',
      ),
      CoreProtocol.mim => copyWith(
        endpoint: found.endpoint,
        mimInner: found.inner ?? '',
      ),
      _ => copyWith(endpoint: found.endpoint),
    };
    final serverName = found.serverName;
    if (serverName == null || !isMasque) return pinned;
    return pinned.withServerNameFirst(serverName);
  }

  String get listenAddress => usesAether ? aetherBindAddress : bindAddress;

  static final RegExp _plainWord = RegExp(r'^[A-Za-z0-9_@%+=:,./-]+$');

  static String quoteArgument(String value) {
    if (_plainWord.hasMatch(value)) return value;
    return "'${value.replaceAll("'", r"'\''")}'";
  }

  static String commandOf(List<String> arguments) =>
      <String>['aether', ...arguments].map(quoteArgument).join(' ');

  static List<String>? splitCommand(String text) {
    final words = <String>[];
    final word = StringBuffer();
    final chars = <String>[
      for (final rune in text.replaceAll('\r\n', '\n').runes)
        String.fromCharCode(rune),
    ];
    var inWord = false;
    String? quote;
    for (var i = 0; i < chars.length; i++) {
      final char = chars[i];
      if (quote == "'") {
        if (char == "'") {
          quote = null;
        } else {
          word.write(char);
        }
        continue;
      }
      if (char == r'\') {
        if (i + 1 >= chars.length) return null;
        final next = chars[++i];
        if (next == '\n') continue;
        if (quote == '"' && !r'"\$`'.contains(next)) word.write(char);
        word.write(next);
        inWord = true;
        continue;
      }
      if (quote == '"') {
        if (char == '"') {
          quote = null;
        } else {
          word.write(char);
        }
        continue;
      }
      if (char == "'" || char == '"') {
        quote = char;
        inWord = true;
      } else if (char.trim().isEmpty) {
        if (inWord) {
          words.add(word.toString());
          word.clear();
          inWord = false;
        }
      } else {
        word.write(char);
        inWord = true;
      }
    }
    if (quote != null) return null;
    if (inWord) words.add(word.toString());
    return words;
  }

  String get builtCommand => commandOf(builtArguments());

  static String? _valueAfter(List<String> args, String flag) {
    final index = args.indexOf(flag);
    if (index < 0 || index + 1 >= args.length) return null;
    return args[index + 1];
  }

  static const Set<String> _programNames = <String>{
    'aether',
    'aether.exe',
    'libaether.so',
  };

  static List<String> _withoutProgram(List<String> words) {
    if (words.isEmpty) return words;
    final name = words.first.split(RegExp(r'[/\\]')).last.toLowerCase();
    return _programNames.contains(name) ? words.sublist(1) : words;
  }

  CoreCommandProblem? coreCommandProblem(String text) {
    final words = splitCommand(text.trim());
    if (words == null) return CoreCommandProblem.quotes;
    final args = _withoutProgram(words);
    if (args.isEmpty) return CoreCommandProblem.empty;
    if (_valueAfter(args, '--bind') != listenAddress) {
      return CoreCommandProblem.listener;
    }
    if (usesAether &&
        _valueAfter(args, '--http-proxy') != aetherHttpProxyAddress) {
      return CoreCommandProblem.httpProxy;
    }
    return null;
  }

  List<String>? get handWrittenArguments {
    final text = coreCommand.trim();
    if (text.isEmpty || coreCommandProblem(text) != null) return null;
    return _withoutProgram(splitCommand(text)!);
  }

  bool get usesCoreCommand => handWrittenArguments != null;

  String get runtimeSignature => jsonEncode(<String, Object?>{
    'payload': toPlatformPayload(),
    'arguments': toCoreArguments(),
    'psiphonBundledList': psiphonBundledList,
  });

  bool needsReconnectFrom(TunnelSettings running) =>
      runtimeSignature != running.runtimeSignature;
}
