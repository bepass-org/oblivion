import 'package:cupertino_ui/cupertino_ui.dart';

class TapTarget extends StatefulWidget {
  const TapTarget({
    super.key,
    required this.onTap,
    required this.builder,
    this.autofocus = false,
  });

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed, bool focused)
  builder;
  final bool autofocus;

  @override
  State<TapTarget> createState() => _TapTargetState();
}

class _TapTargetState extends State<TapTarget> {
  bool _pressed = false;
  bool _focused = false;

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onTap?.call();
        return null;
      },
    ),
  };

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return FocusableActionDetector(
      enabled: enabled,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (value) {
        if (_focused != value) setState(() => _focused = value);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _press(true) : null,
        onTapUp: enabled ? (_) => _press(false) : null,
        onTapCancel: enabled ? () => _press(false) : null,
        onTap: widget.onTap,
        child: widget.builder(context, _pressed, _focused && enabled),
      ),
    );
  }
}
