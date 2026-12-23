import 'package:flutter/material.dart';

import '../../features/background_overlay/presentation/pages/background_permissions_page.dart';
import '../../features/capture/presentation/pages/placeholder_capture_page.dart';
import '../../features/focus/domain/entities/task.dart';
import '../../features/planner/presentation/pages/done_tasks_page.dart';
import '../../features/planner/presentation/pages/fixed_tasks_page.dart';
import '../../features/planner/presentation/pages/task_edit_page.dart';
import '../../features/planner/presentation/pages/tasks_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/review/presentation/pages/placeholder_review_page.dart';
import '../../features/settings/presentation/pages/about_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/timer/presentation/pages/pomodoro_timer_page.dart';

/// Lightweight manual router on top of Navigator 1.0 (ADR-0007).
///
/// Every navigation goes through a named `toXxx` method — no free-text route
/// names or `Navigator.push` calls scattered across widgets.
abstract final class AppRouter {
  static const String home = '/';
  static const String backgroundPermissions = '/background-permissions';
  static const String pomodoro = '/pomodoro';
  static const String tasks = '/tasks';
  static const String taskEdit = '/tasks/edit';
  static const String doneTasks = '/tasks/done';
  static const String fixedTasks = '/fixed-tasks';
  static const String reports = '/reports';
  static const String review = '/review';
  static const String capture = '/capture';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String characterPlayground = '/character-playground';

  /// Routes below the root; `/` is owned by `MaterialApp.home`.
  static Map<String, WidgetBuilder> get routes => <String, WidgetBuilder>{
    backgroundPermissions: (_) => const BackgroundPermissionsPage(),
    pomodoro: (_) => const PomodoroTimerPage(),
    tasks: (_) => const TasksPage(),
    taskEdit: (context) =>
        TaskEditPage(task: ModalRoute.of(context)!.settings.arguments! as Task),
    doneTasks: (_) => const DoneTasksPage(),
    fixedTasks: (_) => const FixedTasksPage(),
    reports: (_) => const ReportsPage(),
    review: (_) => const PlaceholderReviewPage(),
    capture: (_) => const PlaceholderCapturePage(),
    settings: (_) => const SettingsPage(),
    about: (_) => const AboutPage(),
  };

  static Future<T?> toBackgroundPermissions<T extends Object?>(
    BuildContext context,
  ) => Navigator.of(context).pushNamed<T>(backgroundPermissions);

  static Future<T?> toPomodoro<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(pomodoro);

  static Future<T?> toTasks<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(tasks);

  static Future<T?> toTaskEdit<T extends Object?>(
    BuildContext context,
    Task task,
  ) => Navigator.of(context).pushNamed<T>(taskEdit, arguments: task);

  static Future<T?> toDoneTasks<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(doneTasks);

  static Future<T?> toFixedTasks<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(fixedTasks);

  static Future<T?> toReports<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(reports);

  static Future<T?> toReview<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(review);

  static Future<T?> toCapture<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(capture);

  static Future<T?> toSettings<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(settings);

  static Future<T?> toAbout<T extends Object?>(BuildContext context) =>
      Navigator.of(context).pushNamed<T>(about);
}
