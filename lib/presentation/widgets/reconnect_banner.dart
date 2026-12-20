import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../providers/tunnel_providers.dart';

class ReconnectBanner extends ConsumerWidget {
  const ReconnectBanner({super.key, this.margin = EdgeInsets.zero});

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(reconnectNeededProvider)) return const SizedBox.shrink();

    final l10n = L10n.of(context);
    final palette = context.palette;

    return Padding(
      padding: margin,
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
          decoration: BoxDecoration(
            color: palette.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                CupertinoIcons.arrow_2_circlepath,
                size: 18,
                color: palette.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.reconnectNeeded,
                  style: AppText.caption(palette.label),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onPressed: () => ref.read(tunnelProvider.notifier).reconnect(),
                child: Text(
                  l10n.reconnectAction,
                  style: AppText.rowTitle(palette.primary)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
