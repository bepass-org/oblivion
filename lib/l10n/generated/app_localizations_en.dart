// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Oblivion';

  @override
  String get appDisplayName => 'Oblivion';

  @override
  String get appTagline => 'Free internet for all, or no one';

  @override
  String get introMeaning => 'Means \"unawareness, ignorance\"';

  @override
  String get introCredit =>
      'Built through the efforts of #Yousef_Ghobadi and dozens of known and anonymous activists, so that free access to the internet belongs to everyone.';

  @override
  String get memorialTitle => 'In memory of those killed on 18 and 19 Dey';

  @override
  String get memorialBody =>
      'Unarmed people, shot dead by the forces of the Islamic Republic';

  @override
  String get memorialVow => 'We will not forgive, we will not forget';

  @override
  String get introSegaro => '#Segaro';

  @override
  String get introYousef => '#Yousef_Ghobadi';

  @override
  String get introContinue => 'Continue';

  @override
  String get stateDisconnected => 'Not connected';

  @override
  String get stateConnecting => 'Connecting';

  @override
  String get stateValidating => 'Validating tunnel';

  @override
  String get stateReconnecting => 'Reconnecting';

  @override
  String get stateConnected => 'Connected';

  @override
  String get stateDisconnecting => 'Disconnecting';

  @override
  String get stateFailed => 'Connection failed';

  @override
  String get tapToConnect => 'Tap to connect';

  @override
  String get tapToDisconnect => 'Tap to disconnect';

  @override
  String get yourLocation => 'Your location';

  @override
  String get exitLocation => 'Exit location';

  @override
  String get detectingLocation => 'Detecting location';

  @override
  String get locationUnknown => 'Unknown';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get duration => 'Duration';

  @override
  String get protocol => 'Protocol';

  @override
  String get settings => 'Settings';

  @override
  String get logs => 'Logs';

  @override
  String get about => 'About';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeBlack => 'Black';

  @override
  String get themeBlackDesc =>
      'Pure black, easier on OLED screens and their battery';

  @override
  String get themeSystem => 'System';

  @override
  String get sectionCore => 'Core';

  @override
  String get sectionNetwork => 'Network';

  @override
  String get sectionAdvanced => 'Advanced';

  @override
  String get routingTunnelDescMobile =>
      'Routes all device traffic through the tunnel';

  @override
  String get tunnelDegraded =>
      'Only the local proxy is up, device traffic is not going through the tunnel';

  @override
  String get tunnelDegradedHint =>
      'Full tunnel mode needs the app to run with administrator rights';

  @override
  String get zeroTrust => 'Organization account';

  @override
  String get zeroTrustDesc =>
      'Connect with a Cloudflare Zero Trust account instead of a personal one';

  @override
  String get renewKeys => 'Get new WARP keys';

  @override
  String get renewKeysDesc =>
      'Register fresh WARP identities and put them in place of the ones in use';

  @override
  String get renewKeysWhich =>
      'Which keys to replace. The others stay as they are';

  @override
  String get renewKeysRunning =>
      'Registering new keys with WARP. The keys in use stay until every new one is ready';

  @override
  String get keyKindAll => 'All keys';

  @override
  String get keysRenewed =>
      'The new keys are in place and are used from the next connection';

  @override
  String keysNotRenewed(String reason) {
    return 'The keys in use were kept. $reason';
  }

  @override
  String get zeroTrustOff => 'Off';

  @override
  String get zeroTrustTeam => 'Team name';

  @override
  String get zeroTrustTeamDesc =>
      'The name in your <team>.cloudflareaccess.com address';

  @override
  String get zeroTrustToken => 'Login token';

  @override
  String get zeroTrustTokenDesc =>
      'Sign in at <team>.cloudflareaccess.com/warp in a browser and paste the token here';

  @override
  String get zeroTrustServiceToken => 'Service token';

  @override
  String get zeroTrustClientId => 'Client ID';

  @override
  String get zeroTrustClientSecret => 'Client secret';

  @override
  String get zeroTrustGateway =>
      'Send traffic through the organization gateway';

  @override
  String get zeroTrustGatewayDesc =>
      'The organization\'s filtering and logging apply. It adds a hop inside the tunnel and your browsing is recorded.';

  @override
  String get zeroTrustReady => 'Ready to connect';

  @override
  String get zeroTrustNeedsToken =>
      'Add an email address, a login token or a service token';

  @override
  String get zeroTrustSet => 'Set';

  @override
  String get zeroTrustClear => 'Clear the organization account';

  @override
  String get zeroTrustEmail => 'Email address';

  @override
  String get zeroTrustEmailDesc =>
      'The simplest way in. Cloudflare emails a one-time code when you connect, and the app asks you for it.';

  @override
  String get zeroTrustSignIn => 'How you sign in';

  @override
  String get zeroTrustCodeTitle => 'Login code';

  @override
  String zeroTrustCodeBody(String email) {
    return 'A code was emailed to $email. Enter it to finish signing in.';
  }

  @override
  String get zeroTrustCodeRetry =>
      'That code was not accepted. Check your mailbox and try again.';

  @override
  String get zeroTrustCodePlaceholder => 'Code from the email';

  @override
  String get zeroTrustCodeSend => 'Sign in';

  @override
  String get zeroTrustCodeLost => 'The core is no longer waiting for a code';

  @override
  String get notificationConnected => 'Tunnel active';

  @override
  String get notificationConnecting => 'Establishing tunnel';

  @override
  String get notificationDisconnect => 'Disconnect';

  @override
  String get sectionRules => 'Where traffic goes';

  @override
  String get advancedDesc => 'DNS, port, traffic rules and finer settings';

  @override
  String get ruleBlock => 'Blocked sites';

  @override
  String get ruleBlockDesc => 'These addresses are not allowed to open';

  @override
  String get ruleDirect => 'Skip the tunnel';

  @override
  String get ruleDirectDesc =>
      'These open through your own connection instead of the tunnel';

  @override
  String get ruleNone => 'Empty';

  @override
  String get ruleHint =>
      'One address per line. A site name, an IP address or a port number all work.';

  @override
  String get sectionApp => 'App';

  @override
  String get protocolMasque => 'MASQUE';

  @override
  String get protocolMasqueDesc =>
      'Modern QUIC/⁠HTTP-⁠3 transport, best on healthy networks';

  @override
  String get protocolWireGuard => 'WireGuard';

  @override
  String get protocolWireGuardDesc => 'Classic WARP tunnel, lowest overhead';

  @override
  String get protocolGool => 'Gool (WireGuard over MASQUE)';

  @override
  String get protocolGoolDesc =>
      'WireGuard inside MASQUE, for an exit outside your own country';

  @override
  String get protocolGoolClassic => 'Classic Gool (WARP in WARP)';

  @override
  String get protocolGoolClassicDesc => 'WARP inside WARP, two WireGuard hops';

  @override
  String get protocolGoolShort => 'Gool';

  @override
  String get protocolGoolClassicShort => 'Classic Gool';

  @override
  String get transport => 'Connection type';

  @override
  String get transportH3 => 'HTTP/⁠3 over QUIC';

  @override
  String get transportH3Desc =>
      'Faster, but your network has to leave UDP open';

  @override
  String get transportH2 => 'HTTP/⁠2 over TCP';

  @override
  String get transportH2Desc =>
      'Looks like an ordinary website. Pick this when UDP is blocked';

  @override
  String get quicOpener => 'HTTP/⁠3 opener';

  @override
  String get quicOpenerDesc =>
      'What goes ahead of every HTTP/⁠3 handshake. Some networks cut a UDP flow they do not recognise and let one through that starts like a call';

  @override
  String get quicOpenerAuto => 'Automatic';

  @override
  String get quicOpenerAutoDesc =>
      'Both a STUN request and a QUIC v2 packet; a scan keeps whichever gets an answer';

  @override
  String get quicOpenerStun => 'STUN';

  @override
  String get quicOpenerStunDesc =>
      'Start every handshake like a voice or video call';

  @override
  String get quicOpenerQuicV2 => 'QUIC v2';

  @override
  String get quicOpenerQuicV2Desc =>
      'Send first a QUIC version 2 packet the gateway answers';

  @override
  String get quicOpenerOff => 'Off';

  @override
  String get quicOpenerOffDesc => 'Nothing goes ahead of the handshake';

  @override
  String get handshakeVia => 'Handshake abroad';

  @override
  String get handshakeViaDesc =>
      'The HTTP/⁠3 handshake goes through a helper in another country, then the connection moves to your own line at full speed. The exit stays in the helper\'s country';

  @override
  String get handshakeViaOffDesc => 'The handshake goes from your own line';

  @override
  String get handshakeViaCountry => 'Psiphon in a country';

  @override
  String get handshakeViaCountryDesc =>
      'Psiphon starts in the country you pick and makes only the handshake. From Iran, DE reaches the same Cloudflare edge';

  @override
  String get handshakeViaProxy => 'A proxy of your own';

  @override
  String get handshakeViaProxyDesc =>
      'A socks5:// or http:// proxy abroad makes the handshake';

  @override
  String get handshakeViaIdle =>
      'Works only with MASQUE over HTTP/⁠3 and IPv4, without Psiphon or Tor before WARP; it stays off until then';

  @override
  String get handshakeViaUpstream =>
      'A proxy helper does not go with dialling out through a proxy; pick a country instead';

  @override
  String get proxyUrlRefusal =>
      'Write a proxy address such as socks5://127.0.0.1:1080 or http://host:8080';

  @override
  String get nat64 => 'Gool exit (NAT64)';

  @override
  String get nat64Desc =>
      'Gool dials its WireGuard hop through a public NAT64, so Cloudflare puts the exit in that NAT64\'s country';

  @override
  String get nat64AutoDesc =>
      'The Netherlands, Britain, Finland or the United States, whichever answers';

  @override
  String get nat64OffDesc =>
      'Dial directly; the exit stays in your own country';

  @override
  String get nat64Country => 'One country';

  @override
  String get nat64CountryDesc => 'Only the NAT64s of the country you pick';

  @override
  String get customList => 'Your own list';

  @override
  String get nat64CustomDesc =>
      'Country codes or /96 prefixes of your own, separated by commas';

  @override
  String get nat64Refusal =>
      'Write NL, GB, FI, US or /96 prefixes, separated by commas';

  @override
  String get scanMode => 'Scan mode';

  @override
  String get scanTurbo => 'Turbo';

  @override
  String get scanTurboDesc => 'Fast, takes the first working gateway';

  @override
  String get scanBalanced => 'Balanced';

  @override
  String get scanBalancedDesc => 'Reasonable speed and reliability';

  @override
  String get scanThorough => 'Thorough';

  @override
  String get scanThoroughDesc => 'Deeper search, picks the lowest latency';

  @override
  String get scanIronclad => 'Ironclad';

  @override
  String get scanIroncladDesc =>
      'Opens a real tunnel and runs a real HTTP check per candidate';

  @override
  String get obfuscation => 'Obfuscation';

  @override
  String get obfuscationOff => 'Off';

  @override
  String get obfuscationLight => 'Light';

  @override
  String get obfuscationBalanced => 'Balanced';

  @override
  String get obfuscationAggressive => 'Aggressive';

  @override
  String get endpoint => 'Server';

  @override
  String get endpointDesc =>
      'Type a server if you want a specific one, or leave it empty and it will find one';

  @override
  String get endpointAuto => 'Automatic';

  @override
  String get ipVersion => 'IP version';

  @override
  String get ipV4 => 'IPv4';

  @override
  String get ipV6 => 'IPv6';

  @override
  String get ipDual => 'IPv4 + IPv6';

  @override
  String get socksPort => 'SOCKS5 port';

  @override
  String get socksPortDesc => 'Local port the core listens on';

  @override
  String proxyPortsDesc(String http) {
    return 'SOCKS5 listens on this port, and the HTTP proxy on $http';
  }

  @override
  String get allowLan => 'Allow LAN access';

  @override
  String get allowLanDesc => 'Let other devices on your network use this proxy';

  @override
  String get proxyOnly => 'Proxy only mode';

  @override
  String get proxyOnlyDesc => 'Expose SOCKS5 without capturing device traffic';

  @override
  String get splitTunnel => 'Split tunneling';

  @override
  String get splitTunnelDesc => 'Choose which apps bypass the tunnel';

  @override
  String get splitTunnelDisabled => 'Disabled';

  @override
  String get splitTunnelDisabledDesc =>
      'All app traffic goes through the tunnel';

  @override
  String get splitTunnelBlacklist => 'Bypass selected';

  @override
  String get splitTunnelBlacklistDesc => 'Selected apps skip the tunnel';

  @override
  String get splitTunnelWhitelist => 'Only selected';

  @override
  String get splitTunnelWhitelistDesc =>
      'Only the apps you pick go through the tunnel, everything else goes out directly';

  @override
  String splitAllowCount(String count) {
    return '$count apps go through the tunnel';
  }

  @override
  String get splitAllowEmpty =>
      'Pick at least one app, or nothing will go through the tunnel';

  @override
  String get splitTunnelPick => 'Which apps';

  @override
  String get showSystemApps => 'Show system apps';

  @override
  String get searchApps => 'Search apps';

  @override
  String get fragment => 'Send in pieces';

  @override
  String get fragmentDesc =>
      'Sends the TLS hello in pieces so filtering cannot read the server name: on the WARP API calls whatever the protocol, and on MASQUE over HTTP/⁠2';

  @override
  String get logLevel => 'Log level';

  @override
  String get logLevelError => 'Error';

  @override
  String get logLevelWarn => 'Warning';

  @override
  String get logLevelInfo => 'Info';

  @override
  String get logLevelDebug => 'Debug';

  @override
  String get logLevelTrace => 'Trace';

  @override
  String get perfProfile => 'Performance profile';

  @override
  String get perfProfileDesc => 'How much CPU and memory the core may use';

  @override
  String get perfAuto => 'Automatic';

  @override
  String get perfLow => 'Low';

  @override
  String get perfMedium => 'Medium';

  @override
  String get perfHigh => 'High';

  @override
  String get obfuscationOffDesc => 'No reshaping, the fastest handshake';

  @override
  String get obfuscationLightDesc =>
      'A light touch, for networks that barely look';

  @override
  String get obfuscationBalancedDesc =>
      'The usual choice, works on most networks';

  @override
  String get obfuscationAggressiveDesc =>
      'Heaviest reshaping, for networks that fingerprint hard';

  @override
  String get obfuscationAuto => 'Automatic';

  @override
  String get obfuscationAutoDesc =>
      'The core picks: firewall for MASQUE, balanced for WireGuard';

  @override
  String get ipV4Desc => 'Reach gateways over IPv4 only';

  @override
  String get ipV6Desc => 'Reach gateways over IPv6 only';

  @override
  String get ipDualDesc => 'Try both, keep whichever answers';

  @override
  String get logLevelErrorDesc => 'Only what went wrong';

  @override
  String get logLevelWarnDesc => 'Errors and warnings';

  @override
  String get logLevelInfoDesc => 'The usual choice, one line per step';

  @override
  String get logLevelDebugDesc =>
      'Everything the core does, for chasing a problem';

  @override
  String get logLevelTraceDesc => 'Every packet decision, very noisy';

  @override
  String get perfAutoDesc => 'Match the device the app is running on';

  @override
  String get perfLowDesc => 'Smallest buffers, easiest on an old phone';

  @override
  String get perfMediumDesc => 'A middle ground for everyday hardware';

  @override
  String get perfHighDesc => 'Largest buffers, fastest on a strong device';

  @override
  String get quickReconnect => 'Quick reconnect';

  @override
  String get quickReconnectDesc =>
      'Retry the last working gateway before a full rescan';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get resetSettingsDesc => 'Return everything to defaults';

  @override
  String get resetConfirmTitle => 'Reset settings?';

  @override
  String get resetConfirmBody =>
      'All preferences go back to their default values. Your saved identity is kept.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get valueOff => 'Off';

  @override
  String get valueDefault => 'Default';

  @override
  String get copyLogs => 'Copy logs';

  @override
  String get clearLogs => 'Clear logs';

  @override
  String get logsEmpty =>
      'No logs yet. Connect once and they will show up here.';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get aboutBody =>
      'Oblivion is a free and open source app for reaching the internet without censorship. It costs nothing, and selling it or using it commercially is not allowed.';

  @override
  String get aboutCore => 'Aether engine';

  @override
  String get aboutPsiphonCore => 'Psiphon engine';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutSource => 'Source code';

  @override
  String get aboutLicense => 'License';

  @override
  String get vpnPermissionNeeded =>
      'VPN permission is required to route your traffic';

  @override
  String get vpnPermissionDenied =>
      'Permission denied, the tunnel cannot start';

  @override
  String get connectionFailedRetry =>
      'Could not establish a tunnel. Try another protocol or scan mode.';

  @override
  String get exitConfirm => 'Press back again to exit';

  @override
  String get notificationTitle => 'Oblivion';

  @override
  String get mapAttribution => 'Map data by OpenStreetMap contributors';

  @override
  String get sectionTls => 'TLS and camouflage';

  @override
  String get sectionReliability => 'Reliability';

  @override
  String get wiwSection => 'Classic Gool hops';

  @override
  String get wiwSectionDesc =>
      'Hand the two hops over instead of waiting for a sweep.';

  @override
  String get wiwOuter => 'Outer hop';

  @override
  String get wiwOuterDesc =>
      'The edge your network sees. Leave blank to let the scan pick it.';

  @override
  String get wiwInner => 'Inner hop';

  @override
  String get wiwInnerDesc =>
      'The edge reached through the outer one. Leave blank to let the scan pick it.';

  @override
  String get wiwHint =>
      'Write an address and a port together, such as 162.159.192.1:2408. The port is required, and the two hops must be different addresses.';

  @override
  String get wiwScanned => 'Scanned';

  @override
  String get wiwManual => 'Manual';

  @override
  String get wiwInvalidEndpoint =>
      'That is not an address and port. Write them together, such as 162.159.192.1:2408.';

  @override
  String get wiwSameEdge =>
      'Both hops point at the same edge. WARP-in-WARP needs two different addresses.';

  @override
  String get endpointIgnoredOnGool =>
      'Not used by Classic Gool; name the two hops instead.';

  @override
  String get goolPeer => 'Gool WireGuard server';

  @override
  String get goolPeerDesc =>
      'The WireGuard endpoint Gool dials inside the tunnel. Leave empty to use the one its registration names, on port 2408';

  @override
  String get mimInner => 'MIM inner hop';

  @override
  String get mimInnerDesc =>
      'The edge the inner MASQUE tunnel goes to, through the outer one. Leave empty and the core picks it';

  @override
  String get ech => 'Hide the server name (ECH)';

  @override
  String get echDesc =>
      'Encrypts the server name of the MASQUE handshake and of the WARP API calls. If no ECH key can be found, nothing connects rather than show the name';

  @override
  String get echKeyMissing =>
      'ECH is on, but no usable ECH key was found. The connection was stopped so the server name would not go out in the clear';

  @override
  String get fragmentSize => 'Fragment size';

  @override
  String get fragmentDelay => 'Fragment delay';

  @override
  String get rangeHint => 'A single number or a range such as 8-16';

  @override
  String get tlsGroups => 'TLS key groups';

  @override
  String get tlsGroupsDesc =>
      'Groups offered for the key exchange, separated by colons';

  @override
  String get tlsGroupsRefusal =>
      'Write group names separated by \':\', such as P-256:X25519';

  @override
  String get tlsFingerprint => 'TLS fingerprint';

  @override
  String get tlsFingerprintDesc =>
      'Which browser or library the TLS hello copies: its suites, groups, signatures and extensions';

  @override
  String get fingerprintChrome => 'Chrome';

  @override
  String get fingerprintFirefox => 'Firefox';

  @override
  String get fingerprintSemiPython => 'Python (close)';

  @override
  String get fingerprintGo => 'Go';

  @override
  String get fingerprintCustom => 'Custom';

  @override
  String get fingerprintCustomDesc =>
      'Your own values, set in ClientHello details';

  @override
  String get masqueSni => 'MASQUE server name (SNI)';

  @override
  String get masqueSniDesc =>
      'The name the MASQUE handshake shows your network, over HTTP/⁠3 and HTTP/⁠2 alike. A name you pick is sent as it is on every connection';

  @override
  String get masqueSniAuto => 'Automatic';

  @override
  String get masqueSniAutoDesc =>
      'The default. Sends www.cloudflare.com first and, if the network blocks it, moves on to Cloudflare\'s other names and keeps the one that answers';

  @override
  String get masqueSniDefaultDesc =>
      'Always this name. Looks like a visit to Cloudflare\'s own site';

  @override
  String get masqueSniWarpDesc =>
      'What the official WARP app sends. Some networks block it';

  @override
  String get masqueSniCustom => 'Names of your own';

  @override
  String get masqueSniCustomDesc =>
      'One name, or several separated by commas for the core to pick from. Sent exactly as written';

  @override
  String get serverNameRefusal =>
      'Enter a domain name such as www.cloudflare.com, not an IP address';

  @override
  String get echDns => 'ECH key resolver';

  @override
  String get echDnsDesc =>
      'Where the ECH key is looked up: udp://ip, tcp://ip or a DNS-over-HTTPS https:// address, which may end in @address= and @sni=. Leave empty for udp://1.1.1.1';

  @override
  String get echDnsRefusal => 'Write udp://ip, tcp://ip or an https:// address';

  @override
  String get echDomain => 'ECH key domain';

  @override
  String get echDomainDesc =>
      'The domain whose ECH key is used. Leave empty for cloudflare-ech.com';

  @override
  String get domainRefusal => 'Enter a domain name';

  @override
  String get tlsCiphers => 'TLS 1.2 ciphers';

  @override
  String get tlsCiphersDesc =>
      'Cipher suites offered after the TLS 1.3 ones, names separated by colons. Leave empty for Chrome\'s list. HTTP/⁠3 offers TLS 1.3 alone';

  @override
  String get tlsCiphersRefusal => 'Write cipher names separated by colons';

  @override
  String get grease => 'Send GREASE';

  @override
  String get greaseDesc =>
      'Adds the random GREASE values Chrome sends, so the handshake looks like a browser. Turn it off only if a network drops it';

  @override
  String get tlsVerify => 'Check certificates';

  @override
  String get tlsVerifyDesc =>
      'Holds the MASQUE gateway to the certificates the core carries, and checks the WARP API and the ECH key lookup against the device\'s roots. Always on with an organization account';

  @override
  String get tlsInsecure => 'Skip root checks';

  @override
  String get tlsInsecureDesc =>
      'The organization sign-in, the Tor bridge lists, the WARP API and the ECH key lookup are not checked against the device\'s roots. Only for a network that swaps certificates; the MASQUE gateway is not affected';

  @override
  String get tlsDetails => 'ClientHello details';

  @override
  String get tlsDetailsDesc =>
      'Every value of the fingerprint, used in each TLS handshake the core makes';

  @override
  String get sectionTlsSuites => 'Suites and groups';

  @override
  String get sectionTlsExtensions => 'Extensions';

  @override
  String get tls13Ciphers => 'TLS 1.3 cipher suites';

  @override
  String get tls13CiphersDesc =>
      'In order, separated by \':\', from TLS_AES_128_GCM_SHA256, TLS_AES_256_GCM_SHA384 and TLS_CHACHA20_POLY1305_SHA256. Left empty, Chrome\'s order';

  @override
  String get tls13CiphersRefusal =>
      'Use only these three names, each once, separated by \':\'';

  @override
  String get tlsKeyShares => 'Key shares';

  @override
  String get tlsKeySharesDesc =>
      'The groups that get a key share, each one of the TLS groups and in their order. Left empty, Chrome\'s choice';

  @override
  String get tlsKeySharesRefusal =>
      'Pick from the TLS groups, in their order, each once';

  @override
  String get tlsSigalgs => 'Signature algorithms';

  @override
  String get tlsSigalgsDesc =>
      'In order, BoringSSL\'s names separated by \':\', such as ecdsa_secp256r1_sha256. Left empty, Chrome\'s eight';

  @override
  String get tlsSigalgsRefusal => 'Write names separated by \':\', each once';

  @override
  String get tlsCertCompression => 'Certificate compression';

  @override
  String get tlsCertCompressionNoneDesc => 'None offered';

  @override
  String get tlsCertCompressionChromeDesc => 'As Chrome offers it';

  @override
  String get tlsCertCompressionFirefoxDesc => 'As Firefox offers it';

  @override
  String get tlsCertCompressionRefusal =>
      'Pick from zlib, brotli and zstd, each once, separated by \':\'';

  @override
  String get tlsAlps => 'Application settings (ALPS)';

  @override
  String get tlsAlpsOffDesc => 'Not offered';

  @override
  String get tlsAlpsNew => 'New codepoint';

  @override
  String get tlsAlpsNewDesc => 'As Chrome sends it now';

  @override
  String get tlsAlpsOld => 'Old codepoint';

  @override
  String get tlsAlpsOldDesc => 'As Chrome 120 sent it';

  @override
  String get tlsServerPadding => 'Server padding';

  @override
  String get tlsServerPaddingDesc =>
      'Bytes of padding asked of the server, from 0 to 65535; Chrome asks for 6000. Left empty, none';

  @override
  String get tlsTrustAnchors => 'Trust anchor IDs';

  @override
  String get tlsTrustAnchorsDesc =>
      'Dotted IDs separated by \':\', such as 11129.9.1, as Chrome asks for its own. They change no certificate check';

  @override
  String get tlsTrustAnchorsRefusal =>
      'Write dotted numbers separated by \':\', such as 11129.9.1';

  @override
  String get greaseSigalgs => 'GREASE in signature algorithms';

  @override
  String get greaseSigalgsDesc =>
      'A GREASE value first among them, as Chrome puts it';

  @override
  String get echGrease => 'Decoy ECH';

  @override
  String get echGreaseDesc =>
      'Sends an ECH extension that hides nothing when there is no ECH key, as Chrome and Firefox do';

  @override
  String get ocspStapling => 'Ask for OCSP';

  @override
  String get ocspStaplingDesc => 'The status_request extension Chrome sends';

  @override
  String get signedTimestamps => 'Ask for certificate timestamps';

  @override
  String get signedTimestampsDesc =>
      'The signed_certificate_timestamp extension Chrome sends';

  @override
  String get sessionTicket => 'Session ticket';

  @override
  String get sessionTicketDesc => 'The session_ticket extension Chrome sends';

  @override
  String get shuffleExtensions => 'Shuffle extensions';

  @override
  String get shuffleExtensionsDesc =>
      'A new order on every handshake, as Chrome; off keeps one order, as Firefox, Python and Go';

  @override
  String get apiAddress => 'WARP API address';

  @override
  String get apiAddressDesc =>
      'Where registration and key calls go: an IP address or a domain, with a port when it is not 443. The name api.cloudflareclient.com stays in the handshake. Leave empty to reach it directly';

  @override
  String get apiAddressRefusal =>
      'Enter an IP address or a domain, with an optional port such as 188.114.97.6:443';

  @override
  String get apiHost => 'WARP API name';

  @override
  String get apiHostDesc =>
      'The host name of the calls that register and renew keys, also sent in their handshake. Left empty, api.devices.cloudflare.com, then api.cloudflareclient.com when it gets no answer';

  @override
  String get upstream => 'Dial out through a proxy';

  @override
  String get upstreamDesc =>
      'A proxy already running on this device or your network that the core goes out through, such as socks5://127.0.0.1:1080. Psiphon and Tor use it too when no tunnel carries them';

  @override
  String get dataCheck => 'Check data really flows';

  @override
  String get dataCheckDesc =>
      'Do not say connected until real data has gone through';

  @override
  String get validateSeconds => 'Check timeout';

  @override
  String get validateSecondsDesc =>
      'How many seconds to wait before deciding the tunnel works';

  @override
  String get reconnectSeconds => 'Reconnect delay';

  @override
  String get reconnectSecondsDesc =>
      'How long to wait after a drop before trying again';

  @override
  String get wgKeepalive => 'Keep-alive interval';

  @override
  String get wgKeepaliveDesc =>
      'Send a small packet every few seconds so the connection stays open';

  @override
  String get wgProfileRetry => 'Retry other profiles';

  @override
  String get wgProfileRetryDesc =>
      'Try other obfuscation profiles while scanning';

  @override
  String get tabHome => 'Shield';

  @override
  String get slideToConnect => 'Slide to connect';

  @override
  String get releaseToConnect => 'Release to connect';

  @override
  String get aboutApp => 'App repository';

  @override
  String get aboutCoreRepo => 'Core repository';

  @override
  String get aboutCredits => 'Built on';

  @override
  String get aboutFooter =>
      'Oblivion is the app by bepass-org. The tunnel engine is Aether by Cluvex Studio.';

  @override
  String get connectAction => 'Connect';

  @override
  String get disconnectAction => 'Disconnect';

  @override
  String get retryAction => 'Try again';

  @override
  String get tunnelModeSection => 'Tunnel device';

  @override
  String get tunnelInterface => 'Interface name';

  @override
  String get tunnelInterfaceDesc => 'Name of the virtual network card';

  @override
  String get tunnelMtu => 'MTU';

  @override
  String get tunnelMtuDesc =>
      'Largest packet the tunnel carries whole. Between 1280 and 9000';

  @override
  String tunnelMtuMeasured(String path) {
    return 'Measured path $path bytes';
  }

  @override
  String get mtuOptimize => 'Find the best MTU';

  @override
  String get mtuOptimizeDesc =>
      'Measures your real connection and keeps the largest packet that survives it';

  @override
  String get mtuOptimizeTitle => 'MTU optimizer';

  @override
  String get mtuOptimizeMeasuring => 'Measuring your connection';

  @override
  String get mtuOptimizeHint =>
      'A handful of tiny probes go out to public servers. This takes a few seconds.';

  @override
  String get mtuOptimizeLink => 'Local link';

  @override
  String get mtuOptimizePath => 'Internet path';

  @override
  String get mtuOptimizeOverhead => 'Tunnel overhead';

  @override
  String get mtuOptimizeTransport => 'Transport';

  @override
  String get mtuOptimizeResult => 'Best MTU';

  @override
  String get mtuOptimizeCore => 'Core packet size';

  @override
  String get mtuOptimizeApply => 'Apply';

  @override
  String get mtuOptimizeRetry => 'Measure again';

  @override
  String get mtuOptimizeUnchanged =>
      'Your MTU is already the best value for this network';

  @override
  String get mtuOptimizeNarrow =>
      'This network only carries small packets, so the tunnel is set to match it';

  @override
  String get mtuOptimizeTight =>
      'The path is too narrow even for the MASQUE handshake. Try HTTP/⁠2 or WireGuard if the tunnel will not come up.';

  @override
  String get mtuOptimizeBusy =>
      'Disconnect first, so the measurement sees your real network instead of the tunnel';

  @override
  String get mtuOptimizeFailed => 'The measurement did not finish';

  @override
  String get mtuOptimizeFailedUnreachable =>
      'No probe came back. The network may be blocking UDP, or you are offline.';

  @override
  String get mtuOptimizeFailedDf =>
      'This device would not send unfragmented probes, so the path cannot be measured here.';

  @override
  String get mtuOptimizeFailedSocket =>
      'The app could not open a socket for the measurement';

  @override
  String get mtuOptimizePartial =>
      'The measurement ran out of time, so the value below is a safe lower bound';

  @override
  String mtuRangeRefusal(String min, String max) {
    return 'Enter a number between $min and $max';
  }

  @override
  String portRangeRefusal(String min, String max) {
    return 'Enter a port between $min and $max';
  }

  @override
  String secondsRangeRefusal(String min, String max) {
    return 'Enter a number of seconds between $min and $max';
  }

  @override
  String numberRangeRefusal(String min, String max) {
    return 'Enter a number from $min to $max';
  }

  @override
  String get dnsRefusal => 'Enter one or two IP addresses';

  @override
  String get settingsNeedReconnect => 'Reconnect for this to take effect';

  @override
  String get reconnectNeeded => 'Settings changed. Reconnect to use them.';

  @override
  String get reconnectAction => 'Reconnect';

  @override
  String get devNote => 'Read the developer note';

  @override
  String get devNoteDesc => 'How to pick a protocol on a restricted network';

  @override
  String get devNoteTitle => 'Note from the developer';

  @override
  String get devNoteIntro =>
      'On heavily filtered networks, and in Iran above all, MASQUE over HTTP/⁠3 rarely stays up. HTTP/⁠3 rides on QUIC, and QUIC is UDP, which is the first thing those networks throttle or drop. If your line is restricted, do not start there.';

  @override
  String get devNoteHttp2Title => 'Start with HTTP/⁠2';

  @override
  String get devNoteHttp2Body =>
      'In WARP settings, set Connection type to HTTP/⁠2 over TCP. It looks like ordinary web traffic, and on a restricted line it is by far the steadiest choice.';

  @override
  String get devNoteWireGuardTitle => 'Or use WireGuard';

  @override
  String get devNoteWireGuardBody =>
      'Set Protocol to WireGuard. Mind the scanner: on Balanced the search takes a while, so give it time before you decide it failed. If you want a result quickly, set Scan mode to Turbo.';

  @override
  String get devNoteGoolTitle => 'Gool gives a foreign address';

  @override
  String get devNoteGoolBody =>
      'Gool now carries WireGuard inside MASQUE. The WireGuard hop is dialled from inside WARP through a public NAT64, so it comes out in that NAT64\'s country instead of Iran. It follows the connection type you pick, so on a restricted line use it over HTTP/⁠2. The older WARP inside WARP is still in the list as Classic Gool.';

  @override
  String get devNoteDismiss => 'Got it';

  @override
  String get tunnelDeviceState => 'Device state';

  @override
  String get tunnelDeviceEmbedded => 'Embedded';

  @override
  String get tunnelDeviceMissing => 'Not embedded';

  @override
  String get tunnelNeedsPrivileges => 'Needs elevated privileges';

  @override
  String get tunnelReady => 'Ready';

  @override
  String get tunnelModeActive => 'Full device tunnel';

  @override
  String get tunnelModeProxy => 'Proxy only';

  @override
  String get logsAll => 'All';

  @override
  String get logsSourceAether => 'Aether';

  @override
  String get logsSourceHev => 'Tunnel';

  @override
  String get logsFilterEmpty => 'Nothing found';

  @override
  String get logsCopied => 'Copied to clipboard';

  @override
  String get introSlogan => 'Free Internet for All, or No One';

  @override
  String get trayShow => 'Show Oblivion';

  @override
  String get trayHide => 'Hide to tray';

  @override
  String get trayQuit => 'Quit';

  @override
  String get trayStageIdle => 'Disconnected';

  @override
  String get trayStageBusy => 'Connecting';

  @override
  String get trayStageActive => 'Connected';

  @override
  String get transportUdp => 'UDP';

  @override
  String get transportWiw => 'WARP in WARP';

  @override
  String get dnsOverride => 'Tunnel the resolver';

  @override
  String get dnsOverrideDesc =>
      'Sends DNS through the tunnel instead of your ISP resolver';

  @override
  String get dnsServers => 'Resolver addresses';

  @override
  String get dnsServersDesc => 'Used while the tunnel is up';

  @override
  String get switchOff => 'Off';

  @override
  String get switchOn => 'Secure';

  @override
  String get chipFullTunnel => 'Full tunnel';

  @override
  String get chipProxyOnly => 'Proxy only';

  @override
  String get chipNotProtected => 'Not protected';

  @override
  String get trafficUnprotected => 'your traffic is not protected';

  @override
  String sinceLabel(String time) {
    return 'since $time';
  }

  @override
  String get exitNode => 'Exit node';

  @override
  String get gatewayLabel => 'Gateway';

  @override
  String get gatewayAutoHint => 'Aether picks the fastest clean edge';

  @override
  String get metricDownload => 'Download';

  @override
  String get metricUpload => 'Upload';

  @override
  String get metricSocks => 'SOCKS5';

  @override
  String get unitPort => 'port';

  @override
  String get mapYou => 'You';

  @override
  String get mapExit => 'Exit';

  @override
  String settingsSubtitle(String version) {
    return 'Aether core · $version';
  }

  @override
  String get fullTunnelDesc => 'Route every app, not just the SOCKS5 port';

  @override
  String get sectionDeviceTunnel => 'Device tunnel';

  @override
  String get sectionDevice => 'Device';

  @override
  String get logsLive => 'live from the core';

  @override
  String get aboutInMemory => 'In memory of';

  @override
  String get aboutHev => 'hev-socks5-tunnel';

  @override
  String get aboutHevDesc => 'the tun device that carries your packets';

  @override
  String aboutAppSummary(String app, String core) {
    return 'app $app · core aether $core';
  }

  @override
  String get introHeadline => 'Private by default';

  @override
  String get introBody =>
      'Oblivion routes your traffic through the Aether core, so the network you are on cannot read or shape it.';

  @override
  String get introFeatureTunnelTitle => 'MASQUE over QUIC';

  @override
  String get introFeatureTunnelBody =>
      'A tunnel that looks like ordinary HTTPS traffic.';

  @override
  String get introFeatureAccountTitle => 'Nothing to sign up for';

  @override
  String get introFeatureAccountBody =>
      'A dedicated identity is provisioned on first launch.';

  @override
  String get introFeatureControlTitle => 'Choose what goes through';

  @override
  String get introFeatureControlBody =>
      'Split tunnel, custom resolver, per protocol control.';

  @override
  String get introGetStarted => 'Get started';

  @override
  String get introFooter => 'Free and open source · GPL-3.0';

  @override
  String get splitHeaderSubtitle =>
      'Apps listed here bypass the tunnel entirely';

  @override
  String splitBypassCount(String count) {
    return '$count apps bypass the tunnel';
  }

  @override
  String get apply => 'Apply';

  @override
  String get geoUnavailable => 'location could not be detected';

  @override
  String get routingMode => 'Routing mode';

  @override
  String get routingSocks => 'Proxy only';

  @override
  String get routingSocksDesc =>
      'Only apps you point at the local SOCKS5 or HTTP proxy go through the tunnel';

  @override
  String get routingSystem => 'System proxy';

  @override
  String get routingSystemDesc =>
      'Sets the desktop proxy for every app, no admin rights needed';

  @override
  String get routingTunnelDesc =>
      'Routes every packet of the device, needs administrator rights';

  @override
  String get chipSystemProxy => 'System proxy';

  @override
  String get chipSocksOnly => 'Proxy only';

  @override
  String get scannerOff => 'Scanner off, your gateway is used directly';

  @override
  String get endpointManualHint => 'Set a gateway to skip scanning entirely';

  @override
  String get notificationChannelName => 'Tunnel status';

  @override
  String get notificationChannelDesc =>
      'Shows whether the tunnel is up and lets you disconnect';

  @override
  String get notificationPermissionTitle => 'Allow notifications';

  @override
  String get notificationPermissionBody =>
      'Oblivion needs a notification to keep the tunnel alive in the background';

  @override
  String get corePsiphon => 'Psiphon';

  @override
  String get corePsiphonDesc => 'Psiphon network with CDN fronting';

  @override
  String get coreChainDesc =>
      'You, WARP, Psiphon, the internet. The exit is Psiphon, and a network that blocks Psiphon never sees it';

  @override
  String get corePsiphonReverseDesc =>
      'You, Psiphon, WARP, the internet. The exit is WARP, reached from a Psiphon exit, and your network never sees WARP';

  @override
  String get coreTor => 'Tor';

  @override
  String get coreTorDesc => 'Plain Tor, with no tunnel underneath';

  @override
  String get coreTorChainDesc =>
      'You, WARP, Tor, the internet. The exit is Tor, and a network that blocks Tor never sees it';

  @override
  String get coreTorReverseDesc =>
      'You, Tor, WARP, the internet. The exit is WARP, reached from a Tor exit, and your network never sees WARP';

  @override
  String get chainNeedsTcp =>
      'Chained through Aether, so Psiphon keeps to its TCP protocols.';

  @override
  String get psiphonSettings => 'Psiphon';

  @override
  String get psiphonCountry => 'Country';

  @override
  String get psiphonCountryAuto => 'Automatic';

  @override
  String get psiphonCountryDesc => 'Where traffic leaves the Psiphon network';

  @override
  String get psiphonMode => 'Mode';

  @override
  String get psiphonModeCdn => 'CDN fronting';

  @override
  String get psiphonModeCdnDesc => 'Reach servers through CDN edges';

  @override
  String get psiphonModeAuto => 'Automatic';

  @override
  String get psiphonModeAutoDesc =>
      'Let Psiphon pick any protocol it can reach';

  @override
  String get psiphonModeDirect => 'Direct';

  @override
  String get psiphonModeDirectDesc => 'Connect straight to Psiphon servers';

  @override
  String get psiphonCdnFronting => 'CDN fronting';

  @override
  String get psiphonCdnIps => 'Edge addresses';

  @override
  String get psiphonCdnIpsDesc =>
      'Extra IPv4 addresses or CIDR ranges to scan, one per line';

  @override
  String get psiphonCdnSni => 'SNI names';

  @override
  String get psiphonCdnSniDesc =>
      'Names to present to your edge addresses, one per line. Used only with edge addresses';

  @override
  String get psiphonCdnSets => 'Built-in edge lists';

  @override
  String get psiphonCdnSetsDesc =>
      'Which of Psiphon\'s own CDN lists the fronting scan tries, after your own edge addresses. With none picked it tries every list, or only your addresses when you gave some';

  @override
  String get psiphonCdnSetsAll => 'All';

  @override
  String get psiphonCdnSetsNone => 'Your addresses only';

  @override
  String get psiphonBundledList => 'Start from the bundled server list';

  @override
  String get psiphonBundledListDesc =>
      'Psiphon starts with the servers shipped with the app, so the first connection does not wait for a server list download';

  @override
  String get psiphonClearData => 'Clear Psiphon data';

  @override
  String get psiphonClearDataDesc =>
      'Forget the servers and exit countries Psiphon has learned. It starts again from the bundled list or a fresh download';

  @override
  String get psiphonClearDataBusy =>
      'Disconnect first; the running connection uses this data';

  @override
  String get psiphonClearDataConfirm =>
      'Psiphon will forget the servers and exit countries it has learned. Continue?';

  @override
  String get psiphonDataCleared => 'Psiphon data cleared';

  @override
  String get psiphonDataNotCleared => 'Psiphon data could not be cleared';

  @override
  String get psiphonUnprovisioned =>
      'This build carries no Psiphon credentials, so the Psiphon core cannot connect';

  @override
  String get psiphonNotAvailable =>
      'Psiphon settings apply only when the Psiphon core is selected';

  @override
  String get fastFirstConnect => 'Fast first connect';

  @override
  String get fastFirstConnectDesc =>
      'Try a plain connection first, then fall back to obfuscation';

  @override
  String get protocolMim => 'MASQUE-in-MASQUE';

  @override
  String get protocolMimDesc =>
      'Two MASQUE hops, for an exit address in a different range';

  @override
  String get sectionWarp => 'WARP';

  @override
  String get masqueServer => 'MASQUE server';

  @override
  String protocolRunsAsMasque(String engine) {
    return 'With $engine → WARP, WARP is reached over HTTP/⁠2, so this protocol connects as MASQUE';
  }

  @override
  String get placeOff => 'Off';

  @override
  String get placePsiphonOffDesc => 'WARP alone, without Psiphon';

  @override
  String get placeTorOffDesc => 'WARP alone, without Tor';

  @override
  String get placePsiphonChain => 'WARP → Psiphon';

  @override
  String get placePsiphonReverse => 'Psiphon → WARP';

  @override
  String get placePsiphonOnly => 'Psiphon only';

  @override
  String get placeTorChain => 'WARP → Tor';

  @override
  String get placeTorReverse => 'Tor → WARP';

  @override
  String get placeTorOnly => 'Tor only';

  @override
  String placeTurnsOff(String engine) {
    return '$engine turns off: the two work together only with one inside WARP and the other around it';
  }

  @override
  String get psiphonDetails => 'Psiphon settings';

  @override
  String get scanVerified => 'Verified';

  @override
  String get scanVerifiedDesc =>
      'Only edges measured to answer, never a guessed neighbour';

  @override
  String get obfuscationFirewall => 'Firewall';

  @override
  String get obfuscationFirewallDesc =>
      'The MASQUE default, tuned for a filtering firewall';

  @override
  String get obfuscationGfw => 'GFW';

  @override
  String get obfuscationGfwDesc =>
      'The loudest profile, for when nothing else gets through';

  @override
  String get torRelaysTitle => 'Bridge source';

  @override
  String get torRelaysDesc =>
      'Where bridges come from when the network blocks Tor';

  @override
  String get torRelaysAuto => 'BridgeDB and relays';

  @override
  String get torRelaysOnly => 'Relays only';

  @override
  String get torRelaysOff => 'BridgeDB only';

  @override
  String get torRelayPorts => 'Relay ports';

  @override
  String get torRelayPortsWeb => 'Web ports';

  @override
  String get torRelayPortsWebDesc =>
      'Only relays on 80 and 443, the ports strict firewalls tend to leave open';

  @override
  String get torRelayPortsAny => 'Any port';

  @override
  String get torRelayPortsAnyDesc => 'Every relay, whatever port it is on';

  @override
  String get torBridges => 'Bridges';

  @override
  String get torBridgesDesc =>
      'When Tor turns to bridges, which hide it from a network that blocks it';

  @override
  String get torBridgesAuto => 'When Tor is blocked';

  @override
  String get torBridgesFirst => 'From the start';

  @override
  String get torBridgesNever => 'Never';

  @override
  String get torBridgesOwn => 'My own bridge lines';

  @override
  String get torBridgeLines => 'Bridge lines';

  @override
  String get torBridgeLinesDesc =>
      'One per line, as in torrc: obfs4 1.2.3.4:443 FINGERPRINT cert=… iat-mode=0';

  @override
  String get torBridgeLinesRefusal => 'Write at least one bridge line';

  @override
  String get exitLocTitle => 'Exit country';

  @override
  String get exitLocDesc =>
      'Refuse a tunnel that comes out in a country you do not want, and reconnect. Leave empty to accept any';

  @override
  String get exitLocHint => '!IR,AZ,RU';

  @override
  String get exitLocRefusal =>
      'Write two-letter country codes separated by commas, with a ! in front to refuse them, such as !IR,RU or DE,NL';

  @override
  String get findGateway => 'Find a gateway';

  @override
  String get findGatewayDesc =>
      'Scan once now and keep the best gateway, so later connections skip the scan';

  @override
  String get findGatewayRunning =>
      'Looking for a gateway that answers on this network. This can take a few minutes';

  @override
  String gatewayFound(String gateway) {
    return 'Found $gateway. It is now the gateway in your settings';
  }

  @override
  String gatewayNotFound(String reason) {
    return 'No gateway was found. $reason';
  }

  @override
  String get jobsNeedDisconnect =>
      'Disconnect first; the running connection uses the same keys';

  @override
  String get activeModeLabel => 'Mode';

  @override
  String get apiSni => 'WARP API server name';

  @override
  String get apiSniDesc =>
      'The name the ClientHello of the WARP API calls sends; with ECH, the name inside the encrypted hello. Empty means the API name. Cloudflare refuses a server name that differs from the API name';

  @override
  String get copied => 'Copied';

  @override
  String get copy => 'Copy';

  @override
  String get coreCommand => 'Aether command';

  @override
  String get coreCommandDesc =>
      'Built from your settings. Edit it to run a command of your own; your settings then stop changing it, except ports, routing and DNS, which still come from the app';

  @override
  String get coreCommandEdited =>
      'Your own command runs; changes to the settings do not reach it';

  @override
  String get coreCommandEmpty => 'Write the core\'s options after aether';

  @override
  String coreCommandHttpProxy(String address) {
    return 'Keep --http-proxy $address; the app finds the exit country through it';
  }

  @override
  String coreCommandListener(String address) {
    return 'Keep --bind $address; the app connects to the core there';
  }

  @override
  String get coreCommandQuotes => 'A quotation mark is left open';

  @override
  String get coreCommandRowDesc =>
      'See the exact command the app runs, or write your own';

  @override
  String get coreCommandStale =>
      'Your command no longer matches the app\'s ports, so the command built from the settings runs instead';

  @override
  String get coreCommandUseSettings => 'Use the settings';

  @override
  String get errorApp => 'App error';

  @override
  String get errorsClear => 'Clear errors';

  @override
  String get errorsClearConfirm => 'Remove every saved error?';

  @override
  String get errorsDesc =>
      'App errors and tunnel stops are kept here, even after the app closes';

  @override
  String get errorsEmpty => 'Nothing has gone wrong so far';

  @override
  String get errorsTab => 'Errors';

  @override
  String get errorTunnel => 'Tunnel stopped';

  @override
  String get fingerprintChrome120 => 'Chrome 120';

  @override
  String get fingerprintChrome120Desc =>
      'Chrome before post-quantum keys: a smaller hello that fits in one packet';

  @override
  String get fingerprintChromeDesc =>
      'Chrome as it ships today, with post-quantum key exchange';

  @override
  String get fingerprintFirefoxDesc => 'Firefox\'s hello, without GREASE';

  @override
  String get fingerprintGoDesc => 'The TLS of programs written in Go';

  @override
  String get fingerprintSemiPythonDesc =>
      'Close to Python\'s TLS, as scripts and tools send it';

  @override
  String get fragmentDelayDesc =>
      'Milliseconds between pieces: a number or a range, from 0 to 1000. Default: 2 to 10';

  @override
  String get fragmentDelayRefusal =>
      'Write a number or a range such as 2-10, from 0 to 1000';

  @override
  String get fragmentSizeDesc =>
      'Bytes in each piece: a number or a range, from 1 to 4096. Default: 8 to 16';

  @override
  String get fragmentSizeRefusal =>
      'Write a number or a range such as 16-32, from 1 to 4096';

  @override
  String gatewayServerNameMoved(String name) {
    return 'The gateways answered only to $name, so it now comes first among the MASQUE server names.';
  }

  @override
  String get keyGoolHop => 'WireGuard inside MASQUE';

  @override
  String keyIdentityLine(String kind, String device, String ipv4, String ipv6) {
    return '$kind: device $device, IPv4 $ipv4, IPv6 $ipv6';
  }

  @override
  String keyInnerHop(String kind) {
    return '$kind, inner hop';
  }

  @override
  String get logFilterErrors => 'Errors only';

  @override
  String get logFilterEverything => 'All levels';

  @override
  String get logFilterInfo => 'Info and above';

  @override
  String get logFilterLevel => 'Lines to show';

  @override
  String get logFilterWarnings => 'Warnings and errors';

  @override
  String get logHideAddresses => 'Hide addresses';

  @override
  String get logHideAddressesDesc =>
      'Masks IP addresses, emails and device details on screen and in what you copy or share';

  @override
  String get logJumpLatest => 'Latest line';

  @override
  String get logJumpTop => 'First line';

  @override
  String get logLimit => 'Lines kept';

  @override
  String logLimitAuto(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Automatic ($countString)';
  }

  @override
  String logLimitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString lines';
  }

  @override
  String get logLimitDesc =>
      'Older lines are dropped past this number. Automatic keeps fewer on devices with little memory';

  @override
  String get logLineCopied => 'Line copied';

  @override
  String get logNotSaved => 'The file could not be saved';

  @override
  String get logOptions => 'Log options';

  @override
  String get logSave => 'Save to file';

  @override
  String logSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String get logsClearConfirm =>
      'Remove every log line, including the ones kept on the device?';

  @override
  String get logShare => 'Share';

  @override
  String get logsNoMatch => 'No line matches the filters';

  @override
  String get logSourceAll => 'All';

  @override
  String get logSourceApp => 'App';

  @override
  String get logSourceCore => 'Core';

  @override
  String get logSourceTunnel => 'Tunnel';

  @override
  String get logTime => 'Time';

  @override
  String get logTimeFull => 'Full date and time';

  @override
  String get logTimeHidden => 'Hidden';

  @override
  String get logTimeShort => 'Clock time';

  @override
  String get masqueSniRefusal =>
      'Write domain names such as www.cloudflare.com, separated by commas';

  @override
  String get ownValue => 'Your own…';

  @override
  String psiphonHelperDesc(String country) {
    return 'Psiphon in $country only makes the handshake. These settings apply to it; the exit follows the handshake setting';
  }

  @override
  String get psiphonHelperTitle => 'Psiphon for the handshake';

  @override
  String get psiphonTactics => 'Tactics';

  @override
  String get psiphonTacticsAutoDesc =>
      'The core\'s choice: off, since Psiphon runs behind it here';

  @override
  String get psiphonTacticsDesc =>
      'Settings Psiphon fetches for your network before it connects';

  @override
  String get psiphonTacticsOffDesc =>
      'Connect with Psiphon\'s built-in settings only';

  @override
  String get psiphonTacticsOnDesc =>
      'Fetch them first; this can help on a heavily filtered network but takes longer';

  @override
  String tlsDetailsPresetNote(String name) {
    return 'These are the values of $name. Change any of them and the fingerprint becomes Custom.';
  }

  @override
  String get valueOn => 'On';

  @override
  String secondsValue(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get versionMissing => 'Not available';

  @override
  String get sectionXray => 'Xray';

  @override
  String get sectionConnection => 'Connection';

  @override
  String get connectionMethod => 'Connection method';

  @override
  String get methodWarpDesc =>
      'Cloudflare WARP through the Aether core. You can combine it with Psiphon or Tor';

  @override
  String get methodXrayDesc =>
      'Your own VLESS, VMess, Trojan or Shadowsocks server, from a share link';

  @override
  String get methodNeedsDisconnect => 'Disconnect first to change it';

  @override
  String get warpSettings => 'WARP settings';

  @override
  String get torSettings => 'Tor settings';

  @override
  String get xraySettings => 'Xray settings';

  @override
  String get sectionChain => 'With Psiphon and Tor';

  @override
  String get sectionAccount => 'Account';

  @override
  String get sectionRouting => 'Traffic';

  @override
  String get xrayServer => 'Server';

  @override
  String get xrayServerUnset => 'Not set';

  @override
  String get xrayServerDesc => 'Paste a vless, vmess, trojan or ss link';

  @override
  String get xrayLinkTitle => 'Import share link';

  @override
  String get xrayLinkHint => 'vless://, vmess://, trojan:// or ss://';

  @override
  String get xrayLinkInvalid => 'This link could not be read';

  @override
  String get xrayLinkEmpty => 'Paste a share link to use Xray';

  @override
  String get dialMode => 'dialMode';

  @override
  String get dialModeDesc =>
      'What Xray does to the first packets of each connection, to get past filtering';

  @override
  String get dialModeOffDesc => 'The first packets go out as they are';

  @override
  String get dialModeOobDesc => 'Adds an urgent byte to the first packet';

  @override
  String get dialModeOobTwoDesc =>
      'Adds an urgent byte to each of the first two packets';

  @override
  String get dialModeTtlDesc => 'Sends the first packet with TTL 10';

  @override
  String dialModeDecoyDesc(String name) {
    return 'Sends a decoy ClientHello for $name first. It dies before the server and the real one follows; the TTL is measured for each server';
  }

  @override
  String get dialModeOwnDesc =>
      'One option or several separated by ;, such as oob.0,0 or Decoy222.auto.hcaptcha.com';

  @override
  String get dialModeRefusal =>
      'Write oob.N, ttl.N or Decoy222.…, separated by ;';

  @override
  String get kernelTitle => 'Kernel';

  @override
  String kernelDecoySupported(String version) {
    return 'Linux $version: Decoy222 works on this device';
  }

  @override
  String kernelDecoyUnsupported(String version) {
    return 'Linux $version: Decoy222 needs 4.19 or newer to work reliably on this device';
  }
}
