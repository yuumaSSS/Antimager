import '../../rewards/domain/entities/reward_redemption.dart';
import '../../rewards/domain/repositories/reward_repository.dart';
import '../../rewards/domain/usecases/redeem_reward.dart';
import 'entities/ai_tool.dart';

/// Exposes reward create/update/delete/redeem as AI tools and executes them
/// against the rewards layer (PRD §6.3). Redeem goes through [RedeemReward] so
/// points are deducted and history recorded; the rest go through the repository.
class RewardChatTools {
  RewardChatTools({
    required RewardRepository rewardRepository,
    required RedeemReward redeemReward,
  })  : _rewards = rewardRepository,
        _redeem = redeemReward;

  final RewardRepository _rewards;
  final RedeemReward _redeem;

  static const _names = {
    'create_reward',
    'update_reward',
    'delete_reward',
    'redeem_reward',
  };

  /// Tool names this class handles, so the dispatcher can route to it.
  Set<String> get toolNames => _names;

  /// Tool definitions advertised to the model.
  List<AiTool> get definitions => [
        AiTool(
          name: 'create_reward',
          description: 'Create a custom reward the user can redeem with points.',
          parameters: {
            'type': 'object',
            'properties': {
              'name': {'type': 'string', 'description': 'Reward name'},
              'description': {
                'type': 'string',
                'description': 'Optional details',
              },
              'cost': {
                'type': 'integer',
                'description': 'Point cost to redeem, 1-1000',
              },
            },
            'required': ['name', 'cost'],
          },
        ),
        AiTool(
          name: 'update_reward',
          description:
              'Edit an existing reward. Only the provided fields are changed.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the reward to edit'},
              'name': {'type': 'string'},
              'description': {'type': 'string'},
              'cost': {'type': 'integer', 'description': '1-1000'},
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'delete_reward',
          description: 'Delete a reward permanently.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the reward to delete'},
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'redeem_reward',
          description:
              'Redeem a reward for the user, deducting its cost from their '
              'points. Fails if they cannot afford it.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {
                'type': 'string',
                'description': 'Id of the reward to redeem',
              },
            },
            'required': ['id'],
          },
        ),
      ];

  /// Dispatches a tool call to the matching handler. Returns a short result
  /// string for the model (never throws — errors are returned as text).
  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'create_reward' => await _create(args),
        'update_reward' => await _update(args),
        'delete_reward' => await _delete(args),
        'redeem_reward' => await _redeemReward(args),
        _ => 'Unknown tool: $name',
      };
    } catch (e) {
      return 'Tool $name failed: $e';
    }
  }

  Future<String> _create(Map<String, dynamic> args) async {
    final name = (args['name'] as String?)?.trim() ?? '';
    if (name.isEmpty) return 'Cannot create: name is required.';
    final cost = _parseInt(args['cost']);
    if (cost == null) return 'Cannot create: cost must be an integer 1-1000.';

    final result = await _rewards.createReward(
      RewardDraft(
        name: name,
        description: _parseString(args['description']),
        cost: cost,
      ),
    );
    return result.fold(
      (f) => 'Could not create reward: ${f.message}',
      (r) => 'Created reward "${r.name}" costing ${r.cost} points (id: ${r.id}).',
    );
  }

  Future<String> _update(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot update: id is required.';

    final existing = await _rewards.getReward(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No reward found with id "$id".';

    final cost = args.containsKey('cost') ? _parseInt(args['cost']) : null;
    if (args.containsKey('cost') && cost == null) {
      return 'Cannot update: cost must be an integer 1-1000.';
    }

    final updated = current.copyWith(
      name: args.containsKey('name')
          ? (_parseString(args['name']) ?? current.name)
          : null,
      description: args.containsKey('description')
          ? () => _parseString(args['description'])
          : null,
      cost: cost,
    );

    final result = await _rewards.updateReward(updated);
    return result.fold(
      (f) => 'Could not update reward: ${f.message}',
      (r) => 'Updated reward "${r.name}" (id: ${r.id}).',
    );
  }

  Future<String> _delete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot delete: id is required.';

    final existing = await _rewards.getReward(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No reward found with id "$id".';

    final result = await _rewards.deleteReward(id);
    return result.fold(
      (f) => 'Could not delete reward: ${f.message}',
      (_) => 'Deleted reward "${current.name}".',
    );
  }

  Future<String> _redeemReward(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot redeem: id is required.';

    final result = await _redeem(id);
    return result.fold(
      (f) => 'Could not redeem reward: ${f.message}',
      (RewardRedemption r) =>
          'Redeemed "${r.rewardName}" for ${r.cost} points.',
    );
  }

  int? _parseInt(Object? value) => switch (value) {
        final int v => v,
        final double v => v.round(),
        final String v => int.tryParse(v.trim()),
        _ => null,
      };

  /// Returns the trimmed string, or null for null/empty.
  String? _parseString(Object? value) {
    final s = (value as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }
}
