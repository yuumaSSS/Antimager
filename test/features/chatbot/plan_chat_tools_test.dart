import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/domain/plan_chat_tools.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_location.dart';
import 'package:antimager/features/daily_plan/domain/services/plan_reminder_service.dart';
import 'package:antimager/features/daily_plan/domain/usecases/delete_plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/usecases/delete_plan_series.dart';
import 'package:antimager/features/daily_plan/domain/usecases/save_plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/usecases/save_plan_series.dart';
import 'package:antimager/features/daily_plan/domain/usecases/set_plan_entry_done.dart';
import 'package:antimager/features/notifications/domain/notification_scheduler.dart';
import 'package:antimager/features/tasks/domain/entities/task.dart';
import 'package:antimager/features/tasks/domain/entities/task_reminder.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopScheduler implements NotificationScheduler {
  @override
  Future<void> cancel(int notificationId) async {}
  @override
  Future<void> cancelForTask(String taskId, List<TaskReminder> reminders) async {}
  @override
  Future<void> scheduleReminder(Task task, TaskReminder reminder) async {}
  @override
  Future<void> scheduleAt({
    required int notificationId,
    required DateTime when,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> showPenaltyNotification(Task task, int penaltyPoints) async {}
  @override
  Future<void> showRewardAvailableNotification(int totalPoints) async {}
}

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl repo;
  late PlanChatTools tools;
  final today = DateTime(2026, 6, 16, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPlanRepositoryImpl(db.dailyPlanDao);
    final reminders = PlanReminderService(_NoopScheduler());
    tools = PlanChatTools(
      dailyPlanRepository: repo,
      savePlanEntry:
          SavePlanEntry(repository: repo, reminderService: reminders),
      deletePlanEntry:
          DeletePlanEntry(repository: repo, reminderService: reminders),
      setPlanEntryDone:
          SetPlanEntryDone(repository: repo, reminderService: reminders),
      savePlanSeries: SavePlanSeries(repository: repo),
      deletePlanSeries: DeletePlanSeries(repository: repo),
      now: () => today,
    );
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

  test('create/update_plan_entry set and clear a link', () async {
    await tools.execute('create_plan_entry', {
      'start_time': '09:00',
      'title': 'Standup',
      'link': 'https://meet.google.com/xyz',
    });
    var e = (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single;
    expect(e.link, 'https://meet.google.com/xyz');

    await tools.execute('update_plan_entry', {'id': e.id, 'link': ''});
    e = (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single;
    expect(e.link, isNull);
  });

  test('a recurring habit carries its link onto occurrences', () async {
    await tools.execute('create_plan_entry', {
      'start_time': '07:00',
      'title': 'Workout',
      'repeat': 'daily',
      'link': 'https://youtube.com/routine',
    });
    final tomorrow =
        (await repo.watchEntriesForDate(DateTime(2026, 6, 17)).first).single;
    expect(tomorrow.isRecurring, isTrue);
    expect(tomorrow.link, 'https://youtube.com/routine');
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

  test('complete_plan_entry marks the block done and can re-open it', () async {
    await tools.execute('create_plan_entry', {
      'start_time': '09:00',
      'title': 'Gym',
    });
    final id =
        (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single.id;

    final done = await tools.execute('complete_plan_entry', {'id': id});
    expect(done, contains('done'));
    expect(
      (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single.done,
      isTrue,
    );

    await tools.execute('complete_plan_entry', {'id': id, 'done': false});
    expect(
      (await repo.watchEntriesForDate(DateTime(2026, 6, 16)).first).single.done,
      isFalse,
    );
  });

  test('complete_plan_entry reports a missing id', () async {
    final msg = await tools.execute('complete_plan_entry', {'id': 'nope'});
    expect(msg, contains('No plan entry found'));
  });

  // ---- Recurring plans (habits) ----

  final day = DateTime(2026, 6, 16); // the date-only of `today`

  test('create_plan_entry with a daily repeat creates a recurring habit',
      () async {
    final msg = await tools.execute('create_plan_entry', {
      'start_time': '07:00',
      'title': 'Stretch',
      'repeat': 'daily',
    });
    expect(msg, contains('repeating'));

    final entry = (await repo.watchEntriesForDate(day).first).single;
    expect(entry.title, 'Stretch');
    expect(entry.isRecurring, isTrue);
    expect((await repo.activeSeries()).valueOrNull, hasLength(1));
  });

  test('weekly repeat requires weekdays and reports the schedule', () async {
    final missing = await tools.execute('create_plan_entry', {
      'start_time': '07:00',
      'title': 'Gym',
      'repeat': 'weekly',
    });
    expect(missing, contains('weekday'));
    expect((await repo.activeSeries()).valueOrNull, isEmpty);

    final ok = await tools.execute('create_plan_entry', {
      'start_time': '07:00',
      'title': 'Gym',
      'repeat': 'weekly',
      'weekdays': ['mon', 'wed', 'fri'],
    });
    expect(ok, contains('Mon/Wed/Fri'));
  });

  test('delete_plan_entry scope all removes the whole series', () async {
    await tools.execute('create_plan_entry',
        {'start_time': '07:00', 'title': 'Stretch', 'repeat': 'daily'});
    final id = (await repo.watchEntriesForDate(day).first).single.id;

    final msg = await tools.execute('delete_plan_entry', {'id': id, 'scope': 'all'});
    expect(msg, contains('entirely'));
    expect((await repo.activeSeries()).valueOrNull, isEmpty);
    expect(await repo.watchEntriesForDate(day).first, isEmpty);
  });

  test('delete_plan_entry without scope drops only this day', () async {
    await tools.execute('create_plan_entry',
        {'start_time': '07:00', 'title': 'Stretch', 'repeat': 'daily'});
    final id = (await repo.watchEntriesForDate(day).first).single.id;

    final msg = await tools.execute('delete_plan_entry', {'id': id});
    expect(msg, contains('this day only'));
    expect((await repo.activeSeries()).valueOrNull, hasLength(1));
    expect(await repo.watchEntriesForDate(day).first, isEmpty);
    // Tomorrow still occurs.
    expect(
      await repo.watchEntriesForDate(day.add(const Duration(days: 1))).first,
      isNotEmpty,
    );
  });

  test('delete_plan_entry scope following ends the series from the day',
      () async {
    await tools.execute('create_plan_entry',
        {'start_time': '07:00', 'title': 'Stretch', 'repeat': 'daily'});
    final id = (await repo.watchEntriesForDate(day).first).single.id;

    await tools.execute('delete_plan_entry', {'id': id, 'scope': 'following'});
    expect(await repo.watchEntriesForDate(day).first, isEmpty);
    // The day before the series start has nothing either; the prior occurrence
    // (yesterday) would remain, but the series started today, so it's empty.
    expect(
      await repo.watchEntriesForDate(day.add(const Duration(days: 5))).first,
      isEmpty,
    );
  });

  test('update_plan_entry scope all edits the series', () async {
    await tools.execute('create_plan_entry',
        {'start_time': '07:00', 'title': 'Stretch', 'repeat': 'daily'});
    final id = (await repo.watchEntriesForDate(day).first).single.id;

    final msg = await tools.execute('update_plan_entry', {
      'id': id,
      'title': 'Morning yoga',
      'scope': 'all',
    });
    expect(msg, contains('repeating plan'));
    final entry = (await repo.watchEntriesForDate(day).first).single;
    expect(entry.title, 'Morning yoga');
    expect(entry.isRecurring, isTrue);
    expect((await repo.activeSeries()).valueOrNull!.single.title, 'Morning yoga');
  });

  test('update_plan_entry this_day overrides only that day', () async {
    await tools.execute('create_plan_entry',
        {'start_time': '07:00', 'title': 'Stretch', 'repeat': 'daily'});
    final id = (await repo.watchEntriesForDate(day).first).single.id;

    await tools.execute('update_plan_entry', {'id': id, 'title': 'Just today'});
    expect((await repo.watchEntriesForDate(day).first).single.title, 'Just today');
    expect(
      (await repo.watchEntriesForDate(day.add(const Duration(days: 1))).first)
          .single
          .title,
      'Stretch',
    );
  });

  // ---- Location lookup (free device geocoder) ----

  // A fake geocoder standing in for the platform geocoder: knows only "Monas".
  Future<PlanLocation?> fakeGeocoder(String query) async {
    if (query.toLowerCase().contains('monas')) {
      return const PlanLocation(
          latitude: -6.1754, longitude: 106.8272, name: 'Monas');
    }
    return null;
  }

  PlanChatTools toolsWith(PlaceGeocoder geocoder) {
    final reminders = PlanReminderService(_NoopScheduler());
    return PlanChatTools(
      dailyPlanRepository: repo,
      savePlanEntry:
          SavePlanEntry(repository: repo, reminderService: reminders),
      deletePlanEntry:
          DeletePlanEntry(repository: repo, reminderService: reminders),
      setPlanEntryDone:
          SetPlanEntryDone(repository: repo, reminderService: reminders),
      savePlanSeries: SavePlanSeries(repository: repo),
      deletePlanSeries: DeletePlanSeries(repository: repo),
      geocodePlace: geocoder,
      now: () => today,
    );
  }

  test('create_plan_entry resolves a named place to coordinates', () async {
    await toolsWith(fakeGeocoder).execute('create_plan_entry', {
      'start_time': '10:00',
      'title': 'Meeting',
      'location_name': 'Monas',
    });
    final e = (await repo.watchEntriesForDate(day).first).single;
    expect(e.location, isNotNull);
    expect(e.location!.latitude, closeTo(-6.1754, 1e-6));
    expect(e.location!.longitude, closeTo(106.8272, 1e-6));
    expect(e.location!.name, 'Monas');
  });

  test('create_plan_entry still saves when the place is unknown (no pin)',
      () async {
    await toolsWith(fakeGeocoder).execute('create_plan_entry', {
      'start_time': '10:00',
      'title': 'Meeting',
      'location_name': 'Nowhere-xyz-123',
    });
    final e = (await repo.watchEntriesForDate(day).first).single;
    expect(e.title, 'Meeting');
    expect(e.location, isNull);
  });

  test('explicit coordinates override the geocoder', () async {
    await toolsWith(fakeGeocoder).execute('create_plan_entry', {
      'start_time': '10:00',
      'title': 'Meeting',
      'location_name': 'Monas',
      'latitude': 1.5,
      'longitude': 2.5,
    });
    final e = (await repo.watchEntriesForDate(day).first).single;
    expect(e.location!.latitude, 1.5);
    expect(e.location!.longitude, 2.5);
  });

  test('search_location reports coordinates for a known place', () async {
    final msg =
        await toolsWith(fakeGeocoder).execute('search_location', {'query': 'Monas'});
    expect(msg, contains('Monas'));
    expect(msg, contains('-6.17'));
  });

  test('search_location reports when nothing is found', () async {
    final msg = await toolsWith(fakeGeocoder)
        .execute('search_location', {'query': 'Nowhere-xyz-123'});
    expect(msg, contains('No place found'));
  });

  // A habit that does NOT occur today has no occurrence id in context, so the
  // chatbot must be able to act on it via its series id.
  group('acting on a habit by its series id', () {
    // today = Tue 2026-06-16; this series only occurs on Wednesdays.
    Future<String> addWednesdayHabit() async {
      await tools.execute('create_plan_entry', {
        'start_time': '08:00',
        'title': 'Standup',
        'repeat': 'weekly',
        'weekdays': ['wed'],
      });
      final series = (await repo.activeSeries()).valueOrNull!.single;
      return series.id;
    }

    test('delete by series id removes the whole series', () async {
      final id = await addWednesdayHabit();
      final msg = await tools.execute('delete_plan_entry', {'id': id});
      expect(msg, contains('entirely'));
      expect((await repo.activeSeries()).valueOrNull, isEmpty);
    });

    test('delete by series id with scope=following ends it from today',
        () async {
      final id = await addWednesdayHabit();
      final msg = await tools
          .execute('delete_plan_entry', {'id': id, 'scope': 'following'});
      expect(msg, contains('today onward'));
      // Next Wednesday (2026-06-17) no longer occurs.
      expect(await repo.watchEntriesForDate(DateTime(2026, 6, 17)).first,
          isEmpty);
    });

    test('update by series id edits the whole series', () async {
      final id = await addWednesdayHabit();
      final msg = await tools
          .execute('update_plan_entry', {'id': id, 'title': 'Daily standup'});
      expect(msg, contains('repeating plan'));
      final series = (await repo.activeSeries()).valueOrNull!.single;
      expect(series.title, 'Daily standup');
    });

    test('complete by series id explains when no occurrence is today',
        () async {
      final id = await addWednesdayHabit();
      final msg = await tools.execute('complete_plan_entry', {'id': id});
      expect(msg, contains('no occurrence today'));
    });
  });
}
