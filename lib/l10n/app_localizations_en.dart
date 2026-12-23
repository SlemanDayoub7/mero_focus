// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Mero Focus';

  @override
  String get home => 'Home';

  @override
  String get review => 'Review';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get addEntry => 'Add Entry';

  @override
  String get settings => 'Settings';

  @override
  String get themeSection => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageSection => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get settingsLanguageHint => 'Choose the language of the app';

  @override
  String get settingsPreferencesSection => 'Preferences';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsAboutBody =>
      'A calm focus companion that works offline. Your sessions and notes stay on this device.';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsDeveloperLabel => 'Developer';

  @override
  String get settingsDeveloperName => 'Sleman Dayoub · سليمان ديوب';

  @override
  String get settingsAboutMore => 'More about Mero Focus';

  @override
  String get updateCheckTitle => 'Check for updates';

  @override
  String get updateCheckHint => 'See if a newer version is available';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateUpToDate => 'You\'re up to date';

  @override
  String updateAvailableHint(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Check your connection and try again.';

  @override
  String get updateTitle => 'Update available';

  @override
  String get updateTitleRequired => 'Update required';

  @override
  String updateDialogBody(String version) {
    return 'Version $version is available. Updating keeps all your tasks, sessions and settings on this device.';
  }

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';

  @override
  String get updateOpenFailed =>
      'Couldn\'t open the download. Check your connection and try again.';

  @override
  String get aboutTitle => 'About Mero Focus';

  @override
  String get aboutDeveloperBody =>
      'Builds mobile apps people genuinely enjoy using every day, from idea to release. Focuses on clear UX, fast performance, and practical details that make apps feel smooth, not tiring. Cares about reliable, offline-first products that keep user data on-device, and Mero Focus is one of his projects in that spirit.';

  @override
  String get aboutLoveTitle => 'Why I built Mero Focus';

  @override
  String get aboutLoveMessage =>
      'I built Mero Focus because I wanted a calm, simple focus tool without the clutter and noise. If it helps your day even a little, it has done its job. Thanks for giving it a try. 🤍';

  @override
  String get aboutContactTitle => 'Get in touch';

  @override
  String get aboutContactBody =>
      'Have a suggestion or noticed something in Mero Focus? I’d love to hear from you.';

  @override
  String get aboutReportIssueTitle => 'Send feedback';

  @override
  String get aboutReportIssueHint => 'On GitHub Issues';

  @override
  String get aboutLinkedInTitle => 'Connect on LinkedIn';

  @override
  String get aboutLinkOpenFailed =>
      'Couldn\'t open the link. Make sure a browser is available and try again.';

  @override
  String get pomodoroWork => 'Focus';

  @override
  String get pomodoroShortBreak => 'Short break';

  @override
  String get pomodoroLongBreak => 'Long break';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerReset => 'Reset';

  @override
  String get timerStop => 'End';

  @override
  String get timerStartBreak => 'Start break';

  @override
  String get timerSkipBreak => 'Skip break';

  @override
  String get timerSettings => 'Timer settings';

  @override
  String get timerLongBreakEvery => 'Long break after (rounds)';

  @override
  String timerRound(int round) {
    return 'Round $round';
  }

  @override
  String get backgroundNotificationTitle => 'Focus session running';

  @override
  String get backgroundNotificationText => 'Tap to return to Mero Focus';

  @override
  String get overlayTimeLabel => 'Time remaining';

  @override
  String get overlayCloseTooltip => 'Hide floating timer';

  @override
  String get overlayOpenLabel => 'Return to Mero Focus';

  @override
  String get backgroundPermissions => 'Background & overlay';

  @override
  String get backgroundPermissionsIntro =>
      'Two simple options keep your timer reliable after you leave the app.';

  @override
  String get overlayPermissionTitle => 'Floating timer';

  @override
  String get overlayPermissionBody =>
      'Shows a small timer over other apps during a session. Needs the \"draw over other apps\" permission.';

  @override
  String get overlayPermissionAction => 'Grant overlay permission';

  @override
  String get overlayPermissionPromptTitle => 'Enable floating timer?';

  @override
  String get overlayPermissionPromptBody =>
      'Show a small timer over other apps while you\'re away, so you can return with one tap. You can change this anytime in Settings.';

  @override
  String get overlayPermissionPromptOpenSettings => 'Open settings';

  @override
  String get overlayPermissionPromptLater => 'Not now';

  @override
  String get batteryExemptionTitle => 'Battery optimization';

  @override
  String get batteryExemptionBody =>
      'Some phones pause background timers to save power. Exempt Mero Focus so your session keeps running.';

  @override
  String get batteryExemptionAction => 'Exempt from optimization';

  @override
  String get statusEnabled => 'Enabled';

  @override
  String get statusDisabled => 'Not enabled';

  @override
  String get tasks => 'Tasks';

  @override
  String get tasksToday => 'Today';

  @override
  String get tasksTomorrow => 'Tomorrow';

  @override
  String get tasksWeek => 'This week';

  @override
  String get tasksDone => 'Completed';

  @override
  String get tasksCompletedCount => 'Completed tasks';

  @override
  String get tasksRemainingCount => 'Remaining tasks';

  @override
  String get tasksRemainingTime => 'Time remaining';

  @override
  String get tasksToDoCount => 'Tasks to do';

  @override
  String get tasksElapsedTime => 'Time spent';

  @override
  String get tasksEstimatedTime => 'Estimated time';

  @override
  String get tasksShowDone => 'Show completed';

  @override
  String get tasksHideDone => 'Hide completed';

  @override
  String get tasksAddHint => 'Add a task...';

  @override
  String get tasksSort => 'Sort tasks';

  @override
  String get tasksSortProject => 'By fixed task';

  @override
  String get tasksSortDueDate => 'By due date';

  @override
  String get tasksSortPriority => 'By priority';

  @override
  String get tasksSelected => 'Task selected for focus';

  @override
  String get tasksEmpty => 'No tasks in this range';

  @override
  String get tasksEmptyHint => 'Add your first task and start focusing.';

  @override
  String get tasksAddTitle => 'Add a task';

  @override
  String get tasksPlanTitleToday => 'Today\'s plan';

  @override
  String get tasksPlanTitleTomorrow => 'Tomorrow\'s plan';

  @override
  String get tasksPlanTitleWeek => 'This week\'s plan';

  @override
  String tasksDoneOfTotal(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get subjects => 'Fixed tasks';

  @override
  String get subjectsNew => 'New fixed task';

  @override
  String get subjectsEdit => 'Edit fixed task';

  @override
  String get subjectsNameHint => 'Fixed task name (e.g. Maintenance)';

  @override
  String get subjectsEmpty => 'Add the fixed tasks you work on all year';

  @override
  String get subjectsManage => 'Manage';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionReopen => 'Reopen';

  @override
  String get actionClear => 'Clear';

  @override
  String get taskTitleLabel => 'Task';

  @override
  String get taskEstimatedPomodoros => 'Estimated sessions (optional)';

  @override
  String taskPomodorosCount(int count) {
    return '$count pomodoros';
  }

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get taskNoDueDate => 'No due date';

  @override
  String get taskStartFocus => 'Start focus';

  @override
  String get taskPick => 'Select a task';

  @override
  String get taskChoose => 'Choose a task';

  @override
  String get taskChooseHint => 'Link this session to a task';

  @override
  String get taskRunningNow => 'Running now';

  @override
  String taskRunningSubtask(String name) {
    return 'Running: $name';
  }

  @override
  String get reports => 'Reports';

  @override
  String get reportsPomodoro => 'Pomodoro report';

  @override
  String get reportsTasks => 'Tasks report';

  @override
  String get rangeDay => 'Daily';

  @override
  String get rangeWeek => 'Weekly';

  @override
  String get rangeMonth => 'Monthly';

  @override
  String get rangeYear => 'Yearly';

  @override
  String get reportTotalFocus => 'Total focus time';

  @override
  String get reportThisWeek => 'This week';

  @override
  String get reportToday => 'Today';

  @override
  String get reportCompletedCount => 'Completed focus sessions';

  @override
  String get reportCompletedWeek => 'Completed this week';

  @override
  String get reportCompletedToday => 'Completed today';

  @override
  String reportDailyGoal(String current, String goal) {
    return 'Daily goal: $current of $goal';
  }

  @override
  String get reportRangeFocus => 'Focus time';

  @override
  String get reportFocusDays => 'Focus days';

  @override
  String get reportAveragePerDay => 'Average / day';

  @override
  String get reportGoalDays => 'Days meeting goal';

  @override
  String get reportCopySummary => 'Copy summary';

  @override
  String get reportCopied => 'Copied';

  @override
  String get reportRecords => 'Records';

  @override
  String get reportNoData => 'No data';

  @override
  String get reportUntitled => 'Untitled';

  @override
  String reportSummary(String total, String completed, String days) {
    return 'Total focus: $total\nCompleted sessions: $completed\nFocus days: $days';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get taskEstimateNotSet => 'Not set';

  @override
  String taskEstimatedSessions(int count) {
    return 'Estimated sessions: $count';
  }

  @override
  String taskSpentSummary(String time, int count) {
    return 'Time spent: $time • Sessions: $count';
  }

  @override
  String subjectSessionsDone(int count) {
    return '$count sessions done';
  }

  @override
  String get timerFullscreen => 'Full screen';

  @override
  String get timerExitFullscreen => 'Exit full screen';

  @override
  String get settingsSoundSection => 'Sound';

  @override
  String get soundNone => 'No sound';

  @override
  String get soundWhite => 'White noise';

  @override
  String get soundPink => 'Pink noise';

  @override
  String get soundBrown => 'Brown noise';

  @override
  String get soundRain => 'Rain';

  @override
  String get soundSea => 'Sea';

  @override
  String get soundForest => 'Forest';

  @override
  String get soundBirds => 'Birds';

  @override
  String get soundCafe => 'Cafe';

  @override
  String get soundEndTimer => 'Sound at the end of the timer';

  @override
  String get reportDailyGoalEdit => 'Daily goal';

  @override
  String get reportStreak => 'Day streak';

  @override
  String examDaysLeft(int count) {
    return '$count days left';
  }

  @override
  String get examToday => 'The exam is today';

  @override
  String get examPassed => 'The exam date has passed';

  @override
  String get examEdit => 'Edit exam goal';

  @override
  String get examRemove => 'Remove';

  @override
  String get examPlanTitle => 'Quick focus plan';

  @override
  String get examPlanIntro =>
      'If you focus this much every day until the exam:';

  @override
  String examPlanPerDay(int hours) {
    return '$hours hours a day';
  }

  @override
  String examPlanTotal(int total) {
    return 'You will have focused for $total hours by the exam';
  }

  @override
  String get examPlanNoDays => 'Pick a future exam date to see a plan.';

  @override
  String get examPlanMotivation =>
      'Focus and stay consistent — every session brings you closer to your goal.';

  @override
  String get goalsAdd => 'Add a goal';

  @override
  String get goalNameLabel => 'Goal name';

  @override
  String get goalNameHint => 'e.g. Physics exam, learn English';

  @override
  String get goalDateLabel => 'End date (optional)';

  @override
  String get goalNoDate => 'No end date';

  @override
  String reportPeak(String value) {
    return 'Peak: $value';
  }

  @override
  String get reportBySubject => 'Time by fixed task';

  @override
  String get confirmDeleteTitle => 'Delete?';

  @override
  String confirmDeleteBody(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionMarkDone => 'Mark as done';

  @override
  String get actionMore => 'More options';

  @override
  String get subtasksManage => 'Subtasks';

  @override
  String get subtasksAdd => 'Add subtasks';

  @override
  String subtasksProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get subtaskRename => 'Rename';

  @override
  String get subtaskNameHint => 'Subtask name';

  @override
  String get subtaskAddHint => 'Add a subtask (optional)...';

  @override
  String get subtaskGeneral => 'General (no subtask)';

  @override
  String get subtaskTotalAllTime => 'Total time, all time';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersEmpty =>
      'No reminders yet. Add one so you never skip a focus session.';

  @override
  String get reminderAdd => 'Add reminder';

  @override
  String get reminderEdit => 'Edit reminder';

  @override
  String get reminderTitleLabel => 'What do you need to do?';

  @override
  String get reminderTitleHint => 'e.g. Revise chapter 3';

  @override
  String get reminderDefaultTitle => 'Time to focus';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderRepeatDaily => 'Every day';

  @override
  String get reminderRepeatDays => 'Some days';

  @override
  String get reminderRepeatOnce => 'Once';

  @override
  String get reminderEveryDay => 'Every day';

  @override
  String reminderOnceOn(String date) {
    return 'Once on $date';
  }

  @override
  String get reminderDate => 'Date';

  @override
  String get reminderLinkedTask => 'Linked fixed task (optional)';

  @override
  String get reminderNoLink => 'None (start a general session)';

  @override
  String get reminderBody => 'Tap to start your Pomodoro';

  @override
  String get reminderSuggestedTitle => 'Suggestions';

  @override
  String get reminderSuggestMorning => 'Morning focus session';

  @override
  String get reminderSuggestEvening => 'Evening review';

  @override
  String get reminderSuggestPlan => 'Plan tomorrow\'s tasks';

  @override
  String get reminderSmartSection => 'Smart reminders';

  @override
  String get reminderSmartTitle => 'Keep your streak going';

  @override
  String get reminderSmartSubtitle => 'Only on days you haven\'t focused yet';

  @override
  String get reminderSmartBody =>
      'You haven\'t focused today — start a session now.';

  @override
  String get reminderSmartDailyGoalTitle => 'Finish today\'s goal';

  @override
  String get reminderSmartDailyGoalSubtitle =>
      'When today\'s focus goal is still open';

  @override
  String get reminderSmartDailyGoalBody =>
      'You haven\'t reached today\'s focus goal yet — keep going.';

  @override
  String get reminderSmartDueTasksTitle => 'Tasks due today';

  @override
  String get reminderSmartDueTasksSubtitle =>
      'Unfinished tasks due today or earlier';

  @override
  String get reminderSmartDueTasksBody =>
      'You still have tasks due today — start with one now.';

  @override
  String get reminderSmartGoalTitle => 'Goal deadline is close';

  @override
  String get reminderSmartGoalSubtitle =>
      'When a study goal is due within 3 days';

  @override
  String get reminderSmartGoalBody =>
      'A study goal deadline is coming up — focus on it today.';

  @override
  String get reminderNotificationsOff =>
      'Notifications are off, so reminders cannot reach you.';

  @override
  String get reminderAllow => 'Allow';

  @override
  String get reminderChannelName => 'Focus reminders';

  @override
  String get reminderChannelDescription => 'Reminders to start focusing';

  @override
  String get reminderActionSnooze => 'Remind me in 10 minutes';

  @override
  String get reminderActionStart => 'Start now';

  @override
  String get reminderExactAlarmsOff => 'Exact alarms are off';

  @override
  String get reminderExactAlarmsBody =>
      'Reminders can arrive late. Allow exact alarms so they fire on time.';

  @override
  String get weekday1 => 'Mon';

  @override
  String get weekday2 => 'Tue';

  @override
  String get weekday3 => 'Wed';

  @override
  String get weekday4 => 'Thu';

  @override
  String get weekday5 => 'Fri';

  @override
  String get weekday6 => 'Sat';

  @override
  String get weekday7 => 'Sun';

  @override
  String get actionRetry => 'Try again';

  @override
  String get statusLoading => 'Loading…';

  @override
  String get statusSaving => 'Saving…';

  @override
  String get statusOffline =>
      'No connection. Your work stays saved on this device.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorLoadFailed => 'We couldn\'t load this screen.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This section is still being built. Your timer and task data are ready to use now.';

  @override
  String get focusPrimaryHint =>
      'Start when you\'re ready. The timer keeps running in the background.';

  @override
  String get timerStyle => 'Timer style';

  @override
  String get timerStyleArc => 'Arc';

  @override
  String get timerStyleBar => 'Bar';

  @override
  String get characterPlayground => 'Character playground';

  @override
  String get characterMoodCalm => 'Calm';

  @override
  String get characterMoodAlert => 'Alert';

  @override
  String get characterMoodHappy => 'Happy';

  @override
  String get characterBlink => 'Blink';

  @override
  String get characterReact => 'React';

  @override
  String get reportsTabOverview => 'Overview';

  @override
  String get reportsTabActivity => 'Activity';

  @override
  String get reportsTabAnalysis => 'Analysis';

  @override
  String get reportsTabAchievements => 'Achievements';

  @override
  String get reportsShareTooltip => 'Share & export';

  @override
  String get reportsInfoTooltip => 'What does this mean?';

  @override
  String get reportsProFeature => 'Pro feature';

  @override
  String get reportsNoData => 'No data';

  @override
  String get reportsNotEnoughData => 'Not enough data yet';

  @override
  String get reportsAll => 'All';

  @override
  String get reportsLess => 'Less';

  @override
  String get reportsMore => 'More';

  @override
  String get reportsToday => 'Today';

  @override
  String get reportsLast30Days => 'Last 30 days';

  @override
  String get reportsPeriodDay => 'Daily';

  @override
  String get reportsPeriodWeek => 'Weekly';

  @override
  String get reportsPeriodMonth => 'Monthly';

  @override
  String get reportsPeriodAll => 'All time';

  @override
  String get reportsTrendNoData => 'Not enough data to show the trend';

  @override
  String get reportsDailyGoalLine => 'Daily goal line';

  @override
  String get reportsListSeparator => ', ';

  @override
  String reportsTimeAm(String time) {
    return '$time AM';
  }

  @override
  String reportsTimePm(String time) {
    return '$time PM';
  }

  @override
  String reportsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String reportsHoursCount(String hours) {
    return '$hours hours';
  }

  @override
  String get reportsTotalFocusHours => 'Total focus time (h)';

  @override
  String get reportsWeekFocusHours => 'Focus time this week (h)';

  @override
  String get reportsTodayFocusHours => 'Focus time today (h)';

  @override
  String get reportsTotalCompleted => 'Total completed focus sessions';

  @override
  String get reportsWeekCompleted => 'Completed focus sessions this week';

  @override
  String get reportsTodayCompleted => 'Completed focus sessions today';

  @override
  String get reportsFocusTime => 'Focus time';

  @override
  String get reportsVsPrevious => 'vs previous period';

  @override
  String get reportsGoalAchievement => 'Goal achievement';

  @override
  String reportsGoalPerDay(String goal) {
    return 'Goal $goal/day';
  }

  @override
  String reportsDaysAndGoal(String days, String goal) {
    return '$days • goal $goal/day';
  }

  @override
  String get reportsTodayGoalTitle => 'Today’s goal';

  @override
  String reportsGoalProgress(String current, String goal) {
    return '$current of $goal';
  }

  @override
  String get reportsGoalReached => 'Well done, you hit today’s goal';

  @override
  String reportsGoalRemaining(String duration) {
    return '$duration to go';
  }

  @override
  String get reportsEditGoal => 'Edit goal';

  @override
  String get reportsFocusScore => 'Focus score';

  @override
  String get reportsScoreInfoTitle => 'How is the focus score calculated?';

  @override
  String get reportsScoreIntro =>
      'The score is out of 100 and is made of four parts with different weights. Here they are, with your own numbers:';

  @override
  String get reportsScoreConsistency => 'Consistency';

  @override
  String get reportsScoreCompletion => 'Session completion';

  @override
  String get reportsScoreDepth => 'Session depth';

  @override
  String reportsScoreGoalExplain(int percent) {
    return 'We compare your focus time each day with your daily goal and take the average. You reached $percent% of your goal in this period.';
  }

  @override
  String reportsScoreConsistencyExplain(int focus, String total) {
    return 'How many days you focused, even a little. You focused on $focus out of $total.';
  }

  @override
  String reportsScoreCompletionExplain(int done, int total) {
    return 'The share of sessions you finished instead of stopping halfway. You finished $done of $total sessions.';
  }

  @override
  String reportsScoreDepthExplain(int target, int avg) {
    return 'Your average session length compared with $target minutes. Your average is $avg minutes.';
  }

  @override
  String get reportsTipGoal =>
      'Fastest way to raise your score: get your daily time closer to your goal, or adjust the goal to fit your day.';

  @override
  String get reportsTipConsistency =>
      'Fastest way to raise your score: focus for at least one short session every day, even on busy days.';

  @override
  String get reportsTipCompletion =>
      'Fastest way to raise your score: pick a shorter session length so you finish it.';

  @override
  String reportsTipDepth(int target) {
    return 'Fastest way to raise your score: try sessions of $target minutes or more.';
  }

  @override
  String get reportsGradeExceptional => 'Exceptional';

  @override
  String get reportsGradeExcellent => 'Excellent';

  @override
  String get reportsGradeGood => 'Good';

  @override
  String get reportsGradeOnTrack => 'On track';

  @override
  String get reportsGradeStart => 'Start with one small step';

  @override
  String get reportsStreak => 'Streak';

  @override
  String get reportsStreakInfoTitle => 'What is a streak?';

  @override
  String get reportsStreakInfoBody =>
      'A streak is the number of consecutive days you focused, even for a single session. Today doesn’t break your streak until it ends. “Goal streak” counts consecutive days you reached your daily goal.';

  @override
  String get reportsCurrentStreak => 'Current streak';

  @override
  String get reportsLongestStreak => 'Longest streak';

  @override
  String get reportsGoalStreak => 'Goal streak';

  @override
  String get reportsLongestStreakDays => 'Longest streak (days)';

  @override
  String get widgetStreakCurrentLabel => 'Current';

  @override
  String get widgetStreakLongestLabel => 'Longest';

  @override
  String get widgetStreakGoalLabel => 'Goal';

  @override
  String get widgetStartFocus => 'Start focus';

  @override
  String get widgetTodayLabel => 'Today\'s focus';

  @override
  String widgetTodayGoalOf(int minutes) {
    return 'of $minutes min';
  }

  @override
  String widgetTodayPercent(int percent) {
    return '$percent%';
  }

  @override
  String widgetTodayRemaining(int minutes) {
    return '$minutes min to go';
  }

  @override
  String get widgetTodayGoalReached => 'Daily goal reached';

  @override
  String get widgetNextReminderLabel => 'Next reminder';

  @override
  String get widgetNextReminderEmpty => 'No upcoming reminders';

  @override
  String get widgetNextReminderEmptyHint => 'Tap to add a reminder';

  @override
  String get widgetTasksLabel => 'Today\'s tasks';

  @override
  String widgetTasksRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks left',
      one: '1 task left',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String get widgetTasksEmpty => 'No tasks for today';

  @override
  String get widgetTasksEmptyHint => 'Add your first task with +';

  @override
  String get widgetAddTaskHint => 'Add a new task…';

  @override
  String get widgetTimerPlay => 'Play';

  @override
  String get widgetTimerPause => 'Pause';

  @override
  String get widgetTimerStop => 'Stop';

  @override
  String get widgetTimerSkip => 'Skip';

  @override
  String get widgetTimerIdle => 'Start a session';

  @override
  String get widgetTimerContinue => 'Continue';

  @override
  String get widgetTimerStartBreak => 'Start break';

  @override
  String get widgetTimerFinishBreak => 'Finish break';

  @override
  String get widgetListSelectorTitle => 'Choose list';

  @override
  String get widgetCancel => 'Cancel';

  @override
  String get widgetListToday => 'Today';

  @override
  String get widgetListTomorrow => 'Tomorrow';

  @override
  String get widgetListUpcoming => 'Upcoming';

  @override
  String get widgetListSomeday => 'Someday';

  @override
  String get widgetListOverdue => 'Overdue';

  @override
  String get widgetListThisWeek => 'This week';

  @override
  String get widgetListLast7Days => 'Last 7 days';

  @override
  String get widgetListAll => 'All tasks';

  @override
  String get widgetListHigh => 'High priority';

  @override
  String get widgetListMedium => 'Medium priority';

  @override
  String get widgetListLow => 'Low priority';

  @override
  String get widgetFocusTodayLabel => 'Focus time today';

  @override
  String get widgetStreakLabel => 'Streak';

  @override
  String get widgetGoalLabel => 'Goal days';

  @override
  String get widgetTodayDetailLabel => 'Today';

  @override
  String get widgetWeekLabel => 'This week';

  @override
  String get widgetMonthLabel => 'This month';

  @override
  String get widgetNoData => 'No data available';

  @override
  String get widgetNoTaskSpecified => 'No task specified';

  @override
  String get widgetHourUnit => 'h';

  @override
  String get widgetMinuteUnit => 'm';

  @override
  String get reportsCalendar => 'Calendar';

  @override
  String get reportsMonth => 'Month';

  @override
  String get reportsYear => 'Year';

  @override
  String get reportsFocusDays => 'Focus days';

  @override
  String get reportsGoalDays => 'Goal days';

  @override
  String get reportsAchievementRate => 'Success rate';

  @override
  String reportsYearFocusDays(int count, int year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You focused on $count days in $year',
      one: 'You focused on 1 day in $year',
      zero: 'You didn’t focus on any day in $year',
    );
    return '$_temp0';
  }

  @override
  String reportsYearGoalDays(int count, int year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You hit your goal on $count days in $year',
      one: 'You hit your goal on 1 day in $year',
      zero: 'You didn’t hit your goal on any day in $year',
    );
    return '$_temp0';
  }

  @override
  String get reportsPeakHours => 'Peak hours';

  @override
  String get reportsPeakInfo =>
      'We add up all your focus time and spread it across the hours of the day and the days of the week, so you can see when you are most productive. The darker the color, the more you focused at that time.';

  @override
  String get reportsChip30Days => '30 days';

  @override
  String get reportsChip90Days => '90 days';

  @override
  String get reportsAllTasks => 'All tasks';

  @override
  String get reportsModeHours => 'Hours';

  @override
  String get reportsModeDays => 'Days';

  @override
  String get reportsModeGrid => 'Grid';

  @override
  String reportsPeakSummary(String day, String from, String to) {
    return 'Your peak: $day • $from – $to';
  }

  @override
  String get reportsTimeDistribution => 'Time distribution';

  @override
  String reportsTotalOf(String duration) {
    return 'Total $duration';
  }

  @override
  String get reportsCompletedSessions => 'Completed sessions';

  @override
  String get reportsNoDataThisDay => 'No data for this day';

  @override
  String get reportsInsightsTitle => 'Insights for you';

  @override
  String get reportsInsightsEmpty =>
      'Focus for a few days to see personalised insights';

  @override
  String reportsInsightBestHours(String from, String to) {
    return 'You focus best between $from and $to';
  }

  @override
  String reportsInsightBestWeekday(String day, String duration) {
    return 'Your most productive day is $day, averaging $duration';
  }

  @override
  String reportsInsightWeekUp(int percent) {
    return 'Your focus this week is $percent% higher than the same stretch last week';
  }

  @override
  String reportsInsightWeekDown(int percent) {
    return 'Your focus this week is $percent% lower than the same stretch last week';
  }

  @override
  String reportsInsightLonger(String current, String previous) {
    return 'Your sessions got longer: now averaging $current, up from $previous';
  }

  @override
  String reportsInsightShorter(String current, String previous) {
    return 'Your sessions got shorter: now averaging $current, down from $previous';
  }

  @override
  String reportsInsightStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You’re on a $count-day streak, keep it going',
      one: 'You’re on a 1-day streak, keep it going',
    );
    return '$_temp0';
  }

  @override
  String reportsInsightStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You haven’t focused today. Start a session to keep your $count-day streak',
      one:
          'You haven’t focused today. Start a session to keep your 1-day streak',
    );
    return '$_temp0';
  }

  @override
  String reportsInsightGoalRate(int percent) {
    return 'You hit your daily goal on $percent% of the last 30 days';
  }

  @override
  String reportsInsightLowCompletion(int percent) {
    return 'You finish only $percent% of your sessions, try slightly shorter ones';
  }

  @override
  String get reportsTrackHours => 'Focus hours';

  @override
  String get reportsTrackSessions => 'Completed sessions';

  @override
  String get reportsTrackGoalStreak => 'Goal streak';

  @override
  String get reportsTrackDeep => 'Longest session';

  @override
  String reportsValueHours(String value) {
    return '$value hours';
  }

  @override
  String reportsValueSessions(String value) {
    return '$value sessions';
  }

  @override
  String reportsValueDays(String value) {
    return '$value days';
  }

  @override
  String reportsValueMinutes(String value) {
    return '$value minutes';
  }

  @override
  String reportsNextTier(String value) {
    return 'Next: $value';
  }

  @override
  String get reportsCompleted => 'Completed';

  @override
  String get reportsMaxMedal => 'You’ve reached the top medal';

  @override
  String get reportsStartJourney => 'Start your journey';

  @override
  String reportsHoursFocusLabel(String hours) {
    return '$hours focus hours';
  }

  @override
  String reportsNextHoursRemaining(int next, String remaining) {
    return 'Next: $next h • $remaining h to go';
  }

  @override
  String reportsBadgeHours(int tier) {
    return '$tier h';
  }

  @override
  String get reportsTier1 => 'Beginner';

  @override
  String get reportsTier2 => 'Committed';

  @override
  String get reportsTier3 => 'Pro';

  @override
  String get reportsTier4 => 'Expert';

  @override
  String get reportsTier5 => 'Veteran';

  @override
  String get reportsTier6 => 'Legend';

  @override
  String get reportsTier7 => 'The Thousand';

  @override
  String get reportsSessionHistory => 'Session history';

  @override
  String get reportsSessionHistorySub =>
      'Search all your sessions and filter by label and type';

  @override
  String get reportsYearReview => 'Year in review';

  @override
  String get reportsYearReviewSub =>
      'Your key numbers and best days of the year';

  @override
  String get reportsSearchHint => 'Search by task name or label';

  @override
  String get reportsFilterFocus => 'Focus';

  @override
  String get reportsFilterBreak => 'Break';

  @override
  String get reportsFilterUnfinished => 'Unfinished';

  @override
  String reportsSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoMatchingSessions => 'No matching sessions';

  @override
  String reportsSessionUnfinished(String time, int percent) {
    return '$time • unfinished ($percent%)';
  }

  @override
  String reportsYearReviewNoSessions(int year) {
    return 'No sessions in $year';
  }

  @override
  String reportsYouFocusedDuring(int year) {
    return 'You focused during $year';
  }

  @override
  String get reportsBestDay => 'Best day';

  @override
  String get reportsBusiestMonth => 'Busiest month';

  @override
  String get reportsFavoriteHour => 'Favorite hour';

  @override
  String get reportsTopTask => 'Most focused task';

  @override
  String get reportsShareTitle => 'My focus summary';

  @override
  String get reportsChooseFormat => 'Choose a format';

  @override
  String get reportsFormatText => 'Text';

  @override
  String get reportsFormatCsv => 'CSV table';

  @override
  String get reportsFormatImage => 'Story image';

  @override
  String get reportsWhatToInclude => 'What would you like to include?';

  @override
  String get reportsItemSummary => 'Overall summary';

  @override
  String get reportsItemTopTasks => 'Top tasks';

  @override
  String get reportsCsvHint =>
      'One row per day: date, focus minutes, sessions and how many were completed.';

  @override
  String get reportsStoryHint => 'A story-sized (9:16) card, ready to share.';

  @override
  String get reportsHideNames => 'Hide task names';

  @override
  String get reportsHideNamesHint => 'Task names can be personal';

  @override
  String get reportsShareTextButton => 'Share text';

  @override
  String get reportsShareCsvButton => 'Share table';

  @override
  String get reportsPreviewStory => 'Preview story';

  @override
  String get reportsShareImage => 'Share image';

  @override
  String get reportsImageFailed => 'Couldn’t create the image';

  @override
  String reportsShareTotalFocus(String duration) {
    return 'Total focus time: $duration';
  }

  @override
  String reportsShareCompleted(int count) {
    return 'Completed sessions: $count';
  }

  @override
  String reportsShareFocusDays(int count) {
    return 'Focus days: $count';
  }

  @override
  String reportsShareScore(int score) {
    return 'Focus score (last 30 days): $score/100';
  }

  @override
  String reportsShareCurrentStreak(String days) {
    return 'Current streak: $days';
  }

  @override
  String reportsShareLongestStreak(String days) {
    return 'Longest streak: $days';
  }

  @override
  String reportsShareHours(String hours) {
    return 'Focus hours: $hours';
  }

  @override
  String reportsShareTopTasks(String tasks) {
    return 'Most focused tasks: $tasks';
  }

  @override
  String get reportsStoryHoursLabel => 'focus hours';

  @override
  String get reportsStoryTopTask => 'What you focused on most';

  @override
  String get reportsStorySessions => 'sessions';

  @override
  String get reportsTotalLabel => 'Total';

  @override
  String get reportsHourOfDay => 'Hour of the day';

  @override
  String get reportsTrendByHour => 'Focus time by hour of the day';

  @override
  String get reportsTrendByWeekday => 'Focus time by day of the week';

  @override
  String get reportsTrendByDate => 'Focus time by day of the month';

  @override
  String get reportsTapForDetails => 'Tap a bar for details';

  @override
  String get reportsRangeWeek => 'Last 7 days';

  @override
  String get reportsRangeYear => 'Last year';

  @override
  String get reportsRangeAll => 'All time';

  @override
  String get reportsTaskFilter => 'Task';

  @override
  String get reportsPeriodFilter => 'Period';

  @override
  String get reportsAnalysisHighlights => 'Key numbers';

  @override
  String get reportsHlSessions => 'Sessions';

  @override
  String get reportsHlAvgSession => 'Average session';

  @override
  String get reportsHlAvgActiveDay => 'Average active day';

  @override
  String get reportsHlCompletion => 'Completion rate';

  @override
  String get reportsDayParts => 'Your day, part by part';

  @override
  String get reportsPartNight => 'Night (12 AM – 6 AM)';

  @override
  String get reportsPartMorning => 'Morning (6 AM – 12 PM)';

  @override
  String get reportsPartAfternoon => 'Afternoon (12 PM – 6 PM)';

  @override
  String get reportsPartEvening => 'Evening (6 PM – 12 AM)';

  @override
  String get reportsModeHoursHint =>
      'Each bar is one hour of the day and shows your total focus in that hour.';

  @override
  String get reportsModeDaysHint =>
      'Each bar is a day of the week and shows your total focus on that day.';

  @override
  String get reportsModeGridHint =>
      'Rows are days of the week and columns are hours of the day. The darker, the more you focused.';

  @override
  String get reportsTapCellHint => 'Tap a cell for details';

  @override
  String reportsReadoutHour(String from, String to, String duration) {
    return '$from – $to: $duration';
  }

  @override
  String reportsReadoutCell(
    String day,
    String from,
    String to,
    String duration,
  ) {
    return '$day • $from – $to: $duration';
  }

  @override
  String reportsReadoutDay(String day, String duration) {
    return '$day: $duration';
  }

  @override
  String get reportsPeakBadge => 'Peak';

  @override
  String reportsShareOfFocus(int percent) {
    return '$percent% of your focus';
  }

  @override
  String get reportsFormatFile => 'File';

  @override
  String get reportsImageSize => 'Image size';

  @override
  String get reportsSizeStory => 'Story 9:16';

  @override
  String get reportsSizePost => 'Post 4:5';

  @override
  String get reportsFileHint =>
      'A CSV file with one row per day: the date, then columns for what you select.';

  @override
  String get reportsImageHint =>
      'A ready-to-share image built from your selection.';

  @override
  String get reportsShareFileButton => 'Share file';

  @override
  String get reportsPreviewImage => 'Preview image';

  @override
  String get reportsImageTopTasks => 'Most focused tasks';

  @override
  String get reportsAchievementsInfoTitle => 'How do achievements work?';

  @override
  String reportsAchievementsInfoBody(
    int hours,
    int sessions,
    int streak,
    int goalStreak,
    int minutes,
  ) {
    return 'Every achievement has several levels that unlock as your all-time activity grows, not just for one period. Progress is tracked automatically and each new level unlocks the next. The highest levels you can reach: $hours focus hours, $sessions completed sessions, a $streak-day streak, a $goalStreak-day goal streak, and one $minutes-minute session.';
  }

  @override
  String reportsTopLevel(String value) {
    return 'Top level: $value';
  }

  @override
  String get reportsMedals => 'Medals';

  @override
  String reportsShareGoalDays(int days, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You hit your daily goal on $days days ($percent%)',
      one: 'You hit your daily goal on 1 day ($percent%)',
      zero: 'You didn’t hit your daily goal on any day ($percent%)',
    );
    return '$_temp0';
  }

  @override
  String reportsGoalDaysRatio(int days, int total) {
    return '$days of $total';
  }

  @override
  String get reportsWeeklyGoalTitle => 'Weekly goal';

  @override
  String get reportsSetWeeklyGoalCta =>
      'Set a weekly goal to track your progress';

  @override
  String get reportsSetGoalButton => 'Set goal';

  @override
  String reportsWeeklyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day of the week',
    );
    return '$_temp0';
  }

  @override
  String get reportsWeeklyOnTrack => 'You’re on track';

  @override
  String get reportsWeeklyBehind =>
      'A little behind pace, but you can still catch up';

  @override
  String get reportsWeeklyDone => 'You hit this week’s goal';

  @override
  String get reportsWeeklyGoalDialogTitle => 'Weekly goal';

  @override
  String reportsHoursPerWeek(int hours) {
    return '$hours hours per week';
  }

  @override
  String get reportsSave => 'Save';

  @override
  String get reportsCancel => 'Cancel';

  @override
  String get reportsWeeklyReminderToggle => 'Weekly report reminder';

  @override
  String get reportsWeeklyReminderHint =>
      'A notification each week to review your report';

  @override
  String get reportsWeeklyNotifTitle => 'Your weekly report is ready';

  @override
  String get reportsWeeklyNotifBody => 'See how your week went';

  @override
  String get reportsLastWeek => 'Last week';

  @override
  String get reportsVsWeekBefore => 'vs the week before';

  @override
  String reportsReviewBestDay(String day, String duration) {
    return 'Best day: $day ($duration)';
  }

  @override
  String get reportsReviewNoActivity => 'No activity last week';

  @override
  String get reportsShareWeek => 'Share the week’s summary';

  @override
  String get exitConfirmTitle => 'Leave Mero Focus?';

  @override
  String get exitConfirmBodyRunning =>
      'Your focus session is still running. When you leave, the timer keeps counting and the floating timer stays on your screen.';

  @override
  String get exitConfirmBodyIdle => 'Do you want to close the app?';

  @override
  String get exitConfirmKeepRunning => 'Keep running';

  @override
  String get exitConfirmExit => 'Exit';

  @override
  String get exitConfirmStay => 'Stay';

  @override
  String get timerNotificationPaused => 'Paused';

  @override
  String get timerChannelName => 'Focus timer';

  @override
  String get timerChannelDescription =>
      'Keeps the focus timer running in the background.';

  @override
  String timerNotificationEndsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get aboutDeveloperRole =>
      'Software Engineer & Mobile App Developer (Android & Flutter)';

  @override
  String get aboutLegalTitle => 'Privacy & terms';

  @override
  String get aboutPrivacyTitle => 'Privacy policy';

  @override
  String get aboutPrivacyHint => 'How your data stays on your device';

  @override
  String get aboutTermsTitle => 'Terms of use';

  @override
  String get aboutTermsHint => 'The rules for using Mero Focus';

  @override
  String get languageArabicNative => 'العربية';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get settingsBackupSection => 'Backup & restore';

  @override
  String get settingsBackupIntro =>
      'Keep a copy of your data in a folder you choose. The app saves automatic backups after changes and keeps the latest 3.';

  @override
  String get backupFolderNone => 'No folder selected';

  @override
  String get backupFolderNeedsAccess =>
      'Access to the folder was lost. Choose it again.';

  @override
  String get backupFolderTapHint => 'Tap to choose a folder';

  @override
  String get backupFolderChangeHint => 'Tap to change the folder';

  @override
  String backupLastBackupAt(String time) {
    return 'Last backup: $time';
  }

  @override
  String get backupNeverBackedUp => 'No backup saved yet';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupNowInProgress => 'Saving backup…';

  @override
  String get backupRestore => 'Restore backup';

  @override
  String get backupRestoreInProgress => 'Restoring…';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupRestoreSuccess => 'Backup restored';

  @override
  String get backupRestoreTitle => 'Restore this backup?';

  @override
  String get backupRestoreBody =>
      'This replaces your current data with the contents of this backup.';

  @override
  String backupPreviewCreated(String time) {
    return 'Created: $time';
  }

  @override
  String backupPreviewKind(String kind) {
    return 'Type: $kind';
  }

  @override
  String backupPreviewAppVersion(String version) {
    return 'App version: $version';
  }

  @override
  String get backupKindManual => 'Manual';

  @override
  String get backupKindAutomatic => 'Automatic';

  @override
  String get backupKindSafety => 'Safety';

  @override
  String backupPreviewSessions(int count) {
    return 'Focus sessions: $count';
  }

  @override
  String backupPreviewTasks(int count) {
    return 'Tasks: $count';
  }

  @override
  String backupPreviewSubjects(int count) {
    return 'Fixed tasks: $count';
  }

  @override
  String backupPreviewHabits(int count) {
    return 'Habits: $count';
  }

  @override
  String backupPreviewReminders(int count) {
    return 'Reminders: $count';
  }

  @override
  String backupPreviewGoals(int count) {
    return 'Goals: $count';
  }

  @override
  String get backupRestoreSafetyNote =>
      'A safety copy of your current data will be saved in your backup folder first.';

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupErrorFolderNotSelected => 'Choose a backup folder first.';

  @override
  String get backupErrorFolderAccessLost =>
      'The app can no longer access the backup folder. Choose it again.';

  @override
  String get backupErrorStorage =>
      'Couldn\'t access storage. Please try again.';

  @override
  String get backupErrorInvalidFile =>
      'This file is not a valid Mero Focus backup.';

  @override
  String get backupErrorNewerVersion =>
      'This backup was made by a newer app version. Update the app, then try again.';

  @override
  String get backupErrorDamaged => 'The backup file is damaged or incomplete.';

  @override
  String get backupErrorRestoreFailed =>
      'Couldn\'t restore this backup. Please try again.';

  @override
  String get backupErrorBackupFailed =>
      'Couldn\'t save the backup. Check that the folder is available and has free space.';

  @override
  String get taskMakeFixed => 'Make fixed';

  @override
  String get taskRemoveFixed => 'Remove from fixed';
}
