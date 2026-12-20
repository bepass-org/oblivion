import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

enum CrashKind { app, tunnel }

class CrashRecord {
  const CrashRecord({
    required this.time,
    required this.kind,
    required this.title,
    required this.detail,
  });

  final DateTime time;
  final CrashKind kind;
  final String title;
  final String detail;

  Map<String, Object> toJson() => <String, Object>{
    'time': time.toUtc().toIso8601String(),
    'kind': kind.name,
    'title': title,
    'detail': detail,
  };

  static CrashRecord? fromJson(Object? value) {
    if (value is! Map) return null;
    final time = DateTime.tryParse('${value['time']}');
    final title = value['title'];
    if (time == null || title is! String) return null;
    final detail = value['detail'];
    return CrashRecord(
      time: time,
      kind: value['kind'] == CrashKind.tunnel.name
          ? CrashKind.tunnel
          : CrashKind.app,
      title: title,
      detail: detail is String ? detail : '',
    );
  }

  String get report =>
      '${time.toUtc().toIso8601String()} ${kind.name}: $title'
      '${detail.isEmpty ? '' : '\n\n$detail'}';
}

class CrashBook {
  CrashBook(this._file) {
    _records = _read();
  }

  static const int capacity = 30;
  static const int detailLimit = 24000;

  static Future<CrashBook> open() async {
    try {
      final directory = await getApplicationSupportDirectory();
      return CrashBook(
        File('${directory.path}${Platform.pathSeparator}crashes.json'),
      );
    } on Object {
      return CrashBook(null);
    }
  }

  final File? _file;
  late List<CrashRecord> _records;
  final StreamController<CrashRecord?> _changes =
      StreamController<CrashRecord?>.broadcast();

  List<CrashRecord> get records => List<CrashRecord>.unmodifiable(_records);

  Stream<CrashRecord?> get changes => _changes.stream;

  List<CrashRecord> _read() {
    final file = _file;
    if (file == null) return <CrashRecord>[];
    try {
      if (!file.existsSync()) return <CrashRecord>[];
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is! List) return <CrashRecord>[];
      return <CrashRecord>[
        for (final item in decoded) ?CrashRecord.fromJson(item),
      ];
    } on Object {
      return <CrashRecord>[];
    }
  }

  void _write() {
    final file = _file;
    if (file == null) return;
    try {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        jsonEncode(<Object>[for (final record in _records) record.toJson()]),
      );
    } on Object {
      return;
    }
  }

  void record(CrashKind kind, String title, [String detail = '']) {
    final trimmed = detail.length > detailLimit
        ? detail.substring(detail.length - detailLimit)
        : detail;
    final record = CrashRecord(
      time: DateTime.now(),
      kind: kind,
      title: title.trim().isEmpty ? kind.name : title.trim(),
      detail: trimmed.trimRight(),
    );
    _records = <CrashRecord>[record, ..._records].take(capacity).toList();
    _write();
    _changes.add(record);
  }

  void clear() {
    _records = <CrashRecord>[];
    _write();
    _changes.add(null);
  }
}
