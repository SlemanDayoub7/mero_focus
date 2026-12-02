import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../premium/entitlements.dart';
import '../theme/report_palette.dart';

/// Shows [child] when [feature] is unlocked, otherwise a dimmed, non-interactive
/// copy with a lock badge. [onUpgrade] is called when the locked card is tapped.
class ProGate extends ConsumerWidget {
  const ProGate({
    super.key,
    required this.feature,
    required this.child,
    this.onUpgrade,
  });

  final ProFeature feature;
  final Widget child;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(entitlementsProvider).has(feature)) return child;

    return Stack(
      children: [
        //    Opacity(opacity: 0.35, child: IgnorePointer(child: child)),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onUpgrade,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, color: context.rc.text),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.reportsProFeature,
                      style: AppTypography.caption.copyWith(
                        color: context.rc.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
