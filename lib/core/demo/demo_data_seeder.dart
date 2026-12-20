import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../di/core_providers.dart';
import '../ids/record_ids.dart';

/// One-shot sample data for screenshots and manual exploration.
///
/// Lives in core so no feature has to depend on another feature's write layer.
/// It is exposed to the UI only in dev builds by the settings page.
final demoDataSeederProvider = Provider<DemoDataSeeder>((ref) {
  return DemoDataSeeder(
    database: ref.read(appDatabaseProvider),
    preferences: ref.read(sharedPreferencesProvider),
  );
});

class _Subject {
  const _Subject(this.name, this.color, this.tasks, this.subtasks);

  final String name;
  final String color;
  final List<String> tasks;
  final List<String> subtasks;
}

const _subjects = <_Subject>[
  _Subject(
    'Mathematics',
    '#FFFF9E8D',
    ['Calculus review', 'Integration practice', 'Mock exam'],
    ['Theory', 'Applications'],
  ),
  _Subject(
    'Programming',
    '#FF3BDB9A',
    ['Flutter project', 'Dart review', 'Algorithm challenge'],
    ['Design', 'Writing', 'Testing'],
  ),
  _Subject(
    'Physics',
    '#FFF6AA28',
    ['Motion laws', 'Energy problems', 'Electricity lab'],
    ['Concepts', 'Problems'],
  ),
  _Subject(
    'English',
    '#FFA29C93',
    ['Unit 4 vocabulary', 'Listening and reading', 'Paragraph writing'],
    ['Vocabulary', 'Grammar'],
  ),
  _Subject(
    'Reading',
    '#FF7A756D',
    ['Finish chapter 3', 'Article summary', 'Notes review'],
    ['Reading', 'Summary'],
  ),
];

/// Writes coherent demo rows into every local section once.
///
/// Returns `false` when the seed was already applied, so repeated taps never
/// duplicate content. Clearing the app's data allows a fresh seed.
class DemoDataSeeder {
  const DemoDataSeeder({
    required AppDatabase database,
    required SharedPreferences preferences,
  }) : _db = database,
       _prefs = preferences;

  static const _flagKey = 'demo_data_seeded_v1';

  final AppDatabase _db;
  final SharedPreferences _prefs;

  Future<bool> seed({DateTime? now}) async {
    if (_prefs.getBool(_flagKey) ?? false) return false;

    final anchor = now ?? DateTime.now();
    final random = math.Random(11);
    final subjectIds = <String>[];
    final taskIds = <List<String>>[];
    final subtasks = <Map<String, Object?>>[];
    final subtaskLogs = <Map<String, Object?>>[];

    await _db.transaction(() async {
      for (final subject in _subjects) {
        final subjectId = newRecordId();
        await _db
            .into(_db.tags)
            .insert(
              TagsCompanion.insert(
                id: subjectId,
                name: subject.name,
                colorHex: subject.color,
              ),
            );
        subjectIds.add(subjectId);

        final ids = <String>[];
        for (var i = 0; i < subject.tasks.length; i++) {
          // Every task belongs to today's planner scope, with varied hours so
          // the list looks lived in rather than stamped at one moment.
          final due = DateTime(
            anchor.year,
            anchor.month,
            anchor.day,
            9 + i * 4,
          );
          final done = i == 2;
          final taskId = newRecordId();
          await _db
              .into(_db.tasks)
              .insert(
                TasksCompanion.insert(
                  id: taskId,
                  title: subject.tasks[i],
                  subjectId: Value(subjectId),
                  priority: Value(i == 0 ? 3 : 1 + i % 2),
                  dueDate: Value(due),
                  estimatedPomodoros: Value(2 + i % 3),
                  done: Value(done),
                  completedAt: Value<DateTime?>(
                    done
                        ? DateTime(
                            anchor.year,
                            anchor.month,
                            anchor.day,
                            10,
                            15,
                          )
                        : null,
                  ),
                ),
              );
          ids.add(taskId);
        }
        taskIds.add(ids);

        for (var i = 0; i < subject.subtasks.length; i++) {
          subtasks.add(<String, Object?>{
            'id': newRecordId(),
            'subjectId': subjectId,
            'name': subject.subtasks[i],
          });
        }
      }

      final today = DateTime(anchor.year, anchor.month, anchor.day);
      for (var back = 45; back >= 0; back--) {
        final day = DateTime(today.year, today.month, today.day - back);
        // Fridays are lighter in the older history, but today must always
        // have sessions so the planner never shows a misleading 00:00.
        if (back > 0 &&
            day.weekday == DateTime.friday &&
            random.nextDouble() < 0.6) {
          continue;
        }

        final startHour = back == 0
            ? math.max(0, anchor.hour - 4)
            : 8 + random.nextInt(3);
        var cursor = DateTime(day.year, day.month, day.day, startHour);
        final count = back == 0 ? 3 : 1 + random.nextInt(4);
        for (var i = 0; i < count; i++) {
          if (back == 0 && cursor.hour >= anchor.hour) break;
          final subjectIndex = random.nextInt(subjectIds.length);
          final subject = _subjects[subjectIndex];
          final subjectId = subjectIds[subjectIndex];
          final taskId =
              taskIds[subjectIndex][random.nextInt(
                taskIds[subjectIndex].length,
              )];
          final planned = random.nextBool() ? 25 : 50;
          final completed = random.nextDouble() > 0.15;
          final actual = completed
              ? planned
              : math.max(
                  1,
                  (planned * (0.35 + random.nextDouble() * 0.5)).round(),
                );
          final end = cursor.add(Duration(minutes: actual));
          if (back == 0 && end.isAfter(anchor)) break;

          final sessionId = newRecordId();
          await _db
              .into(_db.focusSessions)
              .insert(
                FocusSessionsCompanion.insert(
                  id: sessionId,
                  startTime: cursor,
                  endTime: Value(end),
                  plannedDurationSeconds: planned * 60,
                  actualDurationSeconds: actual * 60,
                  sessionType: 0,
                  completed: Value(completed),
                  completionPercentage: Value((actual * 100 / planned).round()),
                  tagId: Value(subjectId),
                  label: Value(subject.name),
                  taskId: Value(taskId),
                ),
              );

          if (random.nextDouble() < 0.7) {
            final subtask = subtasks.firstWhere(
              (item) => item['subjectId'] == subjectId,
            );
            subtaskLogs.add(<String, Object?>{
              'sessionId': sessionId,
              'subtaskId': subtask['id'],
            });
          }

          final breakEnd = end.add(const Duration(minutes: 5));
          await _db
              .into(_db.focusSessions)
              .insert(
                FocusSessionsCompanion.insert(
                  id: newRecordId(),
                  startTime: end,
                  endTime: Value(breakEnd),
                  plannedDurationSeconds: 5 * 60,
                  actualDurationSeconds: 5 * 60,
                  sessionType: 1,
                  label: const Value(''),
                ),
              );
          cursor = breakEnd.add(Duration(minutes: 5 + random.nextInt(25)));
        }
      }

      for (var h = 0; h < 3; h++) {
        final habitId = newRecordId();
        await _db
            .into(_db.habits)
            .insert(
              HabitsCompanion.insert(
                id: habitId,
                name: ['Read 20 minutes', 'Drink water', 'Daily review'][h],
                icon: ['book', 'water', 'check'][h],
                frequencyType: 0,
                frequencyConfig: '{"days":[]}',
              ),
            );
        for (var back = 29; back >= 0; back--) {
          final date = DateTime(today.year, today.month, today.day - back);
          final done = random.nextDouble() > 0.3;
          await _db
              .into(_db.habitLogs)
              .insert(
                HabitLogsCompanion.insert(
                  id: newRecordId(),
                  habitId: habitId,
                  date: date,
                  completed: done,
                  value: Value(done ? 1.0 : 0.0),
                ),
              );
        }
      }

      const settings = AppSettingsCompanion(
        id: Value(0),
        workDurationSec: Value(25 * 60),
        shortBreakSec: Value(5 * 60),
        longBreakSec: Value(15 * 60),
        roundsBeforeLongBreak: Value(4),
        maxDurationSec: Value(90 * 60),
        dailyGoalMinutes: Value(120),
        studentMode: Value(true),
        studentPromptSeen: Value(true),
        backgroundId: Value('default'),
      );
      final existing = await (_db.select(
        _db.appSettings,
      )..where((row) => row.id.equals(0))).getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.appSettings).insert(settings);
      } else {
        await (_db.update(
          _db.appSettings,
        )..where((row) => row.id.equals(0))).write(settings);
      }
    });

    final goals = <Object?>[
      <String, Object?>{
        'id': 'demo-goal-1',
        'name': 'Pass the math exam',
        'date': anchor.add(const Duration(days: 12)).toIso8601String(),
      },
      <String, Object?>{
        'id': 'demo-goal-2',
        'name': 'Finish the programming project',
        'date': anchor.add(const Duration(days: 25)).toIso8601String(),
      },
      <String, Object?>{
        'id': 'demo-goal-3',
        'name': 'Read a full book',
        'date': null,
      },
    ];
    final reminders = <Object?>[
      <String, Object?>{
        'id': newRecordId(),
        'title': 'Start the morning session',
        'hour': 8,
        'minute': 0,
        'repeat': 'daily',
        'weekdays': <int>[],
        'date': null,
        'subjectId': subjectIds.first,
        'enabled': true,
      },
      <String, Object?>{
        'id': newRecordId(),
        'title': 'Programming review',
        'hour': 19,
        'minute': 30,
        'repeat': 'days',
        'weekdays': <int>[1, 3, 5],
        'date': null,
        'subjectId': subjectIds[1],
        'enabled': true,
      },
      <String, Object?>{
        'id': newRecordId(),
        'title': 'Submit the physics exercise',
        'hour': 21,
        'minute': 0,
        'repeat': 'once',
        'weekdays': <int>[],
        'date': anchor.add(const Duration(days: 2)).toIso8601String(),
        'subjectId': subjectIds[2],
        'enabled': true,
      },
    ];

    await _prefs.setString('subtasks_json', jsonEncode(subtasks));
    await _prefs.setString('subtask_log_json', jsonEncode(subtaskLogs));
    await _prefs.setString('study_goals_json', jsonEncode(goals));
    await _prefs.setString('reminders_json', jsonEncode(reminders));
    await _prefs.setString(
      'smart_reminder_json',
      jsonEncode(<String, Object?>{'enabled': true, 'hour': 21, 'minute': 0}),
    );
    await _prefs.setInt('reports.weeklyGoalMinutes', 10 * 60);
    await _prefs.setBool('reports.weeklyReportEnabled', true);
    await _prefs.setBool('extras_end_sound', true);
    await _prefs.setBool(_flagKey, true);
    return true;
  }
}
