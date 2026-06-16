import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/achievement.dart';

/// Presentation metadata (localized name/description + icon) for an
/// [AchievementDef], keyed by its stable id. Keeps the domain catalogue
/// string- and Flutter-free.
extension AchievementUi on AchievementDef {
  IconData get icon => switch (id) {
        'first_task' => Icons.flag_rounded,
        'ten_tasks' => Icons.checklist_rounded,
        'fifty_tasks' => Icons.bolt_rounded,
        'hundred_tasks' => Icons.workspace_premium_rounded,
        'streak_3' => Icons.local_fire_department_rounded,
        'streak_7' => Icons.whatshot_rounded,
        'streak_30' => Icons.emoji_events_rounded,
        'points_500' => Icons.savings_rounded,
        'points_1000' => Icons.diamond_rounded,
        _ => Icons.star_rounded,
      };

  String name(AppLocalizations l) => switch (id) {
        'first_task' => l.achFirstTaskName,
        'ten_tasks' => l.achTenTasksName,
        'fifty_tasks' => l.achFiftyTasksName,
        'hundred_tasks' => l.achHundredTasksName,
        'streak_3' => l.achStreak3Name,
        'streak_7' => l.achStreak7Name,
        'streak_30' => l.achStreak30Name,
        'points_500' => l.achPoints500Name,
        'points_1000' => l.achPoints1000Name,
        _ => id,
      };

  String description(AppLocalizations l) => switch (id) {
        'first_task' => l.achFirstTaskDesc,
        'ten_tasks' => l.achTenTasksDesc,
        'fifty_tasks' => l.achFiftyTasksDesc,
        'hundred_tasks' => l.achHundredTasksDesc,
        'streak_3' => l.achStreak3Desc,
        'streak_7' => l.achStreak7Desc,
        'streak_30' => l.achStreak30Desc,
        'points_500' => l.achPoints500Desc,
        'points_1000' => l.achPoints1000Desc,
        _ => '',
      };
}
