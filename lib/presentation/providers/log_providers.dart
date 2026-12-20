import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/log_entry.dart';
import '../../data/services/crash_book.dart';
import '../../data/services/tunnel_channel.dart';
import 'app_providers.dart';

final crashBookProvider = Provider<CrashBook>((ref) => CrashBook(null));

class CrashHistory extends Notifier<List<CrashRecord>> {
  @override
  List<CrashRecord> build() {
    final book = ref.watch(crashBookProvider);
    final changes = book.changes.listen((_) => state = book.records);
    ref.onDispose(changes.cancel);
    return book.records;
  }

  void clear() => ref.read(crashBookProvider).clear();
}

final crashHistoryProvider = NotifierProvider<CrashHistory, List<CrashRecord>>(
  CrashHistory.new,
);

final deviceMemoryProvider = FutureProvider<int?>((ref) async {
  try {
    return await ref.watch(tunnelChannelProvider).deviceMemoryMb();
  } on Object {
    return null;
  }
});

int automaticLogLimit(int? memoryMb) {
  if (memoryMb == null) return 2000;
  if (memoryMb < 2048) return 500;
  if (memoryMb < 4096) return 1000;
  return 2000;
}

const List<int> logLimitChoices = <int>[500, 1000, 2000, 5000];

class LogBook extends Notifier<int> {
  static const Duration _batch = Duration(milliseconds: 150);

  final List<LogEntry> _entries = <LogEntry>[];
  final List<String> _early = <String>[];
  Set<String> _restored = const <String>{};
  DateTime _restoredUntil = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _bump;
  int _nextId = 0;
  bool _ready = false;
  late TunnelChannel _channel;

  List<LogEntry> get entries => UnmodifiableListView<LogEntry>(_entries);

  int get capacity {
    final chosen = ref.read(appPreferencesProvider).logLimit;
    if (chosen > 0) return chosen;
    return automaticLogLimit(ref.read(deviceMemoryProvider).value);
  }

  @override
  int build() {
    _channel = ref.watch(tunnelChannelProvider);
    final lines = _channel.logStream.listen(_onLine, onError: (Object _) {});
    final crashes = ref.watch(crashBookProvider).changes.listen(_onCrash);
    ref.listen(
      appPreferencesProvider.select((prefs) => prefs.logLimit),
      (_, _) => _trim(),
    );
    ref.listen(deviceMemoryProvider, (_, _) => _trim());
    ref.onDispose(() {
      lines.cancel();
      crashes.cancel();
      _bump?.cancel();
    });
    unawaited(Future<void>.microtask(_loadRetained));
    return 0;
  }

  void app(String message, {LogLevel level = LogLevel.info}) {
    _entries.add(
      LogEntry.app(message, id: _nextId++, time: DateTime.now(), level: level),
    );
    _settle();
  }

  Future<void> clear() async {
    _entries.clear();
    _early.clear();
    _publish();
    try {
      await _channel.clearLogs();
    } on Object {
      return;
    }
  }

  String export({
    required Iterable<LogEntry> entries,
    required TimestampStyle style,
    required bool hideAddresses,
  }) => entries
      .map((entry) => entry.text(style: style, hideAddresses: hideAddresses))
      .join('\n');

  String tail(int count) {
    final from = _entries.length > count ? _entries.length - count : 0;
    return export(
      entries: _entries.sublist(from),
      style: TimestampStyle.full,
      hideAddresses: false,
    );
  }

  void _onLine(String line) {
    if (line.trim().isEmpty) return;
    if (!_ready) {
      _early.add(line);
      return;
    }
    if (_restored.contains(line.trimRight()) &&
        DateTime.now().isBefore(_restoredUntil)) {
      return;
    }
    _entries.add(
      LogEntry.parse(line, id: _nextId++, receivedAt: DateTime.now()),
    );
    _settle();
  }

  void _onCrash(CrashRecord? record) {
    if (record == null || record.kind != CrashKind.app) return;
    app(record.title, level: LogLevel.error);
  }

  Future<void> _loadRetained() async {
    var retained = '';
    try {
      retained = await _channel.readLogs();
    } on Object {
      retained = '';
    }
    if (!ref.mounted) return;

    final lines = retained
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final now = DateTime.now();
    final restored = <LogEntry>[
      for (final line in lines)
        LogEntry.parse(line, id: _nextId++, receivedAt: now),
    ];
    final known = lines
        .skip(lines.length > 200 ? lines.length - 200 : 0)
        .map((line) => line.trimRight())
        .toSet();
    _entries.insertAll(0, restored);
    for (final line in _early) {
      if (known.contains(line.trimRight())) continue;
      _entries.add(LogEntry.parse(line, id: _nextId++, receivedAt: now));
    }
    _early.clear();
    _restored = known;
    _restoredUntil = now.add(const Duration(seconds: 10));
    _ready = true;
    _trim();
  }

  void _trim() {
    final limit = capacity;
    if (_entries.length > limit) {
      _entries.removeRange(0, _entries.length - limit);
    }
    _publish();
  }

  void _settle() {
    final limit = capacity;
    if (_entries.length > limit) {
      _entries.removeRange(0, _entries.length - limit);
    }
    _bump ??= Timer(_batch, () {
      _bump = null;
      _publish();
    });
  }

  void _publish() {
    if (!ref.mounted) return;
    state = state + 1;
  }
}

final logBookProvider = NotifierProvider<LogBook, int>(LogBook.new);
