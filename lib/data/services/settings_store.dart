import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:shared_preferences/shared_preferences.dart';

import '../models/log_entry.dart';
import '../models/tunnel_settings.dart';
import 'psiphon_data.dart';

const List<String> supportedLocaleCodes = <String>['en', 'fa'];

const String fallbackLocaleCode = 'en';

String resolveDeviceLocaleCode() {
  for (final locale in PlatformDispatcher.instance.locales) {
    final code = locale.languageCode.toLowerCase();
    if (supportedLocaleCodes.contains(code)) return code;
  }
  return fallbackLocaleCode;
}

enum Appearance { dark, black, light, system }

class AppPreferences {
  const AppPreferences({
    this.appearance = Appearance.dark,
    this.logLimit = 0,
    this.logTimestamps = TimestampStyle.time,
    this.logHideAddresses = true,
    this.localeCode = fallbackLocaleCode,
    this.introSeen = false,
    this.devNoteSeen = false,
  });

  final Appearance appearance;
  final int logLimit;
  final TimestampStyle logTimestamps;
  final bool logHideAddresses;
  final String localeCode;
  final bool introSeen;
  final bool devNoteSeen;

  Locale get locale => Locale(localeCode);

  AppPreferences copyWith({
    Appearance? appearance,
    int? logLimit,
    TimestampStyle? logTimestamps,
    bool? logHideAddresses,
    String? localeCode,
    bool? introSeen,
    bool? devNoteSeen,
  }) {
    return AppPreferences(
      appearance: appearance ?? this.appearance,
      logLimit: logLimit ?? this.logLimit,
      logTimestamps: logTimestamps ?? this.logTimestamps,
      logHideAddresses: logHideAddresses ?? this.logHideAddresses,
      localeCode: localeCode ?? this.localeCode,
      introSeen: introSeen ?? this.introSeen,
      devNoteSeen: devNoteSeen ?? this.devNoteSeen,
    );
  }
}

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SettingsStore> open() async =>
      SettingsStore(await SharedPreferences.getInstance());

  static const String _prefix = 'core.';

  static const _kThemeMode = 'app.themeMode';
  static const _kLogLimit = 'app.logLimit';
  static const _kLogTimestamps = 'app.logTimestamps';
  static const _kLogHideAddresses = 'app.logHideAddresses';
  static const _kLocale = 'app.locale';
  static const _kIntroSeen = 'app.introSeen';
  static const _kDevNoteSeen = 'app.devNoteSeen';
  static const _kPsiphonRegions = 'psiphon.regions';

  Map<String, Object>? _stored;

  Map<String, Object?> _readSaved() => <String, Object?>{
    for (final key in _prefs.getKeys())
      if (key.startsWith(_prefix))
        key.substring(_prefix.length): _prefs.get(key),
  };

  TunnelSettings readTunnelSettings() {
    final saved = _readSaved();
    final migrated = TunnelSettings.migrateStore(saved);
    _saveMigration(saved, migrated);

    final settings = TunnelSettings.fromStore(migrated);
    _stored = settings.toStore();
    return settings;
  }

  void _saveMigration(Map<String, Object?> before, Map<String, Object?> after) {
    for (final key in before.keys) {
      if (!after.containsKey(key)) unawaited(_prefs.remove('$_prefix$key'));
    }
    for (final entry in after.entries) {
      final value = entry.value;
      if (value == null || _unchanged(before[entry.key], value)) continue;
      unawaited(_put(entry.key, value));
    }
  }

  static bool _unchanged(Object? stored, Object next) {
    if (stored is List && next is List) {
      if (stored.length != next.length) return false;
      for (var i = 0; i < stored.length; i++) {
        if (stored[i] != next[i]) return false;
      }
      return true;
    }
    return stored == next;
  }

  Future<void> _put(String key, Object value) async {
    final name = '$_prefix$key';
    switch (value) {
      case final String text:
        await _prefs.setString(name, text);
      case final int number:
        await _prefs.setInt(name, number);
      case final bool flag:
        await _prefs.setBool(name, flag);
      case final List<String> items:
        await _prefs.setStringList(name, items);
      case final List<Object?> items:
        await _prefs.setStringList(name, items.whereType<String>().toList());
    }
  }

  Future<void> writeTunnelSettings(TunnelSettings settings) async {
    final next = settings.toStore();
    final stored = _stored;
    _stored = next;

    for (final entry in next.entries) {
      if (stored != null && _unchanged(stored[entry.key], entry.value)) {
        continue;
      }
      await _put(entry.key, entry.value);
    }
  }

  Future<void> resetTunnelSettings() async {
    _stored = null;
    final keys = _prefs.getKeys().where((key) => key.startsWith(_prefix));
    for (final key in keys.toList()) {
      await _prefs.remove(key);
    }
  }

  AppPreferences readAppPreferences() {
    final themeName = _prefs.getString(_kThemeMode);
    return AppPreferences(
      appearance: Appearance.values.firstWhere(
        (appearance) => appearance.name == themeName,
        orElse: () => Appearance.dark,
      ),
      logLimit: _prefs.getInt(_kLogLimit) ?? 0,
      logTimestamps: TimestampStyle.fromWire(_prefs.getString(_kLogTimestamps)),
      logHideAddresses: _prefs.getBool(_kLogHideAddresses) ?? true,
      localeCode: _prefs.getString(_kLocale) ?? resolveDeviceLocaleCode(),
      introSeen: _prefs.getBool(_kIntroSeen) ?? false,
      devNoteSeen: _prefs.getBool(_kDevNoteSeen) ?? false,
    );
  }

  Future<void> writeAppPreferences(AppPreferences prefs) async {
    await _prefs.setString(_kThemeMode, prefs.appearance.name);
    await _prefs.setInt(_kLogLimit, prefs.logLimit);
    await _prefs.setString(_kLogTimestamps, prefs.logTimestamps.wire);
    await _prefs.setBool(_kLogHideAddresses, prefs.logHideAddresses);
    await _prefs.setBool(_kIntroSeen, prefs.introSeen);
    await _prefs.setBool(_kDevNoteSeen, prefs.devNoteSeen);
  }

  bool get hasLocaleOverride => _prefs.getString(_kLocale) != null;

  Set<String> readPsiphonRegions() => <String>{
    for (final code
        in _prefs.getStringList(_kPsiphonRegions) ?? const <String>[])
      if (PsiphonServerList.isCountryCode(code)) code,
  };

  Future<void> writePsiphonRegions(Set<String> regions) async {
    await _prefs.setStringList(_kPsiphonRegions, regions.toList()..sort());
  }

  Future<void> writeLocaleOverride(String code) async {
    await _prefs.setString(_kLocale, code);
  }
}
