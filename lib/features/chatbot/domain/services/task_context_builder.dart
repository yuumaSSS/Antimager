import '../../../daily_plan/domain/entities/plan_entry.dart';
import '../../../daily_plan/domain/entities/plan_series.dart';
import '../../../daily_plan/domain/entities/recurrence_rule.dart';
import '../../../gamification/domain/entities/user_stats.dart';
import '../../../gamification/domain/services/level_service.dart';
import '../../../health/domain/entities/health_profile.dart';
import '../../../health/domain/entities/meal.dart';
import '../../../rewards/domain/entities/reward.dart';
import '../../../rewards/domain/entities/reward_redemption.dart';
import '../../../statistics/domain/entities/weekly_statistics.dart';
import '../../../tasks/domain/entities/quadrant.dart';
import '../../../tasks/domain/entities/recurrence.dart';
import '../../../tasks/domain/entities/subtask.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tracker/domain/entities/tracker.dart';
import '../../../tracker/domain/entities/tracker_category.dart';

/// Builds the system-context string handed to the AI (PRD §6.5): the user's
/// active tasks plus their progress/statistics and rewards, so the assistant
/// can answer questions about all three and act on tasks via its tools.
class TaskContextBuilder {
  const TaskContextBuilder();

  static const _quadrantLabels = {
    Quadrant.doFirst: 'Do First (Important & Urgent)',
    Quadrant.schedule: 'Schedule (Important & Not Urgent)',
    Quadrant.delegate: 'Delegate (Not Important & Urgent)',
    Quadrant.eliminate: 'Eliminate (Not Important & Not Urgent)',
  };

  static const _quadrantShort = {
    Quadrant.doFirst: 'Do First',
    Quadrant.schedule: 'Schedule',
    Quadrant.delegate: 'Delegate',
    Quadrant.eliminate: 'Eliminate',
  };

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// [now] is the device's current local time, injected so the model can
  /// resolve relative dates and set deadlines correctly (its training data has
  /// a stale notion of "today").
  ///
  /// [customReminders] maps a task id to its user-defined reminder times (the
  /// automatic 1-hour-before reminder is implied and not listed), so the model
  /// can see, change, or clear them.
  ///
  /// [stats], [weekly], [rewards] and [redemptions] are read-only context for
  /// answering questions about progress and rewards — the assistant has no
  /// tools to change points or redeem rewards.
  String build(
    List<Task> activeTasks, {
    required DateTime now,
    Map<String, List<DateTime>> customReminders = const {},
    Map<String, List<Subtask>> subtasks = const {},
    UserStats? stats,
    WeeklyStatistics? weekly,
    List<Reward> rewards = const [],
    List<RewardRedemption> redemptions = const [],
    List<PlanEntry> planEntries = const [],
    Map<DateTime, List<PlanEntry>> upcomingPlan = const {},
    List<PlanSeries> planSeries = const [],
    List<Tracker> trackers = const [],
    HealthProfile? healthProfile,
    List<Meal> meals = const [],
    List<Task> completedThisWeek = const [],
    LevelInfo? level,
    int streakFreezeCost = 0,
    int achievementsUnlocked = 0,
    int achievementsTotal = 0,
    String? nextAchievement,
    bool completedToday = false,
  }) {
    final buffer = StringBuffer()
      ..writeln(
        'You are Antimager, a friendly productivity assistant that helps the '
        'user prioritise work using the Eisenhower Matrix. Be concise, '
        'encouraging, and action-oriented.',
      )
      ..writeln()
      ..writeln(
        'The current date and time, in the user\'s local timezone, is '
        '${now.toIso8601String()} (${_weekdays[now.weekday - 1]}). Treat this '
        'as "now" — use it for relative dates like today, tomorrow, or this '
        'week, and when choosing deadlines. Do not rely on your own notion of '
        'the current date.',
      )
      ..writeln()
      ..writeln(
        'You can manage the task list with the create_task, update_task, '
        'delete_task, and complete_task tools. When the user asks to add, '
        'change, remove, or finish a task, call the matching tool — do not just '
        'describe the change. When the user says they finished or did a task, '
        'call complete_task (it awards points; the daily streak comes from '
        'completing the daily plan, not tasks); only '
        'use delete_task when they want it removed without credit. To '
        'edit, delete, or complete a task, use its exact id from the list below. '
        'Quadrant values: do_first, schedule, delegate, eliminate. Points are '
        '1–10. Deadlines are ISO-8601. Every task with a deadline is '
        'automatically reminded 1 hour before it; you can add up to 3 extra '
        'custom reminders via the "reminders" field (ISO-8601 times before the '
        'deadline). On update_task, "reminders" replaces the custom reminders '
        'shown below — pass an empty array to clear them, or omit it to keep '
        'them. Tasks can repeat via the "recurrence" field (none, daily, '
        'weekly, monthly) — a recurring task spawns its next occurrence when '
        'completed. A task can have a checklist via the "subtasks" field (an '
        'array of item titles); on update_task it replaces the checklist (empty '
        'array clears it, omit to keep). To check off or re-open one existing '
        'checklist item without rewriting the list, use set_subtask with the '
        'subtask id shown next to the item. After acting, briefly confirm what '
        'you did.',
      )
      ..writeln()
      ..writeln(
        'You can build the user\'s daily plan (a schedule of time blocks) with '
        'create_plan_entry, update_plan_entry, delete_plan_entry, and '
        'complete_plan_entry (mark a block done when the user finishes it). '
        'Times are HH:mm (24-hour); a plan entry needs a start time and a title, '
        'with an optional end time, note and colour (0-7). create_plan_entry '
        'defaults to today when no date is given, and accepts any date — you '
        'can read and build the plan for other days too, not just today. A '
        'block can also have a location: pass "location_name" (a place or '
        'address) and, when you know them, "latitude"/"longitude" so it shows '
        'on the map; pass an empty "location_name" on update to remove it. The '
        'user can hold a plan card to open its place in Google Maps. A block '
        'can carry a "link" (a URL — meeting link, document, ticket…) that the '
        'user opens by double-tapping the plan card; pass an empty "link" on '
        'update to remove it. Today\'s plan and the following days are listed '
        'below with entry ids (a block\'s place is shown after "@", its link '
        'after "link:") — use the ids to edit, delete or complete.',
      )
      ..writeln()
      ..writeln(
        'A plan can repeat as a habit. Pass create_plan_entry a "repeat" of '
        '"daily", "weekly" (with a "weekdays" array like ["mon","wed","fri"]), '
        'or "monthly", an optional "interval" (every N days/weeks/months) and '
        'optional "end_date" (YYYY-MM-DD). A repeating plan then shows up '
        'automatically on every matching day. When the user wants something '
        'regular — every day, on certain weekdays, or monthly — create it as a '
        'repeating plan instead of adding it day by day. An entry from a '
        'repeating plan is marked "(repeats)" below and the active habits are '
        'listed separately with their own id. To edit or delete such an entry, '
        'set "scope": "this_day" changes only that day, "following" changes this '
        'and all later days, "all" changes the whole series. To remove or change '
        'a whole habit when it has no occurrence today, pass its id from the '
        '"Recurring plans (habits)" list (it acts on the whole series; use '
        'scope "following" to end it from today onward).',
      )
      ..writeln()
      ..writeln(
        'Each daily-plan block automatically reminds the user 10 minutes before '
        'it starts.',
      )
      ..writeln()
      ..writeln(
        'The user can keep progress trackers — long-running goals broken into a '
        'checklist of milestone items they tick off one by one, like a student '
        'checking off chapters or a project\'s steps. Each has a category and a '
        'done/total item count (its completion percentage). These are read-only '
        'context below: use them to answer "how far along am I?", suggest what to '
        'focus on next, and encourage the user toward finishing them.',
      )
      ..writeln()
      ..writeln(
        'The app has a Health tab with the user\'s BMI profile and a '
        'recommended daily meal plan (breakfast, lunch, dinner), both listed '
        'below when set. When the user asks to change a meal recommendation, '
        'call update_meal (one meal) or save_meal_plan (all three at once, '
        'replacing the plan) — size portions to the BMI profile, estimate '
        'calories and macros, and write dish names in the user\'s language. '
        'The BMI profile itself is read-only; the user edits it on the '
        'Health tab.',
      )
      ..writeln()
      ..writeln(
        'You can read the user\'s progress and statistics below to answer '
        'questions and give encouragement — points, level, streak and '
        'achievements are read-only (they come from completing tasks, not set '
        'directly). The one gamification action you can take is buy_streak_freeze, '
        'which spends points to buy a streak freeze (confirm with the user '
        'first). You can manage rewards with create_reward, update_reward, '
        'delete_reward, and redeem_reward (use a reward\'s exact id from the '
        'list below; costs are 1–1000 points). redeem_reward deducts the cost '
        'and only succeeds if the user can afford it — confirm with the user '
        'before redeeming on their behalf.',
      )
      ..writeln();

    _writeTasks(buffer, activeTasks, customReminders, subtasks, now);
    _writePlan(buffer, planEntries, upcomingPlan);
    _writeHabits(buffer, planSeries);
    _writeTrackers(buffer, trackers);
    _writeHealth(buffer, healthProfile, meals);
    _writeCompleted(buffer, completedThisWeek);
    _writeProgress(
      buffer,
      stats,
      weekly,
      level: level,
      streakFreezeCost: streakFreezeCost,
      achievementsUnlocked: achievementsUnlocked,
      achievementsTotal: achievementsTotal,
      nextAchievement: nextAchievement,
      completedToday: completedToday,
    );
    _writeRewards(buffer, rewards, redemptions, stats?.totalPoints ?? 0);

    return buffer.toString();
  }

  void _writePlan(
    StringBuffer buffer,
    List<PlanEntry> planEntries,
    Map<DateTime, List<PlanEntry>> upcomingPlan,
  ) {
    if (planEntries.isEmpty) {
      buffer.writeln('Today\'s plan is empty.');
    } else {
      buffer.writeln('Today\'s plan:');
      for (final e in planEntries) {
        buffer.writeln(_planLine(e));
      }
    }
    buffer.writeln();

    final days = upcomingPlan.keys.toList()..sort();
    final nonEmpty = [for (final d in days) if (upcomingPlan[d]!.isNotEmpty) d];
    if (nonEmpty.isEmpty) return;
    buffer.writeln('Plan for the following days:');
    for (final day in nonEmpty) {
      buffer.writeln('${_date(day)} (${_weekdays[day.weekday - 1]}):');
      for (final e in upcomingPlan[day]!) {
        buffer.writeln(_planLine(e));
      }
    }
    buffer.writeln();
  }

  String _planLine(PlanEntry e) {
    final time = e.endMinute != null
        ? '${_hm(e.startMinute)}–${_hm(e.endMinute!)}'
        : _hm(e.startMinute);
    final note = (e.note == null || e.note!.isEmpty) ? '' : ' — ${e.note}';
    final status = e.done ? ' [done]' : '';
    final repeats = e.isRecurring ? ' (repeats)' : '';
    final place = e.location == null ? '' : ' @ ${e.location!.label}';
    final link =
        (e.link == null || e.link!.trim().isEmpty) ? '' : ' | link: ${e.link}';
    return '- id: ${e.id} | $time | "${e.title}"$note$place$link$status$repeats';
  }

  /// Lists the user's active recurring plans (habits) with their schedule and
  /// id, so the assistant can manage them even on a day none occur. Pass a
  /// habit's `id` to delete_plan_entry/update_plan_entry/complete_plan_entry
  /// (with a "scope") to act on the whole series without needing one of its
  /// daily occurrences.
  void _writeHabits(StringBuffer buffer, List<PlanSeries> series) {
    if (series.isEmpty) return;
    final sorted = [...series]
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    buffer.writeln('Recurring plans (habits):');
    for (final s in sorted) {
      final time = s.endMinute != null
          ? '${_hm(s.startMinute)}–${_hm(s.endMinute!)}'
          : _hm(s.startMinute);
      final place = s.location == null ? '' : ' @ ${s.location!.label}';
      final link = (s.link == null || s.link!.trim().isEmpty)
          ? ''
          : ' | link: ${s.link}';
      buffer.writeln(
          '- id: ${s.id} | "${s.title}" | $time | ${_scheduleOf(s.rule)}$place$link');
    }
    buffer.writeln();
  }

  /// Human summary of a rule, e.g. "weekly on Mon/Wed until 2026-12-31".
  String _scheduleOf(RecurrenceRule r) {
    final n = r.interval;
    final base = switch (r.frequency) {
      PlanFrequency.daily => n > 1 ? 'every $n days' : 'every day',
      PlanFrequency.weekly => n > 1
          ? 'every $n weeks on ${_weekdayMaskNames(r.weekdayMask)}'
          : 'weekly on ${_weekdayMaskNames(r.weekdayMask)}',
      PlanFrequency.monthly => n > 1 ? 'every $n months' : 'every month',
    };
    final end = r.until == null ? '' : ' until ${_date(r.until!)}';
    return '$base$end';
  }

  static const _weekdayAbbrev = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String _weekdayMaskNames(int mask) {
    final days = [
      for (var i = 0; i < 7; i++)
        if (mask & (1 << i) != 0) _weekdayAbbrev[i],
    ];
    return days.isEmpty ? 'no days' : days.join('/');
  }

  /// Minutes-from-midnight as `HH:mm`.
  String _hm(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:'
      '${(minute % 60).toString().padLeft(2, '0')}';

  static const _trackerCategories = {
    TrackerCategory.study: 'study',
    TrackerCategory.gaming: 'gaming',
    TrackerCategory.fitness: 'fitness',
    TrackerCategory.work: 'work',
    TrackerCategory.other: 'other',
  };

  void _writeTrackers(StringBuffer buffer, List<Tracker> trackers) {
    if (trackers.isEmpty) return;
    buffer.writeln('Progress trackers (milestone checklists):');
    for (final t in trackers) {
      final pct = t.hasItems ? ' (${((t.progress ?? 0) * 100).round()}%)' : '';
      final status = t.isComplete
          ? ' [complete]'
          : t.hasItems
              ? ''
              : ' (no items yet)';
      buffer.writeln(
        '- "${t.title}" (${_trackerCategories[t.category]}): '
        '${t.doneCount}/${t.totalCount} items$pct$status',
      );
    }
    buffer.writeln();
  }

  void _writeHealth(
    StringBuffer buffer,
    HealthProfile? profile,
    List<Meal> meals,
  ) {
    if (profile == null && meals.isEmpty) return;
    buffer.writeln('Health:');
    if (profile == null) {
      buffer.writeln('- No BMI profile set yet (the user sets it on the '
          'Health tab).');
    } else {
      buffer.writeln(
        '- BMI profile: ${profile.gender.name}, '
        '${profile.heightCm.toStringAsFixed(0)} cm, '
        '${profile.weightKg.toStringAsFixed(1)} kg — BMI '
        '${profile.bmi.toStringAsFixed(1)} (${profile.category.name})',
      );
    }
    if (meals.isEmpty) {
      buffer.writeln('- No meal recommendation saved yet.');
    } else {
      var kcal = 0;
      double protein = 0, carbs = 0, fat = 0;
      for (final m in meals) {
        kcal += m.calories;
        protein += m.proteinG;
        carbs += m.carbsG;
        fat += m.fatG;
        final desc = (m.description == null || m.description!.isEmpty)
            ? ''
            : ' — ${m.description}';
        buffer.writeln(
          '- ${m.type.name}: "${m.title}"$desc (${m.calories} kcal, '
          '${m.proteinG.toStringAsFixed(0)}g protein, '
          '${m.carbsG.toStringAsFixed(0)}g carbs, '
          '${m.fatG.toStringAsFixed(0)}g fat)',
        );
      }
      buffer.writeln(
        '- Daily total: $kcal kcal, ${protein.toStringAsFixed(0)}g protein, '
        '${carbs.toStringAsFixed(0)}g carbs, ${fat.toStringAsFixed(0)}g fat',
      );
    }
    buffer.writeln();
  }

  void _writeCompleted(StringBuffer buffer, List<Task> completed) {
    if (completed.isEmpty) return;
    buffer.writeln('Completed in the last 7 days (newest first):');
    for (final t in completed.take(15)) {
      final when = t.completedAt != null ? ' on ${_date(t.completedAt!)}' : '';
      buffer.writeln(
        '- "${t.title}"$when (${_quadrantShort[t.quadrant]}, '
        '${t.points} points)',
      );
    }
    buffer.writeln();
  }

  void _writeTasks(
    StringBuffer buffer,
    List<Task> activeTasks,
    Map<String, List<DateTime>> customReminders,
    Map<String, List<Subtask>> subtasks,
    DateTime now,
  ) {
    if (activeTasks.isEmpty) {
      buffer
        ..writeln('The user currently has no active tasks.')
        ..writeln();
      return;
    }

    buffer.writeln('Active tasks:');
    for (final task in activeTasks) {
      final overdue = task.isOverdueAt(now) ? ' [OVERDUE]' : '';
      final deadline = task.deadline != null
          ? '${task.deadline!.toIso8601String()}$overdue'
          : 'no deadline';
      final reminders = customReminders[task.id] ?? const [];
      final reminderText = reminders.isEmpty
          ? ''
          : ' | custom reminders: '
              '${reminders.map((r) => r.toIso8601String()).join(', ')}';
      final recurrenceText = task.recurrence == Recurrence.none
          ? ''
          : ' | repeats: ${task.recurrence.name}';
      final items = subtasks[task.id] ?? const [];
      final checklistText = items.isEmpty
          ? ''
          : ' | checklist: '
              '${items.map((s) => '(subtask id: ${s.id}) '
                  '[${s.done ? 'x' : ' '}] ${s.title}').join(', ')}';
      buffer.writeln(
        '- id: ${task.id} | "${task.title}" | ${_quadrantLabels[task.quadrant]} '
        '| deadline: $deadline | worth ${task.points} points'
        '$recurrenceText$reminderText$checklistText',
      );
    }
    buffer.writeln();
  }

  void _writeProgress(
    StringBuffer buffer,
    UserStats? stats,
    WeeklyStatistics? weekly, {
    LevelInfo? level,
    int streakFreezeCost = 0,
    int achievementsUnlocked = 0,
    int achievementsTotal = 0,
    String? nextAchievement,
    bool completedToday = false,
  }) {
    if (stats == null && weekly == null) return;

    buffer.writeln('Progress & statistics:');
    if (stats != null) {
      buffer
        ..writeln('- Total points: ${stats.totalPoints}')
        ..writeln(
          '- Current streak: ${stats.currentStreak} day(s) '
          '(longest ${stats.longestStreak})',
        );
      if (stats.currentStreak > 0 && !completedToday) {
        buffer.writeln(
          "- Streak at risk: today's daily plan is not at 90% completion yet — "
          'finishing the plan keeps the ${stats.currentStreak}-day streak alive'
          '${stats.streakFreezes > 0 ? ', otherwise a freeze will be used' : ''}.',
        );
      }
      if (level != null) {
        final toNext = level.isMaxLevel
            ? 'max level reached'
            : '${level.nextTarget - stats.totalPoints} points to level '
                '${level.level + 1}';
        buffer.writeln('- Level: ${level.level} ($toNext)');
      }
      final freezeNote =
          streakFreezeCost > 0 ? ' (buy more for $streakFreezeCost points each)' : '';
      buffer.writeln('- Streak freezes owned: ${stats.streakFreezes}$freezeNote');
      if (achievementsTotal > 0) {
        buffer.writeln(
          '- Achievements: $achievementsUnlocked of $achievementsTotal unlocked',
        );
      }
      if (nextAchievement != null && nextAchievement.isNotEmpty) {
        buffer.writeln('- Next achievement: $nextAchievement');
      }
    }
    if (weekly != null) {
      buffer.writeln(
        '- This week: completed ${weekly.tasksCompletedThisWeek} task(s), '
        'earned ${weekly.pointsThisWeek} points (points and rewards come '
        'from tasks)',
      );
      final rate = weekly.planTotalThisWeek == 0
          ? ''
          : ' (${(weekly.planCompletionRate * 100).round()}%)';
      buffer
        ..writeln(
          '- Daily plan this week: ${weekly.planDoneThisWeek} of '
          '${weekly.planTotalThisWeek} block(s) done$rate — the streak and '
          'the statistics dashboard track this',
        )
        ..writeln(
          '- Plan blocks done by day (last 7 days): '
          '${weekly.planDailyCompletions.map((d) => '${_date(d.date)} '
              '(${_weekdays[d.date.weekday - 1].substring(0, 3)}): '
              '${d.count}').join(', ')}',
        );
    }
    buffer.writeln();
  }

  void _writeRewards(
    StringBuffer buffer,
    List<Reward> rewards,
    List<RewardRedemption> redemptions,
    int totalPoints,
  ) {
    if (rewards.isEmpty && redemptions.isEmpty) return;

    if (rewards.isEmpty) {
      buffer.writeln('The user has not created any rewards yet.');
    } else {
      buffer.writeln('Rewards:');
      for (final r in rewards) {
        final status = r.isAffordableWith(totalPoints)
            ? 'affordable now'
            : 'needs ${r.shortfallFrom(totalPoints)} more points';
        final desc = (r.description == null || r.description!.isEmpty)
            ? ''
            : ' | description: "${r.description}"';
        buffer.writeln(
          '- id: ${r.id} | "${r.name}" | costs ${r.cost} points$desc — $status',
        );
      }
    }

    if (redemptions.isNotEmpty) {
      buffer.writeln('Recent redemptions:');
      for (final red in redemptions.take(5)) {
        buffer.writeln(
          '- "${red.rewardName}" (${red.cost} points) on '
          '${_date(red.redeemedAt)}',
        );
      }
    }
    buffer.writeln();
  }

  /// Date-only `yyyy-mm-dd`.
  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
