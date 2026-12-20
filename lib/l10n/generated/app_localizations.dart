import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Oblivion'**
  String get appName;

  /// No description provided for @appDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Oblivion'**
  String get appDisplayName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Free internet for all, or no one'**
  String get appTagline;

  /// No description provided for @introMeaning.
  ///
  /// In en, this message translates to:
  /// **'Means \"unawareness, ignorance\"'**
  String get introMeaning;

  /// No description provided for @introCredit.
  ///
  /// In en, this message translates to:
  /// **'Built through the efforts of #Yousef_Ghobadi and dozens of known and anonymous activists, so that free access to the internet belongs to everyone.'**
  String get introCredit;

  /// No description provided for @memorialTitle.
  ///
  /// In en, this message translates to:
  /// **'In memory of those killed on 18 and 19 Dey'**
  String get memorialTitle;

  /// No description provided for @memorialBody.
  ///
  /// In en, this message translates to:
  /// **'Unarmed people, shot dead by the forces of the Islamic Republic'**
  String get memorialBody;

  /// No description provided for @memorialVow.
  ///
  /// In en, this message translates to:
  /// **'We will not forgive, we will not forget'**
  String get memorialVow;

  /// No description provided for @introSegaro.
  ///
  /// In en, this message translates to:
  /// **'#Segaro'**
  String get introSegaro;

  /// No description provided for @introYousef.
  ///
  /// In en, this message translates to:
  /// **'#Yousef_Ghobadi'**
  String get introYousef;

  /// No description provided for @introContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get introContinue;

  /// No description provided for @stateDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get stateDisconnected;

  /// No description provided for @stateConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get stateConnecting;

  /// No description provided for @stateValidating.
  ///
  /// In en, this message translates to:
  /// **'Validating tunnel'**
  String get stateValidating;

  /// No description provided for @stateReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get stateReconnecting;

  /// No description provided for @stateConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get stateConnected;

  /// No description provided for @stateDisconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting'**
  String get stateDisconnecting;

  /// No description provided for @stateFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get stateFailed;

  /// No description provided for @tapToConnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get tapToConnect;

  /// No description provided for @tapToDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to disconnect'**
  String get tapToDisconnect;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get yourLocation;

  /// No description provided for @exitLocation.
  ///
  /// In en, this message translates to:
  /// **'Exit location'**
  String get exitLocation;

  /// No description provided for @detectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting location'**
  String get detectingLocation;

  /// No description provided for @locationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get locationUnknown;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @protocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get protocol;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get themeBlack;

  /// No description provided for @themeBlackDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure black, easier on OLED screens and their battery'**
  String get themeBlackDesc;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @sectionCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get sectionCore;

  /// No description provided for @sectionNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get sectionNetwork;

  /// No description provided for @sectionAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get sectionAdvanced;

  /// No description provided for @routingTunnelDescMobile.
  ///
  /// In en, this message translates to:
  /// **'Routes all device traffic through the tunnel'**
  String get routingTunnelDescMobile;

  /// No description provided for @tunnelDegraded.
  ///
  /// In en, this message translates to:
  /// **'Only the local proxy is up, device traffic is not going through the tunnel'**
  String get tunnelDegraded;

  /// No description provided for @tunnelDegradedHint.
  ///
  /// In en, this message translates to:
  /// **'Full tunnel mode needs the app to run with administrator rights'**
  String get tunnelDegradedHint;

  /// No description provided for @zeroTrust.
  ///
  /// In en, this message translates to:
  /// **'Organization account'**
  String get zeroTrust;

  /// No description provided for @zeroTrustDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect with a Cloudflare Zero Trust account instead of a personal one'**
  String get zeroTrustDesc;

  /// No description provided for @renewKeys.
  ///
  /// In en, this message translates to:
  /// **'Get new WARP keys'**
  String get renewKeys;

  /// No description provided for @renewKeysDesc.
  ///
  /// In en, this message translates to:
  /// **'Register fresh WARP identities and put them in place of the ones in use'**
  String get renewKeysDesc;

  /// No description provided for @renewKeysWhich.
  ///
  /// In en, this message translates to:
  /// **'Which keys to replace. The others stay as they are'**
  String get renewKeysWhich;

  /// No description provided for @renewKeysRunning.
  ///
  /// In en, this message translates to:
  /// **'Registering new keys with WARP. The keys in use stay until every new one is ready'**
  String get renewKeysRunning;

  /// No description provided for @keyKindAll.
  ///
  /// In en, this message translates to:
  /// **'All keys'**
  String get keyKindAll;

  /// No description provided for @keysRenewed.
  ///
  /// In en, this message translates to:
  /// **'The new keys are in place and are used from the next connection'**
  String get keysRenewed;

  /// No description provided for @keysNotRenewed.
  ///
  /// In en, this message translates to:
  /// **'The keys in use were kept. {reason}'**
  String keysNotRenewed(String reason);

  /// No description provided for @zeroTrustOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get zeroTrustOff;

  /// No description provided for @zeroTrustTeam.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get zeroTrustTeam;

  /// No description provided for @zeroTrustTeamDesc.
  ///
  /// In en, this message translates to:
  /// **'The name in your <team>.cloudflareaccess.com address'**
  String get zeroTrustTeamDesc;

  /// No description provided for @zeroTrustToken.
  ///
  /// In en, this message translates to:
  /// **'Login token'**
  String get zeroTrustToken;

  /// No description provided for @zeroTrustTokenDesc.
  ///
  /// In en, this message translates to:
  /// **'Sign in at <team>.cloudflareaccess.com/warp in a browser and paste the token here'**
  String get zeroTrustTokenDesc;

  /// No description provided for @zeroTrustServiceToken.
  ///
  /// In en, this message translates to:
  /// **'Service token'**
  String get zeroTrustServiceToken;

  /// No description provided for @zeroTrustClientId.
  ///
  /// In en, this message translates to:
  /// **'Client ID'**
  String get zeroTrustClientId;

  /// No description provided for @zeroTrustClientSecret.
  ///
  /// In en, this message translates to:
  /// **'Client secret'**
  String get zeroTrustClientSecret;

  /// No description provided for @zeroTrustGateway.
  ///
  /// In en, this message translates to:
  /// **'Send traffic through the organization gateway'**
  String get zeroTrustGateway;

  /// No description provided for @zeroTrustGatewayDesc.
  ///
  /// In en, this message translates to:
  /// **'The organization\'s filtering and logging apply. It adds a hop inside the tunnel and your browsing is recorded.'**
  String get zeroTrustGatewayDesc;

  /// No description provided for @zeroTrustReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to connect'**
  String get zeroTrustReady;

  /// No description provided for @zeroTrustNeedsToken.
  ///
  /// In en, this message translates to:
  /// **'Add an email address, a login token or a service token'**
  String get zeroTrustNeedsToken;

  /// No description provided for @zeroTrustSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get zeroTrustSet;

  /// No description provided for @zeroTrustClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the organization account'**
  String get zeroTrustClear;

  /// No description provided for @zeroTrustEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get zeroTrustEmail;

  /// No description provided for @zeroTrustEmailDesc.
  ///
  /// In en, this message translates to:
  /// **'The simplest way in. Cloudflare emails a one-time code when you connect, and the app asks you for it.'**
  String get zeroTrustEmailDesc;

  /// No description provided for @zeroTrustSignIn.
  ///
  /// In en, this message translates to:
  /// **'How you sign in'**
  String get zeroTrustSignIn;

  /// No description provided for @zeroTrustCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Login code'**
  String get zeroTrustCodeTitle;

  /// No description provided for @zeroTrustCodeBody.
  ///
  /// In en, this message translates to:
  /// **'A code was emailed to {email}. Enter it to finish signing in.'**
  String zeroTrustCodeBody(String email);

  /// No description provided for @zeroTrustCodeRetry.
  ///
  /// In en, this message translates to:
  /// **'That code was not accepted. Check your mailbox and try again.'**
  String get zeroTrustCodeRetry;

  /// No description provided for @zeroTrustCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get zeroTrustCodePlaceholder;

  /// No description provided for @zeroTrustCodeSend.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get zeroTrustCodeSend;

  /// No description provided for @zeroTrustCodeLost.
  ///
  /// In en, this message translates to:
  /// **'The core is no longer waiting for a code'**
  String get zeroTrustCodeLost;

  /// No description provided for @notificationConnected.
  ///
  /// In en, this message translates to:
  /// **'Tunnel active'**
  String get notificationConnected;

  /// No description provided for @notificationConnecting.
  ///
  /// In en, this message translates to:
  /// **'Establishing tunnel'**
  String get notificationConnecting;

  /// No description provided for @notificationDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get notificationDisconnect;

  /// No description provided for @sectionRules.
  ///
  /// In en, this message translates to:
  /// **'Where traffic goes'**
  String get sectionRules;

  /// No description provided for @advancedDesc.
  ///
  /// In en, this message translates to:
  /// **'DNS, port, traffic rules and finer settings'**
  String get advancedDesc;

  /// No description provided for @ruleBlock.
  ///
  /// In en, this message translates to:
  /// **'Blocked sites'**
  String get ruleBlock;

  /// No description provided for @ruleBlockDesc.
  ///
  /// In en, this message translates to:
  /// **'These addresses are not allowed to open'**
  String get ruleBlockDesc;

  /// No description provided for @ruleDirect.
  ///
  /// In en, this message translates to:
  /// **'Skip the tunnel'**
  String get ruleDirect;

  /// No description provided for @ruleDirectDesc.
  ///
  /// In en, this message translates to:
  /// **'These open through your own connection instead of the tunnel'**
  String get ruleDirectDesc;

  /// No description provided for @ruleNone.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get ruleNone;

  /// No description provided for @ruleHint.
  ///
  /// In en, this message translates to:
  /// **'One address per line. A site name, an IP address or a port number all work.'**
  String get ruleHint;

  /// No description provided for @sectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get sectionApp;

  /// No description provided for @protocolMasque.
  ///
  /// In en, this message translates to:
  /// **'MASQUE'**
  String get protocolMasque;

  /// No description provided for @protocolMasqueDesc.
  ///
  /// In en, this message translates to:
  /// **'Modern QUIC/⁠HTTP-⁠3 transport, best on healthy networks'**
  String get protocolMasqueDesc;

  /// No description provided for @protocolWireGuard.
  ///
  /// In en, this message translates to:
  /// **'WireGuard'**
  String get protocolWireGuard;

  /// No description provided for @protocolWireGuardDesc.
  ///
  /// In en, this message translates to:
  /// **'Classic WARP tunnel, lowest overhead'**
  String get protocolWireGuardDesc;

  /// No description provided for @protocolGool.
  ///
  /// In en, this message translates to:
  /// **'Gool (WireGuard over MASQUE)'**
  String get protocolGool;

  /// No description provided for @protocolGoolDesc.
  ///
  /// In en, this message translates to:
  /// **'WireGuard inside MASQUE, for an exit outside your own country'**
  String get protocolGoolDesc;

  /// No description provided for @protocolGoolClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic Gool (WARP in WARP)'**
  String get protocolGoolClassic;

  /// No description provided for @protocolGoolClassicDesc.
  ///
  /// In en, this message translates to:
  /// **'WARP inside WARP, two WireGuard hops'**
  String get protocolGoolClassicDesc;

  /// No description provided for @protocolGoolShort.
  ///
  /// In en, this message translates to:
  /// **'Gool'**
  String get protocolGoolShort;

  /// No description provided for @protocolGoolClassicShort.
  ///
  /// In en, this message translates to:
  /// **'Classic Gool'**
  String get protocolGoolClassicShort;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Connection type'**
  String get transport;

  /// No description provided for @transportH3.
  ///
  /// In en, this message translates to:
  /// **'HTTP/⁠3 over QUIC'**
  String get transportH3;

  /// No description provided for @transportH3Desc.
  ///
  /// In en, this message translates to:
  /// **'Faster, but your network has to leave UDP open'**
  String get transportH3Desc;

  /// No description provided for @transportH2.
  ///
  /// In en, this message translates to:
  /// **'HTTP/⁠2 over TCP'**
  String get transportH2;

  /// No description provided for @transportH2Desc.
  ///
  /// In en, this message translates to:
  /// **'Looks like an ordinary website. Pick this when UDP is blocked'**
  String get transportH2Desc;

  /// No description provided for @quicOpener.
  ///
  /// In en, this message translates to:
  /// **'HTTP/⁠3 opener'**
  String get quicOpener;

  /// No description provided for @quicOpenerDesc.
  ///
  /// In en, this message translates to:
  /// **'What goes ahead of every HTTP/⁠3 handshake. Some networks cut a UDP flow they do not recognise and let one through that starts like a call'**
  String get quicOpenerDesc;

  /// No description provided for @quicOpenerAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get quicOpenerAuto;

  /// No description provided for @quicOpenerAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Both a STUN request and a QUIC v2 packet; a scan keeps whichever gets an answer'**
  String get quicOpenerAutoDesc;

  /// No description provided for @quicOpenerStun.
  ///
  /// In en, this message translates to:
  /// **'STUN'**
  String get quicOpenerStun;

  /// No description provided for @quicOpenerStunDesc.
  ///
  /// In en, this message translates to:
  /// **'Start every handshake like a voice or video call'**
  String get quicOpenerStunDesc;

  /// No description provided for @quicOpenerQuicV2.
  ///
  /// In en, this message translates to:
  /// **'QUIC v2'**
  String get quicOpenerQuicV2;

  /// No description provided for @quicOpenerQuicV2Desc.
  ///
  /// In en, this message translates to:
  /// **'Send first a QUIC version 2 packet the gateway answers'**
  String get quicOpenerQuicV2Desc;

  /// No description provided for @quicOpenerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get quicOpenerOff;

  /// No description provided for @quicOpenerOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Nothing goes ahead of the handshake'**
  String get quicOpenerOffDesc;

  /// No description provided for @handshakeVia.
  ///
  /// In en, this message translates to:
  /// **'Handshake abroad'**
  String get handshakeVia;

  /// No description provided for @handshakeViaDesc.
  ///
  /// In en, this message translates to:
  /// **'The HTTP/⁠3 handshake goes through a helper in another country, then the connection moves to your own line at full speed. The exit stays in the helper\'s country'**
  String get handshakeViaDesc;

  /// No description provided for @handshakeViaOffDesc.
  ///
  /// In en, this message translates to:
  /// **'The handshake goes from your own line'**
  String get handshakeViaOffDesc;

  /// No description provided for @handshakeViaCountry.
  ///
  /// In en, this message translates to:
  /// **'Psiphon in a country'**
  String get handshakeViaCountry;

  /// No description provided for @handshakeViaCountryDesc.
  ///
  /// In en, this message translates to:
  /// **'Psiphon starts in the country you pick and makes only the handshake. From Iran, DE reaches the same Cloudflare edge'**
  String get handshakeViaCountryDesc;

  /// No description provided for @handshakeViaProxy.
  ///
  /// In en, this message translates to:
  /// **'A proxy of your own'**
  String get handshakeViaProxy;

  /// No description provided for @handshakeViaProxyDesc.
  ///
  /// In en, this message translates to:
  /// **'A socks5:// or http:// proxy abroad makes the handshake'**
  String get handshakeViaProxyDesc;

  /// No description provided for @handshakeViaIdle.
  ///
  /// In en, this message translates to:
  /// **'Works only with MASQUE over HTTP/⁠3 and IPv4, without Psiphon or Tor before WARP; it stays off until then'**
  String get handshakeViaIdle;

  /// No description provided for @handshakeViaUpstream.
  ///
  /// In en, this message translates to:
  /// **'A proxy helper does not go with dialling out through a proxy; pick a country instead'**
  String get handshakeViaUpstream;

  /// No description provided for @proxyUrlRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write a proxy address such as socks5://127.0.0.1:1080 or http://host:8080'**
  String get proxyUrlRefusal;

  /// No description provided for @nat64.
  ///
  /// In en, this message translates to:
  /// **'Gool exit (NAT64)'**
  String get nat64;

  /// No description provided for @nat64Desc.
  ///
  /// In en, this message translates to:
  /// **'Gool dials its WireGuard hop through a public NAT64, so Cloudflare puts the exit in that NAT64\'s country'**
  String get nat64Desc;

  /// No description provided for @nat64AutoDesc.
  ///
  /// In en, this message translates to:
  /// **'The Netherlands, Britain, Finland or the United States, whichever answers'**
  String get nat64AutoDesc;

  /// No description provided for @nat64OffDesc.
  ///
  /// In en, this message translates to:
  /// **'Dial directly; the exit stays in your own country'**
  String get nat64OffDesc;

  /// No description provided for @nat64Country.
  ///
  /// In en, this message translates to:
  /// **'One country'**
  String get nat64Country;

  /// No description provided for @nat64CountryDesc.
  ///
  /// In en, this message translates to:
  /// **'Only the NAT64s of the country you pick'**
  String get nat64CountryDesc;

  /// No description provided for @customList.
  ///
  /// In en, this message translates to:
  /// **'Your own list'**
  String get customList;

  /// No description provided for @nat64CustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Country codes or /96 prefixes of your own, separated by commas'**
  String get nat64CustomDesc;

  /// No description provided for @nat64Refusal.
  ///
  /// In en, this message translates to:
  /// **'Write NL, GB, FI, US or /96 prefixes, separated by commas'**
  String get nat64Refusal;

  /// No description provided for @scanMode.
  ///
  /// In en, this message translates to:
  /// **'Scan mode'**
  String get scanMode;

  /// No description provided for @scanTurbo.
  ///
  /// In en, this message translates to:
  /// **'Turbo'**
  String get scanTurbo;

  /// No description provided for @scanTurboDesc.
  ///
  /// In en, this message translates to:
  /// **'Fast, takes the first working gateway'**
  String get scanTurboDesc;

  /// No description provided for @scanBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get scanBalanced;

  /// No description provided for @scanBalancedDesc.
  ///
  /// In en, this message translates to:
  /// **'Reasonable speed and reliability'**
  String get scanBalancedDesc;

  /// No description provided for @scanThorough.
  ///
  /// In en, this message translates to:
  /// **'Thorough'**
  String get scanThorough;

  /// No description provided for @scanThoroughDesc.
  ///
  /// In en, this message translates to:
  /// **'Deeper search, picks the lowest latency'**
  String get scanThoroughDesc;

  /// No description provided for @scanIronclad.
  ///
  /// In en, this message translates to:
  /// **'Ironclad'**
  String get scanIronclad;

  /// No description provided for @scanIroncladDesc.
  ///
  /// In en, this message translates to:
  /// **'Opens a real tunnel and runs a real HTTP check per candidate'**
  String get scanIroncladDesc;

  /// No description provided for @obfuscation.
  ///
  /// In en, this message translates to:
  /// **'Obfuscation'**
  String get obfuscation;

  /// No description provided for @obfuscationOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get obfuscationOff;

  /// No description provided for @obfuscationLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get obfuscationLight;

  /// No description provided for @obfuscationBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get obfuscationBalanced;

  /// No description provided for @obfuscationAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get obfuscationAggressive;

  /// No description provided for @endpoint.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get endpoint;

  /// No description provided for @endpointDesc.
  ///
  /// In en, this message translates to:
  /// **'Type a server if you want a specific one, or leave it empty and it will find one'**
  String get endpointDesc;

  /// No description provided for @endpointAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get endpointAuto;

  /// No description provided for @ipVersion.
  ///
  /// In en, this message translates to:
  /// **'IP version'**
  String get ipVersion;

  /// No description provided for @ipV4.
  ///
  /// In en, this message translates to:
  /// **'IPv4'**
  String get ipV4;

  /// No description provided for @ipV6.
  ///
  /// In en, this message translates to:
  /// **'IPv6'**
  String get ipV6;

  /// No description provided for @ipDual.
  ///
  /// In en, this message translates to:
  /// **'IPv4 + IPv6'**
  String get ipDual;

  /// No description provided for @socksPort.
  ///
  /// In en, this message translates to:
  /// **'SOCKS5 port'**
  String get socksPort;

  /// No description provided for @socksPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Local port the core listens on'**
  String get socksPortDesc;

  /// No description provided for @proxyPortsDesc.
  ///
  /// In en, this message translates to:
  /// **'SOCKS5 listens on this port, and the HTTP proxy on {http}'**
  String proxyPortsDesc(String http);

  /// No description provided for @allowLan.
  ///
  /// In en, this message translates to:
  /// **'Allow LAN access'**
  String get allowLan;

  /// No description provided for @allowLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Let other devices on your network use this proxy'**
  String get allowLanDesc;

  /// No description provided for @proxyOnly.
  ///
  /// In en, this message translates to:
  /// **'Proxy only mode'**
  String get proxyOnly;

  /// No description provided for @proxyOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Expose SOCKS5 without capturing device traffic'**
  String get proxyOnlyDesc;

  /// No description provided for @splitTunnel.
  ///
  /// In en, this message translates to:
  /// **'Split tunneling'**
  String get splitTunnel;

  /// No description provided for @splitTunnelDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose which apps bypass the tunnel'**
  String get splitTunnelDesc;

  /// No description provided for @splitTunnelDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get splitTunnelDisabled;

  /// No description provided for @splitTunnelDisabledDesc.
  ///
  /// In en, this message translates to:
  /// **'All app traffic goes through the tunnel'**
  String get splitTunnelDisabledDesc;

  /// No description provided for @splitTunnelBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Bypass selected'**
  String get splitTunnelBlacklist;

  /// No description provided for @splitTunnelBlacklistDesc.
  ///
  /// In en, this message translates to:
  /// **'Selected apps skip the tunnel'**
  String get splitTunnelBlacklistDesc;

  /// No description provided for @splitTunnelWhitelist.
  ///
  /// In en, this message translates to:
  /// **'Only selected'**
  String get splitTunnelWhitelist;

  /// No description provided for @splitTunnelWhitelistDesc.
  ///
  /// In en, this message translates to:
  /// **'Only the apps you pick go through the tunnel, everything else goes out directly'**
  String get splitTunnelWhitelistDesc;

  /// No description provided for @splitAllowCount.
  ///
  /// In en, this message translates to:
  /// **'{count} apps go through the tunnel'**
  String splitAllowCount(String count);

  /// No description provided for @splitAllowEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one app, or nothing will go through the tunnel'**
  String get splitAllowEmpty;

  /// No description provided for @splitTunnelPick.
  ///
  /// In en, this message translates to:
  /// **'Which apps'**
  String get splitTunnelPick;

  /// No description provided for @showSystemApps.
  ///
  /// In en, this message translates to:
  /// **'Show system apps'**
  String get showSystemApps;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @fragment.
  ///
  /// In en, this message translates to:
  /// **'Send in pieces'**
  String get fragment;

  /// No description provided for @fragmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends the TLS hello in pieces so filtering cannot read the server name: on the WARP API calls whatever the protocol, and on MASQUE over HTTP/⁠2'**
  String get fragmentDesc;

  /// No description provided for @logLevel.
  ///
  /// In en, this message translates to:
  /// **'Log level'**
  String get logLevel;

  /// No description provided for @logLevelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get logLevelError;

  /// No description provided for @logLevelWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get logLevelWarn;

  /// No description provided for @logLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get logLevelInfo;

  /// No description provided for @logLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get logLevelDebug;

  /// No description provided for @logLevelTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get logLevelTrace;

  /// No description provided for @perfProfile.
  ///
  /// In en, this message translates to:
  /// **'Performance profile'**
  String get perfProfile;

  /// No description provided for @perfProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'How much CPU and memory the core may use'**
  String get perfProfileDesc;

  /// No description provided for @perfAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get perfAuto;

  /// No description provided for @perfLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get perfLow;

  /// No description provided for @perfMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get perfMedium;

  /// No description provided for @perfHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get perfHigh;

  /// No description provided for @obfuscationOffDesc.
  ///
  /// In en, this message translates to:
  /// **'No reshaping, the fastest handshake'**
  String get obfuscationOffDesc;

  /// No description provided for @obfuscationLightDesc.
  ///
  /// In en, this message translates to:
  /// **'A light touch, for networks that barely look'**
  String get obfuscationLightDesc;

  /// No description provided for @obfuscationBalancedDesc.
  ///
  /// In en, this message translates to:
  /// **'The usual choice, works on most networks'**
  String get obfuscationBalancedDesc;

  /// No description provided for @obfuscationAggressiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Heaviest reshaping, for networks that fingerprint hard'**
  String get obfuscationAggressiveDesc;

  /// No description provided for @obfuscationAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get obfuscationAuto;

  /// No description provided for @obfuscationAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'The core picks: firewall for MASQUE, balanced for WireGuard'**
  String get obfuscationAutoDesc;

  /// No description provided for @ipV4Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach gateways over IPv4 only'**
  String get ipV4Desc;

  /// No description provided for @ipV6Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach gateways over IPv6 only'**
  String get ipV6Desc;

  /// No description provided for @ipDualDesc.
  ///
  /// In en, this message translates to:
  /// **'Try both, keep whichever answers'**
  String get ipDualDesc;

  /// No description provided for @logLevelErrorDesc.
  ///
  /// In en, this message translates to:
  /// **'Only what went wrong'**
  String get logLevelErrorDesc;

  /// No description provided for @logLevelWarnDesc.
  ///
  /// In en, this message translates to:
  /// **'Errors and warnings'**
  String get logLevelWarnDesc;

  /// No description provided for @logLevelInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'The usual choice, one line per step'**
  String get logLevelInfoDesc;

  /// No description provided for @logLevelDebugDesc.
  ///
  /// In en, this message translates to:
  /// **'Everything the core does, for chasing a problem'**
  String get logLevelDebugDesc;

  /// No description provided for @logLevelTraceDesc.
  ///
  /// In en, this message translates to:
  /// **'Every packet decision, very noisy'**
  String get logLevelTraceDesc;

  /// No description provided for @perfAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Match the device the app is running on'**
  String get perfAutoDesc;

  /// No description provided for @perfLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Smallest buffers, easiest on an old phone'**
  String get perfLowDesc;

  /// No description provided for @perfMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'A middle ground for everyday hardware'**
  String get perfMediumDesc;

  /// No description provided for @perfHighDesc.
  ///
  /// In en, this message translates to:
  /// **'Largest buffers, fastest on a strong device'**
  String get perfHighDesc;

  /// No description provided for @quickReconnect.
  ///
  /// In en, this message translates to:
  /// **'Quick reconnect'**
  String get quickReconnect;

  /// No description provided for @quickReconnectDesc.
  ///
  /// In en, this message translates to:
  /// **'Retry the last working gateway before a full rescan'**
  String get quickReconnectDesc;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Return everything to defaults'**
  String get resetSettingsDesc;

  /// No description provided for @resetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset settings?'**
  String get resetConfirmTitle;

  /// No description provided for @resetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All preferences go back to their default values. Your saved identity is kept.'**
  String get resetConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @valueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueOff;

  /// No description provided for @valueDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get valueDefault;

  /// No description provided for @copyLogs.
  ///
  /// In en, this message translates to:
  /// **'Copy logs'**
  String get copyLogs;

  /// No description provided for @clearLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get clearLogs;

  /// No description provided for @logsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logs yet. Connect once and they will show up here.'**
  String get logsEmpty;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Oblivion is a free and open source app for reaching the internet without censorship. It costs nothing, and selling it or using it commercially is not allowed.'**
  String get aboutBody;

  /// No description provided for @aboutCore.
  ///
  /// In en, this message translates to:
  /// **'Aether engine'**
  String get aboutCore;

  /// No description provided for @aboutPsiphonCore.
  ///
  /// In en, this message translates to:
  /// **'Psiphon engine'**
  String get aboutPsiphonCore;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get aboutSource;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get aboutLicense;

  /// No description provided for @vpnPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'VPN permission is required to route your traffic'**
  String get vpnPermissionNeeded;

  /// No description provided for @vpnPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied, the tunnel cannot start'**
  String get vpnPermissionDenied;

  /// No description provided for @connectionFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not establish a tunnel. Try another protocol or scan mode.'**
  String get connectionFailedRetry;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get exitConfirm;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Oblivion'**
  String get notificationTitle;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'Map data by OpenStreetMap contributors'**
  String get mapAttribution;

  /// No description provided for @sectionTls.
  ///
  /// In en, this message translates to:
  /// **'TLS and camouflage'**
  String get sectionTls;

  /// No description provided for @sectionReliability.
  ///
  /// In en, this message translates to:
  /// **'Reliability'**
  String get sectionReliability;

  /// No description provided for @wiwSection.
  ///
  /// In en, this message translates to:
  /// **'Classic Gool hops'**
  String get wiwSection;

  /// No description provided for @wiwSectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Hand the two hops over instead of waiting for a sweep.'**
  String get wiwSectionDesc;

  /// No description provided for @wiwOuter.
  ///
  /// In en, this message translates to:
  /// **'Outer hop'**
  String get wiwOuter;

  /// No description provided for @wiwOuterDesc.
  ///
  /// In en, this message translates to:
  /// **'The edge your network sees. Leave blank to let the scan pick it.'**
  String get wiwOuterDesc;

  /// No description provided for @wiwInner.
  ///
  /// In en, this message translates to:
  /// **'Inner hop'**
  String get wiwInner;

  /// No description provided for @wiwInnerDesc.
  ///
  /// In en, this message translates to:
  /// **'The edge reached through the outer one. Leave blank to let the scan pick it.'**
  String get wiwInnerDesc;

  /// No description provided for @wiwHint.
  ///
  /// In en, this message translates to:
  /// **'Write an address and a port together, such as 162.159.192.1:2408. The port is required, and the two hops must be different addresses.'**
  String get wiwHint;

  /// No description provided for @wiwScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get wiwScanned;

  /// No description provided for @wiwManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wiwManual;

  /// No description provided for @wiwInvalidEndpoint.
  ///
  /// In en, this message translates to:
  /// **'That is not an address and port. Write them together, such as 162.159.192.1:2408.'**
  String get wiwInvalidEndpoint;

  /// No description provided for @wiwSameEdge.
  ///
  /// In en, this message translates to:
  /// **'Both hops point at the same edge. WARP-in-WARP needs two different addresses.'**
  String get wiwSameEdge;

  /// No description provided for @endpointIgnoredOnGool.
  ///
  /// In en, this message translates to:
  /// **'Not used by Classic Gool; name the two hops instead.'**
  String get endpointIgnoredOnGool;

  /// No description provided for @goolPeer.
  ///
  /// In en, this message translates to:
  /// **'Gool WireGuard server'**
  String get goolPeer;

  /// No description provided for @goolPeerDesc.
  ///
  /// In en, this message translates to:
  /// **'The WireGuard endpoint Gool dials inside the tunnel. Leave empty to use the one its registration names, on port 2408'**
  String get goolPeerDesc;

  /// No description provided for @mimInner.
  ///
  /// In en, this message translates to:
  /// **'MIM inner hop'**
  String get mimInner;

  /// No description provided for @mimInnerDesc.
  ///
  /// In en, this message translates to:
  /// **'The edge the inner MASQUE tunnel goes to, through the outer one. Leave empty and the core picks it'**
  String get mimInnerDesc;

  /// No description provided for @ech.
  ///
  /// In en, this message translates to:
  /// **'Hide the server name (ECH)'**
  String get ech;

  /// No description provided for @echDesc.
  ///
  /// In en, this message translates to:
  /// **'Encrypts the server name of the MASQUE handshake and of the WARP API calls. If no ECH key can be found, nothing connects rather than show the name'**
  String get echDesc;

  /// No description provided for @echKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'ECH is on, but no usable ECH key was found. The connection was stopped so the server name would not go out in the clear'**
  String get echKeyMissing;

  /// No description provided for @fragmentSize.
  ///
  /// In en, this message translates to:
  /// **'Fragment size'**
  String get fragmentSize;

  /// No description provided for @fragmentDelay.
  ///
  /// In en, this message translates to:
  /// **'Fragment delay'**
  String get fragmentDelay;

  /// No description provided for @rangeHint.
  ///
  /// In en, this message translates to:
  /// **'A single number or a range such as 8-16'**
  String get rangeHint;

  /// No description provided for @tlsGroups.
  ///
  /// In en, this message translates to:
  /// **'TLS key groups'**
  String get tlsGroups;

  /// No description provided for @tlsGroupsDesc.
  ///
  /// In en, this message translates to:
  /// **'Groups offered for the key exchange, separated by colons'**
  String get tlsGroupsDesc;

  /// No description provided for @tlsGroupsRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write group names separated by \':\', such as P-256:X25519'**
  String get tlsGroupsRefusal;

  /// No description provided for @tlsFingerprint.
  ///
  /// In en, this message translates to:
  /// **'TLS fingerprint'**
  String get tlsFingerprint;

  /// No description provided for @tlsFingerprintDesc.
  ///
  /// In en, this message translates to:
  /// **'Which browser or library the TLS hello copies: its suites, groups, signatures and extensions'**
  String get tlsFingerprintDesc;

  /// No description provided for @fingerprintChrome.
  ///
  /// In en, this message translates to:
  /// **'Chrome'**
  String get fingerprintChrome;

  /// No description provided for @fingerprintFirefox.
  ///
  /// In en, this message translates to:
  /// **'Firefox'**
  String get fingerprintFirefox;

  /// No description provided for @fingerprintSemiPython.
  ///
  /// In en, this message translates to:
  /// **'Python (close)'**
  String get fingerprintSemiPython;

  /// No description provided for @fingerprintGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get fingerprintGo;

  /// No description provided for @fingerprintCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get fingerprintCustom;

  /// No description provided for @fingerprintCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Your own values, set in ClientHello details'**
  String get fingerprintCustomDesc;

  /// No description provided for @masqueSni.
  ///
  /// In en, this message translates to:
  /// **'MASQUE server name (SNI)'**
  String get masqueSni;

  /// No description provided for @masqueSniDesc.
  ///
  /// In en, this message translates to:
  /// **'The name the MASQUE handshake shows your network, over HTTP/⁠3 and HTTP/⁠2 alike. A name you pick is sent as it is on every connection'**
  String get masqueSniDesc;

  /// No description provided for @masqueSniAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get masqueSniAuto;

  /// No description provided for @masqueSniAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'The default. Sends www.cloudflare.com first and, if the network blocks it, moves on to Cloudflare\'s other names and keeps the one that answers'**
  String get masqueSniAutoDesc;

  /// No description provided for @masqueSniDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Always this name. Looks like a visit to Cloudflare\'s own site'**
  String get masqueSniDefaultDesc;

  /// No description provided for @masqueSniWarpDesc.
  ///
  /// In en, this message translates to:
  /// **'What the official WARP app sends. Some networks block it'**
  String get masqueSniWarpDesc;

  /// No description provided for @masqueSniCustom.
  ///
  /// In en, this message translates to:
  /// **'Names of your own'**
  String get masqueSniCustom;

  /// No description provided for @masqueSniCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'One name, or several separated by commas for the core to pick from. Sent exactly as written'**
  String get masqueSniCustomDesc;

  /// No description provided for @serverNameRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a domain name such as www.cloudflare.com, not an IP address'**
  String get serverNameRefusal;

  /// No description provided for @echDns.
  ///
  /// In en, this message translates to:
  /// **'ECH key resolver'**
  String get echDns;

  /// No description provided for @echDnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Where the ECH key is looked up: udp://ip, tcp://ip or a DNS-over-HTTPS https:// address, which may end in @address= and @sni=. Leave empty for udp://1.1.1.1'**
  String get echDnsDesc;

  /// No description provided for @echDnsRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write udp://ip, tcp://ip or an https:// address'**
  String get echDnsRefusal;

  /// No description provided for @echDomain.
  ///
  /// In en, this message translates to:
  /// **'ECH key domain'**
  String get echDomain;

  /// No description provided for @echDomainDesc.
  ///
  /// In en, this message translates to:
  /// **'The domain whose ECH key is used. Leave empty for cloudflare-ech.com'**
  String get echDomainDesc;

  /// No description provided for @domainRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a domain name'**
  String get domainRefusal;

  /// No description provided for @tlsCiphers.
  ///
  /// In en, this message translates to:
  /// **'TLS 1.2 ciphers'**
  String get tlsCiphers;

  /// No description provided for @tlsCiphersDesc.
  ///
  /// In en, this message translates to:
  /// **'Cipher suites offered after the TLS 1.3 ones, names separated by colons. Leave empty for Chrome\'s list. HTTP/⁠3 offers TLS 1.3 alone'**
  String get tlsCiphersDesc;

  /// No description provided for @tlsCiphersRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write cipher names separated by colons'**
  String get tlsCiphersRefusal;

  /// No description provided for @grease.
  ///
  /// In en, this message translates to:
  /// **'Send GREASE'**
  String get grease;

  /// No description provided for @greaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds the random GREASE values Chrome sends, so the handshake looks like a browser. Turn it off only if a network drops it'**
  String get greaseDesc;

  /// No description provided for @tlsVerify.
  ///
  /// In en, this message translates to:
  /// **'Check certificates'**
  String get tlsVerify;

  /// No description provided for @tlsVerifyDesc.
  ///
  /// In en, this message translates to:
  /// **'Holds the MASQUE gateway to the certificates the core carries, and checks the WARP API and the ECH key lookup against the device\'s roots. Always on with an organization account'**
  String get tlsVerifyDesc;

  /// No description provided for @tlsInsecure.
  ///
  /// In en, this message translates to:
  /// **'Skip root checks'**
  String get tlsInsecure;

  /// No description provided for @tlsInsecureDesc.
  ///
  /// In en, this message translates to:
  /// **'The organization sign-in, the Tor bridge lists, the WARP API and the ECH key lookup are not checked against the device\'s roots. Only for a network that swaps certificates; the MASQUE gateway is not affected'**
  String get tlsInsecureDesc;

  /// No description provided for @tlsDetails.
  ///
  /// In en, this message translates to:
  /// **'ClientHello details'**
  String get tlsDetails;

  /// No description provided for @tlsDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Every value of the fingerprint, used in each TLS handshake the core makes'**
  String get tlsDetailsDesc;

  /// No description provided for @sectionTlsSuites.
  ///
  /// In en, this message translates to:
  /// **'Suites and groups'**
  String get sectionTlsSuites;

  /// No description provided for @sectionTlsExtensions.
  ///
  /// In en, this message translates to:
  /// **'Extensions'**
  String get sectionTlsExtensions;

  /// No description provided for @tls13Ciphers.
  ///
  /// In en, this message translates to:
  /// **'TLS 1.3 cipher suites'**
  String get tls13Ciphers;

  /// No description provided for @tls13CiphersDesc.
  ///
  /// In en, this message translates to:
  /// **'In order, separated by \':\', from TLS_AES_128_GCM_SHA256, TLS_AES_256_GCM_SHA384 and TLS_CHACHA20_POLY1305_SHA256. Left empty, Chrome\'s order'**
  String get tls13CiphersDesc;

  /// No description provided for @tls13CiphersRefusal.
  ///
  /// In en, this message translates to:
  /// **'Use only these three names, each once, separated by \':\''**
  String get tls13CiphersRefusal;

  /// No description provided for @tlsKeyShares.
  ///
  /// In en, this message translates to:
  /// **'Key shares'**
  String get tlsKeyShares;

  /// No description provided for @tlsKeySharesDesc.
  ///
  /// In en, this message translates to:
  /// **'The groups that get a key share, each one of the TLS groups and in their order. Left empty, Chrome\'s choice'**
  String get tlsKeySharesDesc;

  /// No description provided for @tlsKeySharesRefusal.
  ///
  /// In en, this message translates to:
  /// **'Pick from the TLS groups, in their order, each once'**
  String get tlsKeySharesRefusal;

  /// No description provided for @tlsSigalgs.
  ///
  /// In en, this message translates to:
  /// **'Signature algorithms'**
  String get tlsSigalgs;

  /// No description provided for @tlsSigalgsDesc.
  ///
  /// In en, this message translates to:
  /// **'In order, BoringSSL\'s names separated by \':\', such as ecdsa_secp256r1_sha256. Left empty, Chrome\'s eight'**
  String get tlsSigalgsDesc;

  /// No description provided for @tlsSigalgsRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write names separated by \':\', each once'**
  String get tlsSigalgsRefusal;

  /// No description provided for @tlsCertCompression.
  ///
  /// In en, this message translates to:
  /// **'Certificate compression'**
  String get tlsCertCompression;

  /// No description provided for @tlsCertCompressionNoneDesc.
  ///
  /// In en, this message translates to:
  /// **'None offered'**
  String get tlsCertCompressionNoneDesc;

  /// No description provided for @tlsCertCompressionChromeDesc.
  ///
  /// In en, this message translates to:
  /// **'As Chrome offers it'**
  String get tlsCertCompressionChromeDesc;

  /// No description provided for @tlsCertCompressionFirefoxDesc.
  ///
  /// In en, this message translates to:
  /// **'As Firefox offers it'**
  String get tlsCertCompressionFirefoxDesc;

  /// No description provided for @tlsCertCompressionRefusal.
  ///
  /// In en, this message translates to:
  /// **'Pick from zlib, brotli and zstd, each once, separated by \':\''**
  String get tlsCertCompressionRefusal;

  /// No description provided for @tlsAlps.
  ///
  /// In en, this message translates to:
  /// **'Application settings (ALPS)'**
  String get tlsAlps;

  /// No description provided for @tlsAlpsOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Not offered'**
  String get tlsAlpsOffDesc;

  /// No description provided for @tlsAlpsNew.
  ///
  /// In en, this message translates to:
  /// **'New codepoint'**
  String get tlsAlpsNew;

  /// No description provided for @tlsAlpsNewDesc.
  ///
  /// In en, this message translates to:
  /// **'As Chrome sends it now'**
  String get tlsAlpsNewDesc;

  /// No description provided for @tlsAlpsOld.
  ///
  /// In en, this message translates to:
  /// **'Old codepoint'**
  String get tlsAlpsOld;

  /// No description provided for @tlsAlpsOldDesc.
  ///
  /// In en, this message translates to:
  /// **'As Chrome 120 sent it'**
  String get tlsAlpsOldDesc;

  /// No description provided for @tlsServerPadding.
  ///
  /// In en, this message translates to:
  /// **'Server padding'**
  String get tlsServerPadding;

  /// No description provided for @tlsServerPaddingDesc.
  ///
  /// In en, this message translates to:
  /// **'Bytes of padding asked of the server, from 0 to 65535; Chrome asks for 6000. Left empty, none'**
  String get tlsServerPaddingDesc;

  /// No description provided for @tlsTrustAnchors.
  ///
  /// In en, this message translates to:
  /// **'Trust anchor IDs'**
  String get tlsTrustAnchors;

  /// No description provided for @tlsTrustAnchorsDesc.
  ///
  /// In en, this message translates to:
  /// **'Dotted IDs separated by \':\', such as 11129.9.1, as Chrome asks for its own. They change no certificate check'**
  String get tlsTrustAnchorsDesc;

  /// No description provided for @tlsTrustAnchorsRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write dotted numbers separated by \':\', such as 11129.9.1'**
  String get tlsTrustAnchorsRefusal;

  /// No description provided for @greaseSigalgs.
  ///
  /// In en, this message translates to:
  /// **'GREASE in signature algorithms'**
  String get greaseSigalgs;

  /// No description provided for @greaseSigalgsDesc.
  ///
  /// In en, this message translates to:
  /// **'A GREASE value first among them, as Chrome puts it'**
  String get greaseSigalgsDesc;

  /// No description provided for @echGrease.
  ///
  /// In en, this message translates to:
  /// **'Decoy ECH'**
  String get echGrease;

  /// No description provided for @echGreaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends an ECH extension that hides nothing when there is no ECH key, as Chrome and Firefox do'**
  String get echGreaseDesc;

  /// No description provided for @ocspStapling.
  ///
  /// In en, this message translates to:
  /// **'Ask for OCSP'**
  String get ocspStapling;

  /// No description provided for @ocspStaplingDesc.
  ///
  /// In en, this message translates to:
  /// **'The status_request extension Chrome sends'**
  String get ocspStaplingDesc;

  /// No description provided for @signedTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Ask for certificate timestamps'**
  String get signedTimestamps;

  /// No description provided for @signedTimestampsDesc.
  ///
  /// In en, this message translates to:
  /// **'The signed_certificate_timestamp extension Chrome sends'**
  String get signedTimestampsDesc;

  /// No description provided for @sessionTicket.
  ///
  /// In en, this message translates to:
  /// **'Session ticket'**
  String get sessionTicket;

  /// No description provided for @sessionTicketDesc.
  ///
  /// In en, this message translates to:
  /// **'The session_ticket extension Chrome sends'**
  String get sessionTicketDesc;

  /// No description provided for @shuffleExtensions.
  ///
  /// In en, this message translates to:
  /// **'Shuffle extensions'**
  String get shuffleExtensions;

  /// No description provided for @shuffleExtensionsDesc.
  ///
  /// In en, this message translates to:
  /// **'A new order on every handshake, as Chrome; off keeps one order, as Firefox, Python and Go'**
  String get shuffleExtensionsDesc;

  /// No description provided for @apiAddress.
  ///
  /// In en, this message translates to:
  /// **'WARP API address'**
  String get apiAddress;

  /// No description provided for @apiAddressDesc.
  ///
  /// In en, this message translates to:
  /// **'Where registration and key calls go: an IP address or a domain, with a port when it is not 443. The name api.cloudflareclient.com stays in the handshake. Leave empty to reach it directly'**
  String get apiAddressDesc;

  /// No description provided for @apiAddressRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter an IP address or a domain, with an optional port such as 188.114.97.6:443'**
  String get apiAddressRefusal;

  /// No description provided for @apiHost.
  ///
  /// In en, this message translates to:
  /// **'WARP API name'**
  String get apiHost;

  /// No description provided for @apiHostDesc.
  ///
  /// In en, this message translates to:
  /// **'The host name of the calls that register and renew keys, also sent in their handshake. Left empty, api.devices.cloudflare.com, then api.cloudflareclient.com when it gets no answer'**
  String get apiHostDesc;

  /// No description provided for @upstream.
  ///
  /// In en, this message translates to:
  /// **'Dial out through a proxy'**
  String get upstream;

  /// No description provided for @upstreamDesc.
  ///
  /// In en, this message translates to:
  /// **'A proxy already running on this device or your network that the core goes out through, such as socks5://127.0.0.1:1080. Psiphon and Tor use it too when no tunnel carries them'**
  String get upstreamDesc;

  /// No description provided for @dataCheck.
  ///
  /// In en, this message translates to:
  /// **'Check data really flows'**
  String get dataCheck;

  /// No description provided for @dataCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Do not say connected until real data has gone through'**
  String get dataCheckDesc;

  /// No description provided for @validateSeconds.
  ///
  /// In en, this message translates to:
  /// **'Check timeout'**
  String get validateSeconds;

  /// No description provided for @validateSecondsDesc.
  ///
  /// In en, this message translates to:
  /// **'How many seconds to wait before deciding the tunnel works'**
  String get validateSecondsDesc;

  /// No description provided for @reconnectSeconds.
  ///
  /// In en, this message translates to:
  /// **'Reconnect delay'**
  String get reconnectSeconds;

  /// No description provided for @reconnectSecondsDesc.
  ///
  /// In en, this message translates to:
  /// **'How long to wait after a drop before trying again'**
  String get reconnectSecondsDesc;

  /// No description provided for @wgKeepalive.
  ///
  /// In en, this message translates to:
  /// **'Keep-alive interval'**
  String get wgKeepalive;

  /// No description provided for @wgKeepaliveDesc.
  ///
  /// In en, this message translates to:
  /// **'Send a small packet every few seconds so the connection stays open'**
  String get wgKeepaliveDesc;

  /// No description provided for @wgProfileRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry other profiles'**
  String get wgProfileRetry;

  /// No description provided for @wgProfileRetryDesc.
  ///
  /// In en, this message translates to:
  /// **'Try other obfuscation profiles while scanning'**
  String get wgProfileRetryDesc;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get tabHome;

  /// No description provided for @slideToConnect.
  ///
  /// In en, this message translates to:
  /// **'Slide to connect'**
  String get slideToConnect;

  /// No description provided for @releaseToConnect.
  ///
  /// In en, this message translates to:
  /// **'Release to connect'**
  String get releaseToConnect;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'App repository'**
  String get aboutApp;

  /// No description provided for @aboutCoreRepo.
  ///
  /// In en, this message translates to:
  /// **'Core repository'**
  String get aboutCoreRepo;

  /// No description provided for @aboutCredits.
  ///
  /// In en, this message translates to:
  /// **'Built on'**
  String get aboutCredits;

  /// No description provided for @aboutFooter.
  ///
  /// In en, this message translates to:
  /// **'Oblivion is the app by bepass-org. The tunnel engine is Aether by Cluvex Studio.'**
  String get aboutFooter;

  /// No description provided for @connectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectAction;

  /// No description provided for @disconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// No description provided for @tunnelModeSection.
  ///
  /// In en, this message translates to:
  /// **'Tunnel device'**
  String get tunnelModeSection;

  /// No description provided for @tunnelInterface.
  ///
  /// In en, this message translates to:
  /// **'Interface name'**
  String get tunnelInterface;

  /// No description provided for @tunnelInterfaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Name of the virtual network card'**
  String get tunnelInterfaceDesc;

  /// No description provided for @tunnelMtu.
  ///
  /// In en, this message translates to:
  /// **'MTU'**
  String get tunnelMtu;

  /// No description provided for @tunnelMtuDesc.
  ///
  /// In en, this message translates to:
  /// **'Largest packet the tunnel carries whole. Between 1280 and 9000'**
  String get tunnelMtuDesc;

  /// No description provided for @tunnelMtuMeasured.
  ///
  /// In en, this message translates to:
  /// **'Measured path {path} bytes'**
  String tunnelMtuMeasured(String path);

  /// No description provided for @mtuOptimize.
  ///
  /// In en, this message translates to:
  /// **'Find the best MTU'**
  String get mtuOptimize;

  /// No description provided for @mtuOptimizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Measures your real connection and keeps the largest packet that survives it'**
  String get mtuOptimizeDesc;

  /// No description provided for @mtuOptimizeTitle.
  ///
  /// In en, this message translates to:
  /// **'MTU optimizer'**
  String get mtuOptimizeTitle;

  /// No description provided for @mtuOptimizeMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring your connection'**
  String get mtuOptimizeMeasuring;

  /// No description provided for @mtuOptimizeHint.
  ///
  /// In en, this message translates to:
  /// **'A handful of tiny probes go out to public servers. This takes a few seconds.'**
  String get mtuOptimizeHint;

  /// No description provided for @mtuOptimizeLink.
  ///
  /// In en, this message translates to:
  /// **'Local link'**
  String get mtuOptimizeLink;

  /// No description provided for @mtuOptimizePath.
  ///
  /// In en, this message translates to:
  /// **'Internet path'**
  String get mtuOptimizePath;

  /// No description provided for @mtuOptimizeOverhead.
  ///
  /// In en, this message translates to:
  /// **'Tunnel overhead'**
  String get mtuOptimizeOverhead;

  /// No description provided for @mtuOptimizeTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get mtuOptimizeTransport;

  /// No description provided for @mtuOptimizeResult.
  ///
  /// In en, this message translates to:
  /// **'Best MTU'**
  String get mtuOptimizeResult;

  /// No description provided for @mtuOptimizeCore.
  ///
  /// In en, this message translates to:
  /// **'Core packet size'**
  String get mtuOptimizeCore;

  /// No description provided for @mtuOptimizeApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get mtuOptimizeApply;

  /// No description provided for @mtuOptimizeRetry.
  ///
  /// In en, this message translates to:
  /// **'Measure again'**
  String get mtuOptimizeRetry;

  /// No description provided for @mtuOptimizeUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Your MTU is already the best value for this network'**
  String get mtuOptimizeUnchanged;

  /// No description provided for @mtuOptimizeNarrow.
  ///
  /// In en, this message translates to:
  /// **'This network only carries small packets, so the tunnel is set to match it'**
  String get mtuOptimizeNarrow;

  /// No description provided for @mtuOptimizeTight.
  ///
  /// In en, this message translates to:
  /// **'The path is too narrow even for the MASQUE handshake. Try HTTP/⁠2 or WireGuard if the tunnel will not come up.'**
  String get mtuOptimizeTight;

  /// No description provided for @mtuOptimizeBusy.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first, so the measurement sees your real network instead of the tunnel'**
  String get mtuOptimizeBusy;

  /// No description provided for @mtuOptimizeFailed.
  ///
  /// In en, this message translates to:
  /// **'The measurement did not finish'**
  String get mtuOptimizeFailed;

  /// No description provided for @mtuOptimizeFailedUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No probe came back. The network may be blocking UDP, or you are offline.'**
  String get mtuOptimizeFailedUnreachable;

  /// No description provided for @mtuOptimizeFailedDf.
  ///
  /// In en, this message translates to:
  /// **'This device would not send unfragmented probes, so the path cannot be measured here.'**
  String get mtuOptimizeFailedDf;

  /// No description provided for @mtuOptimizeFailedSocket.
  ///
  /// In en, this message translates to:
  /// **'The app could not open a socket for the measurement'**
  String get mtuOptimizeFailedSocket;

  /// No description provided for @mtuOptimizePartial.
  ///
  /// In en, this message translates to:
  /// **'The measurement ran out of time, so the value below is a safe lower bound'**
  String get mtuOptimizePartial;

  /// No description provided for @mtuRangeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between {min} and {max}'**
  String mtuRangeRefusal(String min, String max);

  /// No description provided for @portRangeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a port between {min} and {max}'**
  String portRangeRefusal(String min, String max);

  /// No description provided for @secondsRangeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of seconds between {min} and {max}'**
  String secondsRangeRefusal(String min, String max);

  /// No description provided for @numberRangeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}'**
  String numberRangeRefusal(String min, String max);

  /// No description provided for @dnsRefusal.
  ///
  /// In en, this message translates to:
  /// **'Enter one or two IP addresses'**
  String get dnsRefusal;

  /// No description provided for @settingsNeedReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect for this to take effect'**
  String get settingsNeedReconnect;

  /// No description provided for @reconnectNeeded.
  ///
  /// In en, this message translates to:
  /// **'Settings changed. Reconnect to use them.'**
  String get reconnectNeeded;

  /// No description provided for @reconnectAction.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnectAction;

  /// No description provided for @devNote.
  ///
  /// In en, this message translates to:
  /// **'Read the developer note'**
  String get devNote;

  /// No description provided for @devNoteDesc.
  ///
  /// In en, this message translates to:
  /// **'How to pick a protocol on a restricted network'**
  String get devNoteDesc;

  /// No description provided for @devNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note from the developer'**
  String get devNoteTitle;

  /// No description provided for @devNoteIntro.
  ///
  /// In en, this message translates to:
  /// **'On heavily filtered networks, and in Iran above all, MASQUE over HTTP/⁠3 rarely stays up. HTTP/⁠3 rides on QUIC, and QUIC is UDP, which is the first thing those networks throttle or drop. If your line is restricted, do not start there.'**
  String get devNoteIntro;

  /// No description provided for @devNoteHttp2Title.
  ///
  /// In en, this message translates to:
  /// **'Start with HTTP/⁠2'**
  String get devNoteHttp2Title;

  /// No description provided for @devNoteHttp2Body.
  ///
  /// In en, this message translates to:
  /// **'In WARP settings, set Connection type to HTTP/⁠2 over TCP. It looks like ordinary web traffic, and on a restricted line it is by far the steadiest choice.'**
  String get devNoteHttp2Body;

  /// No description provided for @devNoteWireGuardTitle.
  ///
  /// In en, this message translates to:
  /// **'Or use WireGuard'**
  String get devNoteWireGuardTitle;

  /// No description provided for @devNoteWireGuardBody.
  ///
  /// In en, this message translates to:
  /// **'Set Protocol to WireGuard. Mind the scanner: on Balanced the search takes a while, so give it time before you decide it failed. If you want a result quickly, set Scan mode to Turbo.'**
  String get devNoteWireGuardBody;

  /// No description provided for @devNoteGoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Gool gives a foreign address'**
  String get devNoteGoolTitle;

  /// No description provided for @devNoteGoolBody.
  ///
  /// In en, this message translates to:
  /// **'Gool now carries WireGuard inside MASQUE. The WireGuard hop is dialled from inside WARP through a public NAT64, so it comes out in that NAT64\'s country instead of Iran. It follows the connection type you pick, so on a restricted line use it over HTTP/⁠2. The older WARP inside WARP is still in the list as Classic Gool.'**
  String get devNoteGoolBody;

  /// No description provided for @devNoteDismiss.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get devNoteDismiss;

  /// No description provided for @tunnelDeviceState.
  ///
  /// In en, this message translates to:
  /// **'Device state'**
  String get tunnelDeviceState;

  /// No description provided for @tunnelDeviceEmbedded.
  ///
  /// In en, this message translates to:
  /// **'Embedded'**
  String get tunnelDeviceEmbedded;

  /// No description provided for @tunnelDeviceMissing.
  ///
  /// In en, this message translates to:
  /// **'Not embedded'**
  String get tunnelDeviceMissing;

  /// No description provided for @tunnelNeedsPrivileges.
  ///
  /// In en, this message translates to:
  /// **'Needs elevated privileges'**
  String get tunnelNeedsPrivileges;

  /// No description provided for @tunnelReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get tunnelReady;

  /// No description provided for @tunnelModeActive.
  ///
  /// In en, this message translates to:
  /// **'Full device tunnel'**
  String get tunnelModeActive;

  /// No description provided for @tunnelModeProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy only'**
  String get tunnelModeProxy;

  /// No description provided for @logsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get logsAll;

  /// No description provided for @logsSourceAether.
  ///
  /// In en, this message translates to:
  /// **'Aether'**
  String get logsSourceAether;

  /// No description provided for @logsSourceHev.
  ///
  /// In en, this message translates to:
  /// **'Tunnel'**
  String get logsSourceHev;

  /// No description provided for @logsFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get logsFilterEmpty;

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get logsCopied;

  /// No description provided for @introSlogan.
  ///
  /// In en, this message translates to:
  /// **'Free Internet for All, or No One'**
  String get introSlogan;

  /// No description provided for @trayShow.
  ///
  /// In en, this message translates to:
  /// **'Show Oblivion'**
  String get trayShow;

  /// No description provided for @trayHide.
  ///
  /// In en, this message translates to:
  /// **'Hide to tray'**
  String get trayHide;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayStageIdle.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get trayStageIdle;

  /// No description provided for @trayStageBusy.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get trayStageBusy;

  /// No description provided for @trayStageActive.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get trayStageActive;

  /// No description provided for @transportUdp.
  ///
  /// In en, this message translates to:
  /// **'UDP'**
  String get transportUdp;

  /// No description provided for @transportWiw.
  ///
  /// In en, this message translates to:
  /// **'WARP in WARP'**
  String get transportWiw;

  /// No description provided for @dnsOverride.
  ///
  /// In en, this message translates to:
  /// **'Tunnel the resolver'**
  String get dnsOverride;

  /// No description provided for @dnsOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends DNS through the tunnel instead of your ISP resolver'**
  String get dnsOverrideDesc;

  /// No description provided for @dnsServers.
  ///
  /// In en, this message translates to:
  /// **'Resolver addresses'**
  String get dnsServers;

  /// No description provided for @dnsServersDesc.
  ///
  /// In en, this message translates to:
  /// **'Used while the tunnel is up'**
  String get dnsServersDesc;

  /// No description provided for @switchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get switchOff;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'Secure'**
  String get switchOn;

  /// No description provided for @chipFullTunnel.
  ///
  /// In en, this message translates to:
  /// **'Full tunnel'**
  String get chipFullTunnel;

  /// No description provided for @chipProxyOnly.
  ///
  /// In en, this message translates to:
  /// **'Proxy only'**
  String get chipProxyOnly;

  /// No description provided for @chipNotProtected.
  ///
  /// In en, this message translates to:
  /// **'Not protected'**
  String get chipNotProtected;

  /// No description provided for @trafficUnprotected.
  ///
  /// In en, this message translates to:
  /// **'your traffic is not protected'**
  String get trafficUnprotected;

  /// No description provided for @sinceLabel.
  ///
  /// In en, this message translates to:
  /// **'since {time}'**
  String sinceLabel(String time);

  /// No description provided for @exitNode.
  ///
  /// In en, this message translates to:
  /// **'Exit node'**
  String get exitNode;

  /// No description provided for @gatewayLabel.
  ///
  /// In en, this message translates to:
  /// **'Gateway'**
  String get gatewayLabel;

  /// No description provided for @gatewayAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Aether picks the fastest clean edge'**
  String get gatewayAutoHint;

  /// No description provided for @metricDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get metricDownload;

  /// No description provided for @metricUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get metricUpload;

  /// No description provided for @metricSocks.
  ///
  /// In en, this message translates to:
  /// **'SOCKS5'**
  String get metricSocks;

  /// No description provided for @unitPort.
  ///
  /// In en, this message translates to:
  /// **'port'**
  String get unitPort;

  /// No description provided for @mapYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get mapYou;

  /// No description provided for @mapExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get mapExit;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aether core · {version}'**
  String settingsSubtitle(String version);

  /// No description provided for @fullTunnelDesc.
  ///
  /// In en, this message translates to:
  /// **'Route every app, not just the SOCKS5 port'**
  String get fullTunnelDesc;

  /// No description provided for @sectionDeviceTunnel.
  ///
  /// In en, this message translates to:
  /// **'Device tunnel'**
  String get sectionDeviceTunnel;

  /// No description provided for @sectionDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get sectionDevice;

  /// No description provided for @logsLive.
  ///
  /// In en, this message translates to:
  /// **'live from the core'**
  String get logsLive;

  /// No description provided for @aboutInMemory.
  ///
  /// In en, this message translates to:
  /// **'In memory of'**
  String get aboutInMemory;

  /// No description provided for @aboutHev.
  ///
  /// In en, this message translates to:
  /// **'hev-socks5-tunnel'**
  String get aboutHev;

  /// No description provided for @aboutHevDesc.
  ///
  /// In en, this message translates to:
  /// **'the tun device that carries your packets'**
  String get aboutHevDesc;

  /// No description provided for @aboutAppSummary.
  ///
  /// In en, this message translates to:
  /// **'app {app} · core aether {core}'**
  String aboutAppSummary(String app, String core);

  /// No description provided for @introHeadline.
  ///
  /// In en, this message translates to:
  /// **'Private by default'**
  String get introHeadline;

  /// No description provided for @introBody.
  ///
  /// In en, this message translates to:
  /// **'Oblivion routes your traffic through the Aether core, so the network you are on cannot read or shape it.'**
  String get introBody;

  /// No description provided for @introFeatureTunnelTitle.
  ///
  /// In en, this message translates to:
  /// **'MASQUE over QUIC'**
  String get introFeatureTunnelTitle;

  /// No description provided for @introFeatureTunnelBody.
  ///
  /// In en, this message translates to:
  /// **'A tunnel that looks like ordinary HTTPS traffic.'**
  String get introFeatureTunnelBody;

  /// No description provided for @introFeatureAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to sign up for'**
  String get introFeatureAccountTitle;

  /// No description provided for @introFeatureAccountBody.
  ///
  /// In en, this message translates to:
  /// **'A dedicated identity is provisioned on first launch.'**
  String get introFeatureAccountBody;

  /// No description provided for @introFeatureControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what goes through'**
  String get introFeatureControlTitle;

  /// No description provided for @introFeatureControlBody.
  ///
  /// In en, this message translates to:
  /// **'Split tunnel, custom resolver, per protocol control.'**
  String get introFeatureControlBody;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// No description provided for @introFooter.
  ///
  /// In en, this message translates to:
  /// **'Free and open source · GPL-3.0'**
  String get introFooter;

  /// No description provided for @splitHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apps listed here bypass the tunnel entirely'**
  String get splitHeaderSubtitle;

  /// No description provided for @splitBypassCount.
  ///
  /// In en, this message translates to:
  /// **'{count} apps bypass the tunnel'**
  String splitBypassCount(String count);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @geoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'location could not be detected'**
  String get geoUnavailable;

  /// No description provided for @routingMode.
  ///
  /// In en, this message translates to:
  /// **'Routing mode'**
  String get routingMode;

  /// No description provided for @routingSocks.
  ///
  /// In en, this message translates to:
  /// **'Proxy only'**
  String get routingSocks;

  /// No description provided for @routingSocksDesc.
  ///
  /// In en, this message translates to:
  /// **'Only apps you point at the local SOCKS5 or HTTP proxy go through the tunnel'**
  String get routingSocksDesc;

  /// No description provided for @routingSystem.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get routingSystem;

  /// No description provided for @routingSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Sets the desktop proxy for every app, no admin rights needed'**
  String get routingSystemDesc;

  /// No description provided for @routingTunnelDesc.
  ///
  /// In en, this message translates to:
  /// **'Routes every packet of the device, needs administrator rights'**
  String get routingTunnelDesc;

  /// No description provided for @chipSystemProxy.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get chipSystemProxy;

  /// No description provided for @chipSocksOnly.
  ///
  /// In en, this message translates to:
  /// **'Proxy only'**
  String get chipSocksOnly;

  /// No description provided for @scannerOff.
  ///
  /// In en, this message translates to:
  /// **'Scanner off, your gateway is used directly'**
  String get scannerOff;

  /// No description provided for @endpointManualHint.
  ///
  /// In en, this message translates to:
  /// **'Set a gateway to skip scanning entirely'**
  String get endpointManualHint;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Tunnel status'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the tunnel is up and lets you disconnect'**
  String get notificationChannelDesc;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Oblivion needs a notification to keep the tunnel alive in the background'**
  String get notificationPermissionBody;

  /// No description provided for @corePsiphon.
  ///
  /// In en, this message translates to:
  /// **'Psiphon'**
  String get corePsiphon;

  /// No description provided for @corePsiphonDesc.
  ///
  /// In en, this message translates to:
  /// **'Psiphon network with CDN fronting'**
  String get corePsiphonDesc;

  /// No description provided for @coreChainDesc.
  ///
  /// In en, this message translates to:
  /// **'You, WARP, Psiphon, the internet. The exit is Psiphon, and a network that blocks Psiphon never sees it'**
  String get coreChainDesc;

  /// No description provided for @corePsiphonReverseDesc.
  ///
  /// In en, this message translates to:
  /// **'You, Psiphon, WARP, the internet. The exit is WARP, reached from a Psiphon exit, and your network never sees WARP'**
  String get corePsiphonReverseDesc;

  /// No description provided for @coreTor.
  ///
  /// In en, this message translates to:
  /// **'Tor'**
  String get coreTor;

  /// No description provided for @coreTorDesc.
  ///
  /// In en, this message translates to:
  /// **'Plain Tor, with no tunnel underneath'**
  String get coreTorDesc;

  /// No description provided for @coreTorChainDesc.
  ///
  /// In en, this message translates to:
  /// **'You, WARP, Tor, the internet. The exit is Tor, and a network that blocks Tor never sees it'**
  String get coreTorChainDesc;

  /// No description provided for @coreTorReverseDesc.
  ///
  /// In en, this message translates to:
  /// **'You, Tor, WARP, the internet. The exit is WARP, reached from a Tor exit, and your network never sees WARP'**
  String get coreTorReverseDesc;

  /// No description provided for @chainNeedsTcp.
  ///
  /// In en, this message translates to:
  /// **'Chained through Aether, so Psiphon keeps to its TCP protocols.'**
  String get chainNeedsTcp;

  /// No description provided for @psiphonSettings.
  ///
  /// In en, this message translates to:
  /// **'Psiphon'**
  String get psiphonSettings;

  /// No description provided for @psiphonCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get psiphonCountry;

  /// No description provided for @psiphonCountryAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get psiphonCountryAuto;

  /// No description provided for @psiphonCountryDesc.
  ///
  /// In en, this message translates to:
  /// **'Where traffic leaves the Psiphon network'**
  String get psiphonCountryDesc;

  /// No description provided for @psiphonMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get psiphonMode;

  /// No description provided for @psiphonModeCdn.
  ///
  /// In en, this message translates to:
  /// **'CDN fronting'**
  String get psiphonModeCdn;

  /// No description provided for @psiphonModeCdnDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach servers through CDN edges'**
  String get psiphonModeCdnDesc;

  /// No description provided for @psiphonModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get psiphonModeAuto;

  /// No description provided for @psiphonModeAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Let Psiphon pick any protocol it can reach'**
  String get psiphonModeAutoDesc;

  /// No description provided for @psiphonModeDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get psiphonModeDirect;

  /// No description provided for @psiphonModeDirectDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect straight to Psiphon servers'**
  String get psiphonModeDirectDesc;

  /// No description provided for @psiphonCdnFronting.
  ///
  /// In en, this message translates to:
  /// **'CDN fronting'**
  String get psiphonCdnFronting;

  /// No description provided for @psiphonCdnIps.
  ///
  /// In en, this message translates to:
  /// **'Edge addresses'**
  String get psiphonCdnIps;

  /// No description provided for @psiphonCdnIpsDesc.
  ///
  /// In en, this message translates to:
  /// **'Extra IPv4 addresses or CIDR ranges to scan, one per line'**
  String get psiphonCdnIpsDesc;

  /// No description provided for @psiphonCdnSni.
  ///
  /// In en, this message translates to:
  /// **'SNI names'**
  String get psiphonCdnSni;

  /// No description provided for @psiphonCdnSniDesc.
  ///
  /// In en, this message translates to:
  /// **'Names to present to your edge addresses, one per line. Used only with edge addresses'**
  String get psiphonCdnSniDesc;

  /// No description provided for @psiphonCdnSets.
  ///
  /// In en, this message translates to:
  /// **'Built-in edge lists'**
  String get psiphonCdnSets;

  /// No description provided for @psiphonCdnSetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Which of Psiphon\'s own CDN lists the fronting scan tries, after your own edge addresses. With none picked it tries every list, or only your addresses when you gave some'**
  String get psiphonCdnSetsDesc;

  /// No description provided for @psiphonCdnSetsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get psiphonCdnSetsAll;

  /// No description provided for @psiphonCdnSetsNone.
  ///
  /// In en, this message translates to:
  /// **'Your addresses only'**
  String get psiphonCdnSetsNone;

  /// No description provided for @psiphonBundledList.
  ///
  /// In en, this message translates to:
  /// **'Start from the bundled server list'**
  String get psiphonBundledList;

  /// No description provided for @psiphonBundledListDesc.
  ///
  /// In en, this message translates to:
  /// **'Psiphon starts with the servers shipped with the app, so the first connection does not wait for a server list download'**
  String get psiphonBundledListDesc;

  /// No description provided for @psiphonClearData.
  ///
  /// In en, this message translates to:
  /// **'Clear Psiphon data'**
  String get psiphonClearData;

  /// No description provided for @psiphonClearDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Forget the servers and exit countries Psiphon has learned. It starts again from the bundled list or a fresh download'**
  String get psiphonClearDataDesc;

  /// No description provided for @psiphonClearDataBusy.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first; the running connection uses this data'**
  String get psiphonClearDataBusy;

  /// No description provided for @psiphonClearDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Psiphon will forget the servers and exit countries it has learned. Continue?'**
  String get psiphonClearDataConfirm;

  /// No description provided for @psiphonDataCleared.
  ///
  /// In en, this message translates to:
  /// **'Psiphon data cleared'**
  String get psiphonDataCleared;

  /// No description provided for @psiphonDataNotCleared.
  ///
  /// In en, this message translates to:
  /// **'Psiphon data could not be cleared'**
  String get psiphonDataNotCleared;

  /// No description provided for @psiphonUnprovisioned.
  ///
  /// In en, this message translates to:
  /// **'This build carries no Psiphon credentials, so the Psiphon core cannot connect'**
  String get psiphonUnprovisioned;

  /// No description provided for @psiphonNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Psiphon settings apply only when the Psiphon core is selected'**
  String get psiphonNotAvailable;

  /// No description provided for @fastFirstConnect.
  ///
  /// In en, this message translates to:
  /// **'Fast first connect'**
  String get fastFirstConnect;

  /// No description provided for @fastFirstConnectDesc.
  ///
  /// In en, this message translates to:
  /// **'Try a plain connection first, then fall back to obfuscation'**
  String get fastFirstConnectDesc;

  /// No description provided for @protocolMim.
  ///
  /// In en, this message translates to:
  /// **'MASQUE-in-MASQUE'**
  String get protocolMim;

  /// No description provided for @protocolMimDesc.
  ///
  /// In en, this message translates to:
  /// **'Two MASQUE hops, for an exit address in a different range'**
  String get protocolMimDesc;

  /// No description provided for @sectionWarp.
  ///
  /// In en, this message translates to:
  /// **'WARP'**
  String get sectionWarp;

  /// No description provided for @masqueServer.
  ///
  /// In en, this message translates to:
  /// **'MASQUE server'**
  String get masqueServer;

  /// No description provided for @protocolRunsAsMasque.
  ///
  /// In en, this message translates to:
  /// **'With {engine} → WARP, WARP is reached over HTTP/⁠2, so this protocol connects as MASQUE'**
  String protocolRunsAsMasque(String engine);

  /// No description provided for @placeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get placeOff;

  /// No description provided for @placePsiphonOffDesc.
  ///
  /// In en, this message translates to:
  /// **'WARP alone, without Psiphon'**
  String get placePsiphonOffDesc;

  /// No description provided for @placeTorOffDesc.
  ///
  /// In en, this message translates to:
  /// **'WARP alone, without Tor'**
  String get placeTorOffDesc;

  /// No description provided for @placePsiphonChain.
  ///
  /// In en, this message translates to:
  /// **'WARP → Psiphon'**
  String get placePsiphonChain;

  /// No description provided for @placePsiphonReverse.
  ///
  /// In en, this message translates to:
  /// **'Psiphon → WARP'**
  String get placePsiphonReverse;

  /// No description provided for @placePsiphonOnly.
  ///
  /// In en, this message translates to:
  /// **'Psiphon only'**
  String get placePsiphonOnly;

  /// No description provided for @placeTorChain.
  ///
  /// In en, this message translates to:
  /// **'WARP → Tor'**
  String get placeTorChain;

  /// No description provided for @placeTorReverse.
  ///
  /// In en, this message translates to:
  /// **'Tor → WARP'**
  String get placeTorReverse;

  /// No description provided for @placeTorOnly.
  ///
  /// In en, this message translates to:
  /// **'Tor only'**
  String get placeTorOnly;

  /// No description provided for @placeTurnsOff.
  ///
  /// In en, this message translates to:
  /// **'{engine} turns off: the two work together only with one inside WARP and the other around it'**
  String placeTurnsOff(String engine);

  /// No description provided for @psiphonDetails.
  ///
  /// In en, this message translates to:
  /// **'Psiphon settings'**
  String get psiphonDetails;

  /// No description provided for @scanVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get scanVerified;

  /// No description provided for @scanVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Only edges measured to answer, never a guessed neighbour'**
  String get scanVerifiedDesc;

  /// No description provided for @obfuscationFirewall.
  ///
  /// In en, this message translates to:
  /// **'Firewall'**
  String get obfuscationFirewall;

  /// No description provided for @obfuscationFirewallDesc.
  ///
  /// In en, this message translates to:
  /// **'The MASQUE default, tuned for a filtering firewall'**
  String get obfuscationFirewallDesc;

  /// No description provided for @obfuscationGfw.
  ///
  /// In en, this message translates to:
  /// **'GFW'**
  String get obfuscationGfw;

  /// No description provided for @obfuscationGfwDesc.
  ///
  /// In en, this message translates to:
  /// **'The loudest profile, for when nothing else gets through'**
  String get obfuscationGfwDesc;

  /// No description provided for @torRelaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Bridge source'**
  String get torRelaysTitle;

  /// No description provided for @torRelaysDesc.
  ///
  /// In en, this message translates to:
  /// **'Where bridges come from when the network blocks Tor'**
  String get torRelaysDesc;

  /// No description provided for @torRelaysAuto.
  ///
  /// In en, this message translates to:
  /// **'BridgeDB and relays'**
  String get torRelaysAuto;

  /// No description provided for @torRelaysOnly.
  ///
  /// In en, this message translates to:
  /// **'Relays only'**
  String get torRelaysOnly;

  /// No description provided for @torRelaysOff.
  ///
  /// In en, this message translates to:
  /// **'BridgeDB only'**
  String get torRelaysOff;

  /// No description provided for @torRelayPorts.
  ///
  /// In en, this message translates to:
  /// **'Relay ports'**
  String get torRelayPorts;

  /// No description provided for @torRelayPortsWeb.
  ///
  /// In en, this message translates to:
  /// **'Web ports'**
  String get torRelayPortsWeb;

  /// No description provided for @torRelayPortsWebDesc.
  ///
  /// In en, this message translates to:
  /// **'Only relays on 80 and 443, the ports strict firewalls tend to leave open'**
  String get torRelayPortsWebDesc;

  /// No description provided for @torRelayPortsAny.
  ///
  /// In en, this message translates to:
  /// **'Any port'**
  String get torRelayPortsAny;

  /// No description provided for @torRelayPortsAnyDesc.
  ///
  /// In en, this message translates to:
  /// **'Every relay, whatever port it is on'**
  String get torRelayPortsAnyDesc;

  /// No description provided for @torBridges.
  ///
  /// In en, this message translates to:
  /// **'Bridges'**
  String get torBridges;

  /// No description provided for @torBridgesDesc.
  ///
  /// In en, this message translates to:
  /// **'When Tor turns to bridges, which hide it from a network that blocks it'**
  String get torBridgesDesc;

  /// No description provided for @torBridgesAuto.
  ///
  /// In en, this message translates to:
  /// **'When Tor is blocked'**
  String get torBridgesAuto;

  /// No description provided for @torBridgesFirst.
  ///
  /// In en, this message translates to:
  /// **'From the start'**
  String get torBridgesFirst;

  /// No description provided for @torBridgesNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get torBridgesNever;

  /// No description provided for @torBridgesOwn.
  ///
  /// In en, this message translates to:
  /// **'My own bridge lines'**
  String get torBridgesOwn;

  /// No description provided for @torBridgeLines.
  ///
  /// In en, this message translates to:
  /// **'Bridge lines'**
  String get torBridgeLines;

  /// No description provided for @torBridgeLinesDesc.
  ///
  /// In en, this message translates to:
  /// **'One per line, as in torrc: obfs4 1.2.3.4:443 FINGERPRINT cert=… iat-mode=0'**
  String get torBridgeLinesDesc;

  /// No description provided for @torBridgeLinesRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write at least one bridge line'**
  String get torBridgeLinesRefusal;

  /// No description provided for @exitLocTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit country'**
  String get exitLocTitle;

  /// No description provided for @exitLocDesc.
  ///
  /// In en, this message translates to:
  /// **'Refuse a tunnel that comes out in a country you do not want, and reconnect. Leave empty to accept any'**
  String get exitLocDesc;

  /// No description provided for @exitLocHint.
  ///
  /// In en, this message translates to:
  /// **'!IR,AZ,RU'**
  String get exitLocHint;

  /// No description provided for @exitLocRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write two-letter country codes separated by commas, with a ! in front to refuse them, such as !IR,RU or DE,NL'**
  String get exitLocRefusal;

  /// No description provided for @findGateway.
  ///
  /// In en, this message translates to:
  /// **'Find a gateway'**
  String get findGateway;

  /// No description provided for @findGatewayDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan once now and keep the best gateway, so later connections skip the scan'**
  String get findGatewayDesc;

  /// No description provided for @findGatewayRunning.
  ///
  /// In en, this message translates to:
  /// **'Looking for a gateway that answers on this network. This can take a few minutes'**
  String get findGatewayRunning;

  /// No description provided for @gatewayFound.
  ///
  /// In en, this message translates to:
  /// **'Found {gateway}. It is now the gateway in your settings'**
  String gatewayFound(String gateway);

  /// No description provided for @gatewayNotFound.
  ///
  /// In en, this message translates to:
  /// **'No gateway was found. {reason}'**
  String gatewayNotFound(String reason);

  /// No description provided for @jobsNeedDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first; the running connection uses the same keys'**
  String get jobsNeedDisconnect;

  /// No description provided for @activeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get activeModeLabel;

  /// No description provided for @apiSni.
  ///
  /// In en, this message translates to:
  /// **'WARP API server name'**
  String get apiSni;

  /// No description provided for @apiSniDesc.
  ///
  /// In en, this message translates to:
  /// **'The name the ClientHello of the WARP API calls sends; with ECH, the name inside the encrypted hello. Empty means the API name. Cloudflare refuses a server name that differs from the API name'**
  String get apiSniDesc;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @coreCommand.
  ///
  /// In en, this message translates to:
  /// **'Aether command'**
  String get coreCommand;

  /// No description provided for @coreCommandDesc.
  ///
  /// In en, this message translates to:
  /// **'Built from your settings. Edit it to run a command of your own; your settings then stop changing it, except ports, routing and DNS, which still come from the app'**
  String get coreCommandDesc;

  /// No description provided for @coreCommandEdited.
  ///
  /// In en, this message translates to:
  /// **'Your own command runs; changes to the settings do not reach it'**
  String get coreCommandEdited;

  /// No description provided for @coreCommandEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write the core\'s options after aether'**
  String get coreCommandEmpty;

  /// No description provided for @coreCommandHttpProxy.
  ///
  /// In en, this message translates to:
  /// **'Keep --http-proxy {address}; the app finds the exit country through it'**
  String coreCommandHttpProxy(String address);

  /// No description provided for @coreCommandListener.
  ///
  /// In en, this message translates to:
  /// **'Keep --bind {address}; the app connects to the core there'**
  String coreCommandListener(String address);

  /// No description provided for @coreCommandQuotes.
  ///
  /// In en, this message translates to:
  /// **'A quotation mark is left open'**
  String get coreCommandQuotes;

  /// No description provided for @coreCommandRowDesc.
  ///
  /// In en, this message translates to:
  /// **'See the exact command the app runs, or write your own'**
  String get coreCommandRowDesc;

  /// No description provided for @coreCommandStale.
  ///
  /// In en, this message translates to:
  /// **'Your command no longer matches the app\'s ports, so the command built from the settings runs instead'**
  String get coreCommandStale;

  /// No description provided for @coreCommandUseSettings.
  ///
  /// In en, this message translates to:
  /// **'Use the settings'**
  String get coreCommandUseSettings;

  /// No description provided for @errorApp.
  ///
  /// In en, this message translates to:
  /// **'App error'**
  String get errorApp;

  /// No description provided for @errorsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear errors'**
  String get errorsClear;

  /// No description provided for @errorsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove every saved error?'**
  String get errorsClearConfirm;

  /// No description provided for @errorsDesc.
  ///
  /// In en, this message translates to:
  /// **'App errors and tunnel stops are kept here, even after the app closes'**
  String get errorsDesc;

  /// No description provided for @errorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has gone wrong so far'**
  String get errorsEmpty;

  /// No description provided for @errorsTab.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errorsTab;

  /// No description provided for @errorTunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel stopped'**
  String get errorTunnel;

  /// No description provided for @fingerprintChrome120.
  ///
  /// In en, this message translates to:
  /// **'Chrome 120'**
  String get fingerprintChrome120;

  /// No description provided for @fingerprintChrome120Desc.
  ///
  /// In en, this message translates to:
  /// **'Chrome before post-quantum keys: a smaller hello that fits in one packet'**
  String get fingerprintChrome120Desc;

  /// No description provided for @fingerprintChromeDesc.
  ///
  /// In en, this message translates to:
  /// **'Chrome as it ships today, with post-quantum key exchange'**
  String get fingerprintChromeDesc;

  /// No description provided for @fingerprintFirefoxDesc.
  ///
  /// In en, this message translates to:
  /// **'Firefox\'s hello, without GREASE'**
  String get fingerprintFirefoxDesc;

  /// No description provided for @fingerprintGoDesc.
  ///
  /// In en, this message translates to:
  /// **'The TLS of programs written in Go'**
  String get fingerprintGoDesc;

  /// No description provided for @fingerprintSemiPythonDesc.
  ///
  /// In en, this message translates to:
  /// **'Close to Python\'s TLS, as scripts and tools send it'**
  String get fingerprintSemiPythonDesc;

  /// No description provided for @fragmentDelayDesc.
  ///
  /// In en, this message translates to:
  /// **'Milliseconds between pieces: a number or a range, from 0 to 1000. Default: 2 to 10'**
  String get fragmentDelayDesc;

  /// No description provided for @fragmentDelayRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write a number or a range such as 2-10, from 0 to 1000'**
  String get fragmentDelayRefusal;

  /// No description provided for @fragmentSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Bytes in each piece: a number or a range, from 1 to 4096. Default: 8 to 16'**
  String get fragmentSizeDesc;

  /// No description provided for @fragmentSizeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write a number or a range such as 16-32, from 1 to 4096'**
  String get fragmentSizeRefusal;

  /// No description provided for @gatewayServerNameMoved.
  ///
  /// In en, this message translates to:
  /// **'The gateways answered only to {name}, so it now comes first among the MASQUE server names.'**
  String gatewayServerNameMoved(String name);

  /// No description provided for @keyGoolHop.
  ///
  /// In en, this message translates to:
  /// **'WireGuard inside MASQUE'**
  String get keyGoolHop;

  /// No description provided for @keyIdentityLine.
  ///
  /// In en, this message translates to:
  /// **'{kind}: device {device}, IPv4 {ipv4}, IPv6 {ipv6}'**
  String keyIdentityLine(String kind, String device, String ipv4, String ipv6);

  /// No description provided for @keyInnerHop.
  ///
  /// In en, this message translates to:
  /// **'{kind}, inner hop'**
  String keyInnerHop(String kind);

  /// No description provided for @logFilterErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors only'**
  String get logFilterErrors;

  /// No description provided for @logFilterEverything.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get logFilterEverything;

  /// No description provided for @logFilterInfo.
  ///
  /// In en, this message translates to:
  /// **'Info and above'**
  String get logFilterInfo;

  /// No description provided for @logFilterLevel.
  ///
  /// In en, this message translates to:
  /// **'Lines to show'**
  String get logFilterLevel;

  /// No description provided for @logFilterWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings and errors'**
  String get logFilterWarnings;

  /// No description provided for @logHideAddresses.
  ///
  /// In en, this message translates to:
  /// **'Hide addresses'**
  String get logHideAddresses;

  /// No description provided for @logHideAddressesDesc.
  ///
  /// In en, this message translates to:
  /// **'Masks IP addresses, emails and device details on screen and in what you copy or share'**
  String get logHideAddressesDesc;

  /// No description provided for @logJumpLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest line'**
  String get logJumpLatest;

  /// No description provided for @logJumpTop.
  ///
  /// In en, this message translates to:
  /// **'First line'**
  String get logJumpTop;

  /// No description provided for @logLimit.
  ///
  /// In en, this message translates to:
  /// **'Lines kept'**
  String get logLimit;

  /// No description provided for @logLimitAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic ({count})'**
  String logLimitAuto(int count);

  /// No description provided for @logLimitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} lines'**
  String logLimitCount(int count);

  /// No description provided for @logLimitDesc.
  ///
  /// In en, this message translates to:
  /// **'Older lines are dropped past this number. Automatic keeps fewer on devices with little memory'**
  String get logLimitDesc;

  /// No description provided for @logLineCopied.
  ///
  /// In en, this message translates to:
  /// **'Line copied'**
  String get logLineCopied;

  /// No description provided for @logNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved'**
  String get logNotSaved;

  /// No description provided for @logOptions.
  ///
  /// In en, this message translates to:
  /// **'Log options'**
  String get logOptions;

  /// No description provided for @logSave.
  ///
  /// In en, this message translates to:
  /// **'Save to file'**
  String get logSave;

  /// No description provided for @logSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String logSaved(String path);

  /// No description provided for @logsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove every log line, including the ones kept on the device?'**
  String get logsClearConfirm;

  /// No description provided for @logShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get logShare;

  /// No description provided for @logsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No line matches the filters'**
  String get logsNoMatch;

  /// No description provided for @logSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get logSourceAll;

  /// No description provided for @logSourceApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get logSourceApp;

  /// No description provided for @logSourceCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get logSourceCore;

  /// No description provided for @logSourceTunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel'**
  String get logSourceTunnel;

  /// No description provided for @logTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get logTime;

  /// No description provided for @logTimeFull.
  ///
  /// In en, this message translates to:
  /// **'Full date and time'**
  String get logTimeFull;

  /// No description provided for @logTimeHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get logTimeHidden;

  /// No description provided for @logTimeShort.
  ///
  /// In en, this message translates to:
  /// **'Clock time'**
  String get logTimeShort;

  /// No description provided for @masqueSniRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write domain names such as www.cloudflare.com, separated by commas'**
  String get masqueSniRefusal;

  /// No description provided for @ownValue.
  ///
  /// In en, this message translates to:
  /// **'Your own…'**
  String get ownValue;

  /// No description provided for @psiphonHelperDesc.
  ///
  /// In en, this message translates to:
  /// **'Psiphon in {country} only makes the handshake. These settings apply to it; the exit follows the handshake setting'**
  String psiphonHelperDesc(String country);

  /// No description provided for @psiphonHelperTitle.
  ///
  /// In en, this message translates to:
  /// **'Psiphon for the handshake'**
  String get psiphonHelperTitle;

  /// No description provided for @psiphonTactics.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get psiphonTactics;

  /// No description provided for @psiphonTacticsAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'The core\'s choice: off, since Psiphon runs behind it here'**
  String get psiphonTacticsAutoDesc;

  /// No description provided for @psiphonTacticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Settings Psiphon fetches for your network before it connects'**
  String get psiphonTacticsDesc;

  /// No description provided for @psiphonTacticsOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect with Psiphon\'s built-in settings only'**
  String get psiphonTacticsOffDesc;

  /// No description provided for @psiphonTacticsOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Fetch them first; this can help on a heavily filtered network but takes longer'**
  String get psiphonTacticsOnDesc;

  /// No description provided for @tlsDetailsPresetNote.
  ///
  /// In en, this message translates to:
  /// **'These are the values of {name}. Change any of them and the fingerprint becomes Custom.'**
  String tlsDetailsPresetNote(String name);

  /// No description provided for @valueOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get valueOn;

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsValue(int seconds);

  /// No description provided for @versionMissing.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get versionMissing;

  /// No description provided for @sectionXray.
  ///
  /// In en, this message translates to:
  /// **'Xray'**
  String get sectionXray;

  /// No description provided for @sectionConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get sectionConnection;

  /// No description provided for @connectionMethod.
  ///
  /// In en, this message translates to:
  /// **'Connection method'**
  String get connectionMethod;

  /// No description provided for @methodWarpDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare WARP through the Aether core. You can combine it with Psiphon or Tor'**
  String get methodWarpDesc;

  /// No description provided for @methodXrayDesc.
  ///
  /// In en, this message translates to:
  /// **'Your own VLESS, VMess, Trojan or Shadowsocks server, from a share link'**
  String get methodXrayDesc;

  /// No description provided for @methodNeedsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first to change it'**
  String get methodNeedsDisconnect;

  /// No description provided for @warpSettings.
  ///
  /// In en, this message translates to:
  /// **'WARP settings'**
  String get warpSettings;

  /// No description provided for @torSettings.
  ///
  /// In en, this message translates to:
  /// **'Tor settings'**
  String get torSettings;

  /// No description provided for @xraySettings.
  ///
  /// In en, this message translates to:
  /// **'Xray settings'**
  String get xraySettings;

  /// No description provided for @sectionChain.
  ///
  /// In en, this message translates to:
  /// **'With Psiphon and Tor'**
  String get sectionChain;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccount;

  /// No description provided for @sectionRouting.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get sectionRouting;

  /// No description provided for @xrayServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get xrayServer;

  /// No description provided for @xrayServerUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get xrayServerUnset;

  /// No description provided for @xrayServerDesc.
  ///
  /// In en, this message translates to:
  /// **'Paste a vless, vmess, trojan or ss link'**
  String get xrayServerDesc;

  /// No description provided for @xrayLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Import share link'**
  String get xrayLinkTitle;

  /// No description provided for @xrayLinkHint.
  ///
  /// In en, this message translates to:
  /// **'vless://, vmess://, trojan:// or ss://'**
  String get xrayLinkHint;

  /// No description provided for @xrayLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link could not be read'**
  String get xrayLinkInvalid;

  /// No description provided for @xrayLinkEmpty.
  ///
  /// In en, this message translates to:
  /// **'Paste a share link to use Xray'**
  String get xrayLinkEmpty;

  /// No description provided for @dialMode.
  ///
  /// In en, this message translates to:
  /// **'dialMode'**
  String get dialMode;

  /// No description provided for @dialModeDesc.
  ///
  /// In en, this message translates to:
  /// **'What Xray does to the first packets of each connection, to get past filtering'**
  String get dialModeDesc;

  /// No description provided for @dialModeOffDesc.
  ///
  /// In en, this message translates to:
  /// **'The first packets go out as they are'**
  String get dialModeOffDesc;

  /// No description provided for @dialModeOobDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds an urgent byte to the first packet'**
  String get dialModeOobDesc;

  /// No description provided for @dialModeOobTwoDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds an urgent byte to each of the first two packets'**
  String get dialModeOobTwoDesc;

  /// No description provided for @dialModeTtlDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends the first packet with TTL 10'**
  String get dialModeTtlDesc;

  /// No description provided for @dialModeDecoyDesc.
  ///
  /// In en, this message translates to:
  /// **'Sends a decoy ClientHello for {name} first. It dies before the server and the real one follows; the TTL is measured for each server'**
  String dialModeDecoyDesc(String name);

  /// No description provided for @dialModeOwnDesc.
  ///
  /// In en, this message translates to:
  /// **'One option or several separated by ;, such as oob.0,0 or Decoy222.auto.hcaptcha.com'**
  String get dialModeOwnDesc;

  /// No description provided for @dialModeRefusal.
  ///
  /// In en, this message translates to:
  /// **'Write oob.N, ttl.N or Decoy222.…, separated by ;'**
  String get dialModeRefusal;

  /// No description provided for @kernelTitle.
  ///
  /// In en, this message translates to:
  /// **'Kernel'**
  String get kernelTitle;

  /// No description provided for @kernelDecoySupported.
  ///
  /// In en, this message translates to:
  /// **'Linux {version}: Decoy222 works on this device'**
  String kernelDecoySupported(String version);

  /// No description provided for @kernelDecoyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Linux {version}: Decoy222 needs 4.19 or newer to work reliably on this device'**
  String kernelDecoyUnsupported(String version);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'fa':
      return L10nFa();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
