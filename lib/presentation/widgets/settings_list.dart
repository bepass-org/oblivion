import 'package:cupertino_ui/cupertino_ui.dart';

import '../../core/theme/app_theme.dart';
import 'tap_target.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  final List<Widget> children;
  final String? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i != 0) {
        rows.add(
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: Container(height: 1, color: palette.separator),
          ),
        );
      }
      rows.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (header != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 8),
            child: Text(
              header!,
              style: AppText.caption(palette.primary)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          )
        else
          const SizedBox(height: 8),
        Container(height: 1, color: palette.separator),
        ...rows,
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: Text(
              footer!,
              style: AppText.caption(palette.labelSecondary),
            ),
          ),
      ],
    );
  }
}

final RegExp _rightToLeft = RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final interactive = enabled && onTap != null;

    final titleColor = destructive
        ? palette.danger
        : (enabled ? palette.label : palette.labelSecondary);

    return TapTarget(
      onTap: interactive ? onTap : null,
      builder: (context, pressed, focused) => Container(
        foregroundDecoration: focused
            ? BoxDecoration(
                border: Border.all(color: palette.primary, width: 2),
              )
            : null,
        color: pressed || focused ? palette.cardPressed : palette.card,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppText.rowTitle(titleColor)),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: AppText.caption(palette.labelSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...<Widget>[
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: _rightToLeft.hasMatch(value!)
                      ? null
                      : TextDirection.ltr,
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.left
                      : TextAlign.right,
                  style: AppText.rowValue(
                    enabled ? palette.primary : palette.labelSecondary,
                  ),
                ),
              ),
            ],
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 12),
              trailing!,
            ],
            if (trailing == null && onTap != null) ...<Widget>[
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.forward,
                size: 15,
                color: enabled ? palette.labelSecondary : palette.separator,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: palette.primary,
      inactiveTrackColor: palette.track,
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
