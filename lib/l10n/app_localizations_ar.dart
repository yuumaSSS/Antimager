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
  String get navTracker => 'المتتبع';

  @override
  String get newTracker => 'متتبع جديد';

  @override
  String get editTracker => 'تعديل المتتبع';

  @override
  String get noTrackersTitle => 'لا توجد متتبعات بعد';

  @override
  String get noTrackersMessage =>
      'أنشئ متتبعًا لمتابعة تقدمك نحو هدف — الفصول المدروسة، العناصر المجموعة، أي شيء لا تريد أن تفقد متابعته.';

  @override
  String get trackerTitleHint => 'مثل: قراءة كتاب الأحياء';

  @override
  String get trackerCategoryLabel => 'الفئة';

  @override
  String get trackerCategoryStudy => 'دراسة';

  @override
  String get trackerCategoryGaming => 'ألعاب';

  @override
  String get trackerCategoryFitness => 'لياقة';

  @override
  String get trackerCategoryWork => 'عمل';

  @override
  String get trackerCategoryOther => 'أخرى';

  @override
  String get trackerTargetLabel => 'الهدف';

  @override
  String get trackerTargetHint => 'اختياري';

  @override
  String get trackerUnitLabel => 'الوحدة';

  @override
  String get trackerUnitHint => 'مثل: فصول';

  @override
  String get trackerStartValueLabel => 'القيمة الابتدائية';

  @override
  String get trackerStartValueHint => 'أنجزت بعضه؟ اختياري';

  @override
  String get trackerNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get trackerLogProgress => 'تسجيل التقدم';

  @override
  String get trackerAddProgress => 'إضافة تقدم';

  @override
  String get trackerEntryNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get trackerEnterAmount => 'أدخل قيمة لتسجيلها.';

  @override
  String get trackerDetailTitle => 'المتتبع';

  @override
  String get trackerNotFoundTitle => 'المتتبع غير موجود';

  @override
  String get trackerNotFoundMessage => 'ربما تم حذف هذا المتتبع.';

  @override
  String get deleteTrackerTitle => 'حذف المتتبع؟';

  @override
  String deleteTrackerMessage(String title) {
    return 'سيتم حذف \"$title\" وسجل تقدمه نهائيًا.';
  }

  @override
  String get trackerNoEntriesTitle => 'لا يوجد تقدم بعد';

  @override
  String get trackerNoEntriesMessage =>
      'اضغط على «تسجيل التقدم» لتسجيل خطوتك الأولى.';

  @override
  String get trackerHistory => 'السجل';

  @override
  String trackerProgressOf(String current, String target) {
    return '$current من $target';
  }

  @override
  String trackerRemaining(String amount) {
    return 'بقي $amount';
  }

  @override
  String get trackerComplete => 'اكتمل كل شيء! 🎉';

  @override
  String get trackerItemsLabel => 'قائمة المهام';

  @override
  String get trackerItemHint => 'أضف خطوة…';

  @override
  String get trackerAddItem => 'إضافة عنصر';

  @override
  String get trackerRemoveItem => 'إزالة العنصر';

  @override
  String get trackerNoItemsMessage =>
      'أضف بعض عناصر القائمة لتتبّع هذا الهدف خطوة بخطوة.';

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
  String rewardDeleted(String name) {
    return 'تم حذف «$name».';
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
  String get pointsUnit => 'نقطة';

  @override
  String costRange(int min, int max) {
    return 'أدخل $min–$max نقطة';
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
  String get planDoneThisWeekLabel => 'كتل الخطة المنجزة';

  @override
  String get pointsThisWeekLabel => 'نقاط هذا الأسبوع';

  @override
  String get planCompletedLast7Days => 'كتل الخطة المنجزة في آخر 7 أيام';

  @override
  String get planWeekCompletionTitle => 'إنجاز الخطة الأسبوعي';

  @override
  String planWeekRatio(int done, int total) {
    return 'أُنجز $done من $total كتلة هذا الأسبوع';
  }

  @override
  String get planWeekEmpty => 'خطّط أيامك لترى تقدمك الأسبوعي هنا.';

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
  String get stopGenerating => 'إيقاف';

  @override
  String get chatSuggestPlan => 'خطّط ليومي';

  @override
  String get chatSuggestProgress => 'كيف أبلي؟';

  @override
  String get chatSuggestPrioritize => 'علام يجب أن أركّز؟';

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
  String get exportChooseMethod => 'كيف تريد التصدير؟';

  @override
  String get saveToDevice => 'حفظ على الجهاز';

  @override
  String get saveToDeviceDesc => 'اختر مجلدًا على هذا الجهاز';

  @override
  String get shareBackup => 'مشاركة';

  @override
  String get shareBackupDesc => 'إرسال إلى تطبيق آخر (Drive، البريد، …)';

  @override
  String exportSavedTo(String path) {
    return 'تم حفظ النسخة الاحتياطية في $path';
  }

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
      'نتيجتك بلمحة: إجمالي نقاطك ومستواك. تكسب نقاطًا كلما أكملت مهمة. سلسلة أيامك (الشعلة) موجودة في تبويب الخطة اليومية — وتنمو كل يوم تُنجز فيه 90% على الأقل من خطتك، فحافظ على استمرارها!';

  @override
  String get tourQuadrantsTitle => 'مصفوفة أيزنهاور';

  @override
  String get tourQuadrantsBody =>
      'تُوزَّع مهامك على أربعة أرباع حسب الأهمية والإلحاح: نفِّذ أولًا، جدوِل، فوِّض، احذف. اضغط على ربع لفتح مهامه، واضغط مطوّلًا على مهمة واسحبها لنقلها إلى ربع آخر.';

  @override
  String get tourAddTitle => 'إضافة مهمة';

  @override
  String get tourAddBody =>
      'اضغط + لإنشاء مهمة: اختر ربعها، وحدّد قيمتها بالنقاط (1–10) وموعدًا نهائيًا اختياريًا، واجعلها تتكرر يوميًا/أسبوعيًا/شهريًا، وأضف قائمة تحقق أو تذكيرات إضافية. لاحقًا، افتح المهمة واضغط \"إكمال\" لتكسب نقاطها.';

  @override
  String get tourOrganizeTitle => 'البحث والتنظيم';

  @override
  String get tourOrganizeBody =>
      'اضغط أيقونة التقويم لعرض جدول أعمال يجمع المهام حسب موعدها (متأخرة، اليوم، هذا الأسبوع…)، أو أيقونة البحث للبحث وتصفية الحالة وفرز المهام.';

  @override
  String get tourNavTitle => 'استكشف كل شيء';

  @override
  String get tourNavBody =>
      'هذه القائمة الرئيسية — مرِّر العجلة للتنقل بين المهام والخطة اليومية والمكافآت والمساعد الذكي والإحصاءات والمتتبع والإعدادات. العنصر في المنتصف هو الشاشة التي أنت فيها.';

  @override
  String get tourPlanTitle => 'خطط ليومك';

  @override
  String get tourPlanBody =>
      'أنشئ جدولاً بكتل زمنية لأي يوم: اضغط + لإضافة كتلة بوقت بداية/نهاية ولون وملاحظة، مع تذكير قبل 10 دقائق من بدايتها. كرّر الكتلة كعادة، أو ثبّتها على مكان في الخريطة، أو أرفق رابطًا. اضغط على الكتلة للتعديل أو الحذف، واضغط مرتين لفتح رابطها، واضغط مطولاً لفتح مكانها في خرائط Google.';

  @override
  String get tourRewardsTitle => 'كافئ نفسك';

  @override
  String get tourRewardsBody =>
      'حوِّل النقاط إلى حافز: اضغط + لإنشاء مكافأة وتحديد تكلفتها. عندما تجمع نقاطًا كافية استبدلها هنا — يظهر رصيدك في الأعلى ويُحفظ سجل الاستبدالات.';

  @override
  String get tourAssistantTitle => 'مساعدك الذكي';

  @override
  String get tourAssistantBody =>
      'تحدّث بلغة عادية لإنجاز الكثير: يمكنه إنشاء المهام وتعديلها وإكمالها وحذفها، وبناء خطتك اليومية وعاداتك، وإدارة المكافآت واستبدالها، والإجابة عن أسئلة نقاطك وسلسلتك وإحصاءاتك. أضف مفتاح API الخاص بك في الإعدادات لتفعيله.';

  @override
  String get tourStatsTitle => 'تابع تقدّمك';

  @override
  String get tourStatsBody =>
      'اطّلع على الصورة الأكبر: مستواك ورتبتك، والإنجازات المفتوحة، وسلسلتك الحالية والأطول، وكتل الخطة المنجزة يوميًا هذا الأسبوع مع إنجاز الخطة الأسبوعي، إضافة إلى النقاط المكتسبة من المهام. يمكنك أيضًا شراء تجميد السلسلة هنا لحمايتها.';

  @override
  String get tourTrackerTitle => 'متتبعات التقدم';

  @override
  String get tourTrackerBody =>
      'قسّم الأهداف طويلة المدى إلى قائمة محطات وعلّمها واحدة تلو الأخرى — مثل طالب يعلّم الفصول أو خطوات مشروع. يعرض كل متتبع عدد العناصر المنجزة.';

  @override
  String get tourTrackerAddTitle => 'أنشئ متتبعًا';

  @override
  String get tourTrackerAddBody =>
      'اضغط + لإضافة متتبع: سمِّه، اختر فئة، واكتب عناصر قائمته. ثم افتحه وعلّم كل عنصر تباعًا — تمتلئ الحلقة والنسبة، ويُحتفى بإنجازها جميعًا.';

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
  String get navPlan => 'الخطة';

  @override
  String get dailyPlanTitle => 'الخطة اليومية';

  @override
  String get planYesterday => 'أمس';

  @override
  String get planEmptyTitle => 'يومك فارغ';

  @override
  String get planEmptyHint =>
      'أضف فترات زمنية لتخطيط يومك — أو اطلب من مدرب الذكاء الاصطناعي إنشاءها.';

  @override
  String planProgressDone(int done, int total) {
    return 'اكتمل $done من $total';
  }

  @override
  String get addPlanEntry => 'إضافة فترة زمنية';

  @override
  String get editPlanEntry => 'تعديل الفترة الزمنية';

  @override
  String get startTimeLabel => 'البداية';

  @override
  String get endTimeLabel => 'النهاية';

  @override
  String get setEndTime => 'إضافة وقت الانتهاء';

  @override
  String get clearEndTime => 'مسح';

  @override
  String get colorLabel => 'اللون';

  @override
  String get planNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get planDeleteConfirm => 'حذف هذه الفترة الزمنية؟';

  @override
  String get pickDate => 'اختر التاريخ';

  @override
  String get planEndBeforeStart => 'يجب أن يكون وقت الانتهاء بعد وقت البدء.';

  @override
  String get planTimeInPast => 'لا يمكنك جدولة وقت قد مضى.';

  @override
  String get agendaTitle => 'الأجندة';

  @override
  String get agendaToday => 'اليوم';

  @override
  String get agendaTomorrow => 'غدًا';

  @override
  String get agendaThisWeek => 'هذا الأسبوع';

  @override
  String get agendaLater => 'لاحقًا';

  @override
  String get agendaEmpty => 'لا توجد مهام مجدولة';

  @override
  String get agendaEmptyHint =>
      'تظهر هنا المهام التي لها موعد نهائي، مرتبة حسب اليوم.';

  @override
  String get streakFreezeTitle => 'تجميد التتابع';

  @override
  String get streakFreezeDesc => 'يحمي تتابعك من يوم واحد فائت.';

  @override
  String streakFreezeOwned(int count) {
    return 'تملك $count';
  }

  @override
  String streakFreezeBuy(int cost) {
    return 'شراء · $cost نقطة';
  }

  @override
  String get streakFreezeMax => 'تم بلوغ الحد الأقصى';

  @override
  String get streakFreezeBought => 'تمت إضافة تجميد التتابع!';

  @override
  String get notEnoughPointsShort => 'نقاط غير كافية';

  @override
  String get dropToMove => 'أفلت على رُبع لنقله';

  @override
  String movedToQuadrant(String quadrant) {
    return 'نُقل إلى $quadrant';
  }

  @override
  String get recurrenceLabel => 'تكرار';

  @override
  String get recurrenceNone => 'بدون تكرار';

  @override
  String get recurrenceDaily => 'يوميًا';

  @override
  String get recurrenceWeekly => 'أسبوعيًا';

  @override
  String get recurrenceMonthly => 'شهريًا';

  @override
  String get recurringNote => 'عند الإكمال، يتم إنشاء التكرار التالي تلقائيًا.';

  @override
  String get subtasksLabel => 'قائمة المهام';

  @override
  String get addSubtask => 'إضافة عنصر';

  @override
  String get subtaskHint => 'عنصر القائمة';

  @override
  String get removeSubtask => 'إزالة العنصر';

  @override
  String subtaskProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get searchAndFilter => 'البحث والتصفية';

  @override
  String get searchTasksHint => 'ابحث عن المهام…';

  @override
  String get noMatchingTasks => 'لا توجد مهام مطابقة';

  @override
  String get noMatchingTasksHint => 'جرّب كلمة بحث أو عامل تصفية مختلف.';

  @override
  String get sortLabel => 'ترتيب حسب';

  @override
  String get sortDeadline => 'الموعد النهائي';

  @override
  String get sortPoints => 'النقاط';

  @override
  String get sortRecent => 'الأحدث';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterAll => 'الكل';

  @override
  String get statusActiveLabel => 'نشطة';

  @override
  String get statusCompletedLabel => 'مكتملة';

  @override
  String get statusArchivedLabel => 'مؤرشفة';

  @override
  String levelTitle(int level) {
    return 'المستوى $level';
  }

  @override
  String levelProgress(int points, int target, int next) {
    return '$points / $target نقطة للوصول إلى المستوى $next';
  }

  @override
  String get maxLevelReached => 'تم بلوغ أعلى مستوى!';

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String get achievementUnlocked => 'تم فتح إنجاز!';

  @override
  String get achievementLocked => 'مقفل';

  @override
  String achievementsProgress(int unlocked, int total) {
    return 'تم فتح $unlocked من $total';
  }

  @override
  String get achFirstTaskName => 'الخطوة الأولى';

  @override
  String get achFirstTaskDesc => 'أكمل مهمتك الأولى.';

  @override
  String get achTenTasksName => 'الانطلاق';

  @override
  String get achTenTasksDesc => 'أكمل 10 مهام.';

  @override
  String get achFiftyTasksName => 'آلة الإنتاجية';

  @override
  String get achFiftyTasksDesc => 'أكمل 50 مهمة.';

  @override
  String get achHundredTasksName => 'المئوي';

  @override
  String get achHundredTasksDesc => 'أكمل 100 مهمة.';

  @override
  String get achStreak3Name => 'في ازدياد';

  @override
  String get achStreak3Desc => 'حقق تتابعًا لمدة 3 أيام.';

  @override
  String get achStreak7Name => 'لا يُوقَف';

  @override
  String get achStreak7Desc => 'حقق تتابعًا لمدة 7 أيام.';

  @override
  String get achStreak30Name => 'سيد العادات';

  @override
  String get achStreak30Desc => 'حقق تتابعًا لمدة 30 يومًا.';

  @override
  String get achPoints500Name => 'جامع النقاط';

  @override
  String get achPoints500Desc => 'اجمع 500 نقطة إجمالًا.';

  @override
  String get achPoints1000Name => 'مكتنز النقاط';

  @override
  String get achPoints1000Desc => 'اجمع 1000 نقطة إجمالًا.';

  @override
  String get planRepeatLabel => 'تكرار';

  @override
  String get planRepeatNone => 'لا يتكرر';

  @override
  String get planRepeatDaily => 'يوميًا';

  @override
  String get planRepeatWeekly => 'أسبوعيًا';

  @override
  String get planRepeatMonthly => 'شهريًا';

  @override
  String planRepeatEveryDays(Object count) {
    return 'كل $count يوم';
  }

  @override
  String planRepeatEveryWeeks(Object count) {
    return 'كل $count أسبوع';
  }

  @override
  String planRepeatEveryMonths(Object count) {
    return 'كل $count شهر';
  }

  @override
  String get planWeekdayMon => 'اثنين';

  @override
  String get planWeekdayTue => 'ثلاثاء';

  @override
  String get planWeekdayWed => 'أربعاء';

  @override
  String get planWeekdayThu => 'خميس';

  @override
  String get planWeekdayFri => 'جمعة';

  @override
  String get planWeekdaySat => 'سبت';

  @override
  String get planWeekdaySun => 'أحد';

  @override
  String get planRepeatPickWeekday => 'اختر يومًا واحدًا على الأقل من الأسبوع.';

  @override
  String get planRepeatNoEnd => 'يتكرر بدون تاريخ انتهاء';

  @override
  String planRepeatEndsOn(Object date) {
    return 'ينتهي في $date';
  }

  @override
  String get planRepeatSetEnd => 'تعيين النهاية';

  @override
  String get planEditScopeTitle => 'تعديل خطة متكررة';

  @override
  String get planEditScopeThis => 'هذا الحدث فقط';

  @override
  String get planEditScopeFollowing => 'هذا الحدث وما يليه';

  @override
  String get planEditScopeAll => 'كل الأحداث';

  @override
  String get planDeleteScopeTitle => 'حذف خطة متكررة';

  @override
  String get planDeleteScopeThis => 'حذف هذا اليوم فقط';

  @override
  String get planDeleteScopeFollowing => 'حذف هذا وما يليه';

  @override
  String get planDeleteSeries => 'حذف السلسلة بأكملها';

  @override
  String get planLocationLabel => 'الموقع';

  @override
  String get planLocationAdd => 'إضافة موقع';

  @override
  String get planLocationClear => 'إزالة الموقع';

  @override
  String get planLocationPickTitle => 'اختيار الموقع';

  @override
  String get planLocationNameHint => 'اسم المكان أو العنوان';

  @override
  String get planLocationTapHint => 'انقر على الخريطة لوضع دبوس';

  @override
  String get planLocationSearchHint => 'ابحث عن مكان أو اكتب اسمًا';

  @override
  String get planLocationSearchNotFound => 'لم يتم العثور على المكان';

  @override
  String get planLocationUseCurrent => 'موقعي';

  @override
  String get planLocationConfirm => 'استخدام هذا الموقع';

  @override
  String get planLocationOpenFailed => 'تعذّر فتح خرائط Google';

  @override
  String get planLinkLabel => 'رابط';

  @override
  String get planLinkHint => 'https://… (اجتماع، مستند، تذكرة)';

  @override
  String get planLinkOpenFailed => 'تعذّر فتح الرابط';

  @override
  String get planLocationPermissionDenied => 'تم رفض إذن الموقع.';

  @override
  String get planLocationServiceOff => 'خدمات الموقع متوقفة.';

  @override
  String get planLocationError => 'تعذر الحصول على موقعك.';

  @override
  String get navHealth => 'الصحة';

  @override
  String get bmiCardTitle => 'مؤشر كتلة جسمك';

  @override
  String get bmiNoProfileTitle => 'تابع صحتك';

  @override
  String get bmiNoProfileMessage =>
      'أدخل جنسك وطولك ووزنك لعرض مؤشر كتلة الجسم — ثم يعدّ مدرب الذكاء الاصطناعي توصيات وجبات يومك.';

  @override
  String get bmiSetButton => 'أدخل بياناتي';

  @override
  String get bmiFormTitle => 'بيانات الجسم';

  @override
  String get genderLabel => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get heightLabel => 'الطول (سم)';

  @override
  String get weightLabel => 'الوزن (كجم)';

  @override
  String get bmiInvalidInput => 'أدخل طولًا ووزنًا صحيحين.';

  @override
  String get bmiUseLocationTitle => 'استخدام موقعي';

  @override
  String get bmiUseLocationSubtitle =>
      'اقتراحات وجبات تناسب الأطباق الشائعة في منطقتك.';

  @override
  String get bmiCategoryUnderweight => 'نحافة';

  @override
  String get bmiCategoryNormal => 'صحي';

  @override
  String get bmiCategoryOverweight => 'زيادة وزن';

  @override
  String get bmiCategoryObese => 'سمنة';

  @override
  String bmiBodySummary(String gender, String height, String weight) {
    return '$gender · $height سم · $weight كجم';
  }

  @override
  String get healthMealsTitle => 'وجبات اليوم';

  @override
  String get mealBreakfast => 'الفطور';

  @override
  String get mealLunch => 'الغداء';

  @override
  String get mealDinner => 'العشاء';

  @override
  String mealCalories(int kcal) {
    return '$kcal سعرة';
  }

  @override
  String get macroProtein => 'بروتين';

  @override
  String get macroCarbs => 'كربوهيدرات';

  @override
  String get macroFat => 'دهون';

  @override
  String gramsValue(String grams) {
    return '$grams غ';
  }

  @override
  String get healthTotalsTitle => 'إجمالي اليوم';

  @override
  String get mealsEmptyTitle => 'لا توجد خطة وجبات بعد';

  @override
  String get mealsEmptyMessage =>
      'أدخل بيانات جسمك أعلاه وسيعدّ مدرب الذكاء الاصطناعي الفطور والغداء والعشاء لك.';

  @override
  String get mealsGenerating => 'مدرب الذكاء الاصطناعي يحضّر وجباتك…';

  @override
  String get mealsRegenerate => 'اقتراحات جديدة';

  @override
  String get mealsGenerated => 'تم تحديث توصيات الوجبات.';

  @override
  String get healthAiNotConfigured =>
      'قم أولًا بإعداد مساعد الذكاء الاصطناعي في الإعدادات — بعدها يمكن إنشاء توصيات الوجبات.';

  @override
  String get healthLocationUnavailableTitle => 'الموقع غير متاح';

  @override
  String get healthLocationServiceOffMessage =>
      'خدمة الموقع مُعطّلة على هذا الجهاز، لذا لن تناسب توصيات الوجبات منطقتك. هل تريد الإنشاء بدون الموقع؟';

  @override
  String get healthLocationDeniedMessage =>
      'تم رفض إذن الموقع، لذا لن تناسب توصيات الوجبات منطقتك. هل تريد الإنشاء بدون الموقع؟';

  @override
  String get healthGenerateAnyway => 'أنشئ على أي حال';

  @override
  String get healthChatHint =>
      'تريد شيئًا مختلفًا؟ اطلب من مدرب الذكاء الاصطناعي، مثل: \"بدّل غدائي بشيء أخف\".';

  @override
  String get tourHealthTitle => 'الصحة والوجبات';

  @override
  String get tourHealthBody =>
      'تابع جسمك وكل بذكاء: يعرض هذا التبويب مؤشر كتلة جسمك وخطة وجبات يومية يقترحها الذكاء الاصطناعي.';

  @override
  String get tourHealthBmiTitle => 'ابدأ ببيانات جسمك';

  @override
  String get tourHealthBmiBody =>
      'أدخل جنسك وطولك ووزنك لعرض مؤشر كتلة الجسم — ثم يعدّ المدرب الفطور والغداء والعشاء مع السعرات والقيم الغذائية. تريد تغييرًا؟ اطلب ذلك في الدردشة.';
}
