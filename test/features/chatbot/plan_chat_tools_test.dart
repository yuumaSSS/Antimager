import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/domain/plan_chat_tools.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl repo;
  late PlanChatTools tools;
  final today = DateTime(2026, 6, 16, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPlanRepositoryImpl(db.dailyPlanDao);
    tools = PlanChatTools(dailyPlanRepository: repo, now: () => today);
  });

  tearDown(() => db.close());

  test('create_plan_entry adds a time block for today by default', () async {
    final msg = await tools.execute('create_plan_entry', {
      'start_time': '09:30',
      'end_time': '10:30',
      'title': 'Deep work',
      'color': 3,
    });
    expect(msg, contains('Added'));

    final entries =
        await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first;
    final e = entries.single;
    expect(e.title, 'Deep work');
    expect(e.startMinute, 9 * 60 + 30);
    expect(e.endMinute, 10 * 60 + 30);
    expect(e.colorIndex, 3);
  });

  test('create_plan_entry honours an explicit date', () async {
    await tools.execute('create_plan_entry', {
      'date': '2026-06-20',
      'start_time': '08:00',
      'title': 'Trip',
    });
    expect(await repo.watchEntriesForDate(DateTime(2026, 6, 20)).first,
        isNotEmpty);
    expect(
        await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first, isEmpty);
  });

  test('create_plan_entry rejects a bad start time', () async {
    final msg = await tools.execute('create_plan_entry', {
      'start_time': '25:99',
      'title': 'X',
    });
    expect(msg, contains('start_time must be HH:mm'));
  });

  test('update_plan_entry edits time and clears the end with empty string',
      () async {
    await tools.execute('create_plan_entry', {
      'start_time': '09:00',
      'end_time': '10:00',
      'title': 'Block',
    });
    final id =
        (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single.id;

    await tools.execute('update_plan_entry', {
      'id': id,
      'start_time': '11:00',
      'end_time': '',
    });
    final e =
        (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single;
    expect(e.startMinute, 11 * 60);
    expect(e.endMinute, isNull);
  });

  test('delete_plan_entry removes it', () async {
    await tools.execute('create_plan_entry', {
      'start_time': '09:00',
      'title': 'Gone',
    });
    final id =
        (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single.id;
    await tools.execute('delete_plan_entry', {'id': id});
    expect(await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first,
        isEmpty);
  });
}
