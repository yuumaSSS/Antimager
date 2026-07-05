import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../achievements/domain/achievement_catalog.dart';
import '../../../achievements/domain/entities/achievement.dart';
import '../../../achievements/domain/repositories/achievement_repository.dart';
import '../../../daily_plan/domain/entities/plan_entry.dart';
import '../../../daily_plan/domain/repositories/daily_plan_repository.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../gamification/domain/services/level_service.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../../../rewards/domain/repositories/reward_repository.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../statistics/domain/usecases/get_weekly_statistics.dart';
import '../../../tasks/domain/entities/subtask.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/entities/task_status.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../../../tracker/domain/repositories/tracker_repository.dart';
import '../entities/chat_message.dart';
import '../gamification_chat_tools.dart';
import '../health_chat_tools.dart';
import '../plan_chat_tools.dart';
import '../reward_chat_tools.dart';
import '../services/ai_chat_service.dart';
import '../services/task_context_builder.dart';
import '../task_chat_tools.dart';

/// Resolves the [AiChatService] for the user's selected provider (null if none).
typedef AiChatServiceResolver = AiChatService? Function();

/// Orchestrates a chatbot turn (PRD §6.5):
///
/// 1. Verifies the AI is configured (provider + model + API key).
/// 2. Builds the context from active tasks plus the user's progress/statistics
///    and rewards (read-only) so the model can answer questions about them.
/// 3. Calls the provider directly on-device — exposing the task tools so the
///    model can create/edit/delete tasks — and returns the reply.
class SendChatMessage {
  SendChatMessage({
    required SettingsRepository settingsRepository,
    required TaskRepository taskRepository,
    required GamificationRepository gamificationRepository,
    required RewardRepository rewardRepository,
    required GetWeeklyStatistics weeklyStatistics,
    required AiChatServiceResolver resolveService,
    required TaskChatTools taskTools,
    required RewardChatTools rewardTools,
    required PlanChatTools planTools,
    required GamificationChatTools gamificationTools,
    required HealthChatTools healthTools,
    required DailyPlanRepository dailyPlanRepository,
    required AchievementRepository achievementRepository,
    required TrackerRepository trackerRepository,
    required HealthRepository healthRepository,
    LevelService levelService = const LevelService(),
    TaskContextBuilder contextBuilder = const TaskContextBuilder(),
  })  : _settings = settingsRepository,
        _tasks = taskRepository,
        _gamification = gamificationRepository,
        _rewards = rewardRepository,
        _weeklyStats = weeklyStatistics,
        _resolve = resolveService,
        _tools = taskTools,
        _rewardChatTools = rewardTools,
        _planChatTools = planTools,
        _gamificationChatTools = gamificationTools,
        _healthChatTools = healthTools,
        _plan = dailyPlanRepository,
        _achievements = achievementRepository,
        _trackers = trackerRepository,
        _health = healthRepository,
        _levels = levelService,
        _ctxBuilder = contextBuilder;

  final SettingsRepository _settings;
  final TaskRepository _tasks;
  final GamificationRepository _gamification;
  final RewardRepository _rewards;
  final GetWeeklyStatistics _weeklyStats;
  final AiChatServiceResolver _resolve;
  final TaskChatTools _tools;
  final RewardChatTools _rewardChatTools;
  final PlanChatTools _planChatTools;
  final GamificationChatTools _gamificationChatTools;
  final HealthChatTools _healthChatTools;
  final DailyPlanRepository _plan;
  final AchievementRepository _achievements;
  final TrackerRepository _trackers;
  final HealthRepository _health;
  final LevelService _levels;
  final TaskContextBuilder _ctxBuilder;

  Future<Result<String>> call(List<ChatMessage> history) async {
    final settingsResult = await _settings.getSettings();
    if (settingsResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final settings = (settingsResult as Success).value;

    final model = settings.aiModel;
    final service = _resolve();
    if (settings.aiProvider == null ||
        model == null ||
        model.isEmpty ||
        service == null) {
      return const FailureResult(AiNotConfiguredFailure());
    }

    final keyResult = await _settings.getApiKey();
    final apiKey = keyResult.valueOrNull;
    if (apiKey == null || apiKey.isEmpty) {
      return const FailureResult(AiNotConfiguredFailure());
    }

    // Gather active tasks for context (never includes deleted/archived tasks),
    // plus each task's custom reminders so the model can see/manage them.
    final now = DateTime.now();
    final activeTasks = await _tasks.watchByStatus(TaskStatus.active).first;
    final customReminders = <String, List<DateTime>>{};
    final subtasks = <String, List<Subtask>>{};
    for (final task in activeTasks) {
      final reminders = await _tasks.getReminders(task.id);
      final custom = (reminders.valueOrNull ?? const [])
          .where((r) => !r.isDefault)
          .map((r) => r.remindAt)
          .toList();
      if (custom.isNotEmpty) customReminders[task.id] = custom;

      final items = await _tasks.watchSubtasks(task.id).first;
      if (items.isNotEmpty) subtasks[task.id] = items;
    }

    // Progress + rewards context. Stats are read-only; rewards are actionable
    // via the reward tools (create/update/delete/redeem).
    final stats = (await _gamification.getStats()).valueOrNull;
    final weekly = (await _weeklyStats(now: now)).valueOrNull;
    final rewards = await _rewards.watchRewards().first;
    final redemptions = await _rewards.watchRedemptions().first;

    // The plan for today plus the following days (so the assistant can read
    // and build the schedule beyond today), and the active recurring series
    // (habits) it can describe and manage.
    final today = DateTime(now.year, now.month, now.day);
    final planEntries = (await _plan.entriesForDate(today)).valueOrNull ?? const [];
    final upcomingPlan = <DateTime, List<PlanEntry>>{};
    for (var i = 1; i < AppConstants.chatPlanContextDays; i++) {
      final day = today.add(Duration(days: i));
      upcomingPlan[day] = (await _plan.entriesForDate(day)).valueOrNull ?? const [];
    }
    final planSeries = (await _plan.activeSeries()).valueOrNull ?? const [];

    // The user's progress trackers (read-only context).
    final trackers = await _trackers.watchTrackers().first;

    // BMI profile (read-only) + the meal plan the health tools can change.
    final healthProfile = (await _health.getProfile()).valueOrNull;
    final meals = (await _health.getMeals()).valueOrNull ?? const [];

    // Recently completed tasks (last 7 days) so the model can recap what the
    // user got done. getCompletedHistory is newest-first and capped at 100.
    final completedHistory =
        (await _tasks.getCompletedHistory()).valueOrNull ?? const <Task>[];
    final weekAgo = now.subtract(const Duration(days: 7));
    final completedThisWeek = completedHistory
        .where((t) => t.completedAt != null && t.completedAt!.isAfter(weekAgo))
        .toList();

    // Level + achievements progress (read-only gamification context).
    final level =
        stats == null ? null : _levels.levelFor(stats.totalPoints);
    final unlockedIds = await _achievements.unlockedIds();
    final nextAchievement = stats == null
        ? null
        : _nextAchievementHint(
            AchievementProgress(
              tasksCompleted: completedHistory.length,
              totalPoints: stats.totalPoints,
              longestStreak: stats.longestStreak,
            ),
            unlockedIds,
          );

    // Whether the streak is already secured today (last completion is today).
    final last = stats?.lastCompletionDate;
    final completedToday = last != null &&
        last.year == now.year &&
        last.month == now.month &&
        last.day == now.day;

    final context = _ctxBuilder.build(
      activeTasks,
      now: now,
      customReminders: customReminders,
      subtasks: subtasks,
      stats: stats,
      weekly: weekly,
      rewards: rewards,
      redemptions: redemptions,
      planEntries: planEntries,
      upcomingPlan: upcomingPlan,
      planSeries: planSeries,
      trackers: trackers,
      healthProfile: healthProfile,
      meals: meals,
      completedThisWeek: completedThisWeek,
      level: level,
      streakFreezeCost: AppConstants.streakFreezeCost,
      achievementsUnlocked: unlockedIds.length,
      achievementsTotal: AchievementCatalog.all.length,
      nextAchievement: nextAchievement,
      completedToday: completedToday,
    );

    try {
      final reply = await service.sendMessage(
        model: model,
        apiKey: apiKey,
        systemContext: context,
        history: boundedHistory(history),
        tools: [
          ..._tools.definitions,
          ..._rewardChatTools.definitions,
          ..._planChatTools.definitions,
          ..._gamificationChatTools.definitions,
          ..._healthChatTools.definitions,
        ],
        onToolCall: (name, args) {
          if (_rewardChatTools.toolNames.contains(name)) {
            return _rewardChatTools.execute(name, args);
          }
          if (_planChatTools.toolNames.contains(name)) {
            return _planChatTools.execute(name, args);
          }
          if (_healthChatTools.toolNames.contains(name)) {
            return _healthChatTools.execute(name, args);
          }
          if (GamificationChatTools.toolNames.contains(name)) {
            return _gamificationChatTools.execute(name, args);
          }
          return _tools.execute(name, args);
        },
      );
      return Success(reply);
    } on NetworkException catch (e) {
      return FailureResult(NetworkFailure(e.message));
    } on AiProviderException catch (e) {
      return FailureResult(AiProviderFailure(e.message));
    } catch (e) {
      return FailureResult(AiProviderFailure(e.toString()));
    }
  }

  /// Builds a short hint describing the closest still-locked achievement
  /// (smallest remaining gap), or null if all are unlocked.
  String? _nextAchievementHint(
    AchievementProgress progress,
    Set<String> unlockedIds,
  ) {
    AchievementDef? closest;
    var smallestGap = 1 << 30;
    for (final def in AchievementCatalog.all) {
      if (unlockedIds.contains(def.id)) continue;
      final gap = def.threshold - progress.valueFor(def.metric);
      if (gap > 0 && gap < smallestGap) {
        smallestGap = gap;
        closest = def;
      }
    }
    if (closest == null) return null;

    final current = progress.valueFor(closest.metric);
    return switch (closest.metric) {
      AchievementMetric.tasksCompleted =>
        'complete $smallestGap more task(s) to reach ${closest.threshold} '
            'completed (currently $current)',
      AchievementMetric.totalPoints =>
        'earn $smallestGap more points to reach ${closest.threshold} total '
            '(currently $current)',
      AchievementMetric.streak =>
        'reach a ${closest.threshold}-day streak (best so far $current)',
    };
  }

  /// Keeps only the most recent [AppConstants.maxChatHistoryMessages] messages
  /// so token cost and context size stay bounded as the (persisted) history
  /// grows. Drops any leading assistant message so the window starts on a user
  /// turn (some providers require the first message to be from the user).
  ///
  /// Pure and static so it can be unit-tested without the use case's many deps.
  static List<ChatMessage> boundedHistory(List<ChatMessage> history) {
    var window = history.length <= AppConstants.maxChatHistoryMessages
        ? history
        : history.sublist(history.length - AppConstants.maxChatHistoryMessages);
    var start = 0;
    while (start < window.length && window[start].role != ChatRole.user) {
      start++;
    }
    if (start > 0) window = window.sublist(start);
    return window;
  }
}
