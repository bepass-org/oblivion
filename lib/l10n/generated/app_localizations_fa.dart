// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class L10nFa extends L10n {
  L10nFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'Oblivion';

  @override
  String get appDisplayName => 'اُوبلیویِن';

  @override
  String get appTagline => 'اینترنت آزاد برای همه، یا هیچ‌کس';

  @override
  String get introMeaning => 'به معنای «بی‌خبری، فراموشی»';

  @override
  String get introCredit =>
      'با تلاش #یوسف_قبادی و ده‌ها کنشگر شناخته‌شده و ناشناس، برای اینکه دسترسی آزاد به اینترنت حق همه باشد.';

  @override
  String get memorialTitle => 'به یاد کشته‌شدگان ۱۸ و ۱۹ دی';

  @override
  String get memorialBody =>
      'مردمی بی‌سلاح که به دست نیروهای جمهوری اسلامی کشته شدند';

  @override
  String get memorialVow => 'نه می‌بخشیم، نه فراموش می‌کنیم';

  @override
  String get introSegaro => '#سگارو';

  @override
  String get introYousef => '#یوسف_قبادی';

  @override
  String get introContinue => 'ادامه';

  @override
  String get stateDisconnected => 'وصل نیست';

  @override
  String get stateConnecting => 'در حال وصل شدن';

  @override
  String get stateValidating => 'در حال بررسی تونل';

  @override
  String get stateReconnecting => 'در حال وصل شدن دوباره';

  @override
  String get stateConnected => 'وصل است';

  @override
  String get stateDisconnecting => 'در حال قطع اتصال';

  @override
  String get stateFailed => 'وصل نشد';

  @override
  String get tapToConnect => 'برای وصل شدن بزنید';

  @override
  String get tapToDisconnect => 'برای قطع اتصال بزنید';

  @override
  String get yourLocation => 'موقعیت شما';

  @override
  String get exitLocation => 'خروجی اتصال';

  @override
  String get detectingLocation => 'در حال پیدا کردن موقعیت';

  @override
  String get locationUnknown => 'نامشخص';

  @override
  String get uploaded => 'آپلود';

  @override
  String get downloaded => 'دانلود';

  @override
  String get duration => 'مدت اتصال';

  @override
  String get protocol => 'پروتکل';

  @override
  String get settings => 'تنظیمات';

  @override
  String get logs => 'لاگ‌ها';

  @override
  String get about => 'درباره';

  @override
  String get language => 'زبان';

  @override
  String get theme => 'پوسته';

  @override
  String get themeDark => 'تیره';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeBlack => 'مشکی';

  @override
  String get themeBlackDesc =>
      'کاملاً مشکی؛ برای صفحه‌های OLED و باتری بهتر است';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get sectionCore => 'هسته';

  @override
  String get sectionNetwork => 'شبکه';

  @override
  String get sectionAdvanced => 'پیشرفته';

  @override
  String get routingTunnelDescMobile => 'همهٔ ترافیک گوشی از تونل رد می‌شود';

  @override
  String get tunnelDegraded =>
      'فقط پروکسی محلی روشن است و ترافیک دستگاه از تونل رد نمی‌شود';

  @override
  String get tunnelDegradedHint =>
      'برای تونل کامل، برنامه را با دسترسی ادمین اجرا کنید';

  @override
  String get zeroTrust => 'اکانت سازمانی';

  @override
  String get zeroTrustDesc =>
      'اتصال با اکانت Zero Trust کلادفلر به‌جای اکانت شخصی';

  @override
  String get renewKeys => 'گرفتن کلیدهای جدید WARP';

  @override
  String get renewKeysDesc =>
      'اکانت‌های جدید WARP می‌سازد و جای اکانت‌های فعلی می‌گذارد';

  @override
  String get renewKeysWhich => 'کدام کلیدها عوض شوند؟ بقیه دست نمی‌خورند';

  @override
  String get renewKeysRunning =>
      'در حال ثبت کلیدهای جدید در WARP. تا همهٔ کلیدهای جدید آماده نشوند، کلیدهای فعلی عوض نمی‌شوند';

  @override
  String get keyKindAll => 'همهٔ کلیدها';

  @override
  String get keysRenewed =>
      'کلیدهای جدید جایگزین شدند و از اتصال بعدی استفاده می‌شوند';

  @override
  String keysNotRenewed(String reason) {
    return 'کلیدهای فعلی دست نخوردند. $reason';
  }

  @override
  String get zeroTrustOff => 'خاموش';

  @override
  String get zeroTrustTeam => 'نام تیم';

  @override
  String get zeroTrustTeamDesc =>
      'همان نامی که در آدرس ⁦<team>.cloudflareaccess.com⁩ دارید';

  @override
  String get zeroTrustToken => 'توکن ورود';

  @override
  String get zeroTrustTokenDesc =>
      'در مرورگر وارد ⁦<team>.cloudflareaccess.com/warp⁩ شوید و توکن را اینجا بچسبانید';

  @override
  String get zeroTrustServiceToken => 'توکن سرویس';

  @override
  String get zeroTrustClientId => 'شناسهٔ کلاینت';

  @override
  String get zeroTrustClientSecret => 'رمز کلاینت';

  @override
  String get zeroTrustGateway => 'عبور از گیت‌وی سازمان';

  @override
  String get zeroTrustGatewayDesc =>
      'فیلترینگ و لاگ سازمان روی اتصال شما فعال می‌شود. یک واسطه داخل تونل اضافه می‌شود و سایت‌هایی که باز می‌کنید ثبت می‌شوند.';

  @override
  String get zeroTrustReady => 'آمادهٔ اتصال';

  @override
  String get zeroTrustNeedsToken =>
      'یک ایمیل، توکن ورود یا توکن سرویس اضافه کنید';

  @override
  String get zeroTrustSet => 'تنظیم شده';

  @override
  String get zeroTrustClear => 'پاک کردن اکانت سازمانی';

  @override
  String get zeroTrustEmail => 'ایمیل';

  @override
  String get zeroTrustEmailDesc =>
      'ساده‌ترین راه ورود. موقع اتصال، کلادفلر یک کد یک‌بارمصرف ایمیل می‌کند و برنامه آن را از شما می‌پرسد.';

  @override
  String get zeroTrustSignIn => 'روش ورود';

  @override
  String get zeroTrustCodeTitle => 'کد ورود';

  @override
  String zeroTrustCodeBody(String email) {
    return 'یک کد به $email فرستاده شد. برای تمام کردن ورود، آن را وارد کنید.';
  }

  @override
  String get zeroTrustCodeRetry =>
      'این کد قبول نشد. ایمیلتان را ببینید و دوباره امتحان کنید.';

  @override
  String get zeroTrustCodePlaceholder => 'کد داخل ایمیل';

  @override
  String get zeroTrustCodeSend => 'ورود';

  @override
  String get zeroTrustCodeLost => 'هسته دیگر منتظر کد نیست';

  @override
  String get notificationConnected => 'تونل وصل است';

  @override
  String get notificationConnecting => 'در حال وصل شدن تونل';

  @override
  String get notificationDisconnect => 'قطع اتصال';

  @override
  String get sectionRules => 'مسیر ترافیک';

  @override
  String get advancedDesc => 'DNS، پورت، مسیر ترافیک و تنظیمات دقیق‌تر';

  @override
  String get ruleBlock => 'سایت‌های بلاک‌شده';

  @override
  String get ruleBlockDesc => 'این آدرس‌ها باز نمی‌شوند';

  @override
  String get ruleDirect => 'بدون تونل';

  @override
  String get ruleDirectDesc =>
      'این آدرس‌ها با اینترنت خودتان باز می‌شوند، نه از تونل';

  @override
  String get ruleNone => 'خالی';

  @override
  String get ruleHint =>
      'هر آدرس را در یک خط بنویسید. نام سایت، آدرس IP یا شمارهٔ پورت، هر کدام قبول است.';

  @override
  String get sectionApp => 'برنامه';

  @override
  String get protocolMasque => 'MASQUE';

  @override
  String get protocolMasqueDesc =>
      'پروتکل جدید روی QUIC/⁠HTTP-⁠3؛ روی اینترنت سالم بهترین گزینه است';

  @override
  String get protocolWireGuard => 'WireGuard';

  @override
  String get protocolWireGuardDesc => 'تونل کلاسیک WARP با کمترین سربار';

  @override
  String get protocolGool => 'Gool (WireGuard روی MASQUE)';

  @override
  String get protocolGoolDesc =>
      'WireGuard داخل MASQUE، برای خروجی بیرون از کشور خودتان';

  @override
  String get protocolGoolClassic => 'Gool کلاسیک (WARP داخل WARP)';

  @override
  String get protocolGoolClassicDesc => 'WARP داخل WARP، با دو هاپ WireGuard';

  @override
  String get protocolGoolShort => 'Gool';

  @override
  String get protocolGoolClassicShort => 'Gool کلاسیک';

  @override
  String get transport => 'نوع اتصال';

  @override
  String get transportH3 => 'HTTP/⁠3 روی QUIC';

  @override
  String get transportH3Desc =>
      'سریع‌تر است، ولی UDP باید روی شبکه‌تان باز باشد';

  @override
  String get transportH2 => 'HTTP/⁠2 روی TCP';

  @override
  String get transportH2Desc =>
      'شبیه یک سایت معمولی دیده می‌شود. وقتی UDP بسته است این را انتخاب کنید';

  @override
  String get quicOpener => 'شروع اتصال HTTP/⁠3';

  @override
  String get quicOpenerDesc =>
      'چیزی که قبل از هر هندشیک HTTP/⁠3 فرستاده می‌شود. بعضی شبکه‌ها ترافیک UDP ناشناس را بعد از چند بسته قطع می‌کنند، ولی اگر مثل یک تماس شروع شود، اجازه می‌دهند رد شود';

  @override
  String get quicOpenerAuto => 'خودکار';

  @override
  String get quicOpenerAutoDesc =>
      'هم درخواست STUN می‌فرستد و هم بستهٔ QUIC v2؛ اسکن هر کدام را که جواب بگیرد نگه می‌دارد';

  @override
  String get quicOpenerStun => 'STUN';

  @override
  String get quicOpenerStunDesc =>
      'هر هندشیک مثل یک تماس صوتی یا تصویری شروع می‌شود';

  @override
  String get quicOpenerQuicV2 => 'QUIC v2';

  @override
  String get quicOpenerQuicV2Desc =>
      'اول یک بستهٔ QUIC نسخهٔ ۲ می‌فرستد که گیت‌وی به آن جواب می‌دهد';

  @override
  String get quicOpenerOff => 'خاموش';

  @override
  String get quicOpenerOffDesc => 'قبل از هندشیک چیزی فرستاده نمی‌شود';

  @override
  String get handshakeVia => 'هندشیک از خارج';

  @override
  String get handshakeViaDesc =>
      'هندشیک HTTP/⁠3 از طریق یک واسطه در کشور دیگری انجام می‌شود و بعد اتصال با سرعت کامل روی اینترنت خودتان ادامه پیدا می‌کند. کشور خروجی همان کشور واسطه می‌ماند';

  @override
  String get handshakeViaOffDesc => 'هندشیک با اینترنت خودتان انجام می‌شود';

  @override
  String get handshakeViaCountry => 'سایفون در یک کشور';

  @override
  String get handshakeViaCountryDesc =>
      'سایفون در کشوری که انتخاب می‌کنید روشن می‌شود و فقط هندشیک را انجام می‌دهد. از ایران، DE به همان سرور کلادفلر می‌رسد';

  @override
  String get handshakeViaProxy => 'پروکسی خودتان';

  @override
  String get handshakeViaProxyDesc =>
      'یک پروکسی ⁦socks5://⁩ یا ⁦http://⁩ در خارج، هندشیک را انجام می‌دهد';

  @override
  String get handshakeViaIdle =>
      'فقط با MASQUE روی HTTP/⁠3 و IPv4 کار می‌کند، وقتی سایفون یا تور قبل از WARP نباشد؛ تا آن موقع خاموش می‌ماند';

  @override
  String get handshakeViaUpstream =>
      'پروکسی واسطه و «اتصال از طریق پروکسی» با هم کار نمی‌کنند؛ به‌جایش یک کشور انتخاب کنید';

  @override
  String get proxyUrlRefusal =>
      'آدرس پروکسی را مثل ⁦socks5://127.0.0.1:1080⁩ یا ⁦http://host:8080⁩ بنویسید';

  @override
  String get nat64 => 'خروجی Gool (NAT64)';

  @override
  String get nat64Desc =>
      'Gool هاپ WireGuard خودش را از طریق یک NAT64 عمومی وصل می‌کند، برای همین کلادفلر خروجی را در کشور همان NAT64 می‌گذارد';

  @override
  String get nat64AutoDesc =>
      'هلند، بریتانیا، فنلاند یا آمریکا، هر کدام که جواب بدهد';

  @override
  String get nat64OffDesc => 'اتصال مستقیم؛ خروجی در کشور خودتان می‌ماند';

  @override
  String get nat64Country => 'یک کشور';

  @override
  String get nat64CountryDesc => 'فقط NAT64های کشوری که انتخاب می‌کنید';

  @override
  String get customList => 'فهرست خودتان';

  @override
  String get nat64CustomDesc =>
      'کد کشورها یا پیشوندهای ‎/96 خودتان، جدا شده با ویرگول';

  @override
  String get nat64Refusal =>
      'NL، GB، FI، US یا پیشوندهای ‎/96 را بنویسید و با ویرگول جدا کنید';

  @override
  String get scanMode => 'حالت اسکن';

  @override
  String get scanTurbo => 'توربو';

  @override
  String get scanTurboDesc => 'سریع، اولین گیت‌وی سالم را می‌گیرد';

  @override
  String get scanBalanced => 'متعادل';

  @override
  String get scanBalancedDesc => 'تعادل بین سرعت و پایداری';

  @override
  String get scanThorough => 'کامل';

  @override
  String get scanThoroughDesc => 'جست‌وجوی عمیق‌تر، انتخاب کم‌تأخیرترین';

  @override
  String get scanIronclad => 'مطمئن‌ترین';

  @override
  String get scanIroncladDesc =>
      'برای هر گزینه یک تونل واقعی می‌سازد و یک درخواست HTTP واقعی می‌فرستد';

  @override
  String get obfuscation => 'مخفی‌سازی';

  @override
  String get obfuscationOff => 'خاموش';

  @override
  String get obfuscationLight => 'سبک';

  @override
  String get obfuscationBalanced => 'متعادل';

  @override
  String get obfuscationAggressive => 'تهاجمی';

  @override
  String get endpoint => 'سرور';

  @override
  String get endpointDesc =>
      'اگر سرور مشخصی می‌خواهید بنویسید، وگرنه خالی بگذارید تا خودش پیدا کند';

  @override
  String get endpointAuto => 'خودکار';

  @override
  String get ipVersion => 'نسخهٔ IP';

  @override
  String get ipV4 => 'IPv4';

  @override
  String get ipV6 => 'IPv6';

  @override
  String get ipDual => 'IPv4 + IPv6';

  @override
  String get socksPort => 'پورت SOCKS5';

  @override
  String get socksPortDesc => 'پورت لوکالی که هسته روی آن گوش می‌دهد';

  @override
  String proxyPortsDesc(String http) {
    return 'SOCKS5 روی این پورت است و پروکسی HTTP روی پورت $http';
  }

  @override
  String get allowLan => 'دسترسی از شبکهٔ محلی';

  @override
  String get allowLanDesc =>
      'دستگاه‌های دیگر شبکه هم بتوانند از این پروکسی استفاده کنند';

  @override
  String get proxyOnly => 'فقط پروکسی';

  @override
  String get proxyOnlyDesc =>
      'فقط SOCKS5 باز می‌شود و ترافیک دستگاه گرفته نمی‌شود';

  @override
  String get splitTunnel => 'تونل انتخابی';

  @override
  String get splitTunnelDesc => 'انتخاب کنید کدام برنامه‌ها از تونل رد نشوند';

  @override
  String get splitTunnelDisabled => 'خاموش';

  @override
  String get splitTunnelDisabledDesc =>
      'ترافیک همهٔ برنامه‌ها از تونل رد می‌شود';

  @override
  String get splitTunnelBlacklist => 'انتخاب‌شده‌ها بدون تونل';

  @override
  String get splitTunnelBlacklistDesc =>
      'برنامه‌های انتخاب‌شده از تونل رد نمی‌شوند';

  @override
  String get splitTunnelWhitelist => 'فقط انتخاب‌شده‌ها';

  @override
  String get splitTunnelWhitelistDesc =>
      'فقط برنامه‌هایی که انتخاب می‌کنید از تونل رد می‌شوند و بقیه مستقیم وصل می‌شوند';

  @override
  String splitAllowCount(String count) {
    return '$count برنامه از تونل رد می‌شوند';
  }

  @override
  String get splitAllowEmpty =>
      'دست‌کم یک برنامه انتخاب کنید، وگرنه هیچ ترافیکی از تونل رد نمی‌شود';

  @override
  String get splitTunnelPick => 'کدام برنامه‌ها';

  @override
  String get showSystemApps => 'نمایش برنامه‌های سیستمی';

  @override
  String get searchApps => 'جست‌وجوی برنامه';

  @override
  String get fragment => 'تکه‌تکه فرستادن';

  @override
  String get fragmentDesc =>
      'ClientHello را تکه‌تکه می‌فرستد تا فیلترینگ نتواند نام سرور را بخواند: در درخواست‌های WARP API با هر پروتکلی، و در MASQUE روی HTTP/⁠2';

  @override
  String get logLevel => 'سطح لاگ';

  @override
  String get logLevelError => 'خطا';

  @override
  String get logLevelWarn => 'هشدار';

  @override
  String get logLevelInfo => 'معمولی';

  @override
  String get logLevelDebug => 'دیباگ';

  @override
  String get logLevelTrace => 'کامل';

  @override
  String get perfProfile => 'مصرف منابع';

  @override
  String get perfProfileDesc => 'هسته چقدر از پردازنده و حافظه استفاده کند';

  @override
  String get perfAuto => 'خودکار';

  @override
  String get perfLow => 'کم';

  @override
  String get perfMedium => 'متوسط';

  @override
  String get perfHigh => 'زیاد';

  @override
  String get obfuscationOffDesc => 'بدون تغییر شکل، سریع‌ترین هندشیک';

  @override
  String get obfuscationLightDesc =>
      'تغییر کم، برای شبکه‌هایی که سخت‌گیر نیستند';

  @override
  String get obfuscationBalancedDesc =>
      'انتخاب معمول، روی بیشتر شبکه‌ها کار می‌کند';

  @override
  String get obfuscationAggressiveDesc =>
      'سنگین‌ترین تغییر شکل، برای شبکه‌های سخت‌گیر';

  @override
  String get obfuscationAuto => 'خودکار';

  @override
  String get obfuscationAutoDesc =>
      'هسته خودش انتخاب می‌کند: firewall برای MASQUE، balanced برای WireGuard';

  @override
  String get ipV4Desc => 'فقط با IPv4 به گیت‌وی‌ها وصل می‌شود';

  @override
  String get ipV6Desc => 'فقط با IPv6 به گیت‌وی‌ها وصل می‌شود';

  @override
  String get ipDualDesc =>
      'هر دو را امتحان می‌کند و هر کدام جواب بدهد نگه می‌دارد';

  @override
  String get logLevelErrorDesc => 'فقط چیزی که خراب شده';

  @override
  String get logLevelWarnDesc => 'خطاها و هشدارها';

  @override
  String get logLevelInfoDesc => 'انتخاب معمول، هر مرحله یک خط';

  @override
  String get logLevelDebugDesc =>
      'هر کاری که هسته انجام می‌دهد، برای پیدا کردن یک مشکل';

  @override
  String get logLevelTraceDesc => 'تصمیم تک‌تک بسته‌ها، خیلی شلوغ';

  @override
  String get perfAutoDesc => 'متناسب با دستگاهی که برنامه روی آن اجرا می‌شود';

  @override
  String get perfLowDesc => 'کوچک‌ترین بافرها، سبک برای گوشی قدیمی';

  @override
  String get perfMediumDesc => 'حد وسط برای سخت‌افزار معمولی';

  @override
  String get perfHighDesc => 'بزرگ‌ترین بافرها، سریع‌ترین روی دستگاه قوی';

  @override
  String get quickReconnect => 'اتصال دوبارهٔ سریع';

  @override
  String get quickReconnectDesc =>
      'قبل از اسکن کامل، آخرین گیت‌وی سالم را امتحان می‌کند';

  @override
  String get resetSettings => 'ریست تنظیمات';

  @override
  String get resetSettingsDesc => 'همه‌چیز به حالت اول برمی‌گردد';

  @override
  String get resetConfirmTitle => 'تنظیمات ریست شود؟';

  @override
  String get resetConfirmBody =>
      'همهٔ تنظیمات به حالت پیش‌فرض برمی‌گردد. اکانت ذخیره‌شدهٔ شما سر جایش می‌ماند.';

  @override
  String get cancel => 'لغو';

  @override
  String get confirm => 'تأیید';

  @override
  String get save => 'ذخیره';

  @override
  String get valueOff => 'خاموش';

  @override
  String get valueDefault => 'پیش‌فرض';

  @override
  String get copyLogs => 'کپی لاگ‌ها';

  @override
  String get clearLogs => 'پاک کردن لاگ‌ها';

  @override
  String get logsEmpty =>
      'هنوز لاگی نیست. یک بار وصل شوید تا اینجا نشان داده شود.';

  @override
  String get copiedToClipboard => 'کپی شد';

  @override
  String get aboutBody =>
      'اوبلیوین یک برنامهٔ آزاد و متن‌باز برای دسترسی به اینترنت بدون سانسور است. رایگان است و فروختن یا استفادهٔ تجاری از آن مجاز نیست.';

  @override
  String get aboutCore => 'هستهٔ Aether';

  @override
  String get aboutPsiphonCore => 'هستهٔ سایفون';

  @override
  String get aboutVersion => 'نسخه';

  @override
  String get aboutSource => 'کد منبع';

  @override
  String get aboutLicense => 'مجوز';

  @override
  String get vpnPermissionNeeded =>
      'برای رد کردن ترافیک از تونل، اجازهٔ VPN لازم است';

  @override
  String get vpnPermissionDenied => 'اجازه داده نشد و تونل نمی‌تواند روشن شود';

  @override
  String get connectionFailedRetry =>
      'تونل وصل نشد. پروتکل یا حالت اسکن دیگری را امتحان کنید.';

  @override
  String get exitConfirm => 'برای خروج دوباره دکمهٔ برگشت را بزنید';

  @override
  String get notificationTitle => 'اوبلیوین';

  @override
  String get mapAttribution => 'داده‌های نقشه از مشارکت‌کنندگان OpenStreetMap';

  @override
  String get sectionTls => 'TLS و پنهان‌کاری';

  @override
  String get sectionReliability => 'پایداری';

  @override
  String get wiwSection => 'هاپ‌های Gool کلاسیک';

  @override
  String get wiwSectionDesc =>
      'به‌جای صبر کردن برای اسکن، دو هاپ را خودتان بدهید.';

  @override
  String get wiwOuter => 'هاپ بیرونی';

  @override
  String get wiwOuterDesc =>
      'سروری که شبکهٔ شما می‌بیند. خالی بگذارید تا اسکن خودش انتخاب کند.';

  @override
  String get wiwInner => 'هاپ درونی';

  @override
  String get wiwInnerDesc =>
      'سروری که از طریق هاپ بیرونی به آن وصل می‌شود. خالی بگذارید تا اسکن خودش انتخاب کند.';

  @override
  String get wiwHint =>
      'آدرس و پورت را با هم بنویسید، مثل 162.159.192.1:2408. پورت لازم است و دو هاپ باید آدرس‌های متفاوت داشته باشند.';

  @override
  String get wiwScanned => 'اسکن خودکار';

  @override
  String get wiwManual => 'دستی';

  @override
  String get wiwInvalidEndpoint =>
      'این آدرس و پورت نیست. آن‌ها را با هم بنویسید، مثل 162.159.192.1:2408.';

  @override
  String get wiwSameEdge =>
      'هر دو هاپ به یک سرور اشاره می‌کنند. WARP داخل WARP به دو آدرس متفاوت نیاز دارد.';

  @override
  String get endpointIgnoredOnGool =>
      'در Gool کلاسیک استفاده نمی‌شود؛ به‌جایش دو هاپ را وارد کنید.';

  @override
  String get goolPeer => 'سرور WireGuard برای Gool';

  @override
  String get goolPeerDesc =>
      'سرور WireGuard که Gool داخل تونل به آن وصل می‌شود. خالی بگذارید تا همان سروری که در ثبت‌نامش آمده با پورت ۲۴۰۸ استفاده شود';

  @override
  String get mimInner => 'هاپ درونی MASQUE در MASQUE';

  @override
  String get mimInnerDesc =>
      'سروری که تونل MASQUE درونی از طریق تونل بیرونی به آن می‌رود. خالی بگذارید تا هسته خودش انتخاب کند';

  @override
  String get ech => 'پنهان کردن نام سرور (ECH)';

  @override
  String get echDesc =>
      'نام سرور را در هندشیک MASQUE و درخواست‌های WARP API رمز می‌کند. اگر کلید ECH پیدا نشود، به‌جای نشان دادن نام، اصلاً وصل نمی‌شود';

  @override
  String get echKeyMissing =>
      'ECH روشن است ولی هیچ کلید ECH قابل استفاده‌ای پیدا نشد. اتصال قطع شد تا نام سرور بدون رمز فرستاده نشود';

  @override
  String get fragmentSize => 'اندازهٔ تکه';

  @override
  String get fragmentDelay => 'فاصلهٔ تکه‌ها';

  @override
  String get rangeHint => 'یک عدد یا یک بازه مثل 8-16';

  @override
  String get tlsGroups => 'گروه‌های کلید TLS';

  @override
  String get tlsGroupsDesc =>
      'گروه‌هایی که برای تبادل کلید پیشنهاد می‌شوند، با دونقطه جدا شده';

  @override
  String get tlsGroupsRefusal =>
      'نام گروه‌ها را با \':\' از هم جدا کنید، مثل P-256:X25519';

  @override
  String get tlsFingerprint => 'اثر انگشت TLS';

  @override
  String get tlsFingerprintDesc =>
      'ClientHello از کدام مرورگر یا کتابخانه تقلید کند: رمزها، گروه‌ها، امضاها و افزونه‌هایش';

  @override
  String get fingerprintChrome => 'کروم';

  @override
  String get fingerprintFirefox => 'فایرفاکس';

  @override
  String get fingerprintSemiPython => 'پایتون (نزدیک)';

  @override
  String get fingerprintGo => 'Go';

  @override
  String get fingerprintCustom => 'دلخواه';

  @override
  String get fingerprintCustomDesc =>
      'مقدارهای خودتان، در «جزئیات ClientHello»';

  @override
  String get masqueSni => 'نام سرور MASQUE (SNI)';

  @override
  String get masqueSniDesc =>
      'نامی که هندشیک MASQUE، چه با HTTP/⁠3 و چه با HTTP/⁠2، به شبکه نشان می‌دهد. اگر نامی انتخاب کنید، در هر اتصال همان فرستاده می‌شود';

  @override
  String get masqueSniAuto => 'خودکار';

  @override
  String get masqueSniAutoDesc =>
      'پیش‌فرض. اول www.cloudflare.com را می‌فرستد و اگر شبکه آن را ببندد، سراغ نام‌های دیگر خود کلادفلر می‌رود و نامی را که جواب بدهد نگه می‌دارد';

  @override
  String get masqueSniDefaultDesc =>
      'همیشه همین نام. شبیه باز کردن سایت خود کلادفلر است';

  @override
  String get masqueSniWarpDesc =>
      'همان نامی که برنامهٔ رسمی WARP می‌فرستد. بعضی شبکه‌ها آن را می‌بندند';

  @override
  String get masqueSniCustom => 'نام‌های دلخواه';

  @override
  String get masqueSniCustomDesc =>
      'یک نام، یا چند نام که با ویرگول جدا شده‌اند تا هسته از میانشان انتخاب کند. دقیقاً همان‌طور که نوشته‌اید فرستاده می‌شود';

  @override
  String get serverNameRefusal =>
      'یک نام دامنه مثل www.cloudflare.com بنویسید، نه آدرس IP';

  @override
  String get echDns => 'سرور DNS کلید ECH';

  @override
  String get echDnsDesc =>
      'جایی که کلید ECH از آن پرسیده می‌شود: ⁦udp://ip⁩، ⁦tcp://ip⁩ یا یک آدرس DNS-over-HTTPS با ⁦https://⁩ که می‌تواند با ⁦@address=⁩ و ⁦@sni=⁩ تمام شود. خالی یعنی ⁦udp://1.1.1.1⁩';

  @override
  String get echDnsRefusal =>
      'به شکل ⁦udp://ip⁩، ⁦tcp://ip⁩ یا یک آدرس ⁦https://⁩ بنویسید';

  @override
  String get echDomain => 'دامنهٔ کلید ECH';

  @override
  String get echDomainDesc =>
      'دامنه‌ای که کلید ECH آن به کار می‌رود. خالی یعنی cloudflare-ech.com';

  @override
  String get domainRefusal => 'یک نام دامنه بنویسید';

  @override
  String get tlsCiphers => 'رمزهای TLS 1.2';

  @override
  String get tlsCiphersDesc =>
      'مجموعه‌رمزهایی که بعد از رمزهای TLS 1.3 پیشنهاد می‌شوند، با دونقطه جدا شده. خالی یعنی فهرست کروم. HTTP/⁠3 فقط TLS 1.3 دارد';

  @override
  String get tlsCiphersRefusal => 'نام رمزها را با دونقطه جدا کنید';

  @override
  String get grease => 'ارسال GREASE';

  @override
  String get greaseDesc =>
      'مقدارهای تصادفی GREASE را مثل کروم می‌فرستد تا هندشیک شبیه مرورگر باشد. فقط اگر شبکه آن را رد می‌کند خاموشش کنید';

  @override
  String get tlsVerify => 'بررسی گواهی‌ها';

  @override
  String get tlsVerifyDesc =>
      'گواهی گیت‌وی MASQUE با گواهی‌هایی که هسته همراه دارد بررسی می‌شود، و WARP API و دریافت کلید ECH با گواهی‌های ریشهٔ دستگاه. با اکانت سازمانی همیشه روشن است';

  @override
  String get tlsInsecure => 'بدون بررسی گواهی ریشه';

  @override
  String get tlsInsecureDesc =>
      'ورود اکانت سازمانی، فهرست پل‌های تور، WARP API و دریافت کلید ECH با گواهی‌های ریشهٔ دستگاه بررسی نمی‌شوند. فقط برای شبکه‌ای که گواهی‌ها را عوض می‌کند؛ روی گیت‌وی MASQUE اثری ندارد';

  @override
  String get tlsDetails => 'جزئیات ClientHello';

  @override
  String get tlsDetailsDesc =>
      'همهٔ مقدارهای اثر انگشت، که در هر هندشیک TLS هسته استفاده می‌شوند';

  @override
  String get sectionTlsSuites => 'رمزها و گروه‌ها';

  @override
  String get sectionTlsExtensions => 'افزونه‌ها';

  @override
  String get tls13Ciphers => 'رمزهای TLS 1.3';

  @override
  String get tls13CiphersDesc =>
      'به ترتیب و جدا شده با \':\'، از بین TLS_AES_128_GCM_SHA256 و TLS_AES_256_GCM_SHA384 و TLS_CHACHA20_POLY1305_SHA256. اگر خالی بماند، ترتیب کروم';

  @override
  String get tls13CiphersRefusal =>
      'فقط همین سه نام را، هر کدام یک بار و جدا شده با \':\'، بنویسید';

  @override
  String get tlsKeyShares => 'کلیدهای اشتراکی';

  @override
  String get tlsKeySharesDesc =>
      'گروه‌هایی که کلید اشتراکی می‌گیرند؛ هر کدام باید از گروه‌های TLS و به همان ترتیب باشد. اگر خالی بماند، انتخاب کروم';

  @override
  String get tlsKeySharesRefusal =>
      'از گروه‌های TLS و به همان ترتیب انتخاب کنید، هر کدام یک بار';

  @override
  String get tlsSigalgs => 'الگوریتم‌های امضا';

  @override
  String get tlsSigalgsDesc =>
      'به ترتیب، با نام‌های BoringSSL و جدا شده با \':\'، مثل ecdsa_secp256r1_sha256. اگر خالی بماند، همان هشت الگوریتم کروم';

  @override
  String get tlsSigalgsRefusal => 'نام‌ها را با \':\' جدا کنید، هر کدام یک بار';

  @override
  String get tlsCertCompression => 'فشرده‌سازی گواهی';

  @override
  String get tlsCertCompressionNoneDesc => 'پیشنهاد نمی‌شود';

  @override
  String get tlsCertCompressionChromeDesc => 'همان‌طور که کروم پیشنهاد می‌دهد';

  @override
  String get tlsCertCompressionFirefoxDesc =>
      'همان‌طور که فایرفاکس پیشنهاد می‌دهد';

  @override
  String get tlsCertCompressionRefusal =>
      'از بین zlib و brotli و zstd انتخاب کنید، هر کدام یک بار و جدا شده با \':\'';

  @override
  String get tlsAlps => 'تنظیمات برنامه (ALPS)';

  @override
  String get tlsAlpsOffDesc => 'پیشنهاد نمی‌شود';

  @override
  String get tlsAlpsNew => 'کد جدید';

  @override
  String get tlsAlpsNewDesc => 'همان که کروم الان می‌فرستد';

  @override
  String get tlsAlpsOld => 'کد قدیمی';

  @override
  String get tlsAlpsOldDesc => 'همان که کروم ۱۲۰ می‌فرستاد';

  @override
  String get tlsServerPadding => 'پدینگ سرور';

  @override
  String get tlsServerPaddingDesc =>
      'چند بایت پدینگ از سرور خواسته شود، از ۰ تا ۶۵۵۳۵؛ کروم ۶۰۰۰ می‌خواهد. اگر خالی بماند، هیچ';

  @override
  String get tlsTrustAnchors => 'شناسه‌های لنگر اعتماد';

  @override
  String get tlsTrustAnchorsDesc =>
      'شناسه‌های نقطه‌دار جدا شده با \':\'، مثل 11129.9.1، همان‌طور که کروم شناسه‌های خودش را می‌خواهد. روی بررسی گواهی اثری ندارند';

  @override
  String get tlsTrustAnchorsRefusal =>
      'عددهای نقطه‌دار را با \':\' جدا کنید، مثل 11129.9.1';

  @override
  String get greaseSigalgs => 'GREASE در الگوریتم‌های امضا';

  @override
  String get greaseSigalgsDesc =>
      'یک مقدار GREASE اول فهرست می‌آید، همان‌طور که کروم می‌گذارد';

  @override
  String get echGrease => 'ECH ساختگی';

  @override
  String get echGreaseDesc =>
      'وقتی کلید ECH نیست، یک افزونهٔ ECH می‌فرستد که چیزی را پنهان نمی‌کند، مثل کروم و فایرفاکس';

  @override
  String get ocspStapling => 'درخواست OCSP';

  @override
  String get ocspStaplingDesc => 'افزونهٔ status_request که کروم می‌فرستد';

  @override
  String get signedTimestamps => 'درخواست مهر زمانی گواهی';

  @override
  String get signedTimestampsDesc =>
      'افزونهٔ signed_certificate_timestamp که کروم می‌فرستد';

  @override
  String get sessionTicket => 'بلیت نشست';

  @override
  String get sessionTicketDesc => 'افزونهٔ session_ticket که کروم می‌فرستد';

  @override
  String get shuffleExtensions => 'ترتیب تصادفی افزونه‌ها';

  @override
  String get shuffleExtensionsDesc =>
      'ترتیب افزونه‌ها در هر هندشیک عوض می‌شود، مثل کروم؛ اگر خاموش باشد یک ترتیب ثابت می‌ماند، مثل فایرفاکس، پایتون و Go';

  @override
  String get apiAddress => 'آدرس WARP API';

  @override
  String get apiAddressDesc =>
      'جایی که درخواست‌های ثبت‌نام و کلید به آن می‌روند: یک آدرس IP یا دامنه، و اگر پورت ۴۴۳ نیست همراه پورت. نام api.cloudflareclient.com در هندشیک می‌ماند. خالی بگذارید تا مستقیم وصل شود';

  @override
  String get apiAddressRefusal =>
      'یک آدرس IP یا دامنه بنویسید، با پورت دلخواه مثل 188.114.97.6:443';

  @override
  String get apiHost => 'نام WARP API';

  @override
  String get apiHostDesc =>
      'نام میزبان درخواست‌های ثبت‌نام و تمدید کلید، که در هندشیک آن‌ها هم فرستاده می‌شود. اگر خالی بماند، api.devices.cloudflare.com و اگر جواب ندهد api.cloudflareclient.com';

  @override
  String get upstream => 'اتصال از طریق پروکسی';

  @override
  String get upstreamDesc =>
      'پروکسی‌ای که همین حالا روی این دستگاه یا شبکهٔ شما روشن است و هسته از طریق آن بیرون می‌رود، مثل ⁦socks5://127.0.0.1:1080⁩. سایفون و تور هم وقتی داخل تونل نباشند از همین راه می‌روند';

  @override
  String get dataCheck => 'بررسی رد شدن داده';

  @override
  String get dataCheckDesc =>
      'تا وقتی داده واقعاً رد و بدل نشود، «وصل است» نشان داده نمی‌شود';

  @override
  String get validateSeconds => 'مهلت بررسی';

  @override
  String get validateSecondsDesc =>
      'چند ثانیه صبر کند تا مطمئن شود تونل کار می‌کند';

  @override
  String get reconnectSeconds => 'فاصلهٔ اتصال دوباره';

  @override
  String get reconnectSecondsDesc =>
      'بعد از قطعی چند ثانیه صبر کند و دوباره وصل شود';

  @override
  String get wgKeepalive => 'فاصلهٔ Keep-alive';

  @override
  String get wgKeepaliveDesc =>
      'هر چند ثانیه یک بستهٔ کوچک می‌فرستد تا اتصال باز بماند';

  @override
  String get wgProfileRetry => 'امتحان پروفایل‌های دیگر';

  @override
  String get wgProfileRetryDesc =>
      'موقع اسکن، پروفایل‌های مخفی‌سازی دیگر را هم امتحان می‌کند';

  @override
  String get tabHome => 'سپر';

  @override
  String get slideToConnect => 'برای وصل شدن بکشید';

  @override
  String get releaseToConnect => 'رها کنید تا وصل شود';

  @override
  String get aboutApp => 'مخزن برنامه';

  @override
  String get aboutCoreRepo => 'مخزن هسته';

  @override
  String get aboutCredits => 'ساخته‌شده بر پایه';

  @override
  String get aboutFooter =>
      'اوبلیوین ساختهٔ bepass-org است و هستهٔ تونل آن، Aether، ساختهٔ Cluvex Studio است.';

  @override
  String get connectAction => 'اتصال';

  @override
  String get disconnectAction => 'قطع اتصال';

  @override
  String get retryAction => 'تلاش دوباره';

  @override
  String get tunnelModeSection => 'تونل دستگاه';

  @override
  String get tunnelInterface => 'نام اینترفیس';

  @override
  String get tunnelInterfaceDesc => 'نام کارت شبکهٔ مجازی';

  @override
  String get tunnelMtu => 'MTU';

  @override
  String get tunnelMtuDesc =>
      'بزرگ‌ترین بسته‌ای که تونل سالم رد می‌کند، بین ۱۲۸۰ تا ۹۰۰۰';

  @override
  String tunnelMtuMeasured(String path) {
    return 'مسیر اندازه‌گیری‌شده: $path بایت';
  }

  @override
  String get mtuOptimize => 'پیدا کردن بهترین MTU';

  @override
  String get mtuOptimizeDesc =>
      'اینترنت شما را واقعاً اندازه می‌گیرد و بزرگ‌ترین بسته‌ای را که سالم رد شود انتخاب می‌کند';

  @override
  String get mtuOptimizeTitle => 'بهینه‌سازی MTU';

  @override
  String get mtuOptimizeMeasuring => 'در حال اندازه‌گیری اتصال شما';

  @override
  String get mtuOptimizeHint =>
      'چند بستهٔ کوچک آزمایشی به سرورهای عمومی فرستاده می‌شود. چند ثانیه طول می‌کشد.';

  @override
  String get mtuOptimizeLink => 'لینک محلی';

  @override
  String get mtuOptimizePath => 'مسیر اینترنت';

  @override
  String get mtuOptimizeOverhead => 'سربار تونل';

  @override
  String get mtuOptimizeTransport => 'انتقال';

  @override
  String get mtuOptimizeResult => 'بهترین MTU';

  @override
  String get mtuOptimizeCore => 'اندازهٔ بستهٔ هسته';

  @override
  String get mtuOptimizeApply => 'اعمال';

  @override
  String get mtuOptimizeRetry => 'اندازه‌گیری دوباره';

  @override
  String get mtuOptimizeUnchanged =>
      'MTU شما همین حالا هم بهترین مقدار برای این شبکه است';

  @override
  String get mtuOptimizeNarrow =>
      'این شبکه فقط بسته‌های کوچک را رد می‌کند، برای همین اندازهٔ تونل هم با آن تنظیم شد';

  @override
  String get mtuOptimizeTight =>
      'این مسیر حتی برای هندشیک MASQUE هم تنگ است. اگر تونل وصل نشد، HTTP/⁠2 یا WireGuard را امتحان کنید.';

  @override
  String get mtuOptimizeBusy =>
      'اول اتصال را قطع کنید تا اندازه‌گیری، شبکهٔ واقعی شما را ببیند، نه تونل را';

  @override
  String get mtuOptimizeFailed => 'اندازه‌گیری کامل نشد';

  @override
  String get mtuOptimizeFailedUnreachable =>
      'هیچ جوابی برنگشت. شاید شبکه UDP را بسته باشد یا اینترنت وصل نباشد.';

  @override
  String get mtuOptimizeFailedDf =>
      'این دستگاه نگذاشت بسته‌ها بدون تکه شدن فرستاده شوند، برای همین مسیر اینجا اندازه‌گیری نمی‌شود.';

  @override
  String get mtuOptimizeFailedSocket =>
      'برنامه نتوانست سوکتی برای اندازه‌گیری باز کند';

  @override
  String get mtuOptimizePartial =>
      'وقت اندازه‌گیری تمام شد، پس مقدار زیر یک حداقل مطمئن است';

  @override
  String mtuRangeRefusal(String min, String max) {
    return 'عددی بین $min و $max وارد کنید';
  }

  @override
  String portRangeRefusal(String min, String max) {
    return 'پورتی بین $min و $max وارد کنید';
  }

  @override
  String secondsRangeRefusal(String min, String max) {
    return 'تعداد ثانیه‌ای بین $min و $max وارد کنید';
  }

  @override
  String numberRangeRefusal(String min, String max) {
    return 'عددی از $min تا $max وارد کنید';
  }

  @override
  String get dnsRefusal => 'یک یا دو آدرس IP وارد کنید';

  @override
  String get settingsNeedReconnect => 'برای اعمال شدن، دوباره وصل شوید';

  @override
  String get reconnectNeeded =>
      'تنظیمات عوض شد. برای استفاده از آن‌ها دوباره وصل شوید.';

  @override
  String get reconnectAction => 'اتصال دوباره';

  @override
  String get devNote => 'یادداشت توسعه‌دهنده';

  @override
  String get devNoteDesc => 'روی اینترنت محدود کدام روش را انتخاب کنید';

  @override
  String get devNoteTitle => 'یادداشت توسعه‌دهنده';

  @override
  String get devNoteIntro =>
      'روی شبکه‌های خیلی فیلترشده، مخصوصاً در ایران، MASQUE روی HTTP/⁠3 کم پیش می‌آید وصل بماند. HTTP/⁠3 روی QUIC کار می‌کند و QUIC یعنی UDP؛ و UDP اولین چیزی است که این شبکه‌ها کند یا قطع می‌کنند. اگر اینترنت شما محدود است، از اینجا شروع نکنید.';

  @override
  String get devNoteHttp2Title => 'با HTTP/⁠2 شروع کنید';

  @override
  String get devNoteHttp2Body =>
      'در تنظیمات WARP، «نوع اتصال» را روی HTTP/⁠2 روی TCP بگذارید. شبیه ترافیک معمولی وب دیده می‌شود و روی اینترنت محدود پایدارترین انتخاب است.';

  @override
  String get devNoteWireGuardTitle => 'یا از WireGuard استفاده کنید';

  @override
  String get devNoteWireGuardBody =>
      'پروتکل را روی WireGuard بگذارید. حواستان به اسکن باشد: در حالت متعادل پیدا کردن سرور طول می‌کشد، پس صبر کنید و زود ناامید نشوید. اگر نتیجه را سریع می‌خواهید، حالت اسکن را روی توربو بگذارید.';

  @override
  String get devNoteGoolTitle => 'Gool با آدرس خارج از کشور';

  @override
  String get devNoteGoolBody =>
      'Gool حالا WireGuard را داخل MASQUE می‌برد. هاپ WireGuard از داخل WARP و از طریق یک NAT64 عمومی وصل می‌شود، برای همین به‌جای ایران از کشور همان NAT64 بیرون می‌آید. Gool همان نوع اتصالی را که انتخاب کرده‌اید استفاده می‌کند؛ روی اینترنت محدود آن را با HTTP/⁠2 استفاده کنید. WARP داخل WARP قدیمی هم با نام «Gool کلاسیک» در فهرست هست.';

  @override
  String get devNoteDismiss => 'متوجه شدم';

  @override
  String get tunnelDeviceState => 'وضعیت دستگاه';

  @override
  String get tunnelDeviceEmbedded => 'داخل برنامه';

  @override
  String get tunnelDeviceMissing => 'داخل برنامه نیست';

  @override
  String get tunnelNeedsPrivileges => 'دسترسی ادمین لازم است';

  @override
  String get tunnelReady => 'آماده';

  @override
  String get tunnelModeActive => 'تونل کامل دستگاه';

  @override
  String get tunnelModeProxy => 'فقط پروکسی';

  @override
  String get logsAll => 'همه';

  @override
  String get logsSourceAether => 'Aether';

  @override
  String get logsSourceHev => 'تونل';

  @override
  String get logsFilterEmpty => 'چیزی پیدا نشد';

  @override
  String get logsCopied => 'کپی شد';

  @override
  String get introSlogan => 'اینترنت آزاد برای همه، یا هیچ‌کس';

  @override
  String get trayShow => 'نمایش اوبلیوین';

  @override
  String get trayHide => 'پنهان کردن پنجره';

  @override
  String get trayQuit => 'خروج';

  @override
  String get trayStageIdle => 'وصل نیست';

  @override
  String get trayStageBusy => 'در حال وصل شدن';

  @override
  String get trayStageActive => 'وصل است';

  @override
  String get transportUdp => 'UDP';

  @override
  String get transportWiw => 'WARP در WARP';

  @override
  String get dnsOverride => 'DNS از داخل تونل';

  @override
  String get dnsOverrideDesc =>
      'درخواست‌های DNS به‌جای سرور اپراتور، از تونل رد می‌شوند';

  @override
  String get dnsServers => 'سرورهای DNS';

  @override
  String get dnsServersDesc =>
      'وقتی تونل روشن است از این سرورها استفاده می‌شود';

  @override
  String get switchOff => 'خاموش';

  @override
  String get switchOn => 'ایمن';

  @override
  String get chipFullTunnel => 'تونل کامل';

  @override
  String get chipProxyOnly => 'فقط پروکسی';

  @override
  String get chipNotProtected => 'محافظت نشده';

  @override
  String get trafficUnprotected => 'ترافیک شما محافظت نشده است';

  @override
  String sinceLabel(String time) {
    return 'از $time';
  }

  @override
  String get exitNode => 'سرور خروجی';

  @override
  String get gatewayLabel => 'گیت‌وی';

  @override
  String get gatewayAutoHint =>
      'Aether خودش سریع‌ترین سرور سالم را انتخاب می‌کند';

  @override
  String get metricDownload => 'دانلود';

  @override
  String get metricUpload => 'آپلود';

  @override
  String get metricSocks => 'SOCKS5';

  @override
  String get unitPort => 'پورت';

  @override
  String get mapYou => 'شما';

  @override
  String get mapExit => 'خروجی';

  @override
  String settingsSubtitle(String version) {
    return 'هستهٔ Aether · $version';
  }

  @override
  String get fullTunnelDesc =>
      'همهٔ برنامه‌ها از تونل رد می‌شوند، نه فقط پورت SOCKS5';

  @override
  String get sectionDeviceTunnel => 'تونل دستگاه';

  @override
  String get sectionDevice => 'دستگاه';

  @override
  String get logsLive => 'زنده از هسته';

  @override
  String get aboutInMemory => 'به یاد';

  @override
  String get aboutHev => 'hev-socks5-tunnel';

  @override
  String get aboutHevDesc => 'دستگاه tun که بسته‌های شما را جابه‌جا می‌کند';

  @override
  String aboutAppSummary(String app, String core) {
    return 'اپ $app · هستهٔ Aether $core';
  }

  @override
  String get introHeadline => 'پیش‌فرض، خصوصی';

  @override
  String get introBody =>
      'اوبلیوین ترافیک شما را از هستهٔ Aether رد می‌کند تا شبکه‌ای که به آن وصلید نتواند آن را بخواند یا دستکاری کند.';

  @override
  String get introFeatureTunnelTitle => 'MASQUE روی QUIC';

  @override
  String get introFeatureTunnelBody =>
      'تونلی که شبیه ترافیک معمولی HTTPS دیده می‌شود.';

  @override
  String get introFeatureAccountTitle => 'بدون ثبت‌نام';

  @override
  String get introFeatureAccountBody =>
      'در اولین اجرا یک اکانت اختصاصی ساخته می‌شود.';

  @override
  String get introFeatureControlTitle => 'انتخاب مسیر ترافیک';

  @override
  String get introFeatureControlBody =>
      'تونل انتخابی، DNS دلخواه و انتخاب پروتکل.';

  @override
  String get introGetStarted => 'شروع کنیم';

  @override
  String get introFooter => 'آزاد و متن‌باز · GPL-3.0';

  @override
  String get splitHeaderSubtitle =>
      'برنامه‌های این فهرست کاملاً بدون تونل وصل می‌شوند';

  @override
  String splitBypassCount(String count) {
    return '$count برنامه بدون تونل وصل می‌شوند';
  }

  @override
  String get apply => 'اعمال';

  @override
  String get geoUnavailable => 'موقعیت پیدا نشد';

  @override
  String get routingMode => 'حالت مسیریابی';

  @override
  String get routingSocks => 'فقط پروکسی';

  @override
  String get routingSocksDesc =>
      'فقط برنامه‌هایی که خودتان به پروکسی محلی SOCKS5 یا HTTP وصل کنید از تونل رد می‌شوند';

  @override
  String get routingSystem => 'پروکسی سیستم';

  @override
  String get routingSystemDesc =>
      'پروکسی را برای همهٔ برنامه‌ها تنظیم می‌کند و دسترسی ادمین لازم ندارد';

  @override
  String get routingTunnelDesc =>
      'همهٔ ترافیک دستگاه از تونل رد می‌شود و دسترسی ادمین لازم دارد';

  @override
  String get chipSystemProxy => 'پروکسی سیستم';

  @override
  String get chipSocksOnly => 'فقط پروکسی';

  @override
  String get scannerOff =>
      'اسکن خاموش است و همان گیت‌وی شما مستقیم استفاده می‌شود';

  @override
  String get endpointManualHint => 'اگر گیت‌وی بدهید، اسکن انجام نمی‌شود';

  @override
  String get notificationChannelName => 'وضعیت تونل';

  @override
  String get notificationChannelDesc =>
      'نشان می‌دهد تونل وصل است یا نه و دکمهٔ قطع اتصال دارد';

  @override
  String get notificationPermissionTitle => 'اجازهٔ اعلان';

  @override
  String get notificationPermissionBody =>
      'اوبلیوین برای زنده نگه داشتن تونل در پس‌زمینه به اجازهٔ اعلان نیاز دارد';

  @override
  String get corePsiphon => 'سایفون';

  @override
  String get corePsiphonDesc => 'شبکهٔ سایفون، پنهان پشت CDN';

  @override
  String get coreChainDesc =>
      'شما، WARP، سایفون، اینترنت. خروجی سایفون است و شبکه‌ای که سایفون را بسته اصلاً آن را نمی‌بیند';

  @override
  String get corePsiphonReverseDesc =>
      'شما، سایفون، WARP، اینترنت. خروجی WARP است که از یک خروجی سایفون گرفته می‌شود و شبکهٔ شما اصلاً WARP را نمی‌بیند';

  @override
  String get coreTor => 'تور';

  @override
  String get coreTorDesc => 'فقط تور، بدون تونل دیگری زیرش';

  @override
  String get coreTorChainDesc =>
      'شما، WARP، تور، اینترنت. خروجی تور است و شبکه‌ای که تور را بسته اصلاً آن را نمی‌بیند';

  @override
  String get coreTorReverseDesc =>
      'شما، تور، WARP، اینترنت. خروجی WARP است که از یک خروجی تور گرفته می‌شود و شبکهٔ شما اصلاً WARP را نمی‌بیند';

  @override
  String get chainNeedsTcp =>
      'چون از داخل Aether رد می‌شود، سایفون فقط از پروتکل‌های TCP خودش استفاده می‌کند.';

  @override
  String get psiphonSettings => 'سایفون';

  @override
  String get psiphonCountry => 'کشور';

  @override
  String get psiphonCountryAuto => 'خودکار';

  @override
  String get psiphonCountryDesc =>
      'ترافیک از کدام کشور از شبکهٔ سایفون بیرون برود';

  @override
  String get psiphonMode => 'حالت';

  @override
  String get psiphonModeCdn => 'از طریق CDN';

  @override
  String get psiphonModeCdnDesc => 'وصل شدن به سرورها از طریق CDN';

  @override
  String get psiphonModeAuto => 'خودکار';

  @override
  String get psiphonModeAutoDesc =>
      'سایفون خودش هر پروتکلی را که جواب بدهد انتخاب می‌کند';

  @override
  String get psiphonModeDirect => 'مستقیم';

  @override
  String get psiphonModeDirectDesc => 'اتصال مستقیم به سرورهای سایفون';

  @override
  String get psiphonCdnFronting => 'اتصال از طریق CDN';

  @override
  String get psiphonCdnIps => 'آدرس‌های CDN';

  @override
  String get psiphonCdnIpsDesc =>
      'آدرس‌های IPv4 یا بازه‌های CIDR بیشتر برای اسکن، هر خط یکی';

  @override
  String get psiphonCdnSni => 'نام‌های SNI';

  @override
  String get psiphonCdnSniDesc =>
      'نام‌هایی که به آدرس‌های CDN شما نشان داده می‌شوند، هر خط یکی. فقط همراه آدرس‌های CDN استفاده می‌شود';

  @override
  String get psiphonCdnSets => 'فهرست‌های CDN داخلی';

  @override
  String get psiphonCdnSetsDesc =>
      'کدام فهرست‌های CDN خود سایفون، بعد از آدرس‌های خودتان، امتحان شوند. اگر هیچ‌کدام انتخاب نشود همهٔ فهرست‌ها امتحان می‌شوند، یا اگر آدرس داده‌اید فقط آدرس‌های شما';

  @override
  String get psiphonCdnSetsAll => 'همه';

  @override
  String get psiphonCdnSetsNone => 'فقط آدرس‌های شما';

  @override
  String get psiphonBundledList => 'شروع با فهرست سرورهای همراه برنامه';

  @override
  String get psiphonBundledListDesc =>
      'سایفون با سرورهای همراه برنامه شروع می‌کند تا اتصال اول منتظر دانلود فهرست سرورها نماند';

  @override
  String get psiphonClearData => 'پاک کردن داده‌های سایفون';

  @override
  String get psiphonClearDataDesc =>
      'سرورها و کشورهای خروجی که سایفون یاد گرفته پاک می‌شوند و دوباره از فهرست همراه برنامه یا یک دانلود تازه شروع می‌کند';

  @override
  String get psiphonClearDataBusy =>
      'اول اتصال را قطع کنید؛ اتصال فعلی از این داده‌ها استفاده می‌کند';

  @override
  String get psiphonClearDataConfirm =>
      'سایفون سرورها و کشورهای خروجی که یاد گرفته را فراموش می‌کند. ادامه می‌دهید؟';

  @override
  String get psiphonDataCleared => 'داده‌های سایفون پاک شد';

  @override
  String get psiphonDataNotCleared => 'داده‌های سایفون پاک نشد';

  @override
  String get psiphonUnprovisioned =>
      'این نسخه اعتبارنامهٔ سایفون را ندارد، پس سایفون نمی‌تواند وصل شود';

  @override
  String get psiphonNotAvailable =>
      'تنظیمات سایفون فقط وقتی سایفون روشن است اثر دارد';

  @override
  String get fastFirstConnect => 'اتصال اول سریع';

  @override
  String get fastFirstConnectDesc =>
      'اول اتصال ساده را امتحان می‌کند و اگر جواب نداد، سراغ مخفی‌سازی می‌رود';

  @override
  String get protocolMim => 'MASQUE در MASQUE';

  @override
  String get protocolMimDesc =>
      'دو هاپ MASQUE، برای گرفتن آدرس خروجی از یک رنج دیگر';

  @override
  String get sectionWarp => 'WARP';

  @override
  String get masqueServer => 'سرور MASQUE';

  @override
  String protocolRunsAsMasque(String engine) {
    return 'وقتی $engine قبل از WARP باشد، WARP فقط با HTTP/⁠2 وصل می‌شود؛ برای همین این پروتکل به‌صورت MASQUE وصل می‌شود';
  }

  @override
  String get placeOff => 'خاموش';

  @override
  String get placePsiphonOffDesc => 'فقط WARP، بدون سایفون';

  @override
  String get placeTorOffDesc => 'فقط WARP، بدون تور';

  @override
  String get placePsiphonChain => 'اول WARP، بعد سایفون';

  @override
  String get placePsiphonReverse => 'اول سایفون، بعد WARP';

  @override
  String get placePsiphonOnly => 'فقط سایفون';

  @override
  String get placeTorChain => 'اول WARP، بعد تور';

  @override
  String get placeTorReverse => 'اول تور، بعد WARP';

  @override
  String get placeTorOnly => 'فقط تور';

  @override
  String placeTurnsOff(String engine) {
    return '$engine خاموش می‌شود؛ این دو فقط وقتی با هم کار می‌کنند که یکی داخل WARP و دیگری بیرون آن باشد';
  }

  @override
  String get psiphonDetails => 'تنظیمات سایفون';

  @override
  String get scanVerified => 'تأییدشده';

  @override
  String get scanVerifiedDesc =>
      'فقط سرورهایی که واقعاً جواب داده‌اند، نه سرورهای حدسی';

  @override
  String get obfuscationFirewall => 'فایروال';

  @override
  String get obfuscationFirewallDesc =>
      'پیش‌فرض MASQUE، مخصوص فایروال‌های فیلترکننده';

  @override
  String get obfuscationGfw => 'GFW';

  @override
  String get obfuscationGfwDesc =>
      'شدیدترین پروفایل، برای وقتی که هیچ‌چیز دیگری جواب نمی‌دهد';

  @override
  String get torRelaysTitle => 'منبع پل‌ها';

  @override
  String get torRelaysDesc =>
      'وقتی شبکه تور را بسته باشد، پل‌ها از کجا گرفته شوند';

  @override
  String get torRelaysAuto => 'BridgeDB و رله‌ها';

  @override
  String get torRelaysOnly => 'فقط رله‌ها';

  @override
  String get torRelaysOff => 'فقط BridgeDB';

  @override
  String get torRelayPorts => 'پورت رله‌ها';

  @override
  String get torRelayPortsWeb => 'پورت‌های وب';

  @override
  String get torRelayPortsWebDesc =>
      'فقط رله‌های روی ۸۰ و ۴۴۳، همان پورت‌هایی که فایروال‌های سخت‌گیر معمولاً باز می‌گذارند';

  @override
  String get torRelayPortsAny => 'هر پورتی';

  @override
  String get torRelayPortsAnyDesc => 'همهٔ رله‌ها، روی هر پورتی که باشند';

  @override
  String get torBridges => 'پل‌ها';

  @override
  String get torBridgesDesc =>
      'تور کی از پل استفاده کند؛ پل‌ها تور را از دید شبکه‌ای که آن را بسته پنهان می‌کنند';

  @override
  String get torBridgesAuto => 'وقتی تور بسته است';

  @override
  String get torBridgesFirst => 'از همان اول';

  @override
  String get torBridgesNever => 'هرگز';

  @override
  String get torBridgesOwn => 'پل‌های خودم';

  @override
  String get torBridgeLines => 'خط‌های پل';

  @override
  String get torBridgeLinesDesc =>
      'هر خط یک پل، به همان شکل torrc: ⁦obfs4 1.2.3.4:443 FINGERPRINT cert=… iat-mode=0⁩';

  @override
  String get torBridgeLinesRefusal => 'دست‌کم یک خط پل بنویسید';

  @override
  String get exitLocTitle => 'کشور خروجی';

  @override
  String get exitLocDesc =>
      'اگر IP خروجی مال کشوری بود که نمی‌خواهید، دوباره وصل می‌شود. خالی بگذارید تا هر کشوری قبول شود';

  @override
  String get exitLocHint => '!IR,AZ,RU';

  @override
  String get exitLocRefusal =>
      'کد دوحرفی کشورها را با ویرگول جدا کنید و برای رد کردن، ! را اول بگذارید؛ مثل !IR,RU یا DE,NL';

  @override
  String get findGateway => 'پیدا کردن گیت‌وی';

  @override
  String get findGatewayDesc =>
      'یک بار همین حالا اسکن می‌کند و بهترین گیت‌وی را نگه می‌دارد تا اتصال‌های بعدی بدون اسکن انجام شوند';

  @override
  String get findGatewayRunning =>
      'دنبال گیت‌وی‌ای می‌گردد که روی این شبکه جواب بدهد. ممکن است چند دقیقه طول بکشد';

  @override
  String gatewayFound(String gateway) {
    return '⁦$gateway⁩ پیدا شد و حالا گیت‌وی تنظیمات شماست';
  }

  @override
  String gatewayNotFound(String reason) {
    return 'گیت‌وی‌ای پیدا نشد. $reason';
  }

  @override
  String get jobsNeedDisconnect =>
      'اول اتصال را قطع کنید؛ اتصال فعلی از همین کلیدها استفاده می‌کند';

  @override
  String get activeModeLabel => 'حالت';

  @override
  String get apiSni => 'نام سرور WARP API';

  @override
  String get apiSniDesc =>
      'نامی که ClientHello درخواست‌های WARP API می‌فرستد؛ با ECH، نام داخل ClientHello رمزشده. خالی یعنی همان نام API. کلادفلر نام سروری را که با نام API فرق داشته باشد رد می‌کند';

  @override
  String get copied => 'کپی شد';

  @override
  String get copy => 'کپی';

  @override
  String get coreCommand => 'فرمان Aether';

  @override
  String get coreCommandDesc =>
      'از روی تنظیمات شما ساخته می‌شود. اگر ویرایشش کنید، فرمان خودتان اجرا می‌شود و تنظیمات دیگر آن را تغییر نمی‌دهند، به‌جز پورت‌ها، مسیریابی و DNS که همچنان از برنامه می‌آیند';

  @override
  String get coreCommandEdited =>
      'فرمان خودتان اجرا می‌شود و تغییر تنظیمات به آن نمی‌رسد';

  @override
  String get coreCommandEmpty => 'گزینه‌های هسته را بعد از aether بنویسید';

  @override
  String coreCommandHttpProxy(String address) {
    return '⁦--http-proxy $address⁩ را نگه دارید؛ برنامه کشور خروجی را از همین راه پیدا می‌کند';
  }

  @override
  String coreCommandListener(String address) {
    return '⁦--bind $address⁩ را نگه دارید؛ برنامه از همین آدرس به هسته وصل می‌شود';
  }

  @override
  String get coreCommandQuotes => 'یک علامت نقل‌قول باز مانده است';

  @override
  String get coreCommandRowDesc =>
      'فرمانی را که برنامه اجرا می‌کند ببینید، یا فرمان خودتان را بنویسید';

  @override
  String get coreCommandStale =>
      'فرمان شما دیگر با پورت‌های برنامه جور نیست، برای همین فرمانی که از تنظیمات ساخته می‌شود اجرا می‌شود';

  @override
  String get coreCommandUseSettings => 'استفاده از تنظیمات';

  @override
  String get errorApp => 'خطای برنامه';

  @override
  String get errorsClear => 'پاک کردن خطاها';

  @override
  String get errorsClearConfirm => 'همهٔ خطاهای ذخیره‌شده پاک شوند؟';

  @override
  String get errorsDesc =>
      'خطاهای برنامه و توقف‌های تونل این‌جا می‌مانند، حتی بعد از بسته شدن برنامه';

  @override
  String get errorsEmpty => 'تا حالا خطایی پیش نیامده';

  @override
  String get errorsTab => 'خطاها';

  @override
  String get errorTunnel => 'تونل قطع شد';

  @override
  String get fingerprintChrome120 => 'کروم ۱۲۰';

  @override
  String get fingerprintChrome120Desc =>
      'کروم قبل از کلیدهای پساکوانتومی: یک ClientHello کوچک‌تر که در یک بسته جا می‌شود';

  @override
  String get fingerprintChromeDesc => 'کروم امروزی، با تبادل کلید پساکوانتومی';

  @override
  String get fingerprintFirefoxDesc => 'ClientHello فایرفاکس، بدون GREASE';

  @override
  String get fingerprintGoDesc => 'TLS برنامه‌هایی که با Go نوشته شده‌اند';

  @override
  String get fingerprintSemiPythonDesc =>
      'نزدیک به TLS پایتون، همان‌طور که اسکریپت‌ها و ابزارها می‌فرستند';

  @override
  String get fragmentDelayDesc =>
      'فاصلهٔ تکه‌ها به میلی‌ثانیه: یک عدد یا یک بازه، از ۰ تا ۱۰۰۰. پیش‌فرض: ۲ تا ۱۰';

  @override
  String get fragmentDelayRefusal =>
      'یک عدد یا بازه‌ای مثل 2-10 بنویسید، از ۰ تا ۱۰۰۰';

  @override
  String get fragmentSizeDesc =>
      'تعداد بایت هر تکه: یک عدد یا یک بازه، از ۱ تا ۴۰۹۶. پیش‌فرض: ۸ تا ۱۶';

  @override
  String get fragmentSizeRefusal =>
      'یک عدد یا بازه‌ای مثل 16-32 بنویسید، از ۱ تا ۴۰۹۶';

  @override
  String gatewayServerNameMoved(String name) {
    return 'گیت‌وی‌ها فقط به نام ⁦$name⁩ جواب دادند، برای همین این نام حالا اول نام‌های سرور MASQUE است.';
  }

  @override
  String get keyGoolHop => 'WireGuard داخل MASQUE';

  @override
  String keyIdentityLine(String kind, String device, String ipv4, String ipv6) {
    return '$kind: دستگاه ⁦$device⁩، IPv4 ⁦$ipv4⁩، IPv6 ⁦$ipv6⁩';
  }

  @override
  String keyInnerHop(String kind) {
    return '$kind، هاپ داخلی';
  }

  @override
  String get logFilterErrors => 'فقط خطاها';

  @override
  String get logFilterEverything => 'همهٔ سطح‌ها';

  @override
  String get logFilterInfo => 'اطلاعات و بالاتر';

  @override
  String get logFilterLevel => 'خط‌هایی که نشان داده شوند';

  @override
  String get logFilterWarnings => 'هشدارها و خطاها';

  @override
  String get logHideAddresses => 'پنهان کردن آدرس‌ها';

  @override
  String get logHideAddressesDesc =>
      'آدرس‌های IP، ایمیل‌ها و مشخصات دستگاه را در صفحه و در متنی که کپی یا ارسال می‌کنید می‌پوشاند';

  @override
  String get logJumpLatest => 'آخرین خط';

  @override
  String get logJumpTop => 'اولین خط';

  @override
  String get logLimit => 'تعداد خط‌ها';

  @override
  String logLimitAuto(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'خودکار ($countString)';
  }

  @override
  String logLimitCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString خط';
  }

  @override
  String get logLimitDesc =>
      'خط‌های قدیمی‌تر از این تعداد پاک می‌شوند. حالت خودکار روی دستگاه‌های کم‌حافظه خط کمتری نگه می‌دارد';

  @override
  String get logLineCopied => 'خط کپی شد';

  @override
  String get logNotSaved => 'فایل ذخیره نشد';

  @override
  String get logOptions => 'تنظیمات لاگ';

  @override
  String get logSave => 'ذخیره در فایل';

  @override
  String logSaved(String path) {
    return 'در ⁦$path⁩ ذخیره شد';
  }

  @override
  String get logsClearConfirm =>
      'همهٔ خط‌های لاگ، حتی آن‌هایی که روی دستگاه ذخیره شده‌اند، پاک شوند؟';

  @override
  String get logShare => 'اشتراک‌گذاری';

  @override
  String get logsNoMatch => 'هیچ خطی با این فیلترها جور نیست';

  @override
  String get logSourceAll => 'همه';

  @override
  String get logSourceApp => 'برنامه';

  @override
  String get logSourceCore => 'هسته';

  @override
  String get logSourceTunnel => 'تونل';

  @override
  String get logTime => 'زمان';

  @override
  String get logTimeFull => 'تاریخ و ساعت کامل';

  @override
  String get logTimeHidden => 'پنهان';

  @override
  String get logTimeShort => 'فقط ساعت';

  @override
  String get masqueSniRefusal =>
      'نام دامنه‌ها را مثل www.cloudflare.com بنویسید و با ویرگول از هم جدا کنید';

  @override
  String get ownValue => 'مقدار دلخواه…';

  @override
  String psiphonHelperDesc(String country) {
    return 'سایفون در $country فقط هندشیک را انجام می‌دهد. این تنظیمات برای همان استفاده می‌شود و خروجی از تنظیم هندشیک پیروی می‌کند';
  }

  @override
  String get psiphonHelperTitle => 'سایفون برای هندشیک';

  @override
  String get psiphonTactics => 'تاکتیک‌ها';

  @override
  String get psiphonTacticsAutoDesc =>
      'انتخاب هسته: خاموش، چون سایفون این‌جا پشت هسته کار می‌کند';

  @override
  String get psiphonTacticsDesc =>
      'تنظیماتی که سایفون قبل از اتصال برای شبکهٔ شما می‌گیرد';

  @override
  String get psiphonTacticsOffDesc => 'فقط با تنظیمات داخلی خود سایفون وصل شود';

  @override
  String get psiphonTacticsOnDesc =>
      'اول آن‌ها را بگیرد؛ روی شبکه‌ای که سخت فیلتر شده کمک می‌کند ولی بیشتر طول می‌کشد';

  @override
  String tlsDetailsPresetNote(String name) {
    return 'این‌ها مقدارهای $name است. اگر هر کدام را عوض کنید، اثر انگشت «دلخواه» می‌شود.';
  }

  @override
  String get valueOn => 'روشن';

  @override
  String secondsValue(int seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString ثانیه';
  }

  @override
  String get versionMissing => 'در دسترس نیست';

  @override
  String get sectionXray => 'Xray';

  @override
  String get sectionConnection => 'اتصال';

  @override
  String get connectionMethod => 'روش اتصال';

  @override
  String get methodWarpDesc =>
      'WARP کلادفلر با هستهٔ Aether. می‌توانید آن را با سایفون یا تور ترکیب کنید';

  @override
  String get methodXrayDesc =>
      'سرور VLESS، VMess، Trojan یا Shadowsocks خودتان، با لینک اشتراک';

  @override
  String get methodNeedsDisconnect => 'برای عوض کردنش اول اتصال را قطع کنید';

  @override
  String get warpSettings => 'تنظیمات WARP';

  @override
  String get torSettings => 'تنظیمات تور';

  @override
  String get xraySettings => 'تنظیمات Xray';

  @override
  String get sectionChain => 'ترکیب با سایفون و تور';

  @override
  String get sectionAccount => 'اکانت';

  @override
  String get sectionRouting => 'ترافیک';

  @override
  String get xrayServer => 'سرور';

  @override
  String get xrayServerUnset => 'تنظیم‌نشده';

  @override
  String get xrayServerDesc =>
      'لینک vless، vmess، trojan یا ss را اینجا بچسبانید';

  @override
  String get xrayLinkTitle => 'ایمپورت لینک اشتراک';

  @override
  String get xrayLinkHint =>
      '«⁦vless://⁩»، «⁦vmess://⁩»، «⁦trojan://⁩» یا «⁦ss://⁩»';

  @override
  String get xrayLinkInvalid => 'این لینک خوانده نشد';

  @override
  String get xrayLinkEmpty => 'برای استفاده از Xray یک لینک اشتراک بچسبانید';

  @override
  String get dialMode => 'dialMode';

  @override
  String get dialModeDesc =>
      'کاری که Xray با اولین بسته‌های هر اتصال می‌کند تا از فیلترینگ رد شود';

  @override
  String get dialModeOffDesc =>
      'اولین بسته‌ها همان‌طور که هستند فرستاده می‌شوند';

  @override
  String get dialModeOobDesc => 'یک بایت urgent به اولین بسته اضافه می‌کند';

  @override
  String get dialModeOobTwoDesc =>
      'به هر کدام از دو بستهٔ اول یک بایت urgent اضافه می‌کند';

  @override
  String get dialModeTtlDesc => 'اولین بسته را با TTL 10 می‌فرستد';

  @override
  String dialModeDecoyDesc(String name) {
    return 'اول یک ClientHello طعمه برای $name می‌فرستد که قبل از رسیدن به سرور از بین می‌رود و بعد ClientHello واقعی می‌رود. TTL برای هر سرور جدا اندازه گرفته می‌شود';
  }

  @override
  String get dialModeOwnDesc =>
      'یک گزینه یا چند گزینه که با «;» جدا شده‌اند، مثل oob.0,0 یا Decoy222.auto.hcaptcha.com';

  @override
  String get dialModeRefusal =>
      'به شکل oob.N، ttl.N یا ⁦Decoy222.…⁩ بنویسید و با «;» جدا کنید';

  @override
  String get kernelTitle => 'کرنل';

  @override
  String kernelDecoySupported(String version) {
    return 'لینوکس ⁦$version⁩: Decoy222 روی این دستگاه کار می‌کند';
  }

  @override
  String kernelDecoyUnsupported(String version) {
    return 'لینوکس ⁦$version⁩: Decoy222 برای کار درست روی این دستگاه به کرنل 4.19 یا جدیدتر نیاز دارد';
  }
}
