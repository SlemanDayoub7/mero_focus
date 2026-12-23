import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Mero Focus'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get addEntry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @themeSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeSection;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the language of the app'**
  String get settingsLanguageHint;

  /// No description provided for @settingsPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsAboutBody.
  ///
  /// In en, this message translates to:
  /// **'A calm focus companion that works offline. Your sessions and notes stay on this device.'**
  String get settingsAboutBody;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsDeveloperLabel.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsDeveloperLabel;

  /// No description provided for @settingsDeveloperName.
  ///
  /// In en, this message translates to:
  /// **'Sleman Dayoub · سليمان ديوب'**
  String get settingsDeveloperName;

  /// No description provided for @settingsAboutMore.
  ///
  /// In en, this message translates to:
  /// **'More about Mero Focus'**
  String get settingsAboutMore;

  /// No description provided for @updateCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheckTitle;

  /// No description provided for @updateCheckHint.
  ///
  /// In en, this message translates to:
  /// **'See if a newer version is available'**
  String get updateCheckHint;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get updateChecking;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date'**
  String get updateUpToDate;

  /// No description provided for @updateAvailableHint.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailableHint(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates. Check your connection and try again.'**
  String get updateCheckFailed;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateTitle;

  /// No description provided for @updateTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateTitleRequired;

  /// No description provided for @updateDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available. Updating keeps all your tasks, sessions and settings on this device.'**
  String updateDialogBody(String version);

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the download. Check your connection and try again.'**
  String get updateOpenFailed;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Mero Focus'**
  String get aboutTitle;

  /// No description provided for @aboutDeveloperBody.
  ///
  /// In en, this message translates to:
  /// **'Builds mobile apps people genuinely enjoy using every day, from idea to release. Focuses on clear UX, fast performance, and practical details that make apps feel smooth, not tiring. Cares about reliable, offline-first products that keep user data on-device, and Mero Focus is one of his projects in that spirit.'**
  String get aboutDeveloperBody;

  /// No description provided for @aboutLoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Why I built Mero Focus'**
  String get aboutLoveTitle;

  /// No description provided for @aboutLoveMessage.
  ///
  /// In en, this message translates to:
  /// **'I built Mero Focus because I wanted a calm, simple focus tool without the clutter and noise. If it helps your day even a little, it has done its job. Thanks for giving it a try. 🤍'**
  String get aboutLoveMessage;

  /// No description provided for @aboutContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get aboutContactTitle;

  /// No description provided for @aboutContactBody.
  ///
  /// In en, this message translates to:
  /// **'Have a suggestion or noticed something in Mero Focus? I’d love to hear from you.'**
  String get aboutContactBody;

  /// No description provided for @aboutReportIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get aboutReportIssueTitle;

  /// No description provided for @aboutReportIssueHint.
  ///
  /// In en, this message translates to:
  /// **'On GitHub Issues'**
  String get aboutReportIssueHint;

  /// No description provided for @aboutLinkedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect on LinkedIn'**
  String get aboutLinkedInTitle;

  /// No description provided for @aboutLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link. Make sure a browser is available and try again.'**
  String get aboutLinkOpenFailed;

  /// No description provided for @pomodoroWork.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get pomodoroWork;

  /// No description provided for @pomodoroShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get pomodoroShortBreak;

  /// No description provided for @pomodoroLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get pomodoroLongBreak;

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get timerStart;

  /// No description provided for @timerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get timerReset;

  /// No description provided for @timerStop.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get timerStop;

  /// No description provided for @timerStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get timerStartBreak;

  /// No description provided for @timerSkipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get timerSkipBreak;

  /// No description provided for @timerSettings.
  ///
  /// In en, this message translates to:
  /// **'Timer settings'**
  String get timerSettings;

  /// No description provided for @timerLongBreakEvery.
  ///
  /// In en, this message translates to:
  /// **'Long break after (rounds)'**
  String get timerLongBreakEvery;

  /// No description provided for @timerRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String timerRound(int round);

  /// No description provided for @backgroundNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session running'**
  String get backgroundNotificationTitle;

  /// No description provided for @backgroundNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Tap to return to Mero Focus'**
  String get backgroundNotificationText;

  /// No description provided for @overlayTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get overlayTimeLabel;

  /// No description provided for @overlayCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide floating timer'**
  String get overlayCloseTooltip;

  /// No description provided for @overlayOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Return to Mero Focus'**
  String get overlayOpenLabel;

  /// No description provided for @backgroundPermissions.
  ///
  /// In en, this message translates to:
  /// **'Background & overlay'**
  String get backgroundPermissions;

  /// No description provided for @backgroundPermissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Two simple options keep your timer reliable after you leave the app.'**
  String get backgroundPermissionsIntro;

  /// No description provided for @overlayPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Floating timer'**
  String get overlayPermissionTitle;

  /// No description provided for @overlayPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Shows a small timer over other apps during a session. Needs the \"draw over other apps\" permission.'**
  String get overlayPermissionBody;

  /// No description provided for @overlayPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'Grant overlay permission'**
  String get overlayPermissionAction;

  /// No description provided for @overlayPermissionPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable floating timer?'**
  String get overlayPermissionPromptTitle;

  /// No description provided for @overlayPermissionPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Show a small timer over other apps while you\'re away, so you can return with one tap. You can change this anytime in Settings.'**
  String get overlayPermissionPromptBody;

  /// No description provided for @overlayPermissionPromptOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get overlayPermissionPromptOpenSettings;

  /// No description provided for @overlayPermissionPromptLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get overlayPermissionPromptLater;

  /// No description provided for @batteryExemptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization'**
  String get batteryExemptionTitle;

  /// No description provided for @batteryExemptionBody.
  ///
  /// In en, this message translates to:
  /// **'Some phones pause background timers to save power. Exempt Mero Focus so your session keeps running.'**
  String get batteryExemptionBody;

  /// No description provided for @batteryExemptionAction.
  ///
  /// In en, this message translates to:
  /// **'Exempt from optimization'**
  String get batteryExemptionAction;

  /// No description provided for @statusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get statusEnabled;

  /// No description provided for @statusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Not enabled'**
  String get statusDisabled;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @tasksToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tasksToday;

  /// No description provided for @tasksTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tasksTomorrow;

  /// No description provided for @tasksWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get tasksWeek;

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tasksDone;

  /// No description provided for @tasksCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks'**
  String get tasksCompletedCount;

  /// No description provided for @tasksRemainingCount.
  ///
  /// In en, this message translates to:
  /// **'Remaining tasks'**
  String get tasksRemainingCount;

  /// No description provided for @tasksRemainingTime.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get tasksRemainingTime;

  /// No description provided for @tasksToDoCount.
  ///
  /// In en, this message translates to:
  /// **'Tasks to do'**
  String get tasksToDoCount;

  /// No description provided for @tasksElapsedTime.
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get tasksElapsedTime;

  /// No description provided for @tasksEstimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get tasksEstimatedTime;

  /// No description provided for @tasksShowDone.
  ///
  /// In en, this message translates to:
  /// **'Show completed'**
  String get tasksShowDone;

  /// No description provided for @tasksHideDone.
  ///
  /// In en, this message translates to:
  /// **'Hide completed'**
  String get tasksHideDone;

  /// No description provided for @tasksAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a task...'**
  String get tasksAddHint;

  /// No description provided for @tasksSort.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks'**
  String get tasksSort;

  /// No description provided for @tasksSortProject.
  ///
  /// In en, this message translates to:
  /// **'By fixed task'**
  String get tasksSortProject;

  /// No description provided for @tasksSortDueDate.
  ///
  /// In en, this message translates to:
  /// **'By due date'**
  String get tasksSortDueDate;

  /// No description provided for @tasksSortPriority.
  ///
  /// In en, this message translates to:
  /// **'By priority'**
  String get tasksSortPriority;

  /// No description provided for @tasksSelected.
  ///
  /// In en, this message translates to:
  /// **'Task selected for focus'**
  String get tasksSelected;

  /// No description provided for @tasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this range'**
  String get tasksEmpty;

  /// No description provided for @tasksEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first task and start focusing.'**
  String get tasksEmptyHint;

  /// No description provided for @tasksAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get tasksAddTitle;

  /// No description provided for @tasksPlanTitleToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get tasksPlanTitleToday;

  /// No description provided for @tasksPlanTitleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s plan'**
  String get tasksPlanTitleTomorrow;

  /// No description provided for @tasksPlanTitleWeek.
  ///
  /// In en, this message translates to:
  /// **'This week\'s plan'**
  String get tasksPlanTitleWeek;

  /// No description provided for @tasksDoneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String tasksDoneOfTotal(int done, int total);

  /// No description provided for @subjects.
  ///
  /// In en, this message translates to:
  /// **'Fixed tasks'**
  String get subjects;

  /// No description provided for @subjectsNew.
  ///
  /// In en, this message translates to:
  /// **'New fixed task'**
  String get subjectsNew;

  /// No description provided for @subjectsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit fixed task'**
  String get subjectsEdit;

  /// No description provided for @subjectsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Fixed task name (e.g. Maintenance)'**
  String get subjectsNameHint;

  /// No description provided for @subjectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add the fixed tasks you work on all year'**
  String get subjectsEmpty;

  /// No description provided for @subjectsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get subjectsManage;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get actionReopen;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskTitleLabel;

  /// No description provided for @taskEstimatedPomodoros.
  ///
  /// In en, this message translates to:
  /// **'Estimated sessions (optional)'**
  String get taskEstimatedPomodoros;

  /// No description provided for @taskPomodorosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pomodoros'**
  String taskPomodorosCount(int count);

  /// No description provided for @taskPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get taskPriorityLow;

  /// No description provided for @taskPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get taskPriorityMedium;

  /// No description provided for @taskPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskPriorityHigh;

  /// No description provided for @taskNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get taskNoDueDate;

  /// No description provided for @taskStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get taskStartFocus;

  /// No description provided for @taskPick.
  ///
  /// In en, this message translates to:
  /// **'Select a task'**
  String get taskPick;

  /// No description provided for @taskChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a task'**
  String get taskChoose;

  /// No description provided for @taskChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Link this session to a task'**
  String get taskChooseHint;

  /// No description provided for @taskRunningNow.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get taskRunningNow;

  /// No description provided for @taskRunningSubtask.
  ///
  /// In en, this message translates to:
  /// **'Running: {name}'**
  String taskRunningSubtask(String name);

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reportsPomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro report'**
  String get reportsPomodoro;

  /// No description provided for @reportsTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks report'**
  String get reportsTasks;

  /// No description provided for @rangeDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get rangeDay;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get rangeMonth;

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get rangeYear;

  /// No description provided for @reportTotalFocus.
  ///
  /// In en, this message translates to:
  /// **'Total focus time'**
  String get reportTotalFocus;

  /// No description provided for @reportThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get reportThisWeek;

  /// No description provided for @reportToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get reportToday;

  /// No description provided for @reportCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed focus sessions'**
  String get reportCompletedCount;

  /// No description provided for @reportCompletedWeek.
  ///
  /// In en, this message translates to:
  /// **'Completed this week'**
  String get reportCompletedWeek;

  /// No description provided for @reportCompletedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get reportCompletedToday;

  /// No description provided for @reportDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal: {current} of {goal}'**
  String reportDailyGoal(String current, String goal);

  /// No description provided for @reportRangeFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get reportRangeFocus;

  /// No description provided for @reportFocusDays.
  ///
  /// In en, this message translates to:
  /// **'Focus days'**
  String get reportFocusDays;

  /// No description provided for @reportAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Average / day'**
  String get reportAveragePerDay;

  /// No description provided for @reportGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Days meeting goal'**
  String get reportGoalDays;

  /// No description provided for @reportCopySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get reportCopySummary;

  /// No description provided for @reportCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get reportCopied;

  /// No description provided for @reportRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get reportRecords;

  /// No description provided for @reportNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get reportNoData;

  /// No description provided for @reportUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get reportUntitled;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Total focus: {total}\nCompleted sessions: {completed}\nFocus days: {days}'**
  String reportSummary(String total, String completed, String days);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @taskEstimateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get taskEstimateNotSet;

  /// No description provided for @taskEstimatedSessions.
  ///
  /// In en, this message translates to:
  /// **'Estimated sessions: {count}'**
  String taskEstimatedSessions(int count);

  /// No description provided for @taskSpentSummary.
  ///
  /// In en, this message translates to:
  /// **'Time spent: {time} • Sessions: {count}'**
  String taskSpentSummary(String time, int count);

  /// No description provided for @subjectSessionsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions done'**
  String subjectSessionsDone(int count);

  /// No description provided for @timerFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get timerFullscreen;

  /// No description provided for @timerExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get timerExitFullscreen;

  /// No description provided for @settingsSoundSection.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSoundSection;

  /// No description provided for @soundNone.
  ///
  /// In en, this message translates to:
  /// **'No sound'**
  String get soundNone;

  /// No description provided for @soundWhite.
  ///
  /// In en, this message translates to:
  /// **'White noise'**
  String get soundWhite;

  /// No description provided for @soundPink.
  ///
  /// In en, this message translates to:
  /// **'Pink noise'**
  String get soundPink;

  /// No description provided for @soundBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown noise'**
  String get soundBrown;

  /// No description provided for @soundRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get soundRain;

  /// No description provided for @soundSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get soundSea;

  /// No description provided for @soundForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get soundForest;

  /// No description provided for @soundBirds.
  ///
  /// In en, this message translates to:
  /// **'Birds'**
  String get soundBirds;

  /// No description provided for @soundCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get soundCafe;

  /// No description provided for @soundEndTimer.
  ///
  /// In en, this message translates to:
  /// **'Sound at the end of the timer'**
  String get soundEndTimer;

  /// No description provided for @reportDailyGoalEdit.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get reportDailyGoalEdit;

  /// No description provided for @reportStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get reportStreak;

  /// No description provided for @examDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String examDaysLeft(int count);

  /// No description provided for @examToday.
  ///
  /// In en, this message translates to:
  /// **'The exam is today'**
  String get examToday;

  /// No description provided for @examPassed.
  ///
  /// In en, this message translates to:
  /// **'The exam date has passed'**
  String get examPassed;

  /// No description provided for @examEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit exam goal'**
  String get examEdit;

  /// No description provided for @examRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get examRemove;

  /// No description provided for @examPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick focus plan'**
  String get examPlanTitle;

  /// No description provided for @examPlanIntro.
  ///
  /// In en, this message translates to:
  /// **'If you focus this much every day until the exam:'**
  String get examPlanIntro;

  /// No description provided for @examPlanPerDay.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours a day'**
  String examPlanPerDay(int hours);

  /// No description provided for @examPlanTotal.
  ///
  /// In en, this message translates to:
  /// **'You will have focused for {total} hours by the exam'**
  String examPlanTotal(int total);

  /// No description provided for @examPlanNoDays.
  ///
  /// In en, this message translates to:
  /// **'Pick a future exam date to see a plan.'**
  String get examPlanNoDays;

  /// No description provided for @examPlanMotivation.
  ///
  /// In en, this message translates to:
  /// **'Focus and stay consistent — every session brings you closer to your goal.'**
  String get examPlanMotivation;

  /// No description provided for @goalsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get goalsAdd;

  /// No description provided for @goalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalNameLabel;

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Physics exam, learn English'**
  String get goalNameHint;

  /// No description provided for @goalDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get goalDateLabel;

  /// No description provided for @goalNoDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get goalNoDate;

  /// No description provided for @reportPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak: {value}'**
  String reportPeak(String value);

  /// No description provided for @reportBySubject.
  ///
  /// In en, this message translates to:
  /// **'Time by fixed task'**
  String get reportBySubject;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String confirmDeleteBody(String name);

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get actionMarkDone;

  /// No description provided for @actionMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get actionMore;

  /// No description provided for @subtasksManage.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasksManage;

  /// No description provided for @subtasksAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subtasks'**
  String get subtasksAdd;

  /// No description provided for @subtasksProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String subtasksProgress(int done, int total);

  /// No description provided for @subtaskRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get subtaskRename;

  /// No description provided for @subtaskNameHint.
  ///
  /// In en, this message translates to:
  /// **'Subtask name'**
  String get subtaskNameHint;

  /// No description provided for @subtaskAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a subtask (optional)...'**
  String get subtaskAddHint;

  /// No description provided for @subtaskGeneral.
  ///
  /// In en, this message translates to:
  /// **'General (no subtask)'**
  String get subtaskGeneral;

  /// No description provided for @subtaskTotalAllTime.
  ///
  /// In en, this message translates to:
  /// **'Total time, all time'**
  String get subtaskTotalAllTime;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet. Add one so you never skip a focus session.'**
  String get remindersEmpty;

  /// No description provided for @reminderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get reminderAdd;

  /// No description provided for @reminderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get reminderEdit;

  /// No description provided for @reminderTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you need to do?'**
  String get reminderTitleLabel;

  /// No description provided for @reminderTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Revise chapter 3'**
  String get reminderTitleHint;

  /// No description provided for @reminderDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to focus'**
  String get reminderDefaultTitle;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get reminderRepeatDaily;

  /// No description provided for @reminderRepeatDays.
  ///
  /// In en, this message translates to:
  /// **'Some days'**
  String get reminderRepeatDays;

  /// No description provided for @reminderRepeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get reminderRepeatOnce;

  /// No description provided for @reminderEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get reminderEveryDay;

  /// No description provided for @reminderOnceOn.
  ///
  /// In en, this message translates to:
  /// **'Once on {date}'**
  String reminderOnceOn(String date);

  /// No description provided for @reminderDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reminderDate;

  /// No description provided for @reminderLinkedTask.
  ///
  /// In en, this message translates to:
  /// **'Linked fixed task (optional)'**
  String get reminderLinkedTask;

  /// No description provided for @reminderNoLink.
  ///
  /// In en, this message translates to:
  /// **'None (start a general session)'**
  String get reminderNoLink;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to start your Pomodoro'**
  String get reminderBody;

  /// No description provided for @reminderSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get reminderSuggestedTitle;

  /// No description provided for @reminderSuggestMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning focus session'**
  String get reminderSuggestMorning;

  /// No description provided for @reminderSuggestEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening review'**
  String get reminderSuggestEvening;

  /// No description provided for @reminderSuggestPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan tomorrow\'s tasks'**
  String get reminderSuggestPlan;

  /// No description provided for @reminderSmartSection.
  ///
  /// In en, this message translates to:
  /// **'Smart reminders'**
  String get reminderSmartSection;

  /// No description provided for @reminderSmartTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak going'**
  String get reminderSmartTitle;

  /// No description provided for @reminderSmartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only on days you haven\'t focused yet'**
  String get reminderSmartSubtitle;

  /// No description provided for @reminderSmartBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t focused today — start a session now.'**
  String get reminderSmartBody;

  /// No description provided for @reminderSmartDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish today\'s goal'**
  String get reminderSmartDailyGoalTitle;

  /// No description provided for @reminderSmartDailyGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When today\'s focus goal is still open'**
  String get reminderSmartDailyGoalSubtitle;

  /// No description provided for @reminderSmartDailyGoalBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t reached today\'s focus goal yet — keep going.'**
  String get reminderSmartDailyGoalBody;

  /// No description provided for @reminderSmartDueTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks due today'**
  String get reminderSmartDueTasksTitle;

  /// No description provided for @reminderSmartDueTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished tasks due today or earlier'**
  String get reminderSmartDueTasksSubtitle;

  /// No description provided for @reminderSmartDueTasksBody.
  ///
  /// In en, this message translates to:
  /// **'You still have tasks due today — start with one now.'**
  String get reminderSmartDueTasksBody;

  /// No description provided for @reminderSmartGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal deadline is close'**
  String get reminderSmartGoalTitle;

  /// No description provided for @reminderSmartGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When a study goal is due within 3 days'**
  String get reminderSmartGoalSubtitle;

  /// No description provided for @reminderSmartGoalBody.
  ///
  /// In en, this message translates to:
  /// **'A study goal deadline is coming up — focus on it today.'**
  String get reminderSmartGoalBody;

  /// No description provided for @reminderNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so reminders cannot reach you.'**
  String get reminderNotificationsOff;

  /// No description provided for @reminderAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get reminderAllow;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Focus reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders to start focusing'**
  String get reminderChannelDescription;

  /// No description provided for @reminderActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 10 minutes'**
  String get reminderActionSnooze;

  /// No description provided for @reminderActionStart.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get reminderActionStart;

  /// No description provided for @reminderExactAlarmsOff.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are off'**
  String get reminderExactAlarmsOff;

  /// No description provided for @reminderExactAlarmsBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders can arrive late. Allow exact alarms so they fire on time.'**
  String get reminderExactAlarmsBody;

  /// No description provided for @weekday1.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekday1;

  /// No description provided for @weekday2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekday2;

  /// No description provided for @weekday3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekday3;

  /// No description provided for @weekday4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekday4;

  /// No description provided for @weekday5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekday5;

  /// No description provided for @weekday6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekday6;

  /// No description provided for @weekday7.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekday7;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @statusLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get statusLoading;

  /// No description provided for @statusSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get statusSaving;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your work stays saved on this device.'**
  String get statusOffline;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this screen.'**
  String get errorLoadFailed;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This section is still being built. Your timer and task data are ready to use now.'**
  String get comingSoonBody;

  /// No description provided for @focusPrimaryHint.
  ///
  /// In en, this message translates to:
  /// **'Start when you\'re ready. The timer keeps running in the background.'**
  String get focusPrimaryHint;

  /// No description provided for @timerStyle.
  ///
  /// In en, this message translates to:
  /// **'Timer style'**
  String get timerStyle;

  /// No description provided for @timerStyleArc.
  ///
  /// In en, this message translates to:
  /// **'Arc'**
  String get timerStyleArc;

  /// No description provided for @timerStyleBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get timerStyleBar;

  /// No description provided for @characterPlayground.
  ///
  /// In en, this message translates to:
  /// **'Character playground'**
  String get characterPlayground;

  /// No description provided for @characterMoodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get characterMoodCalm;

  /// No description provided for @characterMoodAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get characterMoodAlert;

  /// No description provided for @characterMoodHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get characterMoodHappy;

  /// No description provided for @characterBlink.
  ///
  /// In en, this message translates to:
  /// **'Blink'**
  String get characterBlink;

  /// No description provided for @characterReact.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get characterReact;

  /// No description provided for @reportsTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get reportsTabOverview;

  /// No description provided for @reportsTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get reportsTabActivity;

  /// No description provided for @reportsTabAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get reportsTabAnalysis;

  /// No description provided for @reportsTabAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get reportsTabAchievements;

  /// No description provided for @reportsShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share & export'**
  String get reportsShareTooltip;

  /// No description provided for @reportsInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'What does this mean?'**
  String get reportsInfoTooltip;

  /// No description provided for @reportsProFeature.
  ///
  /// In en, this message translates to:
  /// **'Pro feature'**
  String get reportsProFeature;

  /// No description provided for @reportsNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get reportsNoData;

  /// No description provided for @reportsNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet'**
  String get reportsNotEnoughData;

  /// No description provided for @reportsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reportsAll;

  /// No description provided for @reportsLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get reportsLess;

  /// No description provided for @reportsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get reportsMore;

  /// No description provided for @reportsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get reportsToday;

  /// No description provided for @reportsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get reportsLast30Days;

  /// No description provided for @reportsPeriodDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get reportsPeriodDay;

  /// No description provided for @reportsPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get reportsPeriodWeek;

  /// No description provided for @reportsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get reportsPeriodMonth;

  /// No description provided for @reportsPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get reportsPeriodAll;

  /// No description provided for @reportsTrendNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to show the trend'**
  String get reportsTrendNoData;

  /// No description provided for @reportsDailyGoalLine.
  ///
  /// In en, this message translates to:
  /// **'Daily goal line'**
  String get reportsDailyGoalLine;

  /// No description provided for @reportsListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get reportsListSeparator;

  /// No description provided for @reportsTimeAm.
  ///
  /// In en, this message translates to:
  /// **'{time} AM'**
  String reportsTimeAm(String time);

  /// No description provided for @reportsTimePm.
  ///
  /// In en, this message translates to:
  /// **'{time} PM'**
  String reportsTimePm(String time);

  /// No description provided for @reportsDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String reportsDays(int count);

  /// No description provided for @reportsHoursCount.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String reportsHoursCount(String hours);

  /// No description provided for @reportsTotalFocusHours.
  ///
  /// In en, this message translates to:
  /// **'Total focus time (h)'**
  String get reportsTotalFocusHours;

  /// No description provided for @reportsWeekFocusHours.
  ///
  /// In en, this message translates to:
  /// **'Focus time this week (h)'**
  String get reportsWeekFocusHours;

  /// No description provided for @reportsTodayFocusHours.
  ///
  /// In en, this message translates to:
  /// **'Focus time today (h)'**
  String get reportsTodayFocusHours;

  /// No description provided for @reportsTotalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Total completed focus sessions'**
  String get reportsTotalCompleted;

  /// No description provided for @reportsWeekCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed focus sessions this week'**
  String get reportsWeekCompleted;

  /// No description provided for @reportsTodayCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed focus sessions today'**
  String get reportsTodayCompleted;

  /// No description provided for @reportsFocusTime.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get reportsFocusTime;

  /// No description provided for @reportsVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'vs previous period'**
  String get reportsVsPrevious;

  /// No description provided for @reportsGoalAchievement.
  ///
  /// In en, this message translates to:
  /// **'Goal achievement'**
  String get reportsGoalAchievement;

  /// No description provided for @reportsGoalPerDay.
  ///
  /// In en, this message translates to:
  /// **'Goal {goal}/day'**
  String reportsGoalPerDay(String goal);

  /// No description provided for @reportsDaysAndGoal.
  ///
  /// In en, this message translates to:
  /// **'{days} • goal {goal}/day'**
  String reportsDaysAndGoal(String days, String goal);

  /// No description provided for @reportsTodayGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s goal'**
  String get reportsTodayGoalTitle;

  /// No description provided for @reportsGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {goal}'**
  String reportsGoalProgress(String current, String goal);

  /// No description provided for @reportsGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Well done, you hit today’s goal'**
  String get reportsGoalReached;

  /// No description provided for @reportsGoalRemaining.
  ///
  /// In en, this message translates to:
  /// **'{duration} to go'**
  String reportsGoalRemaining(String duration);

  /// No description provided for @reportsEditGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get reportsEditGoal;

  /// No description provided for @reportsFocusScore.
  ///
  /// In en, this message translates to:
  /// **'Focus score'**
  String get reportsFocusScore;

  /// No description provided for @reportsScoreInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'How is the focus score calculated?'**
  String get reportsScoreInfoTitle;

  /// No description provided for @reportsScoreIntro.
  ///
  /// In en, this message translates to:
  /// **'The score is out of 100 and is made of four parts with different weights. Here they are, with your own numbers:'**
  String get reportsScoreIntro;

  /// No description provided for @reportsScoreConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get reportsScoreConsistency;

  /// No description provided for @reportsScoreCompletion.
  ///
  /// In en, this message translates to:
  /// **'Session completion'**
  String get reportsScoreCompletion;

  /// No description provided for @reportsScoreDepth.
  ///
  /// In en, this message translates to:
  /// **'Session depth'**
  String get reportsScoreDepth;

  /// No description provided for @reportsScoreGoalExplain.
  ///
  /// In en, this message translates to:
  /// **'We compare your focus time each day with your daily goal and take the average. You reached {percent}% of your goal in this period.'**
  String reportsScoreGoalExplain(int percent);

  /// No description provided for @reportsScoreConsistencyExplain.
  ///
  /// In en, this message translates to:
  /// **'How many days you focused, even a little. You focused on {focus} out of {total}.'**
  String reportsScoreConsistencyExplain(int focus, String total);

  /// No description provided for @reportsScoreCompletionExplain.
  ///
  /// In en, this message translates to:
  /// **'The share of sessions you finished instead of stopping halfway. You finished {done} of {total} sessions.'**
  String reportsScoreCompletionExplain(int done, int total);

  /// No description provided for @reportsScoreDepthExplain.
  ///
  /// In en, this message translates to:
  /// **'Your average session length compared with {target} minutes. Your average is {avg} minutes.'**
  String reportsScoreDepthExplain(int target, int avg);

  /// No description provided for @reportsTipGoal.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to raise your score: get your daily time closer to your goal, or adjust the goal to fit your day.'**
  String get reportsTipGoal;

  /// No description provided for @reportsTipConsistency.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to raise your score: focus for at least one short session every day, even on busy days.'**
  String get reportsTipConsistency;

  /// No description provided for @reportsTipCompletion.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to raise your score: pick a shorter session length so you finish it.'**
  String get reportsTipCompletion;

  /// No description provided for @reportsTipDepth.
  ///
  /// In en, this message translates to:
  /// **'Fastest way to raise your score: try sessions of {target} minutes or more.'**
  String reportsTipDepth(int target);

  /// No description provided for @reportsGradeExceptional.
  ///
  /// In en, this message translates to:
  /// **'Exceptional'**
  String get reportsGradeExceptional;

  /// No description provided for @reportsGradeExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reportsGradeExcellent;

  /// No description provided for @reportsGradeGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reportsGradeGood;

  /// No description provided for @reportsGradeOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get reportsGradeOnTrack;

  /// No description provided for @reportsGradeStart.
  ///
  /// In en, this message translates to:
  /// **'Start with one small step'**
  String get reportsGradeStart;

  /// No description provided for @reportsStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get reportsStreak;

  /// No description provided for @reportsStreakInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'What is a streak?'**
  String get reportsStreakInfoTitle;

  /// No description provided for @reportsStreakInfoBody.
  ///
  /// In en, this message translates to:
  /// **'A streak is the number of consecutive days you focused, even for a single session. Today doesn’t break your streak until it ends. “Goal streak” counts consecutive days you reached your daily goal.'**
  String get reportsStreakInfoBody;

  /// No description provided for @reportsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get reportsCurrentStreak;

  /// No description provided for @reportsLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get reportsLongestStreak;

  /// No description provided for @reportsGoalStreak.
  ///
  /// In en, this message translates to:
  /// **'Goal streak'**
  String get reportsGoalStreak;

  /// No description provided for @reportsLongestStreakDays.
  ///
  /// In en, this message translates to:
  /// **'Longest streak (days)'**
  String get reportsLongestStreakDays;

  /// No description provided for @widgetStreakCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get widgetStreakCurrentLabel;

  /// No description provided for @widgetStreakLongestLabel.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get widgetStreakLongestLabel;

  /// No description provided for @widgetStreakGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get widgetStreakGoalLabel;

  /// No description provided for @widgetStartFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get widgetStartFocus;

  /// No description provided for @widgetTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s focus'**
  String get widgetTodayLabel;

  /// No description provided for @widgetTodayGoalOf.
  ///
  /// In en, this message translates to:
  /// **'of {minutes} min'**
  String widgetTodayGoalOf(int minutes);

  /// No description provided for @widgetTodayPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String widgetTodayPercent(int percent);

  /// No description provided for @widgetTodayRemaining.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min to go'**
  String widgetTodayRemaining(int minutes);

  /// No description provided for @widgetTodayGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get widgetTodayGoalReached;

  /// No description provided for @widgetNextReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Next reminder'**
  String get widgetNextReminderLabel;

  /// No description provided for @widgetNextReminderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming reminders'**
  String get widgetNextReminderEmpty;

  /// No description provided for @widgetNextReminderEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add a reminder'**
  String get widgetNextReminderEmptyHint;

  /// No description provided for @widgetTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get widgetTasksLabel;

  /// No description provided for @widgetTasksRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks} =1{1 task left} other{{count} tasks left}}'**
  String widgetTasksRemaining(int count);

  /// No description provided for @widgetTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today'**
  String get widgetTasksEmpty;

  /// No description provided for @widgetTasksEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first task with +'**
  String get widgetTasksEmptyHint;

  /// No description provided for @widgetAddTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Add a new task…'**
  String get widgetAddTaskHint;

  /// No description provided for @widgetTimerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get widgetTimerPlay;

  /// No description provided for @widgetTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get widgetTimerPause;

  /// No description provided for @widgetTimerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get widgetTimerStop;

  /// No description provided for @widgetTimerSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get widgetTimerSkip;

  /// No description provided for @widgetTimerIdle.
  ///
  /// In en, this message translates to:
  /// **'Start a session'**
  String get widgetTimerIdle;

  /// No description provided for @widgetTimerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get widgetTimerContinue;

  /// No description provided for @widgetTimerStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get widgetTimerStartBreak;

  /// No description provided for @widgetTimerFinishBreak.
  ///
  /// In en, this message translates to:
  /// **'Finish break'**
  String get widgetTimerFinishBreak;

  /// No description provided for @widgetListSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose list'**
  String get widgetListSelectorTitle;

  /// No description provided for @widgetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get widgetCancel;

  /// No description provided for @widgetListToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetListToday;

  /// No description provided for @widgetListTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get widgetListTomorrow;

  /// No description provided for @widgetListUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get widgetListUpcoming;

  /// No description provided for @widgetListSomeday.
  ///
  /// In en, this message translates to:
  /// **'Someday'**
  String get widgetListSomeday;

  /// No description provided for @widgetListOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get widgetListOverdue;

  /// No description provided for @widgetListThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get widgetListThisWeek;

  /// No description provided for @widgetListLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get widgetListLast7Days;

  /// No description provided for @widgetListAll.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get widgetListAll;

  /// No description provided for @widgetListHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get widgetListHigh;

  /// No description provided for @widgetListMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium priority'**
  String get widgetListMedium;

  /// No description provided for @widgetListLow.
  ///
  /// In en, this message translates to:
  /// **'Low priority'**
  String get widgetListLow;

  /// No description provided for @widgetFocusTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus time today'**
  String get widgetFocusTodayLabel;

  /// No description provided for @widgetStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get widgetStreakLabel;

  /// No description provided for @widgetGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal days'**
  String get widgetGoalLabel;

  /// No description provided for @widgetTodayDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetTodayDetailLabel;

  /// No description provided for @widgetWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get widgetWeekLabel;

  /// No description provided for @widgetMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get widgetMonthLabel;

  /// No description provided for @widgetNoData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get widgetNoData;

  /// No description provided for @widgetNoTaskSpecified.
  ///
  /// In en, this message translates to:
  /// **'No task specified'**
  String get widgetNoTaskSpecified;

  /// No description provided for @widgetHourUnit.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get widgetHourUnit;

  /// No description provided for @widgetMinuteUnit.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get widgetMinuteUnit;

  /// No description provided for @reportsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get reportsCalendar;

  /// No description provided for @reportsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get reportsMonth;

  /// No description provided for @reportsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get reportsYear;

  /// No description provided for @reportsFocusDays.
  ///
  /// In en, this message translates to:
  /// **'Focus days'**
  String get reportsFocusDays;

  /// No description provided for @reportsGoalDays.
  ///
  /// In en, this message translates to:
  /// **'Goal days'**
  String get reportsGoalDays;

  /// No description provided for @reportsAchievementRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get reportsAchievementRate;

  /// No description provided for @reportsYearFocusDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{You didn’t focus on any day in {year}} =1{You focused on 1 day in {year}} other{You focused on {count} days in {year}}}'**
  String reportsYearFocusDays(int count, int year);

  /// No description provided for @reportsYearGoalDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{You didn’t hit your goal on any day in {year}} =1{You hit your goal on 1 day in {year}} other{You hit your goal on {count} days in {year}}}'**
  String reportsYearGoalDays(int count, int year);

  /// No description provided for @reportsPeakHours.
  ///
  /// In en, this message translates to:
  /// **'Peak hours'**
  String get reportsPeakHours;

  /// No description provided for @reportsPeakInfo.
  ///
  /// In en, this message translates to:
  /// **'We add up all your focus time and spread it across the hours of the day and the days of the week, so you can see when you are most productive. The darker the color, the more you focused at that time.'**
  String get reportsPeakInfo;

  /// No description provided for @reportsChip30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get reportsChip30Days;

  /// No description provided for @reportsChip90Days.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get reportsChip90Days;

  /// No description provided for @reportsAllTasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get reportsAllTasks;

  /// No description provided for @reportsModeHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get reportsModeHours;

  /// No description provided for @reportsModeDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get reportsModeDays;

  /// No description provided for @reportsModeGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get reportsModeGrid;

  /// No description provided for @reportsPeakSummary.
  ///
  /// In en, this message translates to:
  /// **'Your peak: {day} • {from} – {to}'**
  String reportsPeakSummary(String day, String from, String to);

  /// No description provided for @reportsTimeDistribution.
  ///
  /// In en, this message translates to:
  /// **'Time distribution'**
  String get reportsTimeDistribution;

  /// No description provided for @reportsTotalOf.
  ///
  /// In en, this message translates to:
  /// **'Total {duration}'**
  String reportsTotalOf(String duration);

  /// No description provided for @reportsCompletedSessions.
  ///
  /// In en, this message translates to:
  /// **'Completed sessions'**
  String get reportsCompletedSessions;

  /// No description provided for @reportsNoDataThisDay.
  ///
  /// In en, this message translates to:
  /// **'No data for this day'**
  String get reportsNoDataThisDay;

  /// No description provided for @reportsInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights for you'**
  String get reportsInsightsTitle;

  /// No description provided for @reportsInsightsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Focus for a few days to see personalised insights'**
  String get reportsInsightsEmpty;

  /// No description provided for @reportsInsightBestHours.
  ///
  /// In en, this message translates to:
  /// **'You focus best between {from} and {to}'**
  String reportsInsightBestHours(String from, String to);

  /// No description provided for @reportsInsightBestWeekday.
  ///
  /// In en, this message translates to:
  /// **'Your most productive day is {day}, averaging {duration}'**
  String reportsInsightBestWeekday(String day, String duration);

  /// No description provided for @reportsInsightWeekUp.
  ///
  /// In en, this message translates to:
  /// **'Your focus this week is {percent}% higher than the same stretch last week'**
  String reportsInsightWeekUp(int percent);

  /// No description provided for @reportsInsightWeekDown.
  ///
  /// In en, this message translates to:
  /// **'Your focus this week is {percent}% lower than the same stretch last week'**
  String reportsInsightWeekDown(int percent);

  /// No description provided for @reportsInsightLonger.
  ///
  /// In en, this message translates to:
  /// **'Your sessions got longer: now averaging {current}, up from {previous}'**
  String reportsInsightLonger(String current, String previous);

  /// No description provided for @reportsInsightShorter.
  ///
  /// In en, this message translates to:
  /// **'Your sessions got shorter: now averaging {current}, down from {previous}'**
  String reportsInsightShorter(String current, String previous);

  /// No description provided for @reportsInsightStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You’re on a 1-day streak, keep it going} other{You’re on a {count}-day streak, keep it going}}'**
  String reportsInsightStreak(int count);

  /// No description provided for @reportsInsightStreakAtRisk.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You haven’t focused today. Start a session to keep your 1-day streak} other{You haven’t focused today. Start a session to keep your {count}-day streak}}'**
  String reportsInsightStreakAtRisk(int count);

  /// No description provided for @reportsInsightGoalRate.
  ///
  /// In en, this message translates to:
  /// **'You hit your daily goal on {percent}% of the last 30 days'**
  String reportsInsightGoalRate(int percent);

  /// No description provided for @reportsInsightLowCompletion.
  ///
  /// In en, this message translates to:
  /// **'You finish only {percent}% of your sessions, try slightly shorter ones'**
  String reportsInsightLowCompletion(int percent);

  /// No description provided for @reportsTrackHours.
  ///
  /// In en, this message translates to:
  /// **'Focus hours'**
  String get reportsTrackHours;

  /// No description provided for @reportsTrackSessions.
  ///
  /// In en, this message translates to:
  /// **'Completed sessions'**
  String get reportsTrackSessions;

  /// No description provided for @reportsTrackGoalStreak.
  ///
  /// In en, this message translates to:
  /// **'Goal streak'**
  String get reportsTrackGoalStreak;

  /// No description provided for @reportsTrackDeep.
  ///
  /// In en, this message translates to:
  /// **'Longest session'**
  String get reportsTrackDeep;

  /// No description provided for @reportsValueHours.
  ///
  /// In en, this message translates to:
  /// **'{value} hours'**
  String reportsValueHours(String value);

  /// No description provided for @reportsValueSessions.
  ///
  /// In en, this message translates to:
  /// **'{value} sessions'**
  String reportsValueSessions(String value);

  /// No description provided for @reportsValueDays.
  ///
  /// In en, this message translates to:
  /// **'{value} days'**
  String reportsValueDays(String value);

  /// No description provided for @reportsValueMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} minutes'**
  String reportsValueMinutes(String value);

  /// No description provided for @reportsNextTier.
  ///
  /// In en, this message translates to:
  /// **'Next: {value}'**
  String reportsNextTier(String value);

  /// No description provided for @reportsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reportsCompleted;

  /// No description provided for @reportsMaxMedal.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached the top medal'**
  String get reportsMaxMedal;

  /// No description provided for @reportsStartJourney.
  ///
  /// In en, this message translates to:
  /// **'Start your journey'**
  String get reportsStartJourney;

  /// No description provided for @reportsHoursFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'{hours} focus hours'**
  String reportsHoursFocusLabel(String hours);

  /// No description provided for @reportsNextHoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'Next: {next} h • {remaining} h to go'**
  String reportsNextHoursRemaining(int next, String remaining);

  /// No description provided for @reportsBadgeHours.
  ///
  /// In en, this message translates to:
  /// **'{tier} h'**
  String reportsBadgeHours(int tier);

  /// No description provided for @reportsTier1.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get reportsTier1;

  /// No description provided for @reportsTier2.
  ///
  /// In en, this message translates to:
  /// **'Committed'**
  String get reportsTier2;

  /// No description provided for @reportsTier3.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get reportsTier3;

  /// No description provided for @reportsTier4.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get reportsTier4;

  /// No description provided for @reportsTier5.
  ///
  /// In en, this message translates to:
  /// **'Veteran'**
  String get reportsTier5;

  /// No description provided for @reportsTier6.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get reportsTier6;

  /// No description provided for @reportsTier7.
  ///
  /// In en, this message translates to:
  /// **'The Thousand'**
  String get reportsTier7;

  /// No description provided for @reportsSessionHistory.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get reportsSessionHistory;

  /// No description provided for @reportsSessionHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Search all your sessions and filter by label and type'**
  String get reportsSessionHistorySub;

  /// No description provided for @reportsYearReview.
  ///
  /// In en, this message translates to:
  /// **'Year in review'**
  String get reportsYearReview;

  /// No description provided for @reportsYearReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Your key numbers and best days of the year'**
  String get reportsYearReviewSub;

  /// No description provided for @reportsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by task name or label'**
  String get reportsSearchHint;

  /// No description provided for @reportsFilterFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get reportsFilterFocus;

  /// No description provided for @reportsFilterBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get reportsFilterBreak;

  /// No description provided for @reportsFilterUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get reportsFilterUnfinished;

  /// No description provided for @reportsSessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions} =1{1 session} other{{count} sessions}}'**
  String reportsSessionCount(int count);

  /// No description provided for @reportsNoMatchingSessions.
  ///
  /// In en, this message translates to:
  /// **'No matching sessions'**
  String get reportsNoMatchingSessions;

  /// No description provided for @reportsSessionUnfinished.
  ///
  /// In en, this message translates to:
  /// **'{time} • unfinished ({percent}%)'**
  String reportsSessionUnfinished(String time, int percent);

  /// No description provided for @reportsYearReviewNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions in {year}'**
  String reportsYearReviewNoSessions(int year);

  /// No description provided for @reportsYouFocusedDuring.
  ///
  /// In en, this message translates to:
  /// **'You focused during {year}'**
  String reportsYouFocusedDuring(int year);

  /// No description provided for @reportsBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get reportsBestDay;

  /// No description provided for @reportsBusiestMonth.
  ///
  /// In en, this message translates to:
  /// **'Busiest month'**
  String get reportsBusiestMonth;

  /// No description provided for @reportsFavoriteHour.
  ///
  /// In en, this message translates to:
  /// **'Favorite hour'**
  String get reportsFavoriteHour;

  /// No description provided for @reportsTopTask.
  ///
  /// In en, this message translates to:
  /// **'Most focused task'**
  String get reportsTopTask;

  /// No description provided for @reportsShareTitle.
  ///
  /// In en, this message translates to:
  /// **'My focus summary'**
  String get reportsShareTitle;

  /// No description provided for @reportsChooseFormat.
  ///
  /// In en, this message translates to:
  /// **'Choose a format'**
  String get reportsChooseFormat;

  /// No description provided for @reportsFormatText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get reportsFormatText;

  /// No description provided for @reportsFormatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV table'**
  String get reportsFormatCsv;

  /// No description provided for @reportsFormatImage.
  ///
  /// In en, this message translates to:
  /// **'Story image'**
  String get reportsFormatImage;

  /// No description provided for @reportsWhatToInclude.
  ///
  /// In en, this message translates to:
  /// **'What would you like to include?'**
  String get reportsWhatToInclude;

  /// No description provided for @reportsItemSummary.
  ///
  /// In en, this message translates to:
  /// **'Overall summary'**
  String get reportsItemSummary;

  /// No description provided for @reportsItemTopTasks.
  ///
  /// In en, this message translates to:
  /// **'Top tasks'**
  String get reportsItemTopTasks;

  /// No description provided for @reportsCsvHint.
  ///
  /// In en, this message translates to:
  /// **'One row per day: date, focus minutes, sessions and how many were completed.'**
  String get reportsCsvHint;

  /// No description provided for @reportsStoryHint.
  ///
  /// In en, this message translates to:
  /// **'A story-sized (9:16) card, ready to share.'**
  String get reportsStoryHint;

  /// No description provided for @reportsHideNames.
  ///
  /// In en, this message translates to:
  /// **'Hide task names'**
  String get reportsHideNames;

  /// No description provided for @reportsHideNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Task names can be personal'**
  String get reportsHideNamesHint;

  /// No description provided for @reportsShareTextButton.
  ///
  /// In en, this message translates to:
  /// **'Share text'**
  String get reportsShareTextButton;

  /// No description provided for @reportsShareCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Share table'**
  String get reportsShareCsvButton;

  /// No description provided for @reportsPreviewStory.
  ///
  /// In en, this message translates to:
  /// **'Preview story'**
  String get reportsPreviewStory;

  /// No description provided for @reportsShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get reportsShareImage;

  /// No description provided for @reportsImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t create the image'**
  String get reportsImageFailed;

  /// No description provided for @reportsShareTotalFocus.
  ///
  /// In en, this message translates to:
  /// **'Total focus time: {duration}'**
  String reportsShareTotalFocus(String duration);

  /// No description provided for @reportsShareCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed sessions: {count}'**
  String reportsShareCompleted(int count);

  /// No description provided for @reportsShareFocusDays.
  ///
  /// In en, this message translates to:
  /// **'Focus days: {count}'**
  String reportsShareFocusDays(int count);

  /// No description provided for @reportsShareScore.
  ///
  /// In en, this message translates to:
  /// **'Focus score (last 30 days): {score}/100'**
  String reportsShareScore(int score);

  /// No description provided for @reportsShareCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak: {days}'**
  String reportsShareCurrentStreak(String days);

  /// No description provided for @reportsShareLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {days}'**
  String reportsShareLongestStreak(String days);

  /// No description provided for @reportsShareHours.
  ///
  /// In en, this message translates to:
  /// **'Focus hours: {hours}'**
  String reportsShareHours(String hours);

  /// No description provided for @reportsShareTopTasks.
  ///
  /// In en, this message translates to:
  /// **'Most focused tasks: {tasks}'**
  String reportsShareTopTasks(String tasks);

  /// No description provided for @reportsStoryHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'focus hours'**
  String get reportsStoryHoursLabel;

  /// No description provided for @reportsStoryTopTask.
  ///
  /// In en, this message translates to:
  /// **'What you focused on most'**
  String get reportsStoryTopTask;

  /// No description provided for @reportsStorySessions.
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get reportsStorySessions;

  /// No description provided for @reportsTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportsTotalLabel;

  /// No description provided for @reportsHourOfDay.
  ///
  /// In en, this message translates to:
  /// **'Hour of the day'**
  String get reportsHourOfDay;

  /// No description provided for @reportsTrendByHour.
  ///
  /// In en, this message translates to:
  /// **'Focus time by hour of the day'**
  String get reportsTrendByHour;

  /// No description provided for @reportsTrendByWeekday.
  ///
  /// In en, this message translates to:
  /// **'Focus time by day of the week'**
  String get reportsTrendByWeekday;

  /// No description provided for @reportsTrendByDate.
  ///
  /// In en, this message translates to:
  /// **'Focus time by day of the month'**
  String get reportsTrendByDate;

  /// No description provided for @reportsTapForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar for details'**
  String get reportsTapForDetails;

  /// No description provided for @reportsRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get reportsRangeWeek;

  /// No description provided for @reportsRangeYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get reportsRangeYear;

  /// No description provided for @reportsRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get reportsRangeAll;

  /// No description provided for @reportsTaskFilter.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get reportsTaskFilter;

  /// No description provided for @reportsPeriodFilter.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reportsPeriodFilter;

  /// No description provided for @reportsAnalysisHighlights.
  ///
  /// In en, this message translates to:
  /// **'Key numbers'**
  String get reportsAnalysisHighlights;

  /// No description provided for @reportsHlSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get reportsHlSessions;

  /// No description provided for @reportsHlAvgSession.
  ///
  /// In en, this message translates to:
  /// **'Average session'**
  String get reportsHlAvgSession;

  /// No description provided for @reportsHlAvgActiveDay.
  ///
  /// In en, this message translates to:
  /// **'Average active day'**
  String get reportsHlAvgActiveDay;

  /// No description provided for @reportsHlCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get reportsHlCompletion;

  /// No description provided for @reportsDayParts.
  ///
  /// In en, this message translates to:
  /// **'Your day, part by part'**
  String get reportsDayParts;

  /// No description provided for @reportsPartNight.
  ///
  /// In en, this message translates to:
  /// **'Night (12 AM – 6 AM)'**
  String get reportsPartNight;

  /// No description provided for @reportsPartMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning (6 AM – 12 PM)'**
  String get reportsPartMorning;

  /// No description provided for @reportsPartAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon (12 PM – 6 PM)'**
  String get reportsPartAfternoon;

  /// No description provided for @reportsPartEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening (6 PM – 12 AM)'**
  String get reportsPartEvening;

  /// No description provided for @reportsModeHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Each bar is one hour of the day and shows your total focus in that hour.'**
  String get reportsModeHoursHint;

  /// No description provided for @reportsModeDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Each bar is a day of the week and shows your total focus on that day.'**
  String get reportsModeDaysHint;

  /// No description provided for @reportsModeGridHint.
  ///
  /// In en, this message translates to:
  /// **'Rows are days of the week and columns are hours of the day. The darker, the more you focused.'**
  String get reportsModeGridHint;

  /// No description provided for @reportsTapCellHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a cell for details'**
  String get reportsTapCellHint;

  /// No description provided for @reportsReadoutHour.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}: {duration}'**
  String reportsReadoutHour(String from, String to, String duration);

  /// No description provided for @reportsReadoutCell.
  ///
  /// In en, this message translates to:
  /// **'{day} • {from} – {to}: {duration}'**
  String reportsReadoutCell(
    String day,
    String from,
    String to,
    String duration,
  );

  /// No description provided for @reportsReadoutDay.
  ///
  /// In en, this message translates to:
  /// **'{day}: {duration}'**
  String reportsReadoutDay(String day, String duration);

  /// No description provided for @reportsPeakBadge.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get reportsPeakBadge;

  /// No description provided for @reportsShareOfFocus.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your focus'**
  String reportsShareOfFocus(int percent);

  /// No description provided for @reportsFormatFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get reportsFormatFile;

  /// No description provided for @reportsImageSize.
  ///
  /// In en, this message translates to:
  /// **'Image size'**
  String get reportsImageSize;

  /// No description provided for @reportsSizeStory.
  ///
  /// In en, this message translates to:
  /// **'Story 9:16'**
  String get reportsSizeStory;

  /// No description provided for @reportsSizePost.
  ///
  /// In en, this message translates to:
  /// **'Post 4:5'**
  String get reportsSizePost;

  /// No description provided for @reportsFileHint.
  ///
  /// In en, this message translates to:
  /// **'A CSV file with one row per day: the date, then columns for what you select.'**
  String get reportsFileHint;

  /// No description provided for @reportsImageHint.
  ///
  /// In en, this message translates to:
  /// **'A ready-to-share image built from your selection.'**
  String get reportsImageHint;

  /// No description provided for @reportsShareFileButton.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get reportsShareFileButton;

  /// No description provided for @reportsPreviewImage.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get reportsPreviewImage;

  /// No description provided for @reportsImageTopTasks.
  ///
  /// In en, this message translates to:
  /// **'Most focused tasks'**
  String get reportsImageTopTasks;

  /// No description provided for @reportsAchievementsInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'How do achievements work?'**
  String get reportsAchievementsInfoTitle;

  /// No description provided for @reportsAchievementsInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Every achievement has several levels that unlock as your all-time activity grows, not just for one period. Progress is tracked automatically and each new level unlocks the next. The highest levels you can reach: {hours} focus hours, {sessions} completed sessions, a {streak}-day streak, a {goalStreak}-day goal streak, and one {minutes}-minute session.'**
  String reportsAchievementsInfoBody(
    int hours,
    int sessions,
    int streak,
    int goalStreak,
    int minutes,
  );

  /// No description provided for @reportsTopLevel.
  ///
  /// In en, this message translates to:
  /// **'Top level: {value}'**
  String reportsTopLevel(String value);

  /// No description provided for @reportsMedals.
  ///
  /// In en, this message translates to:
  /// **'Medals'**
  String get reportsMedals;

  /// No description provided for @reportsShareGoalDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{You didn’t hit your daily goal on any day ({percent}%)} =1{You hit your daily goal on 1 day ({percent}%)} other{You hit your daily goal on {days} days ({percent}%)}}'**
  String reportsShareGoalDays(int days, int percent);

  /// No description provided for @reportsGoalDaysRatio.
  ///
  /// In en, this message translates to:
  /// **'{days} of {total}'**
  String reportsGoalDaysRatio(int days, int total);

  /// No description provided for @reportsWeeklyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get reportsWeeklyGoalTitle;

  /// No description provided for @reportsSetWeeklyGoalCta.
  ///
  /// In en, this message translates to:
  /// **'Set a weekly goal to track your progress'**
  String get reportsSetWeeklyGoalCta;

  /// No description provided for @reportsSetGoalButton.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get reportsSetGoalButton;

  /// No description provided for @reportsWeeklyDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last day of the week} =1{1 day left} other{{count} days left}}'**
  String reportsWeeklyDaysLeft(int count);

  /// No description provided for @reportsWeeklyOnTrack.
  ///
  /// In en, this message translates to:
  /// **'You’re on track'**
  String get reportsWeeklyOnTrack;

  /// No description provided for @reportsWeeklyBehind.
  ///
  /// In en, this message translates to:
  /// **'A little behind pace, but you can still catch up'**
  String get reportsWeeklyBehind;

  /// No description provided for @reportsWeeklyDone.
  ///
  /// In en, this message translates to:
  /// **'You hit this week’s goal'**
  String get reportsWeeklyDone;

  /// No description provided for @reportsWeeklyGoalDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get reportsWeeklyGoalDialogTitle;

  /// No description provided for @reportsHoursPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours per week'**
  String reportsHoursPerWeek(int hours);

  /// No description provided for @reportsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get reportsSave;

  /// No description provided for @reportsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reportsCancel;

  /// No description provided for @reportsWeeklyReminderToggle.
  ///
  /// In en, this message translates to:
  /// **'Weekly report reminder'**
  String get reportsWeeklyReminderToggle;

  /// No description provided for @reportsWeeklyReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A notification each week to review your report'**
  String get reportsWeeklyReminderHint;

  /// No description provided for @reportsWeeklyNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly report is ready'**
  String get reportsWeeklyNotifTitle;

  /// No description provided for @reportsWeeklyNotifBody.
  ///
  /// In en, this message translates to:
  /// **'See how your week went'**
  String get reportsWeeklyNotifBody;

  /// No description provided for @reportsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get reportsLastWeek;

  /// No description provided for @reportsVsWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'vs the week before'**
  String get reportsVsWeekBefore;

  /// No description provided for @reportsReviewBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day: {day} ({duration})'**
  String reportsReviewBestDay(String day, String duration);

  /// No description provided for @reportsReviewNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity last week'**
  String get reportsReviewNoActivity;

  /// No description provided for @reportsShareWeek.
  ///
  /// In en, this message translates to:
  /// **'Share the week’s summary'**
  String get reportsShareWeek;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Mero Focus?'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmBodyRunning.
  ///
  /// In en, this message translates to:
  /// **'Your focus session is still running. When you leave, the timer keeps counting and the floating timer stays on your screen.'**
  String get exitConfirmBodyRunning;

  /// No description provided for @exitConfirmBodyIdle.
  ///
  /// In en, this message translates to:
  /// **'Do you want to close the app?'**
  String get exitConfirmBodyIdle;

  /// No description provided for @exitConfirmKeepRunning.
  ///
  /// In en, this message translates to:
  /// **'Keep running'**
  String get exitConfirmKeepRunning;

  /// No description provided for @exitConfirmExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirmExit;

  /// No description provided for @exitConfirmStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get exitConfirmStay;

  /// No description provided for @timerNotificationPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerNotificationPaused;

  /// No description provided for @timerChannelName.
  ///
  /// In en, this message translates to:
  /// **'Focus timer'**
  String get timerChannelName;

  /// No description provided for @timerChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Keeps the focus timer running in the background.'**
  String get timerChannelDescription;

  /// No description provided for @timerNotificationEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String timerNotificationEndsAt(String time);

  /// No description provided for @aboutDeveloperRole.
  ///
  /// In en, this message translates to:
  /// **'Software Engineer & Mobile App Developer (Android & Flutter)'**
  String get aboutDeveloperRole;

  /// No description provided for @aboutLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & terms'**
  String get aboutLegalTitle;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'How your data stays on your device'**
  String get aboutPrivacyHint;

  /// No description provided for @aboutTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get aboutTermsTitle;

  /// No description provided for @aboutTermsHint.
  ///
  /// In en, this message translates to:
  /// **'The rules for using Mero Focus'**
  String get aboutTermsHint;

  /// No description provided for @languageArabicNative.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabicNative;

  /// No description provided for @languageEnglishNative.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishNative;

  /// No description provided for @settingsBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get settingsBackupSection;

  /// No description provided for @settingsBackupIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep a copy of your data in a folder you choose. The app saves automatic backups after changes and keeps the latest 3.'**
  String get settingsBackupIntro;

  /// No description provided for @backupFolderNone.
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get backupFolderNone;

  /// No description provided for @backupFolderNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Access to the folder was lost. Choose it again.'**
  String get backupFolderNeedsAccess;

  /// No description provided for @backupFolderTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a folder'**
  String get backupFolderTapHint;

  /// No description provided for @backupFolderChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to change the folder'**
  String get backupFolderChangeHint;

  /// No description provided for @backupLastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String backupLastBackupAt(String time);

  /// No description provided for @backupNeverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'No backup saved yet'**
  String get backupNeverBackedUp;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupNowInProgress.
  ///
  /// In en, this message translates to:
  /// **'Saving backup…'**
  String get backupNowInProgress;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreInProgress.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get backupRestoreInProgress;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestoreSuccess;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your current data with the contents of this backup.'**
  String get backupRestoreBody;

  /// No description provided for @backupPreviewCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {time}'**
  String backupPreviewCreated(String time);

  /// No description provided for @backupPreviewKind.
  ///
  /// In en, this message translates to:
  /// **'Type: {kind}'**
  String backupPreviewKind(String kind);

  /// No description provided for @backupPreviewAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version: {version}'**
  String backupPreviewAppVersion(String version);

  /// No description provided for @backupKindManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get backupKindManual;

  /// No description provided for @backupKindAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get backupKindAutomatic;

  /// No description provided for @backupKindSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get backupKindSafety;

  /// No description provided for @backupPreviewSessions.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions: {count}'**
  String backupPreviewSessions(int count);

  /// No description provided for @backupPreviewTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks: {count}'**
  String backupPreviewTasks(int count);

  /// No description provided for @backupPreviewSubjects.
  ///
  /// In en, this message translates to:
  /// **'Fixed tasks: {count}'**
  String backupPreviewSubjects(int count);

  /// No description provided for @backupPreviewHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits: {count}'**
  String backupPreviewHabits(int count);

  /// No description provided for @backupPreviewReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders: {count}'**
  String backupPreviewReminders(int count);

  /// No description provided for @backupPreviewGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals: {count}'**
  String backupPreviewGoals(int count);

  /// No description provided for @backupRestoreSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'A safety copy of your current data will be saved in your backup folder first.'**
  String get backupRestoreSafetyNote;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreConfirm;

  /// No description provided for @backupErrorFolderNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup folder first.'**
  String get backupErrorFolderNotSelected;

  /// No description provided for @backupErrorFolderAccessLost.
  ///
  /// In en, this message translates to:
  /// **'The app can no longer access the backup folder. Choose it again.'**
  String get backupErrorFolderAccessLost;

  /// No description provided for @backupErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t access storage. Please try again.'**
  String get backupErrorStorage;

  /// No description provided for @backupErrorInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid Mero Focus backup.'**
  String get backupErrorInvalidFile;

  /// No description provided for @backupErrorNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer app version. Update the app, then try again.'**
  String get backupErrorNewerVersion;

  /// No description provided for @backupErrorDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged or incomplete.'**
  String get backupErrorDamaged;

  /// No description provided for @backupErrorRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore this backup. Please try again.'**
  String get backupErrorRestoreFailed;

  /// No description provided for @backupErrorBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup. Check that the folder is available and has free space.'**
  String get backupErrorBackupFailed;

  /// No description provided for @taskMakeFixed.
  ///
  /// In en, this message translates to:
  /// **'Make fixed'**
  String get taskMakeFixed;

  /// No description provided for @taskRemoveFixed.
  ///
  /// In en, this message translates to:
  /// **'Remove from fixed'**
  String get taskRemoveFixed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
