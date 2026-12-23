// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ميرو فوكس';

  @override
  String get home => 'الرئيسية';

  @override
  String get review => 'المراجعة';

  @override
  String get pomodoro => 'بومودورو';

  @override
  String get addEntry => 'إضافة عنصر';

  @override
  String get settings => 'الإعدادات';

  @override
  String get themeSection => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'النظام';

  @override
  String get languageSection => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزية';

  @override
  String get settingsLanguageHint => 'اختر لغة التطبيق';

  @override
  String get settingsPreferencesSection => 'التفضيلات';

  @override
  String get settingsAboutSection => 'حول التطبيق';

  @override
  String get settingsAboutBody =>
      'رفيق هادئ للتركيز يعمل بدون إنترنت. جلساتك وملاحظاتك تبقى على هذا الجهاز.';

  @override
  String get settingsVersionLabel => 'الإصدار';

  @override
  String get settingsDeveloperLabel => 'المطوّر';

  @override
  String get settingsDeveloperName => 'Sleman Dayoub · سليمان ديوب';

  @override
  String get settingsAboutMore => 'المزيد عن ميرو فوكس';

  @override
  String get updateCheckTitle => 'التحقق من التحديثات';

  @override
  String get updateCheckHint => 'تحقق مما إذا كان هناك إصدار أحدث متاح';

  @override
  String get updateChecking => 'جارٍ التحقق من التحديثات…';

  @override
  String get updateUpToDate => 'التطبيق محدّث إلى آخر إصدار';

  @override
  String updateAvailableHint(String version) {
    return 'الإصدار $version متاح';
  }

  @override
  String get updateCheckFailed =>
      'تعذّر التحقق من التحديثات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get updateTitle => 'يتوفر تحديث';

  @override
  String get updateTitleRequired => 'التحديث مطلوب';

  @override
  String updateDialogBody(String version) {
    return 'الإصدار $version متاح الآن. سيحتفظ التحديث بجميع مهامك وجلساتك وإعداداتك على هذا الجهاز.';
  }

  @override
  String get updateWhatsNew => 'الجديد';

  @override
  String get updateNow => 'تحديث الآن';

  @override
  String get updateLater => 'لاحقًا';

  @override
  String get updateOpenFailed =>
      'تعذّر فتح رابط التنزيل. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get aboutTitle => 'عن ميرو فوكس';

  @override
  String get aboutDeveloperBody =>
      'أعمل على تطوير تطبيقات موبايل يستمتع الناس باستخدامها يوميًا، من الفكرة حتى الإطلاق. أُركّز على وضوح التجربة وسرعتها، وعلى التفاصيل التي تجعل الاستخدام سلسًا ومريحًا. كما أبني تطبيقات موثوقة تعمل دون اتصال وتُبقي بيانات المستخدم على جهازه، وميرو فوكس أحد هذه المشاريع.';

  @override
  String get aboutLoveTitle => 'لماذا صنعت ميرو فوكس؟';

  @override
  String get aboutLoveMessage =>
      'صنعت ميرو فوكس لأنني أردت أداة تركيز بسيطة وهادئة، بعيدة عن التعقيد والضوضاء. إذا ساعدك ولو بقليل في يومك، فقد حقق هدفه. شكرًا لأنك جرّبته. 🤍';

  @override
  String get aboutContactTitle => 'تواصل معي';

  @override
  String get aboutContactBody =>
      'لديك اقتراح أو لاحظت شيئًا في ميرو فوكس؟ يسعدني سماع ملاحظاتك.';

  @override
  String get aboutReportIssueTitle => 'أرسل ملاحظة';

  @override
  String get aboutReportIssueHint => 'عبر GitHub Issues';

  @override
  String get aboutLinkedInTitle => 'تواصل عبر LinkedIn';

  @override
  String get aboutLinkOpenFailed =>
      'تعذّر فتح الرابط. تأكد من وجود متصفح وحاول مرة أخرى.';

  @override
  String get pomodoroWork => 'تركيز';

  @override
  String get pomodoroShortBreak => 'استراحة قصيرة';

  @override
  String get pomodoroLongBreak => 'استراحة طويلة';

  @override
  String get timerStart => 'ابدأ';

  @override
  String get timerPause => 'إيقاف مؤقت';

  @override
  String get timerReset => 'إعادة ضبط';

  @override
  String get timerStop => 'إنهاء';

  @override
  String get timerStartBreak => 'ابدأ الاستراحة';

  @override
  String get timerSkipBreak => 'تخطّي الاستراحة';

  @override
  String get timerSettings => 'إعدادات المؤقت';

  @override
  String get timerLongBreakEvery => 'استراحة طويلة بعد (جولات)';

  @override
  String timerRound(int round) {
    return 'الجولة $round';
  }

  @override
  String get backgroundNotificationTitle => 'جلسة التركيز قيد التشغيل';

  @override
  String get backgroundNotificationText => 'اضغط للعودة إلى ميرو فوكس';

  @override
  String get overlayTimeLabel => 'الوقت المتبقي';

  @override
  String get overlayCloseTooltip => 'إخفاء المؤقت العائم';

  @override
  String get overlayOpenLabel => 'العودة إلى ميرو فوكس';

  @override
  String get backgroundPermissions => 'الخلفية والنافذة العائمة';

  @override
  String get backgroundPermissionsIntro =>
      'خياران بسيطان يحافظان على عمل المؤقت بعد مغادرتك التطبيق.';

  @override
  String get overlayPermissionTitle => 'المؤقت العائم';

  @override
  String get overlayPermissionBody =>
      'يُبقي مؤقّتًا صغيرًا ظاهرًا فوق التطبيقات الأخرى أثناء الجلسة، ويحتاج إلى إذن «العرض فوق التطبيقات الأخرى».';

  @override
  String get overlayPermissionAction => 'منح إذن النافذة العائمة';

  @override
  String get overlayPermissionPromptTitle => 'تفعيل المؤقت العائم؟';

  @override
  String get overlayPermissionPromptBody =>
      'اعرض مؤقتًا صغيرًا فوق التطبيقات الأخرى أثناء غيابك، لتعود بنقرة واحدة. يمكنك تغيير ذلك في أي وقت من الإعدادات.';

  @override
  String get overlayPermissionPromptOpenSettings => 'فتح الإعدادات';

  @override
  String get overlayPermissionPromptLater => 'ليس الآن';

  @override
  String get batteryExemptionTitle => 'تحسين البطارية';

  @override
  String get batteryExemptionBody =>
      'قد توقف بعض الأجهزة المؤقّت في الخلفية لتوفير الطاقة. استثنِ ميرو فوكس حتى تستمر جلستك.';

  @override
  String get batteryExemptionAction => 'استثناء من التحسين';

  @override
  String get statusEnabled => 'مفعّل';

  @override
  String get statusDisabled => 'غير مفعّل';

  @override
  String get tasks => 'المهام';

  @override
  String get tasksToday => 'اليوم';

  @override
  String get tasksTomorrow => 'غداً';

  @override
  String get tasksWeek => 'هذا الأسبوع';

  @override
  String get tasksDone => 'تم الانتهاء';

  @override
  String get tasksCompletedCount => 'المهام المكتملة';

  @override
  String get tasksRemainingCount => 'المهام المتبقية';

  @override
  String get tasksRemainingTime => 'الوقت المتبقي';

  @override
  String get tasksToDoCount => 'المهام التي يجب القيام بها';

  @override
  String get tasksElapsedTime => 'الوقت المنقضي';

  @override
  String get tasksEstimatedTime => 'الوقت المقدّر';

  @override
  String get tasksShowDone => 'عرض المهام المكتملة';

  @override
  String get tasksHideDone => 'إخفاء المهام المكتملة';

  @override
  String get tasksAddHint => 'أضف مهمة...';

  @override
  String get tasksSort => 'ترتيب المهام';

  @override
  String get tasksSortProject => 'حسب المهمة الثابتة';

  @override
  String get tasksSortDueDate => 'حسب تاريخ الاستحقاق';

  @override
  String get tasksSortPriority => 'حسب الأولوية';

  @override
  String get tasksSelected => 'تم اختيار المهمة للتركيز';

  @override
  String get tasksEmpty => 'لا توجد مهام في هذا النطاق';

  @override
  String get tasksEmptyHint => 'أضف مهمتك الأولى وابدأ التركيز.';

  @override
  String get tasksAddTitle => 'إضافة مهمة';

  @override
  String get tasksPlanTitleToday => 'خطة اليوم';

  @override
  String get tasksPlanTitleTomorrow => 'خطة الغد';

  @override
  String get tasksPlanTitleWeek => 'خطة هذا الأسبوع';

  @override
  String tasksDoneOfTotal(int done, int total) {
    return '$done من $total منجزة';
  }

  @override
  String get subjects => 'المهام الثابتة';

  @override
  String get subjectsNew => 'مهمة ثابتة جديدة';

  @override
  String get subjectsEdit => 'تعديل المهمة الثابتة';

  @override
  String get subjectsNameHint => 'اسم المهمة الثابتة (مثلاً: الصيانة)';

  @override
  String get subjectsEmpty => 'أضف المهام الثابتة التي تعمل عليها طوال السنة';

  @override
  String get subjectsManage => 'إدارة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionAdd => 'إضافة';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionReopen => 'إعادة فتح';

  @override
  String get actionClear => 'مسح';

  @override
  String get taskTitleLabel => 'المهمة';

  @override
  String get taskEstimatedPomodoros => 'الجلسات المقدّرة (اختياري)';

  @override
  String taskPomodorosCount(int count) {
    return '$count بومودورو';
  }

  @override
  String get taskPriorityLow => 'منخفضة';

  @override
  String get taskPriorityMedium => 'متوسطة';

  @override
  String get taskPriorityHigh => 'عالية';

  @override
  String get taskNoDueDate => 'بدون تاريخ انتهاء';

  @override
  String get taskStartFocus => 'ابدأ التركيز';

  @override
  String get taskPick => 'حدد مهمة';

  @override
  String get taskChoose => 'اختر مهمة';

  @override
  String get taskChooseHint => 'اربط الجلسة بمهمة';

  @override
  String get taskRunningNow => 'قيد التشغيل الآن';

  @override
  String taskRunningSubtask(String name) {
    return 'قيد التشغيل: $name';
  }

  @override
  String get reports => 'التقارير';

  @override
  String get reportsPomodoro => 'تقرير البومودورو';

  @override
  String get reportsTasks => 'تقرير المهام';

  @override
  String get rangeDay => 'يومي';

  @override
  String get rangeWeek => 'أسبوعي';

  @override
  String get rangeMonth => 'شهري';

  @override
  String get rangeYear => 'سنوي';

  @override
  String get reportTotalFocus => 'وقت التركيز الكلي';

  @override
  String get reportThisWeek => 'هذا الأسبوع';

  @override
  String get reportToday => 'اليوم';

  @override
  String get reportCompletedCount => 'التركيزات المكتملة';

  @override
  String get reportCompletedWeek => 'مكتملة هذا الأسبوع';

  @override
  String get reportCompletedToday => 'مكتملة اليوم';

  @override
  String reportDailyGoal(String current, String goal) {
    return 'هدف اليوم: $current من $goal';
  }

  @override
  String get reportRangeFocus => 'وقت التركيز';

  @override
  String get reportFocusDays => 'أيام التركيز';

  @override
  String get reportAveragePerDay => 'المتوسط / يوم';

  @override
  String get reportGoalDays => 'أيام تحقق الهدف';

  @override
  String get reportCopySummary => 'نسخ الملخص';

  @override
  String get reportCopied => 'تم النسخ';

  @override
  String get reportRecords => 'السجلات';

  @override
  String get reportNoData => 'لا توجد بيانات';

  @override
  String get reportUntitled => 'بدون عنوان';

  @override
  String reportSummary(String total, String completed, String days) {
    return 'إجمالي التركيز: $total\nالتركيزات المكتملة: $completed\nأيام التركيز: $days';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ساعة $minutes دقيقة';
  }

  @override
  String get taskEstimateNotSet => 'غير محدد';

  @override
  String taskEstimatedSessions(int count) {
    return 'الجلسات المقدّرة: $count';
  }

  @override
  String taskSpentSummary(String time, int count) {
    return 'الوقت المستغرق: $time • الجلسات: $count';
  }

  @override
  String subjectSessionsDone(int count) {
    return '$count جلسة منجزة';
  }

  @override
  String get timerFullscreen => 'ملء الشاشة';

  @override
  String get timerExitFullscreen => 'إنهاء ملء الشاشة';

  @override
  String get settingsSoundSection => 'الصوت';

  @override
  String get soundNone => 'بدون صوت';

  @override
  String get soundWhite => 'ضوضاء بيضاء';

  @override
  String get soundPink => 'ضوضاء وردية';

  @override
  String get soundBrown => 'ضوضاء بنية';

  @override
  String get soundRain => 'مطر';

  @override
  String get soundSea => 'بحر';

  @override
  String get soundForest => 'غابة';

  @override
  String get soundBirds => 'طيور';

  @override
  String get soundCafe => 'مقهى';

  @override
  String get soundEndTimer => 'صوت عند نهاية المؤقت';

  @override
  String get reportDailyGoalEdit => 'الهدف اليومي';

  @override
  String get reportStreak => 'أيام متتالية';

  @override
  String examDaysLeft(int count) {
    return 'تبقّى $count يوم';
  }

  @override
  String get examToday => 'الامتحان اليوم';

  @override
  String get examPassed => 'انتهى موعد الامتحان';

  @override
  String get examEdit => 'تعديل هدف الامتحان';

  @override
  String get examRemove => 'حذف';

  @override
  String get examPlanTitle => 'خطة تركيز سريعة';

  @override
  String get examPlanIntro => 'إذا ركّزت هذا القدر كل يوم حتى الامتحان:';

  @override
  String examPlanPerDay(int hours) {
    return '$hours ساعات يومياً';
  }

  @override
  String examPlanTotal(int total) {
    return 'ستكون قد ركّزت $total ساعة حتى الامتحان';
  }

  @override
  String get examPlanNoDays => 'اختر تاريخ امتحان قادم لعرض الخطة.';

  @override
  String get examPlanMotivation => 'ركّز واستمر — كل جلسة تقرّبك من هدفك.';

  @override
  String get goalsAdd => 'أضف هدفاً';

  @override
  String get goalNameLabel => 'اسم الهدف';

  @override
  String get goalNameHint => 'مثلاً: امتحان الفيزياء، تعلّم الإنجليزي';

  @override
  String get goalDateLabel => 'تاريخ الانتهاء (اختياري)';

  @override
  String get goalNoDate => 'بدون تاريخ انتهاء';

  @override
  String reportPeak(String value) {
    return 'الأعلى: $value';
  }

  @override
  String get reportBySubject => 'الوقت حسب المهمة الثابتة';

  @override
  String get confirmDeleteTitle => 'حذف؟';

  @override
  String confirmDeleteBody(String name) {
    return 'هل تريد حذف «$name»؟ لا يمكن التراجع عن ذلك.';
  }

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionMarkDone => 'تحديد كمنجزة';

  @override
  String get actionMore => 'المزيد من الخيارات';

  @override
  String get subtasksManage => 'المهام الفرعية';

  @override
  String get subtasksAdd => 'إضافة مهام فرعية';

  @override
  String subtasksProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get subtaskRename => 'إعادة تسمية';

  @override
  String get subtaskNameHint => 'اسم المهمة الفرعية';

  @override
  String get subtaskAddHint => 'أضف مهمة فرعية (اختياري)...';

  @override
  String get subtaskGeneral => 'عام (بدون مهمة فرعية)';

  @override
  String get subtaskTotalAllTime => 'الإجمالي على مدى الوقت';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get remindersEmpty =>
      'لا توجد تذكيرات بعد. أضف تذكيراً حتى لا تفوّت جلسة تركيز.';

  @override
  String get reminderAdd => 'إضافة تذكير';

  @override
  String get reminderEdit => 'تعديل التذكير';

  @override
  String get reminderTitleLabel => 'ما الذي عليك فعله؟';

  @override
  String get reminderTitleHint => 'مثلاً: مراجعة الفصل الثالث';

  @override
  String get reminderDefaultTitle => 'حان وقت التركيز';

  @override
  String get reminderTime => 'الوقت';

  @override
  String get reminderRepeatDaily => 'كل يوم';

  @override
  String get reminderRepeatDays => 'أيام محددة';

  @override
  String get reminderRepeatOnce => 'مرة واحدة';

  @override
  String get reminderEveryDay => 'كل يوم';

  @override
  String reminderOnceOn(String date) {
    return 'مرة واحدة بتاريخ $date';
  }

  @override
  String get reminderDate => 'التاريخ';

  @override
  String get reminderLinkedTask => 'مهمة ثابتة مرتبطة (اختياري)';

  @override
  String get reminderNoLink => 'بدون (ابدأ جلسة عامة)';

  @override
  String get reminderBody => 'اضغط لبدء البومودورو';

  @override
  String get reminderSuggestedTitle => 'اقتراحات';

  @override
  String get reminderSuggestMorning => 'جلسة تركيز صباحية';

  @override
  String get reminderSuggestEvening => 'مراجعة مسائية';

  @override
  String get reminderSuggestPlan => 'خطط لمهام الغد';

  @override
  String get reminderSmartSection => 'تذكيرات ذكية';

  @override
  String get reminderSmartTitle => 'حافظ على استمراريتك';

  @override
  String get reminderSmartSubtitle => 'فقط في الأيام التي لم تركز فيها بعد';

  @override
  String get reminderSmartBody => 'لم تركز اليوم بعد — ابدأ جلسة الآن.';

  @override
  String get reminderSmartDailyGoalTitle => 'أكمل هدفك اليومي';

  @override
  String get reminderSmartDailyGoalSubtitle =>
      'عندما يبقى هدف التركيز اليومي دون إنجاز';

  @override
  String get reminderSmartDailyGoalBody =>
      'لم تصل إلى هدف التركيز اليومي بعد — أكمل جلسة الآن.';

  @override
  String get reminderSmartDueTasksTitle => 'مهام مستحقة اليوم';

  @override
  String get reminderSmartDueTasksSubtitle =>
      'المهام غير المنجزة المستحقة اليوم أو قبلها';

  @override
  String get reminderSmartDueTasksBody =>
      'لا تزال لديك مهام مستحقة لم تنجزها — ابدأ بواحدة الآن.';

  @override
  String get reminderSmartGoalTitle => 'موعد هدفك يقترب';

  @override
  String get reminderSmartGoalSubtitle =>
      'عندما يقترب موعد أحد أهدافك الدراسية خلال 3 أيام';

  @override
  String get reminderSmartGoalBody =>
      'موعد أحد أهدافك الدراسية يقترب — خصص وقتاً له اليوم.';

  @override
  String get reminderNotificationsOff =>
      'الإشعارات متوقفة، لذلك لن تصلك التذكيرات.';

  @override
  String get reminderAllow => 'السماح';

  @override
  String get reminderChannelName => 'تذكيرات التركيز';

  @override
  String get reminderChannelDescription => 'تذكيرات لبدء التركيز';

  @override
  String get reminderActionSnooze => 'ذكّرني بعد 10 دقائق';

  @override
  String get reminderActionStart => 'ابدأ الآن';

  @override
  String get reminderExactAlarmsOff => 'المنبهات الدقيقة متوقفة';

  @override
  String get reminderExactAlarmsBody =>
      'قد تتأخر التذكيرات. اسمح بالمنبهات الدقيقة ليصل التذكير في وقته.';

  @override
  String get weekday1 => 'الاثنين';

  @override
  String get weekday2 => 'الثلاثاء';

  @override
  String get weekday3 => 'الأربعاء';

  @override
  String get weekday4 => 'الخميس';

  @override
  String get weekday5 => 'الجمعة';

  @override
  String get weekday6 => 'السبت';

  @override
  String get weekday7 => 'الأحد';

  @override
  String get actionRetry => 'حاول مرة أخرى';

  @override
  String get statusLoading => 'جارٍ التحميل…';

  @override
  String get statusSaving => 'جارٍ الحفظ…';

  @override
  String get statusOffline => 'لا يوجد اتصال. عملك محفوظ على هذا الجهاز.';

  @override
  String get errorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get errorLoadFailed => 'تعذّر تحميل هذه الشاشة.';

  @override
  String get comingSoonTitle => 'قريبًا';

  @override
  String get comingSoonBody =>
      'هذا القسم قيد الإنشاء. المؤقت والمهام جاهزة للاستخدام الآن.';

  @override
  String get focusPrimaryHint =>
      'ابدأ عندما تكون جاهزًا. سيستمر المؤقت في الخلفية.';

  @override
  String get timerStyle => 'نمط المؤقت';

  @override
  String get timerStyleArc => 'قوس';

  @override
  String get timerStyleBar => 'شريط';

  @override
  String get characterPlayground => '????? ???????';

  @override
  String get characterMoodCalm => '????';

  @override
  String get characterMoodAlert => '?????';

  @override
  String get characterMoodHappy => '????';

  @override
  String get characterBlink => '????';

  @override
  String get characterReact => '?????';

  @override
  String get reportsTabOverview => 'نظرة عامة';

  @override
  String get reportsTabActivity => 'النشاط';

  @override
  String get reportsTabAnalysis => 'التحليل';

  @override
  String get reportsTabAchievements => 'الإنجازات';

  @override
  String get reportsShareTooltip => 'مشاركة وتصدير';

  @override
  String get reportsInfoTooltip => 'ما معنى هذا؟';

  @override
  String get reportsProFeature => 'ميزة Pro';

  @override
  String get reportsNoData => 'لا توجد بيانات';

  @override
  String get reportsNotEnoughData => 'لا توجد بيانات كافية بعد';

  @override
  String get reportsAll => 'الكل';

  @override
  String get reportsLess => 'أقل';

  @override
  String get reportsMore => 'أكثر';

  @override
  String get reportsToday => 'اليوم';

  @override
  String get reportsLast30Days => 'آخر 30 يومًا';

  @override
  String get reportsPeriodDay => 'يوميًا';

  @override
  String get reportsPeriodWeek => 'أسبوعيًا';

  @override
  String get reportsPeriodMonth => 'شهريًا';

  @override
  String get reportsPeriodAll => 'الإجمالي';

  @override
  String get reportsTrendNoData => 'لا توجد بيانات كافية لعرض الاتجاه';

  @override
  String get reportsDailyGoalLine => 'خط الهدف اليومي';

  @override
  String get reportsListSeparator => '، ';

  @override
  String reportsTimeAm(String time) {
    return '$time ص';
  }

  @override
  String reportsTimePm(String time) {
    return '$time م';
  }

  @override
  String reportsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String reportsHoursCount(String hours) {
    return '$hours ساعة';
  }

  @override
  String get reportsTotalFocusHours => 'مجموع وقت التركيز (س)';

  @override
  String get reportsWeekFocusHours => 'وقت التركيز هذا الأسبوع (س)';

  @override
  String get reportsTodayFocusHours => 'وقت التركيز اليوم (س)';

  @override
  String get reportsTotalCompleted => 'مجموع التركيزات المكتملة';

  @override
  String get reportsWeekCompleted => 'التركيزات المكتملة هذا الأسبوع';

  @override
  String get reportsTodayCompleted => 'التركيزات المكتملة اليوم';

  @override
  String get reportsFocusTime => 'وقت التركيز';

  @override
  String get reportsVsPrevious => 'مقارنة بالفترة السابقة';

  @override
  String get reportsGoalAchievement => 'تحقيق الهدف';

  @override
  String reportsGoalPerDay(String goal) {
    return 'هدف $goal/يوم';
  }

  @override
  String reportsDaysAndGoal(String days, String goal) {
    return '$days • هدف $goal/يوم';
  }

  @override
  String get reportsTodayGoalTitle => 'هدف اليوم';

  @override
  String reportsGoalProgress(String current, String goal) {
    return '$current من $goal';
  }

  @override
  String get reportsGoalReached => 'أحسنت، حققت هدف اليوم';

  @override
  String reportsGoalRemaining(String duration) {
    return 'باقي $duration';
  }

  @override
  String get reportsEditGoal => 'تعديل الهدف';

  @override
  String get reportsFocusScore => 'درجة التركيز';

  @override
  String get reportsScoreInfoTitle => 'كيف تُحسب درجة التركيز؟';

  @override
  String get reportsScoreIntro =>
      'الدرجة من 100، وتُحسب من أربعة أشياء بأوزان مختلفة. هذه تفاصيلها بأرقامك أنت:';

  @override
  String get reportsScoreConsistency => 'الانتظام';

  @override
  String get reportsScoreCompletion => 'إكمال الجلسات';

  @override
  String get reportsScoreDepth => 'عمق الجلسات';

  @override
  String reportsScoreGoalExplain(int percent) {
    return 'نقارن وقت تركيزك كل يوم بهدفك اليومي ونأخذ المعدل. وصلت إلى $percent% من هدفك في هذه الفترة.';
  }

  @override
  String reportsScoreConsistencyExplain(int focus, String total) {
    return 'عدد الأيام التي ركّزت فيها ولو قليلًا. ركّزت في $focus من أصل $total.';
  }

  @override
  String reportsScoreCompletionExplain(int done, int total) {
    return 'نسبة الجلسات التي أنهيتها للنهاية بدل إيقافها في المنتصف. أنهيت $done من $total جلسة.';
  }

  @override
  String reportsScoreDepthExplain(int target, int avg) {
    return 'متوسط طول جلساتك مقارنةً بـ $target دقيقة. متوسطك $avg دقيقة.';
  }

  @override
  String get reportsTipGoal =>
      'أسرع طريقة لرفع درجتك: قرّب وقتك اليومي من هدفك، أو عدّل الهدف ليناسب يومك.';

  @override
  String get reportsTipConsistency =>
      'أسرع طريقة لرفع درجتك: ركّز ولو جلسة قصيرة كل يوم، حتى في الأيام المزدحمة.';

  @override
  String get reportsTipCompletion =>
      'أسرع طريقة لرفع درجتك: اختر مدة جلسة أقصر لتُكملها للنهاية.';

  @override
  String reportsTipDepth(int target) {
    return 'أسرع طريقة لرفع درجتك: جرّب جلسات بطول $target دقيقة أو أكثر.';
  }

  @override
  String get reportsGradeExceptional => 'استثنائي';

  @override
  String get reportsGradeExcellent => 'ممتاز';

  @override
  String get reportsGradeGood => 'جيد';

  @override
  String get reportsGradeOnTrack => 'في الطريق';

  @override
  String get reportsGradeStart => 'ابدأ بخطوة صغيرة';

  @override
  String get reportsStreak => 'السلسلة';

  @override
  String get reportsStreakInfoTitle => 'ما هي السلسلة؟';

  @override
  String get reportsStreakInfoBody =>
      'السلسلة هي عدد الأيام المتتالية التي ركّزت فيها ولو جلسة واحدة. اليوم الحالي لا يكسر السلسلة قبل أن ينتهي. \"أيام الهدف\" هي الأيام المتتالية التي وصلت فيها إلى هدفك اليومي.';

  @override
  String get reportsCurrentStreak => 'السلسلة الحالية';

  @override
  String get reportsLongestStreak => 'أطول سلسلة';

  @override
  String get reportsGoalStreak => 'سلسلة الهدف';

  @override
  String get reportsLongestStreakDays => 'أطول سلسلة (يوم)';

  @override
  String get widgetStreakCurrentLabel => 'الحالية';

  @override
  String get widgetStreakLongestLabel => 'الأطول';

  @override
  String get widgetStreakGoalLabel => 'الهدف';

  @override
  String get widgetStartFocus => 'ابدأ التركيز';

  @override
  String get widgetTodayLabel => 'تركيز اليوم';

  @override
  String widgetTodayGoalOf(int minutes) {
    return 'من $minutes دقيقة';
  }

  @override
  String widgetTodayPercent(int percent) {
    return '$percent%';
  }

  @override
  String widgetTodayRemaining(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'متبقٍ $minutes دقيقة',
      many: 'متبقٍ $minutes دقيقة',
      few: 'متبقٍ $minutes دقائق',
      two: 'متبقٍ دقيقتان',
      one: 'متبقٍ دقيقة واحدة',
      zero: 'اكتمل هدف اليوم',
    );
    return '$_temp0';
  }

  @override
  String get widgetTodayGoalReached => 'أكملت هدف اليوم';

  @override
  String get widgetNextReminderLabel => 'التذكير القادم';

  @override
  String get widgetNextReminderEmpty => 'لا توجد تذكيرات قادمة';

  @override
  String get widgetNextReminderEmptyHint => 'اضغط لإضافة تذكير';

  @override
  String get widgetTasksLabel => 'مهام اليوم';

  @override
  String widgetTasksRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبقٍ $count مهمة',
      many: 'متبقٍ $count مهمة',
      few: 'متبقٍ $count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
      zero: 'لا مهام',
    );
    return '$_temp0';
  }

  @override
  String get widgetTasksEmpty => 'لا توجد مهام اليوم';

  @override
  String get widgetTasksEmptyHint => 'أضف أول مهمة من الزر +';

  @override
  String get widgetAddTaskHint => 'أضف مهمة جديدة…';

  @override
  String get widgetTimerPlay => 'تشغيل';

  @override
  String get widgetTimerPause => 'إيقاف مؤقت';

  @override
  String get widgetTimerStop => 'إيقاف';

  @override
  String get widgetTimerSkip => 'تخطي';

  @override
  String get widgetTimerIdle => 'ابدأ جلسة';

  @override
  String get widgetTimerContinue => 'متابعة';

  @override
  String get widgetTimerStartBreak => 'بدء الاستراحة';

  @override
  String get widgetTimerFinishBreak => 'إنهاء الاستراحة';

  @override
  String get widgetListSelectorTitle => 'اختر القائمة';

  @override
  String get widgetCancel => 'إلغاء';

  @override
  String get widgetListToday => 'اليوم';

  @override
  String get widgetListTomorrow => 'الغد';

  @override
  String get widgetListUpcoming => 'القادمة';

  @override
  String get widgetListSomeday => 'يوم ما';

  @override
  String get widgetListOverdue => 'المتأخرة';

  @override
  String get widgetListThisWeek => 'هذا الأسبوع';

  @override
  String get widgetListLast7Days => 'آخر ٧ أيام';

  @override
  String get widgetListAll => 'كل المهام';

  @override
  String get widgetListHigh => 'أولوية عالية';

  @override
  String get widgetListMedium => 'أولوية متوسطة';

  @override
  String get widgetListLow => 'أولوية منخفضة';

  @override
  String get widgetFocusTodayLabel => 'وقت التركيز اليوم';

  @override
  String get widgetStreakLabel => 'السلسلة';

  @override
  String get widgetGoalLabel => 'تحقيق الهدف';

  @override
  String get widgetTodayDetailLabel => 'اليوم';

  @override
  String get widgetWeekLabel => 'هذا الأسبوع';

  @override
  String get widgetMonthLabel => 'هذا الشهر';

  @override
  String get widgetNoData => 'لا توجد بيانات';

  @override
  String get widgetNoTaskSpecified => 'بدون مهمة';

  @override
  String get widgetHourUnit => 'س';

  @override
  String get widgetMinuteUnit => 'د';

  @override
  String get reportsCalendar => 'التقويم';

  @override
  String get reportsMonth => 'شهر';

  @override
  String get reportsYear => 'سنة';

  @override
  String get reportsFocusDays => 'أيام التركيز';

  @override
  String get reportsGoalDays => 'أيام تحقيق الهدف';

  @override
  String get reportsAchievementRate => 'معدل الإنجاز';

  @override
  String reportsYearFocusDays(int count, int year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ركّزت $count يوم خلال $year',
      many: 'ركّزت $count يومًا خلال $year',
      few: 'ركّزت $count أيام خلال $year',
      two: 'ركّزت يومين خلال $year',
      one: 'ركّزت يومًا واحدًا خلال $year',
      zero: 'لم تركّز في أي يوم خلال $year',
    );
    return '$_temp0';
  }

  @override
  String reportsYearGoalDays(int count, int year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حققت هدفك $count يوم خلال $year',
      many: 'حققت هدفك $count يومًا خلال $year',
      few: 'حققت هدفك $count أيام خلال $year',
      two: 'حققت هدفك يومين خلال $year',
      one: 'حققت هدفك يومًا واحدًا خلال $year',
      zero: 'لم تحقق هدفك في أي يوم خلال $year',
    );
    return '$_temp0';
  }

  @override
  String get reportsPeakHours => 'ساعات الذروة';

  @override
  String get reportsPeakInfo =>
      'نجمع كل وقت تركيزك ونوزّعه على ساعات اليوم وأيام الأسبوع، لتعرف متى تكون أكثر إنتاجية. كلما كان اللون أغمق كان تركيزك في ذلك الوقت أكثر.';

  @override
  String get reportsChip30Days => '30 يومًا';

  @override
  String get reportsChip90Days => '90 يومًا';

  @override
  String get reportsAllTasks => 'كل المهام';

  @override
  String get reportsModeHours => 'الساعات';

  @override
  String get reportsModeDays => 'الأيام';

  @override
  String get reportsModeGrid => 'الشبكة';

  @override
  String reportsPeakSummary(String day, String from, String to) {
    return 'ذروتك: $day • $from - $to';
  }

  @override
  String get reportsTimeDistribution => 'توزيع الوقت';

  @override
  String reportsTotalOf(String duration) {
    return 'إجمالي $duration';
  }

  @override
  String get reportsCompletedSessions => 'جلسات مكتملة';

  @override
  String get reportsNoDataThisDay => 'لا توجد بيانات لهذا اليوم';

  @override
  String get reportsInsightsTitle => 'رؤى مخصّصة لك';

  @override
  String get reportsInsightsEmpty => 'ركّز عدة أيام لتظهر لك رؤى مخصّصة';

  @override
  String reportsInsightBestHours(String from, String to) {
    return 'أفضل وقت لتركيزك بين $from و$to';
  }

  @override
  String reportsInsightBestWeekday(String day, String duration) {
    return 'أكثر أيامك إنتاجية هو $day بمتوسط $duration';
  }

  @override
  String reportsInsightWeekUp(int percent) {
    return 'تركيزك هذا الأسبوع أعلى بنسبة $percent% من نفس الفترة الأسبوع الماضي';
  }

  @override
  String reportsInsightWeekDown(int percent) {
    return 'تركيزك هذا الأسبوع أقل بنسبة $percent% من نفس الفترة الأسبوع الماضي';
  }

  @override
  String reportsInsightLonger(String current, String previous) {
    return 'جلساتك صارت أطول: متوسطها $current بعد أن كان $previous';
  }

  @override
  String reportsInsightShorter(String current, String previous) {
    return 'جلساتك صارت أقصر: متوسطها $current بعد أن كان $previous';
  }

  @override
  String reportsInsightStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أنت على سلسلة $count يوم، حافظ عليها',
      many: 'أنت على سلسلة $count يومًا، حافظ عليها',
      few: 'أنت على سلسلة $count أيام، حافظ عليها',
      two: 'أنت على سلسلة يومين، حافظ عليها',
      one: 'أنت على سلسلة يوم واحد، حافظ عليها',
    );
    return '$_temp0';
  }

  @override
  String reportsInsightStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم تركّز اليوم بعد. ابدأ جلسة لتحافظ على سلسلة $count يوم',
      many: 'لم تركّز اليوم بعد. ابدأ جلسة لتحافظ على سلسلة $count يومًا',
      few: 'لم تركّز اليوم بعد. ابدأ جلسة لتحافظ على سلسلة $count أيام',
      two: 'لم تركّز اليوم بعد. ابدأ جلسة لتحافظ على سلسلة يومين',
      one: 'لم تركّز اليوم بعد. ابدأ جلسة لتحافظ على سلسلة يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String reportsInsightGoalRate(int percent) {
    return 'حققت هدفك اليومي في $percent% من أيام آخر 30 يومًا';
  }

  @override
  String reportsInsightLowCompletion(int percent) {
    return 'تُكمل $percent% فقط من جلساتك، جرّب جلسات أقصر قليلًا';
  }

  @override
  String get reportsTrackHours => 'ساعات التركيز';

  @override
  String get reportsTrackSessions => 'الجلسات المكتملة';

  @override
  String get reportsTrackGoalStreak => 'سلسلة تحقيق الهدف';

  @override
  String get reportsTrackDeep => 'أطول جلسة';

  @override
  String reportsValueHours(String value) {
    return '$value ساعة';
  }

  @override
  String reportsValueSessions(String value) {
    return '$value جلسة';
  }

  @override
  String reportsValueDays(String value) {
    return '$value يوم';
  }

  @override
  String reportsValueMinutes(String value) {
    return '$value دقيقة';
  }

  @override
  String reportsNextTier(String value) {
    return 'التالي: $value';
  }

  @override
  String get reportsCompleted => 'مكتمل';

  @override
  String get reportsMaxMedal => 'وصلت إلى أعلى ميدالية';

  @override
  String get reportsStartJourney => 'ابدأ رحلتك';

  @override
  String reportsHoursFocusLabel(String hours) {
    return '$hours ساعة تركيز';
  }

  @override
  String reportsNextHoursRemaining(int next, String remaining) {
    return 'التالي: $next ساعة • باقي $remaining س';
  }

  @override
  String reportsBadgeHours(int tier) {
    return '$tier س';
  }

  @override
  String get reportsTier1 => 'مبتدئ';

  @override
  String get reportsTier2 => 'ملتزم';

  @override
  String get reportsTier3 => 'محترف';

  @override
  String get reportsTier4 => 'خبير';

  @override
  String get reportsTier5 => 'محنّك';

  @override
  String get reportsTier6 => 'أسطورة';

  @override
  String get reportsTier7 => 'الألف';

  @override
  String get reportsSessionHistory => 'سجل الجلسات';

  @override
  String get reportsSessionHistorySub =>
      'ابحث في كل جلساتك وصفِّها حسب الوسم والنوع';

  @override
  String get reportsYearReview => 'ملخص السنة';

  @override
  String get reportsYearReviewSub => 'أبرز أرقامك وأفضل أيامك خلال السنة';

  @override
  String get reportsSearchHint => 'ابحث باسم المهمة أو الوسم';

  @override
  String get reportsFilterFocus => 'تركيز';

  @override
  String get reportsFilterBreak => 'استراحة';

  @override
  String get reportsFilterUnfinished => 'غير مكتملة';

  @override
  String reportsSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جلسة',
      many: '$count جلسة',
      few: '$count جلسات',
      two: 'جلستان',
      one: 'جلسة واحدة',
      zero: 'لا جلسات',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoMatchingSessions => 'لا توجد جلسات مطابقة';

  @override
  String reportsSessionUnfinished(String time, int percent) {
    return '$time • غير مكتملة ($percent%)';
  }

  @override
  String reportsYearReviewNoSessions(int year) {
    return 'لا توجد جلسات في $year';
  }

  @override
  String reportsYouFocusedDuring(int year) {
    return 'ركّزت خلال $year';
  }

  @override
  String get reportsBestDay => 'أفضل يوم';

  @override
  String get reportsBusiestMonth => 'أنشط شهر';

  @override
  String get reportsFavoriteHour => 'ساعتك المفضلة';

  @override
  String get reportsTopTask => 'أكثر مهمة تركيزًا';

  @override
  String get reportsShareTitle => 'ملخص تركيزي';

  @override
  String get reportsChooseFormat => 'اختر الصيغة';

  @override
  String get reportsFormatText => 'نص';

  @override
  String get reportsFormatCsv => 'جدول CSV';

  @override
  String get reportsFormatImage => 'صورة للستوري';

  @override
  String get reportsWhatToInclude => 'ماذا تريد أن تضمّن؟';

  @override
  String get reportsItemSummary => 'الملخص العام';

  @override
  String get reportsItemTopTasks => 'أكثر المهام';

  @override
  String get reportsCsvHint =>
      'جدول بالأيام: التاريخ، دقائق التركيز، عدد الجلسات، المكتمل منها.';

  @override
  String get reportsStoryHint => 'بطاقة بمقاس القصص (9:16) جاهزة للمشاركة.';

  @override
  String get reportsHideNames => 'إخفاء أسماء المهام';

  @override
  String get reportsHideNamesHint => 'أسماء المهام قد تكون شخصية';

  @override
  String get reportsShareTextButton => 'مشاركة النص';

  @override
  String get reportsShareCsvButton => 'مشاركة الجدول';

  @override
  String get reportsPreviewStory => 'معاينة القصة';

  @override
  String get reportsShareImage => 'مشاركة الصورة';

  @override
  String get reportsImageFailed => 'تعذّر إنشاء الصورة';

  @override
  String reportsShareTotalFocus(String duration) {
    return 'إجمالي وقت التركيز: $duration';
  }

  @override
  String reportsShareCompleted(int count) {
    return 'الجلسات المكتملة: $count';
  }

  @override
  String reportsShareFocusDays(int count) {
    return 'أيام التركيز: $count';
  }

  @override
  String reportsShareScore(int score) {
    return 'درجة التركيز (آخر 30 يومًا): $score/100';
  }

  @override
  String reportsShareCurrentStreak(String days) {
    return 'السلسلة الحالية: $days';
  }

  @override
  String reportsShareLongestStreak(String days) {
    return 'أطول سلسلة: $days';
  }

  @override
  String reportsShareHours(String hours) {
    return 'ساعات التركيز: $hours ساعة';
  }

  @override
  String reportsShareTopTasks(String tasks) {
    return 'أكثر المهام تركيزًا: $tasks';
  }

  @override
  String get reportsStoryHoursLabel => 'ساعة تركيز';

  @override
  String get reportsStoryTopTask => 'أكثر ما ركّزت عليه';

  @override
  String get reportsStorySessions => 'جلسة';

  @override
  String get reportsTotalLabel => 'الإجمالي';

  @override
  String get reportsHourOfDay => 'الساعة من اليوم';

  @override
  String get reportsTrendByHour => 'وقت التركيز حسب ساعات اليوم';

  @override
  String get reportsTrendByWeekday => 'وقت التركيز حسب أيام الأسبوع';

  @override
  String get reportsTrendByDate => 'وقت التركيز حسب أيام الشهر';

  @override
  String get reportsTapForDetails => 'اضغط على عمود لرؤية التفاصيل';

  @override
  String get reportsRangeWeek => 'آخر 7 أيام';

  @override
  String get reportsRangeYear => 'آخر سنة';

  @override
  String get reportsRangeAll => 'كل الوقت';

  @override
  String get reportsTaskFilter => 'المهمة';

  @override
  String get reportsPeriodFilter => 'الفترة';

  @override
  String get reportsAnalysisHighlights => 'أرقام الفترة';

  @override
  String get reportsHlSessions => 'الجلسات';

  @override
  String get reportsHlAvgSession => 'متوسط الجلسة';

  @override
  String get reportsHlAvgActiveDay => 'متوسط اليوم النشط';

  @override
  String get reportsHlCompletion => 'نسبة الإكمال';

  @override
  String get reportsDayParts => 'أوقات يومك';

  @override
  String get reportsPartNight => 'ليلًا (12 ص - 6 ص)';

  @override
  String get reportsPartMorning => 'صباحًا (6 ص - 12 م)';

  @override
  String get reportsPartAfternoon => 'بعد الظهر (12 م - 6 م)';

  @override
  String get reportsPartEvening => 'مساءً (6 م - 12 ص)';

  @override
  String get reportsModeHoursHint =>
      'كل عمود يمثّل ساعة من اليوم، ويعرض مجموع تركيزك فيها.';

  @override
  String get reportsModeDaysHint =>
      'كل شريط يمثّل يومًا من أيام الأسبوع، ويعرض مجموع تركيزك فيه.';

  @override
  String get reportsModeGridHint =>
      'الصفوف أيام الأسبوع والأعمدة ساعات اليوم. كلما كان اللون أغمق زاد تركيزك.';

  @override
  String get reportsTapCellHint => 'اضغط على خلية لرؤية التفاصيل';

  @override
  String reportsReadoutHour(String from, String to, String duration) {
    return '$from - $to: $duration';
  }

  @override
  String reportsReadoutCell(
    String day,
    String from,
    String to,
    String duration,
  ) {
    return '$day • $from - $to: $duration';
  }

  @override
  String reportsReadoutDay(String day, String duration) {
    return '$day: $duration';
  }

  @override
  String get reportsPeakBadge => 'الذروة';

  @override
  String reportsShareOfFocus(int percent) {
    return '$percent% من تركيزك';
  }

  @override
  String get reportsFormatFile => 'ملف';

  @override
  String get reportsImageSize => 'حجم الصورة';

  @override
  String get reportsSizeStory => 'قصة 9:16';

  @override
  String get reportsSizePost => 'منشور 4:5';

  @override
  String get reportsFileHint =>
      'ملف CSV بصف لكل يوم: التاريخ، ثم أعمدة حسب ما تختاره.';

  @override
  String get reportsImageHint => 'صورة جاهزة للمشاركة تُبنى من اختيارك.';

  @override
  String get reportsShareFileButton => 'مشاركة الملف';

  @override
  String get reportsPreviewImage => 'معاينة الصورة';

  @override
  String get reportsImageTopTasks => 'أكثر المهام تركيزًا';

  @override
  String get reportsAchievementsInfoTitle => 'كيف تعمل الإنجازات؟';

  @override
  String reportsAchievementsInfoBody(
    int hours,
    int sessions,
    int streak,
    int goalStreak,
    int minutes,
  ) {
    return 'لكل إنجاز عدّة مستويات تُفتح تدريجيًا بحسب نشاطك الكلي منذ بدايتك، وليس لفترة محددة. يُحسب تقدّمك تلقائيًا، وكل مستوى جديد يفتح الذي بعده. أعلى ما يمكنك الوصول إليه: $hours ساعة تركيز، و$sessions جلسة مكتملة، وسلسلة $streak يومًا، وسلسلة هدف $goalStreak يومًا، وجلسة واحدة بطول $minutes دقيقة.';
  }

  @override
  String reportsTopLevel(String value) {
    return 'أعلى مستوى: $value';
  }

  @override
  String get reportsMedals => 'الميداليات';

  @override
  String reportsShareGoalDays(int days, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'حققت هدفك اليومي في $days يوم ($percent%)',
      many: 'حققت هدفك اليومي في $days يومًا ($percent%)',
      few: 'حققت هدفك اليومي في $days أيام ($percent%)',
      two: 'حققت هدفك اليومي في يومين ($percent%)',
      one: 'حققت هدفك اليومي في يوم واحد ($percent%)',
      zero: 'لم تحقق هدفك اليومي في أي يوم ($percent%)',
    );
    return '$_temp0';
  }

  @override
  String reportsGoalDaysRatio(int days, int total) {
    return '$days من $total';
  }

  @override
  String get reportsWeeklyGoalTitle => 'الهدف الأسبوعي';

  @override
  String get reportsSetWeeklyGoalCta => 'حدّد هدفًا أسبوعيًا لتتابع تقدّمك';

  @override
  String get reportsSetGoalButton => 'تحديد الهدف';

  @override
  String reportsWeeklyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم',
      many: 'باقي $count يومًا',
      few: 'باقي $count أيام',
      two: 'باقي يومان',
      one: 'باقي يوم واحد',
      zero: 'آخر يوم في الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get reportsWeeklyOnTrack => 'أنت على المسار الصحيح';

  @override
  String get reportsWeeklyBehind =>
      'متأخر قليلًا عن الوتيرة، لكن لا يزال بإمكانك اللحاق';

  @override
  String get reportsWeeklyDone => 'حققت هدف هذا الأسبوع';

  @override
  String get reportsWeeklyGoalDialogTitle => 'الهدف الأسبوعي';

  @override
  String reportsHoursPerWeek(int hours) {
    return '$hours ساعة في الأسبوع';
  }

  @override
  String get reportsSave => 'حفظ';

  @override
  String get reportsCancel => 'إلغاء';

  @override
  String get reportsWeeklyReminderToggle => 'تذكير بتقرير الأسبوع';

  @override
  String get reportsWeeklyReminderHint => 'إشعار كل أسبوع لتراجع تقريرك';

  @override
  String get reportsWeeklyNotifTitle => 'تقريرك الأسبوعي جاهز';

  @override
  String get reportsWeeklyNotifBody => 'شاهد كيف كان أسبوعك';

  @override
  String get reportsLastWeek => 'الأسبوع الماضي';

  @override
  String get reportsVsWeekBefore => 'مقارنة بالأسبوع الذي قبله';

  @override
  String reportsReviewBestDay(String day, String duration) {
    return 'أفضل يوم: $day ($duration)';
  }

  @override
  String get reportsReviewNoActivity => 'لا يوجد نشاط في الأسبوع الماضي';

  @override
  String get reportsShareWeek => 'مشاركة ملخص الأسبوع';

  @override
  String get exitConfirmTitle => 'هل تريد مغادرة ميرو فوكس؟';

  @override
  String get exitConfirmBodyRunning =>
      'جلسة التركيز ما زالت جارية. عند المغادرة سيستمر المؤقت في العد وتبقى النافذة العائمة على شاشتك.';

  @override
  String get exitConfirmBodyIdle => 'هل تريد إغلاق التطبيق؟';

  @override
  String get exitConfirmKeepRunning => 'متابعة التركيز';

  @override
  String get exitConfirmExit => 'خروج';

  @override
  String get exitConfirmStay => 'بقاء';

  @override
  String get timerNotificationPaused => 'متوقف مؤقتًا';

  @override
  String get timerChannelName => 'مؤقت التركيز';

  @override
  String get timerChannelDescription => 'يبقي مؤقت التركيز يعمل في الخلفية.';

  @override
  String timerNotificationEndsAt(String time) {
    return 'ينتهي عند $time';
  }

  @override
  String get aboutDeveloperRole =>
      'مهندس برمجيات ومطوّر تطبيقات موبايل (Android وFlutter)';

  @override
  String get aboutLegalTitle => 'الخصوصية والشروط';

  @override
  String get aboutPrivacyTitle => 'سياسة الخصوصية';

  @override
  String get aboutPrivacyHint => 'كيف تبقى بياناتك على جهازك';

  @override
  String get aboutTermsTitle => 'شروط الاستخدام';

  @override
  String get aboutTermsHint => 'قواعد استخدام التطبيق';

  @override
  String get languageArabicNative => 'العربية';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get settingsBackupSection => 'النسخ الاحتياطي والاستعادة';

  @override
  String get settingsBackupIntro =>
      'احتفظ بنسخة من بياناتك في مجلد تختاره. ينشئ التطبيق نسخاً تلقائية بعد التغييرات ويحتفظ بأحدث 3 نسخ.';

  @override
  String get backupFolderNone => 'لم يتم اختيار مجلد';

  @override
  String get backupFolderNeedsAccess =>
      'انتهت صلاحية الوصول إلى المجلد. اختره مرة أخرى.';

  @override
  String get backupFolderTapHint => 'اضغط لاختيار مجلد';

  @override
  String get backupFolderChangeHint => 'اضغط لتغيير المجلد';

  @override
  String backupLastBackupAt(String time) {
    return 'آخر نسخة احتياطية: $time';
  }

  @override
  String get backupNeverBackedUp => 'لم تُحفظ أي نسخة احتياطية بعد';

  @override
  String get backupNow => 'انسخ الآن';

  @override
  String get backupNowInProgress => 'جارٍ حفظ النسخة…';

  @override
  String get backupRestore => 'استعادة نسخة احتياطية';

  @override
  String get backupRestoreInProgress => 'جارٍ الاستعادة…';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية';

  @override
  String get backupRestoreSuccess => 'تمت استعادة النسخة الاحتياطية';

  @override
  String get backupRestoreTitle => 'هل تريد استعادة هذه النسخة؟';

  @override
  String get backupRestoreBody =>
      'سيستبدل هذا بياناتك الحالية بمحتوى هذه النسخة الاحتياطية.';

  @override
  String backupPreviewCreated(String time) {
    return 'أُنشئت: $time';
  }

  @override
  String backupPreviewKind(String kind) {
    return 'النوع: $kind';
  }

  @override
  String backupPreviewAppVersion(String version) {
    return 'إصدار التطبيق: $version';
  }

  @override
  String get backupKindManual => 'يدوية';

  @override
  String get backupKindAutomatic => 'تلقائية';

  @override
  String get backupKindSafety => 'أمان';

  @override
  String backupPreviewSessions(int count) {
    return 'جلسات التركيز: $count';
  }

  @override
  String backupPreviewTasks(int count) {
    return 'المهام: $count';
  }

  @override
  String backupPreviewSubjects(int count) {
    return 'المهام الثابتة: $count';
  }

  @override
  String backupPreviewHabits(int count) {
    return 'العادات: $count';
  }

  @override
  String backupPreviewReminders(int count) {
    return 'التذكيرات: $count';
  }

  @override
  String backupPreviewGoals(int count) {
    return 'الأهداف: $count';
  }

  @override
  String get backupRestoreSafetyNote =>
      'ستُحفظ نسخة أمان من بياناتك الحالية في مجلد النسخ الاحتياطي أولاً.';

  @override
  String get backupRestoreConfirm => 'استعادة';

  @override
  String get backupErrorFolderNotSelected => 'اختر مجلد النسخ الاحتياطي أولاً.';

  @override
  String get backupErrorFolderAccessLost =>
      'لم يعد التطبيق يستطيع الوصول إلى مجلد النسخ الاحتياطي. اختره مرة أخرى.';

  @override
  String get backupErrorStorage => 'تعذّر الوصول إلى التخزين. حاول مرة أخرى.';

  @override
  String get backupErrorInvalidFile =>
      'هذا الملف ليس نسخة احتياطية صالحة لـ Mero Focus.';

  @override
  String get backupErrorNewerVersion =>
      'أُنشئت هذه النسخة بإصدار أحدث من التطبيق. حدّث التطبيق ثم حاول مرة أخرى.';

  @override
  String get backupErrorDamaged => 'ملف النسخة الاحتياطية تالف أو غير مكتمل.';

  @override
  String get backupErrorRestoreFailed =>
      'تعذّرت استعادة هذه النسخة. حاول مرة أخرى.';

  @override
  String get backupErrorBackupFailed =>
      'تعذّر حفظ النسخة الاحتياطية. تأكد من أن المجلد متاح وفيه مساحة كافية.';

  @override
  String get taskMakeFixed => 'تثبيت كمهمة ثابتة';

  @override
  String get taskRemoveFixed => 'إزالة من المهام الثابتة';
}
