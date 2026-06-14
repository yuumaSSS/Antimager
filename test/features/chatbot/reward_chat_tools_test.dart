import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/domain/reward_chat_tools.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/rewards/data/repositories/reward_repository_impl.dart';
import 'package:antimager/features/rewards/domain/entities/reward.dart';
import 'package:antimager/features/rewards/domain/repositories/reward_repository.dart';
import 'package:antimager/features/rewards/domain/usecases/redeem_reward.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late RewardRepository rewards;
  late GamificationRepositoryImpl gamification;
  late RewardChatTools tools;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    rewards = RewardRepositoryImpl(db.rewardDao);
    gamification = GamificationRepositoryImpl(db.userStatsDao);
    tools = RewardChatTools(
      rewardRepository: rewards,
      redeemReward: RedeemReward(
        rewardRepository: rewards,
        gamificationRepository: gamification,
      ),
    );
  });

  tearDown(() => db.close());

  Future<List<Reward>> allRewards() => rewards.watchRewards().first;

  test('create_reward adds a reward', () async {
    final msg = await tools.execute('create_reward', {
      'name': 'Coffee',
      'cost': 50,
    });
    expect(msg, contains('Created reward'));

    final list = await allRewards();
    expect(list.single.name, 'Coffee');
    expect(list.single.cost, 50);
  });

  test('create_reward rejects an out-of-range cost', () async {
    final msg = await tools.execute('create_reward', {
      'name': 'Too pricey',
      'cost': 5000,
    });
    expect(msg, contains('Could not create'));
    expect(await allRewards(), isEmpty);
  });

  test('update_reward edits only the provided fields', () async {
    await tools.execute('create_reward', {'name': 'Snack', 'cost': 30});
    final id = (await allRewards()).single.id;

    final msg = await tools.execute('update_reward', {
      'id': id,
      'cost': 80,
    });
    expect(msg, contains('Updated reward'));

    final updated = (await allRewards()).single;
    expect(updated.cost, 80);
    expect(updated.name, 'Snack'); // unchanged
  });

  test('delete_reward removes the reward', () async {
    await tools.execute('create_reward', {'name': 'Temp', 'cost': 10});
    final id = (await allRewards()).single.id;

    final msg = await tools.execute('delete_reward', {'id': id});
    expect(msg, contains('Deleted reward'));
    expect(await allRewards(), isEmpty);
  });

  test('redeem_reward deducts points when affordable', () async {
    await gamification.addPoints(100);
    await tools.execute('create_reward', {'name': 'Movie', 'cost': 60});
    final id = (await allRewards()).single.id;

    final msg = await tools.execute('redeem_reward', {'id': id});
    expect(msg, contains('Redeemed'));

    final stats = (await gamification.getStats()).valueOrNull;
    expect(stats?.totalPoints, 40);
    expect(await rewards.watchRedemptions().first, hasLength(1));
  });

  test('redeem_reward fails when the user cannot afford it', () async {
    await gamification.addPoints(20);
    await tools.execute('create_reward', {'name': 'Pricey', 'cost': 90});
    final id = (await allRewards()).single.id;

    final msg = await tools.execute('redeem_reward', {'id': id});
    expect(msg, contains('Could not redeem'));

    final stats = (await gamification.getStats()).valueOrNull;
    expect(stats?.totalPoints, 20); // untouched
    expect(await rewards.watchRedemptions().first, isEmpty);
  });
}
