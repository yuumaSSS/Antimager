import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/glass.dart';
import '../providers/gamification_providers.dart';

/// Card to buy & track streak freezes (gamification follow-up). Spending points
/// here protects the streak from a single missed day.
class StreakFreezeCard extends ConsumerStatefulWidget {
  const StreakFreezeCard({super.key});

  @override
  ConsumerState<StreakFreezeCard> createState() => _StreakFreezeCardState();
}

class _StreakFreezeCardState extends ConsumerState<StreakFreezeCard> {
  bool _busy = false;

  static const _frost = Color(0xFF4FC3F7);

  Future<void> _buy() async {
    setState(() => _busy = true);
    final result = await ref.read(buyStreakFreezeProvider)();
    if (!mounted) return;
    setState(() => _busy = false);
    final l = AppLocalizations.of(context);
    result.fold(
      (failure) =>
          showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error),
      (_) => showGlassSnackBar(context, l.streakFreezeBought,
          kind: GlassSnackKind.success, duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final owned = ref.watch(streakFreezesProvider);
    final points = ref.watch(totalPointsProvider);
    final atMax = owned >= AppConstants.maxStreakFreezes;
    final affordable = points >= AppConstants.streakFreezeCost;

    return DepthCard(
      borderColor: _frost,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.ac_unit_rounded, color: _frost),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l.streakFreezeTitle,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              // Owned-count pips.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < AppConstants.maxStreakFreezes; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Icon(
                        Icons.ac_unit_rounded,
                        size: 16,
                        color: i < owned
                            ? _frost
                            : theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.3),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l.streakFreezeDesc,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(l.streakFreezeOwned(owned),
                  style: theme.textTheme.bodyMedium),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: (_busy || atMax || !affordable) ? null : _buy,
                icon: const Icon(Icons.ac_unit_rounded, size: 18),
                label: Text(
                  atMax
                      ? l.streakFreezeMax
                      : !affordable
                          ? l.notEnoughPointsShort
                          : l.streakFreezeBuy(AppConstants.streakFreezeCost),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
