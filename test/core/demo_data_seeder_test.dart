import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/database/app_database.dart';
import 'package:mero_focus/core/demo/demo_data_seeder.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('seeds every local section exactly once', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting();
    addTearDown(db.close);
    final seeder = DemoDataSeeder(database: db, preferences: prefs);
    final now = DateTime(2026, 12, 18, 15);

    expect(await seeder.seed(now: now), isTrue);

    expect(await db.select(db.tags).get(), hasLength(5));
    expect(await db.select(db.tasks).get(), hasLength(15));
    final sessions = await db.select(db.focusSessions).get();
    expect(sessions.length, greaterThan(20));
    expect(
      sessions.where(
        (session) =>
            session.sessionType == 0 &&
            session.startTime.year == now.year &&
            session.startTime.month == now.month &&
            session.startTime.day == now.day,
      ),
      isNotEmpty,
      reason: 'today must have focus time even when the seed day is Friday',
    );
    expect(await db.select(db.habits).get(), hasLength(3));
    expect(await db.select(db.habitLogs).get(), hasLength(90));

    final settings = await (db.select(db.appSettings)
          ..where((row) => row.id.equals(0)))
        .getSingle();
    expect(settings.dailyGoalMinutes, 120);
    expect(settings.studentMode, isTrue);

    final goals = jsonDecode(prefs.getString('study_goals_json')!) as List;
    final reminders = jsonDecode(prefs.getString('reminders_json')!) as List;
    final subtasks = jsonDecode(prefs.getString('subtasks_json')!) as List;
    final logs = jsonDecode(prefs.getString('subtask_log_json')!) as List;
    expect(goals, hasLength(3));
    expect(reminders, hasLength(3));
    expect(subtasks, hasLength(11));
    expect(logs, isNotEmpty);
    expect(prefs.getInt('reports.weeklyGoalMinutes'), 600);
    expect(prefs.getBool('reports.weeklyReportEnabled'), isTrue);
    final smart = jsonDecode(prefs.getString('smart_reminder_json')!) as Map;
    expect(smart['enabled'], isTrue);

    expect(await seeder.seed(now: now), isFalse);
  });
}
