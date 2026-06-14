import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../rewards/domain/repositories/reward_repository.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../statistics/domain/usecases/get_weekly_statistics.dart';
import '../../../tasks/domain/entities/task_status.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/chat_message.dart';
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
    TaskContextBuilder contextBuilder = const TaskContextBuilder(),
  })  : _settings = settingsRepository,
        _tasks = taskRepository,
        _gamification = gamificationRepository,
        _rewards = rewardRepository,
        _weeklyStats = weeklyStatistics,
        _resolve = resolveService,
        _tools = taskTools,
        _rewardChatTools = rewardTools,
        _ctxBuilder = contextBuilder;

  final SettingsRepository _settings;
  final TaskRepository _tasks;
  final GamificationRepository _gamification;
  final RewardRepository _rewards;
  final GetWeeklyStatistics _weeklyStats;
  final AiChatServiceResolver _resolve;
  final TaskChatTools _tools;
  final RewardChatTools _rewardChatTools;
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
    for (final task in activeTasks) {
      final reminders = await _tasks.getReminders(task.id);
      final custom = (reminders.valueOrNull ?? const [])
          .where((r) => !r.isDefault)
          .map((r) => r.remindAt)
          .toList();
      if (custom.isNotEmpty) customReminders[task.id] = custom;
    }

    // Progress + rewards context. Stats are read-only; rewards are actionable
    // via the reward tools (create/update/delete/redeem).
    final stats = (await _gamification.getStats()).valueOrNull;
    final weekly = (await _weeklyStats(now: now)).valueOrNull;
    final rewards = await _rewards.watchRewards().first;
    final redemptions = await _rewards.watchRedemptions().first;

    final context = _ctxBuilder.build(
      activeTasks,
      now: now,
      customReminders: customReminders,
      stats: stats,
      weekly: weekly,
      rewards: rewards,
      redemptions: redemptions,
    );

    try {
      final reply = await service.sendMessage(
        model: model,
        apiKey: apiKey,
        systemContext: context,
        history: history,
        tools: [..._tools.definitions, ..._rewardChatTools.definitions],
        onToolCall: (name, args) => _rewardChatTools.toolNames.contains(name)
            ? _rewardChatTools.execute(name, args)
            : _tools.execute(name, args),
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
}
