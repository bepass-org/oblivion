import 'dart:io';

enum LogSource { app, core, tunnel }

enum LogLevel { debug, info, warn, error }

enum TimestampStyle {
  full('full'),
  time('time'),
  hidden('hidden');

  const TimestampStyle(this.wire);

  final String wire;

  static TimestampStyle fromWire(String? value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => time);
}

class LogEntry {
  const LogEntry({
    required this.id,
    required this.time,
    required this.source,
    required this.level,
    required this.origin,
    required this.message,
  });

  final int id;
  final DateTime time;
  final LogSource source;
  final LogLevel level;
  final String origin;
  final String message;

  static final RegExp _stamp = RegExp(
    r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z)\s+',
  );
  static final RegExp _label = RegExp(r'^\[([A-Za-z][\w.-]*)\]\s?');
  static final RegExp _header = RegExp(
    r'^\[(\d{4}-\d{2}-\d{2}T[^\s\]]+)\s+(TRACE|DEBUG|INFO|WARN|ERROR)\s+([^\]]*)\]\s?',
  );

  static const Map<String, LogSource> _sources = <String, LogSource>{
    'app': LogSource.app,
    'tunnel': LogSource.tunnel,
    'hevtun': LogSource.tunnel,
    'hev': LogSource.tunnel,
  };

  factory LogEntry.parse(
    String line, {
    required int id,
    required DateTime receivedAt,
  }) {
    var rest = line.trimRight();
    DateTime? time;

    final stamp = _stamp.firstMatch(rest);
    if (stamp != null) {
      time = DateTime.tryParse(stamp.group(1)!);
      rest = rest.substring(stamp.end);
    }

    var origin = '';
    final label = _label.firstMatch(rest);
    if (label != null) {
      origin = label.group(1)!.toLowerCase();
      rest = rest.substring(label.end);
    }

    LogLevel? level;
    final header = _header.firstMatch(rest);
    if (header != null) {
      time ??= DateTime.tryParse(header.group(1)!);
      level = _levelOf(header.group(2)!);
      if (origin.isEmpty) origin = header.group(3)!.split('::').first.trim();
      rest = rest.substring(header.end);
    }

    return LogEntry(
      id: id,
      time: time ?? receivedAt,
      source: _sources[origin] ?? LogSource.core,
      level: _refine(level, rest),
      origin: origin.isEmpty ? 'aether' : origin,
      message: rest,
    );
  }

  factory LogEntry.app(
    String message, {
    required int id,
    required DateTime time,
    LogLevel level = LogLevel.info,
  }) => LogEntry(
    id: id,
    time: time,
    source: LogSource.app,
    level: level,
    origin: 'app',
    message: message,
  );

  static LogLevel _levelOf(String name) => switch (name) {
    'ERROR' => LogLevel.error,
    'WARN' => LogLevel.warn,
    'INFO' => LogLevel.info,
    _ => LogLevel.debug,
  };

  static LogLevel _refine(LogLevel? level, String message) {
    final text = message.trimLeft();
    if (text.startsWith('Error:')) return LogLevel.error;
    if (level != null) return level;
    if (text.startsWith('[-]') || text.startsWith('[!]')) return LogLevel.warn;
    return LogLevel.info;
  }

  String stampOf(TimestampStyle style) {
    switch (style) {
      case TimestampStyle.hidden:
        return '';
      case TimestampStyle.full:
        return time.toUtc().toIso8601String();
      case TimestampStyle.time:
        final local = time.toLocal();
        String two(int value) => value.toString().padLeft(2, '0');
        return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
    }
  }

  String text({required TimestampStyle style, required bool hideAddresses}) {
    final stamp = stampOf(style);
    final body = hideAddresses ? LogPrivacy.mask(message) : message;
    final level = switch (this.level) {
      LogLevel.debug => 'DEBUG',
      LogLevel.info => 'INFO',
      LogLevel.warn => 'WARN',
      LogLevel.error => 'ERROR',
    };
    return <String>[
      if (stamp.isNotEmpty) stamp,
      level.padRight(5),
      '[$origin]',
      body,
    ].join(' ');
  }

  bool matches(String query) {
    if (query.isEmpty) return true;
    final needle = query.toLowerCase();
    return message.toLowerCase().contains(needle) ||
        origin.toLowerCase().contains(needle);
  }
}

class LogPrivacy {
  const LogPrivacy._();

  static final RegExp _ipv4 = RegExp(
    r'(?<!\d)(?<!\d\.)(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?!\d)(?!\.\d)',
  );
  static final RegExp _ipv6 = RegExp(
    r'(?<![\w:.])(?:[0-9A-Fa-f]{0,4}:){2,7}[0-9A-Fa-f]{0,4}(?![\w:])',
  );
  static final RegExp _email = RegExp(
    r'([A-Za-z0-9._%+-])[A-Za-z0-9._%+-]*@([A-Za-z0-9.-]+\.[A-Za-z]{2,})',
  );
  static final RegExp _hardware = RegExp(r'\b(cpus|mem)=\d+(MB)?\b');
  static final RegExp _uuid = RegExp(
    r'\b([0-9a-fA-F]{8})-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b',
  );

  static const Set<String> _kept = <String>{'127.0.0.1', '0.0.0.0'};

  static String mask(String text) {
    var masked = text.replaceAllMapped(_email, (m) => '${m[1]}***@${m[2]}');
    masked = masked.replaceAllMapped(_ipv4, (m) {
      final address = m[0]!;
      if (_kept.contains(address)) return address;
      final octets = <int?>[for (var i = 1; i <= 4; i++) int.tryParse(m[i]!)];
      if (octets.any((octet) => octet == null || octet > 255)) return address;
      return '${m[1]}.${m[2]}.x.x';
    });
    masked = masked.replaceAllMapped(_ipv6, (m) {
      final address = m[0]!;
      if (InternetAddress.tryParse(address)?.type != InternetAddressType.IPv6) {
        return address;
      }
      final groups = address.split(':');
      if (groups.length < 3 || groups[0].isEmpty || groups[1].isEmpty) {
        return 'x::x';
      }
      return '${groups[0]}:${groups[1]}:x::x';
    });
    masked = masked.replaceAllMapped(_uuid, (m) => '${m[1]}-…');
    return masked.replaceAllMapped(_hardware, (m) => '${m[1]}=x');
  }
}
