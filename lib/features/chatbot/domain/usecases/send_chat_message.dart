import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../tasks/domain/entities/task_status.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/chat_message.dart';
import '../services/ai_chat_service.dart';
import '../services/task_context_builder.dart';
import '../task_chat_tools.dart';

/// Resolves the [AiChatService] for the user's selected provider (null if none).
typedef AiChatServiceResolver = AiChatService? Function();

/// Orchestrates a chatbot turn (PRD §6.5):
///
/// 1. Verifies the AI is configured (provider + model + API key).
/// 2. Builds the task context from active tasks.
/// 3. Calls the provider directly on-device — exposing the task tools so the
///    model can create/edit/delete tasks — and returns the reply.
class SendChatMessage {
  SendChatMessage({
    required SettingsRepository settingsRepository,
    required TaskRepository taskRepository,
    required AiChatServiceResolver resolveService,
    required TaskChatTools taskTools,
    TaskContextBuilder contextBuilder = const TaskContextBuilder(),
  })  : _settings = settingsRepository,
        _tasks = taskRepository,
        _resolve = resolveService,
        _tools = taskTools,
        _ctxBuilder = contextBuilder;

  final SettingsRepository _settings;
  final TaskRepository _tasks;
  final AiChatServiceResolver _resolve;
  final TaskChatTools _tools;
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
    final context = _ctxBuilder.build(
      activeTasks,
      now: DateTime.now(),
      customReminders: customReminders,
    );

    try {
      final reply = await service.sendMessage(
        model: model,
        apiKey: apiKey,
        systemContext: context,
        history: history,
        tools: _tools.definitions,
        onToolCall: _tools.execute,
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
