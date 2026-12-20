import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/log_entry.dart';
import '../../data/services/crash_book.dart';
import '../../data/services/settings_store.dart';
import '../../data/services/tunnel_channel.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/log_providers.dart';
import '../widgets/pickers.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_list.dart';

enum _Tab { logs, errors }

String logSourceTitle(L10n l10n, LogSource? source) => switch (source) {
  null => l10n.logSourceAll,
  LogSource.app => l10n.logSourceApp,
  LogSource.core => l10n.logSourceCore,
  LogSource.tunnel => l10n.logSourceTunnel,
};

String logLevelFilterTitle(L10n l10n, LogLevel level) => switch (level) {
  LogLevel.debug => l10n.logFilterEverything,
  LogLevel.info => l10n.logFilterInfo,
  LogLevel.warn => l10n.logFilterWarnings,
  LogLevel.error => l10n.logFilterErrors,
};

String timestampTitle(L10n l10n, TimestampStyle style) => switch (style) {
  TimestampStyle.full => l10n.logTimeFull,
  TimestampStyle.time => l10n.logTimeShort,
  TimestampStyle.hidden => l10n.logTimeHidden,
};

String _exportName(String kind) {
  final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
    RegExp(r'[:.]'),
    '-',
  );
  return 'oblivion-$kind-$stamp.txt';
}

Future<void> _exportText(
  BuildContext context,
  WidgetRef ref,
  L10n l10n,
  String name,
  String text,
) async {
  String? saved;
  try {
    saved = await ref.read(tunnelChannelProvider).exportText(name, text);
  } on Object {
    saved = null;
  }
  if (!context.mounted || saved == '') return;
  await showNoticeDialog(
    context: context,
    title: l10n.logShare,
    message: saved == null ? l10n.logNotSaved : l10n.logSaved(saved),
    dismissLabel: l10n.confirm,
  );
}

void _flash(BuildContext context, String message) {
  showCupertinoDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (dialogContext.mounted) Navigator.of(dialogContext).pop();
      });
      return CupertinoAlertDialog(content: Text(message));
    },
  );
}

class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final ScrollController _scroll = ScrollController();
  _Tab _tab = _Tab.logs;
  String _query = '';
  LogSource? _source;
  LogLevel _minimum = LogLevel.debug;
  bool _following = true;
  bool _atTop = true;
  List<LogEntry>? _held;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final following = position.pixels >= position.maxScrollExtent - 32;
    final atTop = position.pixels <= 32;
    if (following != _following || atTop != _atTop) {
      setState(() {
        _following = following;
        _atTop = atTop;
        if (following) _held = null;
      });
    }
  }

  void _jump({required bool toEnd}) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    _scroll.animateTo(
      toEnd ? position.maxScrollExtent : 0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _followLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_following || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  List<LogEntry> _visible(List<LogEntry> entries) => <LogEntry>[
    for (final entry in entries)
      if ((_source == null || entry.source == _source) &&
          entry.level.index >= _minimum.index &&
          entry.matches(_query))
        entry,
  ];

  Future<void> _clear(L10n l10n) async {
    final errors = _tab == _Tab.errors;
    final confirmed = await showConfirmDialog(
      context: context,
      title: errors ? l10n.errorsClear : l10n.clearLogs,
      message: errors ? l10n.errorsClearConfirm : l10n.logsClearConfirm,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
    if (errors) {
      ref.read(crashHistoryProvider.notifier).clear();
    } else {
      _held = null;
      await ref.read(logBookProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    ref.watch(logBookProvider);
    final book = ref.read(logBookProvider.notifier);
    final prefs = ref.watch(appPreferencesProvider);
    final crashes = ref.watch(crashHistoryProvider);
    final all = _following
        ? book.entries
        : (_held ??= List<LogEntry>.of(book.entries));
    final visible = _visible(all);
    if (_tab == _Tab.logs) _followLatest();

    final hasContent = _tab == _Tab.logs ? all.isNotEmpty : crashes.isNotEmpty;

    return CupertinoPageScaffold(
      backgroundColor: palette.canvas,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            ScreenHeader(
              title: l10n.logs,
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButtonPlain(
                    icon: CupertinoIcons.slider_horizontal_3,
                    label: l10n.logOptions,
                    onTap: () => Navigator.of(context).push(
                      CupertinoPageRoute<void>(
                        builder: (_) => const _LogOptionsScreen(),
                      ),
                    ),
                  ),
                  if (hasContent)
                    IconButtonPlain(
                      icon: CupertinoIcons.trash,
                      label: _tab == _Tab.errors
                          ? l10n.errorsClear
                          : l10n.clearLogs,
                      onTap: () => _clear(l10n),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<_Tab>(
                  groupValue: _tab,
                  onValueChanged: (value) {
                    if (value != null) setState(() => _tab = value);
                  },
                  children: <_Tab, Widget>{
                    _Tab.logs: Text(l10n.logs),
                    _Tab.errors: Text(
                      crashes.isEmpty
                          ? l10n.errorsTab
                          : '${l10n.errorsTab} · ${crashes.length}',
                    ),
                  },
                ),
              ),
            ),
            Expanded(
              child: _tab == _Tab.logs
                  ? _logsBody(l10n, palette, prefs, all, visible)
                  : _CrashList(records: crashes),
            ),
            if (_tab == _Tab.logs)
              _LogActions(
                onCopy: visible.isEmpty
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(
                            text: book.export(
                              entries: visible,
                              style: prefs.logTimestamps,
                              hideAddresses: prefs.logHideAddresses,
                            ),
                          ),
                        );
                        if (context.mounted) _flash(context, l10n.logsCopied);
                      },
                onShare: all.isEmpty || !TunnelChannel.canExportText
                    ? null
                    : () => _exportText(
                        context,
                        ref,
                        l10n,
                        _exportName('logs'),
                        book.export(
                          entries: all,
                          style: TimestampStyle.full,
                          hideAddresses: prefs.logHideAddresses,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _logsBody(
    L10n l10n,
    AppPalette palette,
    AppPreferences prefs,
    List<LogEntry> all,
    List<LogEntry> visible,
  ) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: CupertinoSearchTextField(
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: <Widget>[
              for (final source in <LogSource?>[null, ...LogSource.values])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: _FilterChip(
                    label: logSourceTitle(l10n, source),
                    selected: _source == source,
                    onTap: () => setState(() => _source = source),
                  ),
                ),
              _FilterChip(
                label: logLevelFilterTitle(l10n, _minimum),
                selected: _minimum != LogLevel.debug,
                icon: CupertinoIcons.chevron_down,
                onTap: () => showChoiceSheet<LogLevel>(
                  context: context,
                  title: l10n.logFilterLevel,
                  selected: _minimum,
                  options: <PickerOption<LogLevel>>[
                    for (final level in LogLevel.values)
                      PickerOption(
                        value: level,
                        title: logLevelFilterTitle(l10n, level),
                      ),
                  ],
                  onSelected: (level) => setState(() => _minimum = level),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: palette.separator),
        Expanded(
          child: all.isEmpty
              ? _Empty(text: l10n.logsEmpty)
              : visible.isEmpty
              ? _Empty(text: l10n.logsNoMatch)
              : Stack(
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: CupertinoScrollbar(
                        controller: _scroll,
                        thumbVisibility: true,
                        child: ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.only(top: 4, bottom: 64),
                          itemCount: visible.length,
                          itemBuilder: (context, index) => _LogRow(
                            key: ValueKey<int>(visible[index].id),
                            entry: visible[index],
                            style: prefs.logTimestamps,
                            hideAddresses: prefs.logHideAddresses,
                            onCopy: (text) async {
                              await Clipboard.setData(
                                ClipboardData(text: text),
                              );
                              if (context.mounted) {
                                _flash(context, l10n.logLineCopied);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 20,
                      bottom: 12,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (!_atTop)
                            _JumpButton(
                              icon: CupertinoIcons.arrow_up_to_line,
                              label: l10n.logJumpTop,
                              onTap: () => _jump(toEnd: false),
                            ),
                          if (!_atTop && !_following) const SizedBox(height: 8),
                          if (!_following)
                            _JumpButton(
                              icon: CupertinoIcons.arrow_down_to_line,
                              label: l10n.logJumpLatest,
                              onTap: () => _jump(toEnd: true),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    super.key,
    required this.entry,
    required this.style,
    required this.hideAddresses,
    required this.onCopy,
  });

  final LogEntry entry;
  final TimestampStyle style;
  final bool hideAddresses;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = switch (entry.level) {
      LogLevel.error => palette.danger,
      LogLevel.warn => palette.primary,
      LogLevel.info => palette.separator,
      LogLevel.debug => palette.separator,
    };
    final text = switch (entry.level) {
      LogLevel.error => palette.danger,
      LogLevel.debug => palette.labelSecondary,
      _ => palette.label,
    };
    final stamp = entry.stampOf(style);
    final message = hideAddresses
        ? LogPrivacy.mask(entry.message)
        : entry.message;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          onCopy(entry.text(style: style, hideAddresses: hideAddresses)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 3, 16, 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 3,
              height: 16,
              margin: const EdgeInsets.only(top: 2, right: 8),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: <TextSpan>[
                    if (stamp.isNotEmpty)
                      TextSpan(
                        text: '$stamp  ',
                        style: AppText.mono(palette.labelSecondary),
                      ),
                    TextSpan(
                      text: '${entry.origin}  ',
                      style: AppText.mono(palette.labelSecondary),
                    ),
                    TextSpan(text: message, style: AppText.mono(text)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.canvas : palette.label;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.primary : palette.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? palette.primary : palette.separator,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(label, style: AppText.caption(color)),
              if (icon != null) ...<Widget>[
                const SizedBox(width: 4),
                Icon(icon, size: 12, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: palette.card,
            shape: BoxShape.circle,
            border: Border.all(color: palette.separator),
          ),
          child: Icon(icon, size: 18, color: palette.label),
        ),
      ),
    );
  }
}

class _LogActions extends StatelessWidget {
  const _LogActions({required this.onCopy, required this.onShare});

  final VoidCallback? onCopy;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: CupertinoButton(
              color: palette.primary,
              borderRadius: BorderRadius.circular(10),
              padding: const EdgeInsets.symmetric(vertical: 13),
              onPressed: onCopy,
              child: Text(
                l10n.copyLogs,
                style: AppText.rowTitle(const Color(0xFF000000)),
              ),
            ),
          ),
          if (TunnelChannel.canExportText) ...<Widget>[
            const SizedBox(width: 10),
            Expanded(
              child: CupertinoButton(
                color: palette.card,
                borderRadius: BorderRadius.circular(10),
                padding: const EdgeInsets.symmetric(vertical: 13),
                onPressed: onShare,
                child: Text(
                  Platform.isAndroid ? l10n.logShare : l10n.logSave,
                  style: AppText.rowTitle(palette.label),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.caption(palette.labelSecondary),
        ),
      ),
    );
  }
}

class _CrashList extends ConsumerWidget {
  const _CrashList({required this.records});

  final List<CrashRecord> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final hide = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.logHideAddresses),
    );
    if (records.isEmpty) return _Empty(text: l10n.errorsEmpty);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
          child: Text(
            l10n.errorsDesc,
            style: AppText.caption(palette.labelSecondary),
          ),
        ),
        SettingsGroup(
          children: <Widget>[
            for (final record in records)
              SettingsRow(
                title: record.kind == CrashKind.tunnel
                    ? l10n.errorTunnel
                    : l10n.errorApp,
                subtitle: hide ? LogPrivacy.mask(record.title) : record.title,
                value: _when(context, record.time),
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => _CrashDetailScreen(record: record),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static String _when(BuildContext context, DateTime time) {
    final local = time.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}

class _CrashDetailScreen extends ConsumerWidget {
  const _CrashDetailScreen({required this.record});

  final CrashRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final hide = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.logHideAddresses),
    );
    final report = hide ? LogPrivacy.mask(record.report) : record.report;

    return CupertinoPageScaffold(
      backgroundColor: palette.canvas,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            ScreenHeader(
              title: record.kind == CrashKind.tunnel
                  ? l10n.errorTunnel
                  : l10n.errorApp,
            ),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: CupertinoScrollbar(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Text(report, style: AppText.mono(palette.label)),
                  ),
                ),
              ),
            ),
            _LogActions(
              onCopy: () async {
                await Clipboard.setData(ClipboardData(text: report));
                if (context.mounted) _flash(context, l10n.logsCopied);
              },
              onShare: TunnelChannel.canExportText
                  ? () => _exportText(
                      context,
                      ref,
                      l10n,
                      _exportName('error'),
                      report,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogOptionsScreen extends ConsumerWidget {
  const _LogOptionsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final prefs = ref.watch(appPreferencesProvider);
    final controller = ref.read(appPreferencesProvider.notifier);
    final automatic = automaticLogLimit(ref.watch(deviceMemoryProvider).value);

    String limitTitle(int value) =>
        value == 0 ? l10n.logLimitAuto(automatic) : l10n.logLimitCount(value);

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
                ScreenHeader(title: l10n.logOptions),
                SettingsGroup(
                  children: <Widget>[
                    SettingsRow(
                      title: l10n.logHideAddresses,
                      subtitle: l10n.logHideAddressesDesc,
                      trailing: AppSwitch(
                        value: prefs.logHideAddresses,
                        onChanged: (value) =>
                            controller.setLogOptions(hideAddresses: value),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.logTime,
                      value: timestampTitle(l10n, prefs.logTimestamps),
                      onTap: () => showChoiceSheet<TimestampStyle>(
                        context: context,
                        title: l10n.logTime,
                        selected: prefs.logTimestamps,
                        options: <PickerOption<TimestampStyle>>[
                          for (final style in TimestampStyle.values)
                            PickerOption(
                              value: style,
                              title: timestampTitle(l10n, style),
                            ),
                        ],
                        onSelected: (style) =>
                            controller.setLogOptions(timestamps: style),
                      ),
                    ),
                    SettingsRow(
                      title: l10n.logLimit,
                      subtitle: l10n.logLimitDesc,
                      value: limitTitle(prefs.logLimit),
                      onTap: () => showChoiceSheet<int>(
                        context: context,
                        title: l10n.logLimit,
                        message: l10n.logLimitDesc,
                        selected: prefs.logLimit,
                        options: <PickerOption<int>>[
                          for (final value in <int>[0, ...logLimitChoices])
                            PickerOption(
                              value: value,
                              title: limitTitle(value),
                            ),
                        ],
                        onSelected: (value) =>
                            controller.setLogOptions(limit: value),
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
