// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navTasks => 'المهام';

  @override
  String get navRewards => 'المكافآت';

  @override
  String get navCoach => 'المساعد';

  @override
  String get navStats => 'الإحصائيات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get somethingWrong => 'حدث خطأ ما.';

  @override
  String get quadrantDoFirst => 'افعلها أولاً';

  @override
  String get quadrantSchedule => 'جدولة';

  @override
  String get quadrantDelegate => 'تفويض';

  @override
  String get quadrantEliminate => 'إلغاء';

  @override
  String get quadrantDoFirstSub => 'مهم وعاجل';

  @override
  String get quadrantScheduleSub => 'مهم · غير عاجل';

  @override
  String get quadrantDelegateSub => 'غير مهم · عاجل';

  @override
  String get quadrantEliminateSub => 'غير مهم · غير عاجل';

  @override
  String get myTasks => 'مهامي';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get nothingHereTitle => 'لا شيء هنا بعد';

  @override
  String nothingHereMessage(String quadrant) {
    return 'أضِف أول مهمة «$quadrant» وابدأ بكسب النقاط.';
  }

  @override
  String pointsEarned(int points) {
    return '🎉 +$points نقطة! أحسنت.';
  }

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get titleLabel => 'العنوان';

  @override
  String get titleHint => 'ما الذي يجب إنجازه؟';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get quadrantLabel => 'الرُّبع';

  @override
  String get pointsLabel => 'النقاط';

  @override
  String get titleRequired => 'العنوان مطلوب';

  @override
  String get addDeadline => 'إضافة موعد نهائي (اختياري)';

  @override
  String get clearDeadline => 'مسح الموعد النهائي';

  @override
  String get createTask => 'إنشاء مهمة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get couldNotSaveTask => 'تعذّر حفظ المهمة';

  @override
  String get copiedToClipboard => 'تم النسخ إلى الحافظة';

  @override
  String get remindersLabel => 'التذكيرات';

  @override
  String get reminderDefaultNote =>
      'سيتم تذكيرك دائمًا قبل الموعد النهائي بساعة. أضف حتى 3 تذكيرات أخرى.';

  @override
  String get reminderNeedsDeadline => 'حدّد موعدًا نهائيًا لإضافة التذكيرات.';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get removeReminder => 'إزالة التذكير';

  @override
  String get maxRemindersReached => 'يمكنك إضافة 3 تذكيرات مخصّصة كحد أقصى.';

  @override
  String get reminderOutOfRange =>
      'اختر وقتًا في المستقبل وقبل الموعد النهائي.';

  @override
  String get deadlineInPast => 'يجب أن يكون الموعد النهائي في المستقبل.';

  @override
  String get task => 'مهمة';

  @override
  String completeWithPoints(int points) {
    return 'إكمال  ·  +$points';
  }

  @override
  String get moveToQuadrant => 'نقل إلى رُبع';

  @override
  String get completed => 'مكتملة';

  @override
  String get noDeadline => 'بدون موعد نهائي';

  @override
  String get overdue => 'متأخرة';

  @override
  String get deleteTaskTitle => 'حذف المهمة؟';

  @override
  String get deleteTaskMessage => 'لا يمكن التراجع عن هذا. لن تتغيّر النقاط.';

  @override
  String get taskNoLongerExists => 'لم تعد هذه المهمة موجودة.';

  @override
  String pointsBang(int points) {
    return '🎉 +$points نقطة!';
  }

  @override
  String get rewards => 'المكافآت';

  @override
  String get newReward => 'مكافأة جديدة';

  @override
  String get redemptionHistory => 'سجل الاستبدال';

  @override
  String get yourBalance => 'رصيدك';

  @override
  String pointsValue(int points) {
    return '$points نقطة';
  }

  @override
  String get noRewardsTitle => 'لا مكافآت بعد';

  @override
  String get noRewardsMessage => 'أنشئ مكافآت لتدلّل نفسك عند جمع نقاط كافية.';

  @override
  String get redeem => 'استبدال';

  @override
  String needMore(int points) {
    return 'تحتاج $points أكثر';
  }

  @override
  String rewardRedeemed(String name) {
    return 'استمتع! تم استبدال «$name».';
  }

  @override
  String get deleteRewardTitle => 'حذف المكافأة؟';

  @override
  String deleteRewardMessage(String name) {
    return 'سيؤدي هذا إلى حذف «$name».';
  }

  @override
  String get editReward => 'تعديل المكافأة';

  @override
  String get rewardName => 'اسم المكافأة';

  @override
  String get rewardNameHint => 'مثال: ليلة أفلام';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get cost => 'التكلفة';

  @override
  String costValue(int cost) {
    return '$cost نقطة';
  }

  @override
  String get createReward => 'إنشاء مكافأة';

  @override
  String get couldNotSaveReward => 'تعذّر حفظ المكافأة';

  @override
  String get noRedemptionsTitle => 'لا عمليات استبدال بعد';

  @override
  String get noRedemptionsMessage => 'بعد استبدال مكافأة ستظهر هنا.';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get dayStreak => 'أيام متتالية';

  @override
  String get bestStreak => 'أفضل تتابع';

  @override
  String get doneThisWeek => 'المُنجز هذا الأسبوع';

  @override
  String get pointsThisWeekLabel => 'نقاط هذا الأسبوع';

  @override
  String get completedLast7Days => 'المُكتمل في آخر 7 أيام';

  @override
  String get quadrantDistribution => 'توزيع الأرباع';

  @override
  String get distributionEmpty => 'أكمل المهام لرؤية التوزيع.';

  @override
  String get aiCoach => 'مساعد الذكاء الاصطناعي';

  @override
  String get newConversation => 'محادثة جديدة';

  @override
  String get setupCoachTitle => 'قم بإعداد مساعدك الذكي';

  @override
  String get setupCoachMessage =>
      'أضِف مزوّد ذكاء اصطناعي ومفتاح API في الإعدادات لبدء المحادثة حول مهامك.';

  @override
  String get askAnythingTitle => 'اسألني أي شيء';

  @override
  String get askAnythingMessage =>
      'يمكنني تخطيط يومك وإدارة المهام — مثل: «أضِف ‹شراء الحليب› إلى افعلها أولاً، 5 نقاط»، «انقل التقرير إلى الجدولة»، أو «احذف مهمة النادي».';

  @override
  String get askCoachHint => 'اسأل مساعدك…';

  @override
  String get appearance => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get apiKey => 'مفتاح API';

  @override
  String aiConfigured(String provider) {
    return 'تم إعداد $provider';
  }

  @override
  String get notConfigured => 'غير مُعدّ';

  @override
  String get dataSection => 'البيانات';

  @override
  String get exportData => 'تصدير البيانات';

  @override
  String get exportDataDesc =>
      'احفظ ملف نسخة احتياطية لكل المهام والمكافآت والتقدم';

  @override
  String get importData => 'استيراد البيانات';

  @override
  String get importDataDesc => 'استعد كل شيء من ملف نسخة احتياطية';

  @override
  String get importWarning =>
      'سيؤدي هذا إلى استبدال جميع المهام والمكافآت والتقدم الحالي بالنسخة الاحتياطية. لا يمكن التراجع. هل تريد المتابعة؟';

  @override
  String get importSuccess => 'تمت استعادة البيانات من النسخة الاحتياطية';

  @override
  String get help => 'المساعدة';

  @override
  String get replayTutorial => 'إعادة الشرح';

  @override
  String get aboutTagline => 'Antimager · Carpe Diem';

  @override
  String get langEnglish => 'English';

  @override
  String get langIndonesian => 'Bahasa Indonesia';

  @override
  String get langMandarin => '中文';

  @override
  String get langJapanese => '日本語';

  @override
  String get langArabic => 'العربية';

  @override
  String get provider => 'المزوّد';

  @override
  String get model => 'النموذج';

  @override
  String get apiKeyHint => 'الصق مفتاحك السري';

  @override
  String get apiKeyNote =>
      'يُخزَّن مفتاحك مشفّرًا على هذا الجهاز ويُرسَل فقط إلى مزوّد الذكاء الاصطناعي الذي تختاره.';

  @override
  String get removeAiConfig => 'إزالة إعداد الذكاء الاصطناعي';

  @override
  String get enterApiKey => 'الرجاء إدخال مفتاح API';

  @override
  String get aiConfiguredToast => 'تم إعداد المساعد الذكي';

  @override
  String get aiConfigRemoved => 'تمت إزالة إعداد الذكاء الاصطناعي';

  @override
  String get addApiKey => 'إضافة مفتاح API';

  @override
  String get editApiKey => 'تعديل مفتاح API';

  @override
  String get apiKeyLabel => 'التسمية';

  @override
  String get apiKeyLabelHint => 'مثال: OpenAI الشخصي';

  @override
  String get apiKeySaved => 'تم حفظ مفتاح API';

  @override
  String get testConnection => 'اختبار الاتصال';

  @override
  String get testingConnection => 'جارٍ الاختبار…';

  @override
  String get apiKeyValid => 'تم الاتصال بنجاح — المفتاح يعمل';

  @override
  String get apiKeyDeleted => 'تم حذف مفتاح API';

  @override
  String get savedApiKeys => 'مفاتيح API المحفوظة';

  @override
  String get noApiKeysTitle => 'لا توجد مفاتيح API بعد';

  @override
  String get noApiKeysMessage => 'أضف مفتاح API لبدء استخدام المساعد الذكي.';

  @override
  String get activeConfiguration => 'الإعداد النشط';

  @override
  String get activeKey => 'نشط';

  @override
  String keySelected(String name) {
    return 'يتم الآن استخدام $name';
  }

  @override
  String get deleteApiKeyTitle => 'حذف مفتاح API';

  @override
  String deleteApiKeyMessage(String name) {
    return 'حذف \"$name\"؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get removeAllKeysMessage =>
      'سيؤدي هذا إلى إزالة جميع مفاتيح API المحفوظة من هذا الجهاز.';

  @override
  String get tourSummaryTitle => 'النقاط والتتابع';

  @override
  String get tourSummaryBody =>
      'اكسب النقاط بإكمال المهام وحافظ على تتابعك اليومي.';

  @override
  String get tourQuadrantsTitle => 'مصفوفة أيزنهاور';

  @override
  String get tourQuadrantsBody =>
      'صنّف المهام في أربعة أرباع لتعرف دائمًا ما يجب فعله أولًا.';

  @override
  String get tourAddTitle => 'إضافة مهمة';

  @override
  String get tourAddBody =>
      'اضغط هنا لإنشاء مهمة وتحديد ربعها ونقاطها وموعدها النهائي وتذكيراتها المخصّصة.';

  @override
  String get tourNavTitle => 'استكشف كل شيء';

  @override
  String get tourNavBody =>
      'بدّل بين المهام والمكافآت والمساعد الذكي والإحصاءات والإعدادات.';

  @override
  String get tourRewardsTitle => 'كافئ نفسك';

  @override
  String get tourRewardsBody =>
      'أنفق النقاط التي تكسبها على مكافآت مخصّصة تنشئها هنا.';

  @override
  String get tourAssistantTitle => 'مساعدك الذكي';

  @override
  String get tourAssistantBody =>
      'تحدّث لتخطيط يومك: إنشاء المهام والمكافآت وتعديلها وحذفها، والسؤال عن نقاطك وسلسلتك وإحصاءاتك.';

  @override
  String get tourStatsTitle => 'تابع تقدّمك';

  @override
  String get tourStatsBody =>
      'اطّلع على سلاسل إنجازك وإكمالك الأسبوعي وتوزيع مهامك.';

  @override
  String get skip => 'تخطّي';

  @override
  String get next => 'التالي';

  @override
  String get letsGo => 'لنبدأ!';

  @override
  String get onboard1Title => 'رتّب الأولويات بمصفوفة آيزنهاور';

  @override
  String get onboard1Body =>
      'صنّف المهام إلى أربعة أرباع — افعلها أولاً، جدولة، تفويض، إلغاء — لتعرف دائمًا الأهم.';

  @override
  String get onboard2Title => 'اكسب النقاط وتجنّب الخصم';

  @override
  String get onboard2Body =>
      'أكمل المهمة لتكسب نقاطها. إذا فاتك الموعد النهائي تخسر نصفها — فالتزم بالخطة!';

  @override
  String get onboard3Title => 'كافئ نفسك';

  @override
  String get onboard3Body =>
      'أنشئ مكافآت مخصّصة واستبدلها بالنقاط التي تجمعها. الإنتاجية يجب أن تكون ممتعة.';

  @override
  String get onboard4Title => 'تعرّف على مساعدك الذكي';

  @override
  String get onboard4Body =>
      'أضِف مفتاح API في الإعدادات واسأل المساعد عمّا تفعله تاليًا بناءً على مهامك الحقيقية.';

  @override
  String get dropToMove => 'Drop on a quadrant to move';

  @override
  String movedToQuadrant(String quadrant) {
    return 'Moved to $quadrant';
  }

  @override
  String get recurrenceLabel => 'Repeat';

  @override
  String get recurrenceNone => 'Don\'t repeat';

  @override
  String get recurrenceDaily => 'Daily';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get recurringNote =>
      'When completed, the next occurrence is created automatically.';

  @override
  String get subtasksLabel => 'Checklist';

  @override
  String get addSubtask => 'Add item';

  @override
  String get subtaskHint => 'Checklist item';

  @override
  String get removeSubtask => 'Remove item';

  @override
  String subtaskProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get searchAndFilter => 'Search & filter';

  @override
  String get searchTasksHint => 'Search tasks…';

  @override
  String get noMatchingTasks => 'No matching tasks';

  @override
  String get noMatchingTasksHint => 'Try a different search term or filter.';

  @override
  String get sortLabel => 'Sort by';

  @override
  String get sortDeadline => 'Deadline';

  @override
  String get sortPoints => 'Points';

  @override
  String get sortRecent => 'Newest';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'All';

  @override
  String get statusActiveLabel => 'Active';

  @override
  String get statusCompletedLabel => 'Completed';

  @override
  String get statusArchivedLabel => 'Archived';

  @override
  String levelTitle(int level) {
    return 'Level $level';
  }

  @override
  String levelProgress(int points, int target, int next) {
    return '$points / $target pts to level $next';
  }

  @override
  String get maxLevelReached => 'Max level reached!';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementUnlocked => 'Achievement unlocked!';

  @override
  String get achievementLocked => 'Locked';

  @override
  String achievementsProgress(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get achFirstTaskName => 'First step';

  @override
  String get achFirstTaskDesc => 'Complete your first task.';

  @override
  String get achTenTasksName => 'Getting things done';

  @override
  String get achTenTasksDesc => 'Complete 10 tasks.';

  @override
  String get achFiftyTasksName => 'Productivity machine';

  @override
  String get achFiftyTasksDesc => 'Complete 50 tasks.';

  @override
  String get achHundredTasksName => 'Centurion';

  @override
  String get achHundredTasksDesc => 'Complete 100 tasks.';

  @override
  String get achStreak3Name => 'On a roll';

  @override
  String get achStreak3Desc => 'Reach a 3-day streak.';

  @override
  String get achStreak7Name => 'Unstoppable';

  @override
  String get achStreak7Desc => 'Reach a 7-day streak.';

  @override
  String get achStreak30Name => 'Habit master';

  @override
  String get achStreak30Desc => 'Reach a 30-day streak.';

  @override
  String get achPoints500Name => 'Point collector';

  @override
  String get achPoints500Desc => 'Earn 500 total points.';

  @override
  String get achPoints1000Name => 'Point hoarder';

  @override
  String get achPoints1000Desc => 'Earn 1000 total points.';
}
