import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

import '../../../../core/providers/core_providers.dart';
import '../../../daily_plan/domain/entities/plan_location.dart';
import '../../../achievements/presentation/providers/achievement_providers.dart';
import '../../../daily_plan/presentation/providers/daily_plan_providers.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../health/presentation/providers/health_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../../tracker/presentation/providers/tracker_providers.dart';
import '../../data/anthropic_chat_service.dart';
import '../../data/chat_history_repository.dart';
import '../../data/gemini_chat_service.dart';
import '../../data/openai_chat_service.dart';
import '../../domain/gamification_chat_tools.dart';
import '../../domain/health_chat_tools.dart';
import '../../domain/plan_chat_tools.dart';
import '../../domain/reward_chat_tools.dart';
import '../../domain/services/ai_chat_service.dart';
import '../../domain/task_chat_tools.dart';
import '../../domain/usecases/send_chat_message.dart';

/// Shared HTTP client for AI calls; closed when the provider is disposed.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Builds the on-device [AiChatService] for an explicit [provider].
///
/// Used to validate a key against the provider the user picked in the API-key
/// form, before it's saved or made active.
AiChatService aiChatServiceFor(AiProvider provider, http.Client client) =>
    switch (provider) {
      AiProvider.gemini => GeminiChatService(client),
      AiProvider.openai => OpenAiChatService(client),
      AiProvider.anthropic => AnthropicChatService(client),
    };

/// Resolves the on-device [AiChatService] for the currently selected provider,
/// or null when no provider is configured (PRD §6.5).
final aiChatServiceProvider = Provider<AiChatService?>((ref) {
  final provider = ref.watch(settingsProvider).valueOrNull?.aiProvider;
  final client = ref.watch(httpClientProvider);
  return provider == null ? null : aiChatServiceFor(provider, client);
});

/// Persists the chatbot conversation across app restarts.
final chatHistoryRepositoryProvider = Provider<ChatHistoryRepository>((ref) {
  return ChatHistoryRepository(ref.watch(databaseProvider).chatDao);
});

/// Task create/edit/delete tools the chatbot can call.
final taskChatToolsProvider = Provider<TaskChatTools>((ref) {
  return TaskChatTools(
    createTask: ref.watch(createTaskProvider),
    updateTask: ref.watch(updateTaskProvider),
    completeTask: ref.watch(completeTaskProvider),
    taskRepository: ref.watch(taskRepositoryProvider),
    evaluateAchievements: ref.watch(evaluateAchievementsProvider),
  );
});

/// Gamification action tools the chatbot can call (e.g. buy a streak freeze).
final gamificationChatToolsProvider = Provider<GamificationChatTools>((ref) {
  return GamificationChatTools(
    buyStreakFreeze: ref.watch(buyStreakFreezeProvider),
  );
});

/// Meal-recommendation tools the chatbot (and the automatic BMI-triggered
/// generation) can call.
final healthChatToolsProvider = Provider<HealthChatTools>((ref) {
  return HealthChatTools(
    healthRepository: ref.watch(healthRepositoryProvider),
    now: ref.watch(clockProvider),
  );
});

/// Reward create/update/delete/redeem tools the chatbot can call.
final rewardChatToolsProvider = Provider<RewardChatTools>((ref) {
  return RewardChatTools(
    rewardRepository: ref.watch(rewardRepositoryProvider),
    redeemReward: ref.watch(redeemRewardProvider),
  );
});

/// Resolves a place name/address to coordinates via the device geocoder — the
/// platform geocoder (`geocoding`), NOT a billed Google Maps/Geocoding/Places
/// API, so it stays free. Lets the chatbot pin a location the user names.
final placeGeocoderProvider = Provider<PlaceGeocoder>((ref) {
  return (String query) async {
    final q = query.trim();
    if (q.isEmpty) return null;
    try {
      final results = await locationFromAddress(q);
      if (results.isEmpty) return null;
      final first = results.first;
      return PlanLocation(
        latitude: first.latitude,
        longitude: first.longitude,
        name: q,
      );
    } catch (_) {
      // No geocoder / offline / nothing found.
      return null;
    }
  };
});

/// Daily-plan create/update/delete tools the chatbot can call (including
/// recurring "habit" series and the scope-aware edit/delete).
final planChatToolsProvider = Provider<PlanChatTools>((ref) {
  return PlanChatTools(
    dailyPlanRepository: ref.watch(dailyPlanRepositoryProvider),
    savePlanEntry: ref.watch(savePlanEntryProvider),
    deletePlanEntry: ref.watch(deletePlanEntryProvider),
    setPlanEntryDone: ref.watch(setPlanEntryDoneProvider),
    savePlanSeries: ref.watch(savePlanSeriesProvider),
    deletePlanSeries: ref.watch(deletePlanSeriesProvider),
    geocodePlace: ref.watch(placeGeocoderProvider),
    now: ref.watch(clockProvider),
  );
});

/// Use case provider for sending a chatbot message.
final sendChatMessageProvider = Provider<SendChatMessage>((ref) {
  return SendChatMessage(
    settingsRepository: ref.watch(settingsRepositoryProvider),
    taskRepository: ref.watch(taskRepositoryProvider),
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
    rewardRepository: ref.watch(rewardRepositoryProvider),
    weeklyStatistics: ref.watch(getWeeklyStatisticsProvider),
    resolveService: () => ref.read(aiChatServiceProvider),
    taskTools: ref.watch(taskChatToolsProvider),
    rewardTools: ref.watch(rewardChatToolsProvider),
    planTools: ref.watch(planChatToolsProvider),
    gamificationTools: ref.watch(gamificationChatToolsProvider),
    healthTools: ref.watch(healthChatToolsProvider),
    dailyPlanRepository: ref.watch(dailyPlanRepositoryProvider),
    achievementRepository: ref.watch(achievementRepositoryProvider),
    trackerRepository: ref.watch(trackerRepositoryProvider),
    healthRepository: ref.watch(healthRepositoryProvider),
    levelService: ref.watch(levelServiceProvider),
  );
});

/// Whether the chatbot is usable right now: provider + model + API key are set.
final chatbotAvailableProvider = FutureProvider<bool>((ref) async {
  final settings = ref.watch(settingsProvider).valueOrNull;
  if (settings == null) return false;
  final configured = settings.aiProvider != null &&
      (settings.aiModel?.isNotEmpty ?? false);
  if (!configured) return false;

  final hasKey = await ref.watch(settingsRepositoryProvider).hasApiKey();
  return hasKey.valueOrNull ?? false;
});
