import '../../../core/constants/app_constants.dart';
import '../../gamification/domain/usecases/buy_streak_freeze.dart';
import 'entities/ai_tool.dart';

/// Exposes gamification actions as AI tools (PRD §6.5 follow-up). Currently the
/// only mutating gamification action available to the assistant: buying a
/// streak freeze, which spends points. Everything else about progress (points,
/// level, streak, achievements) is read-only context, earned by completing
/// tasks rather than set directly.
class GamificationChatTools {
  GamificationChatTools({required BuyStreakFreeze buyStreakFreeze})
      : _buyFreeze = buyStreakFreeze;

  final BuyStreakFreeze _buyFreeze;

  /// Names of the tools handled here, so the dispatcher can route to it.
  static const Set<String> toolNames = {'buy_streak_freeze'};

  /// Tool definitions advertised to the model.
  List<AiTool> get definitions => [
        AiTool(
          name: 'buy_streak_freeze',
          description:
              'Buy one streak freeze for the user, spending '
              '${AppConstants.streakFreezeCost} points. A streak freeze covers '
              'one missed day so the streak survives (up to '
              '${AppConstants.maxStreakFreezes} owned). Fails if the user is at '
              'the cap or cannot afford it. Confirm with the user before buying '
              'on their behalf.',
          parameters: {
            'type': 'object',
            'properties': <String, dynamic>{},
          },
        ),
      ];

  /// Dispatches a tool call to the matching handler. Returns a short result
  /// string for the model (never throws — errors are returned as text).
  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'buy_streak_freeze' => await _buy(),
        _ => 'Unknown tool: $name',
      };
    } catch (e) {
      return 'Tool $name failed: $e';
    }
  }

  Future<String> _buy() async {
    final result = await _buyFreeze();
    return result.fold(
      (f) => 'Could not buy a streak freeze: ${f.message}',
      (stats) => 'Bought a streak freeze for '
          '${AppConstants.streakFreezeCost} points. You now own '
          '${stats.streakFreezes} (${stats.totalPoints} points left).',
    );
  }
}
