import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Top-level tabs of the home shell, in the order of the bottom bar.
enum HomeTab { timer, tasks, reminders, reports, settings }

/// Which tab the shell shows.
///
/// Kept outside the shell widget so flows such as "start focus from a task"
/// can switch to the timer instead of pushing a second copy of the timer on
/// top of the app.
class HomeTabController extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.timer;

  void select(HomeTab tab) => state = tab;
}

final homeTabProvider = NotifierProvider<HomeTabController, HomeTab>(
  HomeTabController.new,
);
