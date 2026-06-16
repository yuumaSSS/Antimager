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
  String get doneThisWeek => '本周完成';

  @override
  String get pointsThisWeekLabel => '本周积分';

  @override
  String get completedLast7Days => '最近 7 天完成情况';

  @override
  String get quadrantDistribution => '象限分布';

  @override
  String get distributionEmpty => '完成任务后即可查看分布。';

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
  String get tourSummaryBody => '完成任务即可获得积分，并保持每日连胜。';

  @override
  String get tourQuadrantsTitle => '艾森豪威尔矩阵';

  @override
  String get tourQuadrantsBody => '将任务分入四个象限，让你始终知道先做什么。';

  @override
  String get tourAddTitle => '添加任务';

  @override
  String get tourAddBody => '点击这里创建任务，并设置象限、积分、截止时间和自定义提醒。';

  @override
  String get tourNavTitle => '探索全部功能';

  @override
  String get tourNavBody => '在任务、奖励、AI 助手、统计和设置之间切换。';

  @override
  String get tourRewardsTitle => '奖励自己';

  @override
  String get tourRewardsBody => '用你赚取的积分兑换在这里创建的自定义奖励。';

  @override
  String get tourAssistantTitle => '你的 AI 助手';

  @override
  String get tourAssistantBody => '通过聊天规划你的一天：创建、编辑和删除任务与奖励，并查询你的积分、连续天数和统计。';

  @override
  String get tourStatsTitle => '追踪你的进度';

  @override
  String get tourStatsBody => '查看连胜、每周完成情况以及任务分布。';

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
