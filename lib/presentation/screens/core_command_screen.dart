import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/tunnel_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/tunnel_providers.dart';
import '../widgets/reconnect_banner.dart';
import '../widgets/screen_header.dart';

class CoreCommandScreen extends ConsumerStatefulWidget {
  const CoreCommandScreen({super.key});

  @override
  ConsumerState<CoreCommandScreen> createState() => _CoreCommandScreenState();
}

class _CoreCommandScreenState extends ConsumerState<CoreCommandScreen> {
  late final TextEditingController _text;
  String? _problem;
  bool _copied = false;
  Timer? _copiedReset;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(tunnelSettingsProvider);
    _text = TextEditingController(
      text: settings.usesCoreCommand
          ? settings.coreCommand.trim()
          : settings.builtCommand,
    );
  }

  @override
  void dispose() {
    _copiedReset?.cancel();
    _text.dispose();
    super.dispose();
  }

  String _describe(L10n l10n, TunnelSettings settings, CoreCommandProblem p) =>
      switch (p) {
        CoreCommandProblem.quotes => l10n.coreCommandQuotes,
        CoreCommandProblem.empty => l10n.coreCommandEmpty,
        CoreCommandProblem.listener => l10n.coreCommandListener(
          settings.listenAddress,
        ),
        CoreCommandProblem.httpProxy => l10n.coreCommandHttpProxy(
          settings.aetherHttpProxyAddress,
        ),
      };

  Future<void> _save(L10n l10n) async {
    final settings = ref.read(tunnelSettingsProvider);
    final text = _text.text.trim();
    final problem = settings.coreCommandProblem(text);
    if (problem != null) {
      setState(() => _problem = _describe(l10n, settings, problem));
      return;
    }
    final words = TunnelSettings.splitCommand(text)!;
    final args = words.first == 'aether' ? words.sublist(1) : words;
    final built = settings.builtArguments();
    final unchanged =
        args.length == built.length &&
        Iterable<int>.generate(args.length).every((i) => args[i] == built[i]);
    setState(() => _problem = null);
    await ref
        .read(tunnelSettingsProvider.notifier)
        .update((s) => s.copyWith(coreCommand: unchanged ? '' : text));
  }

  Future<void> _useSettings() async {
    await ref
        .read(tunnelSettingsProvider.notifier)
        .update((s) => s.copyWith(coreCommand: ''));
    if (!mounted) return;
    setState(() {
      _problem = null;
      _text.text = ref.read(tunnelSettingsProvider).builtCommand;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text.trim()));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedReset?.cancel();
    _copiedReset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final palette = context.palette;
    final settings = ref.watch(tunnelSettingsProvider);
    final edited = settings.usesCoreCommand;
    final stale = settings.coreCommand.trim().isNotEmpty && !edited;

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
                ScreenHeader(title: l10n.coreCommand),
                const ReconnectBanner(
                  margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
                  child: Text(
                    stale
                        ? l10n.coreCommandStale
                        : (edited
                              ? l10n.coreCommandEdited
                              : l10n.coreCommandDesc),
                    style: AppText.caption(
                      stale || edited ? palette.danger : palette.labelSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CupertinoTextField(
                    controller: _text,
                    textDirection: TextDirection.ltr,
                    minLines: 8,
                    maxLines: 16,
                    keyboardType: TextInputType.multiline,
                    autocorrect: false,
                    enableSuggestions: false,
                    padding: const EdgeInsets.all(14),
                    style: AppText.mono(palette.label),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.separator),
                    ),
                    onChanged: (_) {
                      if (_problem != null) setState(() => _problem = null);
                    },
                  ),
                ),
                if (_problem != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                    child: Text(
                      _problem!,
                      style: AppText.caption(palette.danger),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      CupertinoButton.filled(
                        onPressed: () => _save(l10n),
                        child: Text(l10n.save),
                      ),
                      CupertinoButton(
                        onPressed: _copy,
                        child: Text(_copied ? l10n.copied : l10n.copy),
                      ),
                      if (edited || stale)
                        CupertinoButton(
                          onPressed: _useSettings,
                          child: Text(l10n.coreCommandUseSettings),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
