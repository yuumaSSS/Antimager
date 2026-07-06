// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navTasks => '任务';

  @override
  String get navRewards => '奖励';

  @override
  String get navCoach => '助手';

  @override
  String get navStats => '统计';

  @override
  String get navSettings => '设置';

  @override
  String get navTracker => '追踪';

  @override
  String get newTracker => '新建追踪';

  @override
  String get editTracker => '编辑追踪';

  @override
  String get noTrackersTitle => '还没有追踪项';

  @override
  String get noTrackersMessage => '创建一个追踪项来记录目标的进度——读过的章节、刷到的物品，任何你不想忘记的进度。';

  @override
  String get trackerTitleHint => '例如：阅读生物课本';

  @override
  String get trackerCategoryLabel => '类别';

  @override
  String get trackerCategoryStudy => '学习';

  @override
  String get trackerCategoryGaming => '游戏';

  @override
  String get trackerCategoryFitness => '健身';

  @override
  String get trackerCategoryWork => '工作';

  @override
  String get trackerCategoryOther => '其他';

  @override
  String get trackerTargetLabel => '目标';

  @override
  String get trackerTargetHint => '可选';

  @override
  String get trackerUnitLabel => '单位';

  @override
  String get trackerUnitHint => '例如：章';

  @override
  String get trackerStartValueLabel => '初始值';

  @override
  String get trackerStartValueHint => '已有进度？可选';

  @override
  String get trackerNoteLabel => '备注（可选）';

  @override
  String get trackerLogProgress => '记录进度';

  @override
  String get trackerAddProgress => '添加进度';

  @override
  String get trackerEntryNoteLabel => '备注（可选）';

  @override
  String get trackerEnterAmount => '请输入要记录的数量。';

  @override
  String get trackerDetailTitle => '追踪';

  @override
  String get trackerNotFoundTitle => '未找到追踪项';

  @override
  String get trackerNotFoundMessage => '该追踪项可能已被删除。';

  @override
  String get deleteTrackerTitle => '删除追踪项？';

  @override
  String deleteTrackerMessage(String title) {
    return '“$title”及其进度历史将被永久删除。';
  }

  @override
  String get trackerNoEntriesTitle => '还没有进度';

  @override
  String get trackerNoEntriesMessage => '点按“记录进度”来记录第一步。';

  @override
  String get trackerHistory => '历史';

  @override
  String trackerProgressOf(String current, String target) {
    return '$current / $target';
  }

  @override
  String trackerRemaining(String amount) {
    return '还差 $amount';
  }

  @override
  String get trackerComplete => '全部完成！🎉';

  @override
  String get trackerItemsLabel => '清单';

  @override
  String get trackerItemHint => '添加一个步骤…';

  @override
  String get trackerAddItem => '添加项目';

  @override
  String get trackerRemoveItem => '移除项目';

  @override
  String get trackerNoItemsMessage => '添加几个清单项目，逐步追踪这个目标。';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get retry => '重试';

  @override
  String get somethingWrong => '出错了。';

  @override
  String get quadrantDoFirst => '立即做';

  @override
  String get quadrantSchedule => '计划做';

  @override
  String get quadrantDelegate => '委派';

  @override
  String get quadrantEliminate => '删除';

  @override
  String get quadrantDoFirstSub => '重要且紧急';

  @override
  String get quadrantScheduleSub => '重要 · 不紧急';

  @override
  String get quadrantDelegateSub => '不重要 · 紧急';

  @override
  String get quadrantEliminateSub => '不重要 · 不紧急';

  @override
  String get myTasks => '我的任务';

  @override
  String get newTask => '新建任务';

  @override
  String get nothingHereTitle => '这里还没有内容';

  @override
  String nothingHereMessage(String quadrant) {
    return '添加你的第一个“$quadrant”任务，开始赚取积分吧。';
  }

  @override
  String pointsEarned(int points) {
    return '🎉 +$points 积分！做得好。';
  }

  @override
  String get editTask => '编辑任务';

  @override
  String get titleLabel => '标题';

  @override
  String get titleHint => '需要完成什么？';

  @override
  String get descriptionOptional => '描述（可选）';

  @override
  String get quadrantLabel => '象限';

  @override
  String get pointsLabel => '积分';

  @override
  String get titleRequired => '标题为必填项';

  @override
  String get addDeadline => '添加截止时间（可选）';

  @override
  String get clearDeadline => '清除截止时间';

  @override
  String get createTask => '创建任务';

  @override
  String get saveChanges => '保存更改';

  @override
  String get couldNotSaveTask => '无法保存任务';

  @override
  String get copiedToClipboard => '已复制到剪贴板';

  @override
  String get remindersLabel => '提醒';

  @override
  String get reminderDefaultNote => '系统始终会在截止时间前 1 小时提醒你。最多可再添加 3 个。';

  @override
  String get reminderNeedsDeadline => '请先设置截止时间再添加提醒。';

  @override
  String get addReminder => '添加提醒';

  @override
  String get removeReminder => '移除提醒';

  @override
  String get maxRemindersReached => '最多只能添加 3 个自定义提醒。';

  @override
  String get reminderOutOfRange => '请选择未来且早于截止时间的时间。';

  @override
  String get deadlineInPast => '截止时间必须在未来。';

  @override
  String get task => '任务';

  @override
  String completeWithPoints(int points) {
    return '完成  ·  +$points';
  }

  @override
  String get moveToQuadrant => '移动到象限';

  @override
  String get completed => '已完成';

  @override
  String get noDeadline => '无截止时间';

  @override
  String get overdue => '已逾期';

  @override
  String get deleteTaskTitle => '删除任务？';

  @override
  String get deleteTaskMessage => '此操作无法撤销。积分不会改变。';

  @override
  String get taskNoLongerExists => '该任务已不存在。';

  @override
  String pointsBang(int points) {
    return '🎉 +$points 积分！';
  }

  @override
  String get rewards => '奖励';

  @override
  String get newReward => '新建奖励';

  @override
  String get redemptionHistory => '兑换记录';

  @override
  String get yourBalance => '你的余额';

  @override
  String pointsValue(int points) {
    return '$points 积分';
  }

  @override
  String get noRewardsTitle => '还没有奖励';

  @override
  String get noRewardsMessage => '创建奖励，在积分足够时犒劳自己。';

  @override
  String get redeem => '兑换';

  @override
  String needMore(int points) {
    return '还差 $points 积分';
  }

  @override
  String rewardRedeemed(String name) {
    return '尽情享受！已兑换“$name”。';
  }

  @override
  String rewardDeleted(String name) {
    return '已删除“$name”。';
  }

  @override
  String get deleteRewardTitle => '删除奖励？';

  @override
  String deleteRewardMessage(String name) {
    return '这将删除“$name”。';
  }

  @override
  String get editReward => '编辑奖励';

  @override
  String get rewardName => '奖励名称';

  @override
  String get rewardNameHint => '例如：看电影';

  @override
  String get nameRequired => '名称为必填项';

  @override
  String get cost => '所需积分';

  @override
  String costValue(int cost) {
    return '$cost 积分';
  }

  @override
  String get pointsUnit => '积分';

  @override
  String costRange(int min, int max) {
    return '请输入 $min–$max 积分';
  }

  @override
  String get createReward => '创建奖励';

  @override
  String get couldNotSaveReward => '无法保存奖励';

  @override
  String get noRedemptionsTitle => '还没有兑换记录';

  @override
  String get noRedemptionsMessage => '兑换奖励后会显示在这里。';

  @override
  String get statistics => '统计';

  @override
  String get dayStreak => '连续天数';

  @override
  String get bestStreak => '最佳连续';

  @override
  String get planDoneThisWeekLabel => '本周完成的计划块';

  @override
  String get pointsThisWeekLabel => '本周积分';

  @override
  String get planCompletedLast7Days => '最近 7 天完成的计划块';

  @override
  String get planWeekCompletionTitle => '本周计划完成度';

  @override
  String planWeekRatio(int done, int total) {
    return '本周已完成 $done / $total 个计划块';
  }

  @override
  String get planWeekEmpty => '安排每日计划后，这里会显示每周进度。';

  @override
  String get aiCoach => 'AI 助手';

  @override
  String get newConversation => '新对话';

  @override
  String get setupCoachTitle => '设置你的 AI 助手';

  @override
  String get setupCoachMessage => '在“设置”中添加 AI 提供商和 API 密钥，即可开始聊你的任务。';

  @override
  String get askAnythingTitle => '尽管问我';

  @override
  String get askAnythingMessage =>
      '我可以帮你规划一天并管理任务 — 例如“把‘买牛奶’加到立即做，5 分”、“把报告移到计划做”，或“删除健身任务”。';

  @override
  String get askCoachHint => '向助手提问…';

  @override
  String get stopGenerating => '停止';

  @override
  String get chatSuggestPlan => '规划我的一天';

  @override
  String get chatSuggestProgress => '我表现如何？';

  @override
  String get chatSuggestPrioritize => '我应该专注于什么？';

  @override
  String get appearance => '外观';

  @override
  String get language => '语言';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get apiKey => 'API 密钥';

  @override
  String aiConfigured(String provider) {
    return '已配置 $provider';
  }

  @override
  String get notConfigured => '尚未配置';

  @override
  String get dataSection => '数据';

  @override
  String get exportData => '导出数据';

  @override
  String get exportDataDesc => '保存所有任务、奖励和进度的备份文件';

  @override
  String get importData => '导入数据';

  @override
  String get importDataDesc => '从备份文件恢复全部数据';

  @override
  String get importWarning => '这将用备份替换当前所有任务、奖励和进度，且无法撤销。是否继续？';

  @override
  String get importSuccess => '已从备份恢复数据';

  @override
  String get exportChooseMethod => '你想如何导出？';

  @override
  String get saveToDevice => '保存到设备';

  @override
  String get saveToDeviceDesc => '选择此设备上的文件夹';

  @override
  String get shareBackup => '分享';

  @override
  String get shareBackupDesc => '发送到其他应用（云盘、邮件……）';

  @override
  String exportSavedTo(String path) {
    return '备份已保存到 $path';
  }

  @override
  String get help => '帮助';

  @override
  String get replayTutorial => '重看教程';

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
  String get provider => '提供商';

  @override
  String get model => '模型';

  @override
  String get apiKeyHint => '粘贴你的密钥';

  @override
  String get apiKeyNote => '密钥以加密方式存储在本设备，仅发送给你选择的 AI 提供商。';

  @override
  String get removeAiConfig => '移除 AI 配置';

  @override
  String get enterApiKey => '请输入 API 密钥';

  @override
  String get aiConfiguredToast => 'AI 助手已配置';

  @override
  String get aiConfigRemoved => '已移除 AI 配置';

  @override
  String get addApiKey => '添加 API 密钥';

  @override
  String get editApiKey => '编辑 API 密钥';

  @override
  String get apiKeyLabel => '标签';

  @override
  String get apiKeyLabelHint => '例如：个人 OpenAI';

  @override
  String get apiKeySaved => 'API 密钥已保存';

  @override
  String get testConnection => '测试连接';

  @override
  String get testingConnection => '测试中…';

  @override
  String get apiKeyValid => '连接成功 — 密钥可用';

  @override
  String get apiKeyDeleted => 'API 密钥已删除';

  @override
  String get savedApiKeys => '已保存的 API 密钥';

  @override
  String get noApiKeysTitle => '尚无 API 密钥';

  @override
  String get noApiKeysMessage => '添加 API 密钥以开始使用 AI 助手。';

  @override
  String get activeConfiguration => '当前配置';

  @override
  String get activeKey => '使用中';

  @override
  String keySelected(String name) {
    return '正在使用 $name';
  }

  @override
  String get deleteApiKeyTitle => '删除 API 密钥';

  @override
  String deleteApiKeyMessage(String name) {
    return '删除“$name”？此操作无法撤销。';
  }

  @override
  String get removeAllKeysMessage => '这将从本设备移除所有已保存的 API 密钥。';

  @override
  String get tourSummaryTitle => '积分与连胜';

  @override
  String get tourSummaryBody =>
      '一眼看清你的成绩：总积分和等级。每完成一个任务都会获得积分。每日连续记录（火焰）在“每日计划”标签页——每天完成当日计划的至少 90% 它就会增长，别让它中断！';

  @override
  String get tourQuadrantsTitle => '艾森豪威尔矩阵';

  @override
  String get tourQuadrantsBody =>
      '你的任务按重要性和紧急程度分为四个象限：立即做、计划做、委托做、删除。点按某个象限查看其任务；长按任务并拖动可移到其他象限。';

  @override
  String get tourAddTitle => '添加任务';

  @override
  String get tourAddBody =>
      '点按 + 创建任务：选择象限，设置积分（1–10）和可选的截止时间，让它按日/周/月重复，并添加清单或额外提醒。之后打开任务并点按“完成”即可获得积分。';

  @override
  String get tourOrganizeTitle => '查找与整理';

  @override
  String get tourOrganizeBody =>
      '点按日历图标查看按截止时间分组的日程（逾期、今天、本周……），或点按搜索图标来搜索、按状态筛选并排序任务。';

  @override
  String get tourNavTitle => '探索全部功能';

  @override
  String get tourNavBody =>
      '这是主菜单——滑动滚轮可在任务、每日计划、奖励、AI 助手、统计、追踪和设置之间切换。居中的项目就是你当前所在的页面。';

  @override
  String get tourPlanTitle => '规划你的一天';

  @override
  String get tourPlanBody =>
      '为任意一天安排时间块：点按 + 添加带开始/结束时间、颜色和备注的时间块，开始前 10 分钟会收到提醒。可将时间块设为重复习惯、固定到地图上的地点，或附加链接。点按时间块可编辑或删除，双击打开其链接，长按在 Google 地图中打开其地点。';

  @override
  String get tourRewardsTitle => '奖励自己';

  @override
  String get tourRewardsBody =>
      '把积分变成动力：点按 + 创建奖励并设定花费。积分足够时即可在此兑换——余额显示在顶部，兑换历史会被保存。';

  @override
  String get tourAssistantTitle => '你的 AI 助手';

  @override
  String get tourAssistantBody =>
      '用日常语言聊天就能完成很多事：它可以创建、编辑、完成和删除任务，安排每日计划与习惯，管理和兑换奖励，并回答关于积分、连续记录和统计的问题。在设置中添加你自己的 API 密钥即可启用。';

  @override
  String get tourStatsTitle => '追踪你的进度';

  @override
  String get tourStatsBody =>
      '查看全局：你的等级与段位、已解锁成就、当前与最长连续记录、本周每天完成的计划块与每周计划完成度，以及任务带来的积分。你也可以在此购买连续记录保护卡。';

  @override
  String get tourTrackerTitle => '进度追踪';

  @override
  String get tourTrackerBody =>
      '把长期目标拆成里程碑清单，逐项打勾——比如学生勾选章节，或项目的各个步骤。每个追踪项都会显示已完成多少项。';

  @override
  String get tourTrackerAddTitle => '创建追踪项';

  @override
  String get tourTrackerAddBody =>
      '点按 + 添加追踪项：命名、选择类别，并列出清单项目。然后打开它，随时勾选每一项——进度环和百分比会随之填满，全部完成时还会有庆祝。';

  @override
  String get skip => '跳过';

  @override
  String get next => '下一步';

  @override
  String get letsGo => '开始吧！';

  @override
  String get onboard1Title => '用艾森豪威尔矩阵排优先级';

  @override
  String get onboard1Body => '把任务分到四个象限 — 立即做、计划做、委派、删除 — 让你始终清楚什么最重要。';

  @override
  String get onboard2Title => '赚取积分，避免扣分';

  @override
  String get onboard2Body => '完成任务即可获得积分。错过截止时间会扣掉一半 — 所以要按时完成！';

  @override
  String get onboard3Title => '犒劳自己';

  @override
  String get onboard3Body => '创建自定义奖励，用赚到的积分兑换。高效也应该让人愉快。';

  @override
  String get onboard4Title => '认识你的 AI 助手';

  @override
  String get onboard4Body => '在“设置”中添加 API 密钥，根据你的真实任务向助手询问接下来该做什么。';

  @override
  String get navPlan => '计划';

  @override
  String get dailyPlanTitle => '每日计划';

  @override
  String get planYesterday => '昨天';

  @override
  String get planEmptyTitle => '今天还很空';

  @override
  String get planEmptyHint => '添加时间块来规划你的一天 — 或让 AI 教练帮你制定。';

  @override
  String planProgressDone(int done, int total) {
    return '已完成 $done / $total';
  }

  @override
  String get addPlanEntry => '添加时间块';

  @override
  String get editPlanEntry => '编辑时间块';

  @override
  String get startTimeLabel => '开始';

  @override
  String get endTimeLabel => '结束';

  @override
  String get setEndTime => '添加结束时间';

  @override
  String get clearEndTime => '清除';

  @override
  String get colorLabel => '颜色';

  @override
  String get planNoteLabel => '备注（可选）';

  @override
  String get planDeleteConfirm => '删除这个时间块？';

  @override
  String get pickDate => '选择日期';

  @override
  String get planEndBeforeStart => '结束时间必须晚于开始时间。';

  @override
  String get planTimeInPast => '无法安排已经过去的时间。';

  @override
  String get agendaTitle => '日程';

  @override
  String get agendaToday => '今天';

  @override
  String get agendaTomorrow => '明天';

  @override
  String get agendaThisWeek => '本周';

  @override
  String get agendaLater => '稍后';

  @override
  String get agendaEmpty => '没有已排期的任务';

  @override
  String get agendaEmptyHint => '设置了截止时间的任务会按天显示在这里。';

  @override
  String get streakFreezeTitle => '连续打卡保护';

  @override
  String get streakFreezeDesc => '保护你的连续记录，抵消一天的中断。';

  @override
  String streakFreezeOwned(int count) {
    return '拥有 $count 个';
  }

  @override
  String streakFreezeBuy(int cost) {
    return '购买 · $cost 分';
  }

  @override
  String get streakFreezeMax => '已达上限';

  @override
  String get streakFreezeBought => '已添加连续打卡保护！';

  @override
  String get notEnoughPointsShort => '积分不足';

  @override
  String get dropToMove => '拖到某个象限以移动';

  @override
  String movedToQuadrant(String quadrant) {
    return '已移动到 $quadrant';
  }

  @override
  String get recurrenceLabel => '重复';

  @override
  String get recurrenceNone => '不重复';

  @override
  String get recurrenceDaily => '每天';

  @override
  String get recurrenceWeekly => '每周';

  @override
  String get recurrenceMonthly => '每月';

  @override
  String get recurringNote => '完成后会自动创建下一个周期的任务。';

  @override
  String get subtasksLabel => '清单';

  @override
  String get addSubtask => '添加项目';

  @override
  String get subtaskHint => '清单项目';

  @override
  String get removeSubtask => '删除项目';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get searchAndFilter => '搜索与筛选';

  @override
  String get searchTasksHint => '搜索任务…';

  @override
  String get noMatchingTasks => '没有匹配的任务';

  @override
  String get noMatchingTasksHint => '试试其他关键词或筛选条件。';

  @override
  String get sortLabel => '排序';

  @override
  String get sortDeadline => '截止时间';

  @override
  String get sortPoints => '积分';

  @override
  String get sortRecent => '最新';

  @override
  String get filterStatus => '状态';

  @override
  String get filterAll => '全部';

  @override
  String get statusActiveLabel => '进行中';

  @override
  String get statusCompletedLabel => '已完成';

  @override
  String get statusArchivedLabel => '已归档';

  @override
  String levelTitle(int level) {
    return '等级 $level';
  }

  @override
  String levelProgress(int points, int target, int next) {
    return '距离等级 $next 还差 $points / $target 分';
  }

  @override
  String get maxLevelReached => '已达最高等级！';

  @override
  String get achievementsTitle => '成就';

  @override
  String get achievementUnlocked => '解锁成就！';

  @override
  String get achievementLocked => '未解锁';

  @override
  String achievementsProgress(int unlocked, int total) {
    return '已解锁 $unlocked / $total';
  }

  @override
  String get achFirstTaskName => '第一步';

  @override
  String get achFirstTaskDesc => '完成你的第一个任务。';

  @override
  String get achTenTasksName => '渐入佳境';

  @override
  String get achTenTasksDesc => '完成 10 个任务。';

  @override
  String get achFiftyTasksName => '效率机器';

  @override
  String get achFiftyTasksDesc => '完成 50 个任务。';

  @override
  String get achHundredTasksName => '百夫长';

  @override
  String get achHundredTasksDesc => '完成 100 个任务。';

  @override
  String get achStreak3Name => '渐入状态';

  @override
  String get achStreak3Desc => '达成 3 天连续打卡。';

  @override
  String get achStreak7Name => '势不可挡';

  @override
  String get achStreak7Desc => '达成 7 天连续打卡。';

  @override
  String get achStreak30Name => '习惯大师';

  @override
  String get achStreak30Desc => '达成 30 天连续打卡。';

  @override
  String get achPoints500Name => '积分收藏家';

  @override
  String get achPoints500Desc => '累计获得 500 分。';

  @override
  String get achPoints1000Name => '积分囤积者';

  @override
  String get achPoints1000Desc => '累计获得 1000 分。';

  @override
  String get planRepeatLabel => '重复';

  @override
  String get planRepeatNone => '不重复';

  @override
  String get planRepeatDaily => '每天';

  @override
  String get planRepeatWeekly => '每周';

  @override
  String get planRepeatMonthly => '每月';

  @override
  String planRepeatEveryDays(Object count) {
    return '每 $count 天';
  }

  @override
  String planRepeatEveryWeeks(Object count) {
    return '每 $count 周';
  }

  @override
  String planRepeatEveryMonths(Object count) {
    return '每 $count 个月';
  }

  @override
  String get planWeekdayMon => '一';

  @override
  String get planWeekdayTue => '二';

  @override
  String get planWeekdayWed => '三';

  @override
  String get planWeekdayThu => '四';

  @override
  String get planWeekdayFri => '五';

  @override
  String get planWeekdaySat => '六';

  @override
  String get planWeekdaySun => '日';

  @override
  String get planRepeatPickWeekday => '请至少选择一周中的一天。';

  @override
  String get planRepeatNoEnd => '无结束日期重复';

  @override
  String planRepeatEndsOn(Object date) {
    return '结束于 $date';
  }

  @override
  String get planRepeatSetEnd => '设置结束';

  @override
  String get planEditScopeTitle => '编辑重复计划';

  @override
  String get planEditScopeThis => '仅此事件';

  @override
  String get planEditScopeFollowing => '此事件及后续';

  @override
  String get planEditScopeAll => '所有事件';

  @override
  String get planDeleteScopeTitle => '删除重复计划';

  @override
  String get planDeleteScopeThis => '仅删除当天';

  @override
  String get planDeleteScopeFollowing => '删除此项及后续';

  @override
  String get planDeleteSeries => '删除整个系列';

  @override
  String get planLocationLabel => '位置';

  @override
  String get planLocationAdd => '添加位置';

  @override
  String get planLocationClear => '移除位置';

  @override
  String get planLocationPickTitle => '选择位置';

  @override
  String get planLocationNameHint => '地点名称或地址';

  @override
  String get planLocationTapHint => '点击地图放置图钉';

  @override
  String get planLocationSearchHint => '搜索地点或输入名称';

  @override
  String get planLocationSearchNotFound => '未找到地点';

  @override
  String get planLocationUseCurrent => '我的位置';

  @override
  String get planLocationConfirm => '使用此位置';

  @override
  String get planLocationOpenFailed => '无法打开 Google 地图';

  @override
  String get planLinkLabel => '链接';

  @override
  String get planLinkHint => 'https://…（会议、文档、工单）';

  @override
  String get planLinkOpenFailed => '无法打开链接';

  @override
  String get planLocationPermissionDenied => '位置权限被拒绝。';

  @override
  String get planLocationServiceOff => '位置服务已关闭。';

  @override
  String get planLocationError => '无法获取你的位置。';

  @override
  String get navHealth => '健康';

  @override
  String get bmiCardTitle => '你的 BMI';

  @override
  String get bmiNoProfileTitle => '关注你的健康';

  @override
  String get bmiNoProfileMessage => '填写性别、身高和体重即可查看 BMI——AI 教练随后会为你安排一天的饮食建议。';

  @override
  String get bmiSetButton => '填写我的信息';

  @override
  String get bmiFormTitle => '身体信息';

  @override
  String get genderLabel => '性别';

  @override
  String get genderMale => '男';

  @override
  String get genderFemale => '女';

  @override
  String get heightLabel => '身高（cm）';

  @override
  String get weightLabel => '体重（kg）';

  @override
  String get bmiInvalidInput => '请输入有效的身高和体重。';

  @override
  String get bmiUseLocationTitle => '使用我的位置';

  @override
  String get bmiUseLocationSubtitle => '根据你居住地常见的菜肴推荐餐食。';

  @override
  String get bmiCategoryUnderweight => '偏瘦';

  @override
  String get bmiCategoryNormal => '健康';

  @override
  String get bmiCategoryOverweight => '超重';

  @override
  String get bmiCategoryObese => '肥胖';

  @override
  String bmiBodySummary(String gender, String height, String weight) {
    return '$gender · $height cm · $weight kg';
  }

  @override
  String get healthMealsTitle => '今日三餐';

  @override
  String get mealBreakfast => '早餐';

  @override
  String get mealLunch => '午餐';

  @override
  String get mealDinner => '晚餐';

  @override
  String mealCalories(int kcal) {
    return '$kcal 千卡';
  }

  @override
  String get macroProtein => '蛋白质';

  @override
  String get macroCarbs => '碳水';

  @override
  String get macroFat => '脂肪';

  @override
  String gramsValue(String grams) {
    return '$grams 克';
  }

  @override
  String get healthTotalsTitle => '全天合计';

  @override
  String get mealsEmptyTitle => '还没有饮食计划';

  @override
  String get mealsEmptyMessage => '先在上方填写身体信息，AI 教练就会为你安排早餐、午餐和晚餐。';

  @override
  String get mealsGenerating => 'AI 教练正在准备你的三餐…';

  @override
  String get mealsRegenerate => '换一批建议';

  @override
  String get mealsGenerated => '饮食建议已更新。';

  @override
  String get healthAiNotConfigured => '请先在设置中配置 AI 助手，然后才能生成饮食建议。';

  @override
  String get healthLocationUnavailableTitle => '位置不可用';

  @override
  String get healthLocationServiceOffMessage =>
      '设备的位置服务已关闭，饮食建议将无法匹配你所在的地区。要在没有位置的情况下生成吗？';

  @override
  String get healthLocationDeniedMessage =>
      '位置权限被拒绝，饮食建议将无法匹配你所在的地区。要在没有位置的情况下生成吗？';

  @override
  String get healthGenerateAnyway => '仍然生成';

  @override
  String get healthChatHint => '想换口味？直接问 AI 教练，例如“把午餐换成清淡一点的”。';

  @override
  String get tourHealthTitle => '健康与饮食';

  @override
  String get tourHealthBody => '关注身体、吃得更聪明：此标签页显示你的 BMI 和 AI 推荐的一日三餐。';

  @override
  String get tourHealthBmiTitle => '先填写身体信息';

  @override
  String get tourHealthBmiBody =>
      '输入性别、身高和体重即可查看 BMI——AI 教练随后会为你安排早、午、晚餐，并附上卡路里和营养。想调整？在聊天里告诉教练即可。';
}
