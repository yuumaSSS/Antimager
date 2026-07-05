import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/tracker.dart';
import '../providers/tracker_providers.dart';
import '../widgets/tracker_card.dart';
import '../widgets/tracker_form_sheet.dart';
import 'tracker_detail_screen.dart';

/// Progress trackers: the user's goals and how far along each one is.
class TrackerScreen extends ConsumerWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trackersAsync = ref.watch(trackersProvider);

    return Scaffold(
      appBar: glassAppBar(
        // Showcase the (top-anchored, always-present) title with the tooltip
        // dropped into the body, so the tour never spills into the status bar.
        title: tourStep(
          context,
          key: TourKeys.tracker,
          title: l.tourTrackerTitle,
          description: l.tourTrackerBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.navTracker),
        ),
      ),
      floatingActionButton: tourStep(
        context,
        key: TourKeys.trackerAdd,
        title: l.tourTrackerAddTitle,
        description: l.tourTrackerAddBody,
        // The FAB hugs the bottom edge; open the tooltip upward so it clears
        // the system navigation bar.
        tooltipPosition: TooltipPosition.top,
        targetShape: const StadiumBorder(),
        child: FloatingActionButton.extended(
          heroTag: 'fab_tracker',
          onPressed: () => showTrackerFormSheet(context),
          icon: const Icon(Icons.add),
          label: Text(l.newTracker),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView<List<Tracker>>(
          value: trackersAsync,
          data: (trackers) {
            // Folding the visit count into the PopIn keys remounts them, so
            // the entrance replays every time this tab is opened.
            final visit = ref.watch(tabVisitProvider(AppTabs.tracker));
            if (trackers.isEmpty) {
              return PopIn(
                key: ValueKey('tracker-empty-$visit'),
                child: EmptyState(
                  icon: Icons.track_changes_rounded,
                  title: l.noTrackersTitle,
                  message: l.noTrackersMessage,
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                96,
              ),
              children: [
                for (var i = 0; i < trackers.length; i++)
                  PopIn(
                    key: ValueKey('tracker-$visit-${trackers[i].id}'),
                    // Staggered; capped so a long list never waits.
                    delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                    child: TrackerCard(
                      tracker: trackers[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              TrackerDetailScreen(id: trackers[i].id),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
