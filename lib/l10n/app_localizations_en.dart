// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navTasks => 'Tasks';

  @override
  String get navRewards => 'Rewards';

  @override
  String get navCoach => 'Assistant';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get navTracker => 'Tracker';

  @override
  String get newTracker => 'New tracker';

  @override
  String get editTracker => 'Edit tracker';

  @override
  String get noTrackersTitle => 'No trackers yet';

  @override
  String get noTrackersMessage =>
      'Create a tracker to follow your progress toward a goal — chapters studied, items farmed, anything you don\'t want to lose track of.';

  @override
  String get trackerTitleHint => 'e.g. Read Biology textbook';

  @override
  String get trackerCategoryLabel => 'Category';

  @override
  String get trackerCategoryStudy => 'Study';

  @override
  String get trackerCategoryGaming => 'Gaming';

  @override
  String get trackerCategoryFitness => 'Fitness';

  @override
  String get trackerCategoryWork => 'Work';

  @override
  String get trackerCategoryOther => 'Other';

  @override
  String get trackerTargetLabel => 'Target';

  @override
  String get trackerTargetHint => 'Optional';

  @override
  String get trackerUnitLabel => 'Unit';

  @override
  String get trackerUnitHint => 'e.g. chapters';

  @override
  String get trackerStartValueLabel => 'Starting value';

  @override
  String get trackerStartValueHint => 'Already partway? Optional';

  @override
  String get trackerNoteLabel => 'Note (optional)';

  @override
  String get trackerLogProgress => 'Log progress';

  @override
  String get trackerAddProgress => 'Add progress';

  @override
  String get trackerEntryNoteLabel => 'Note (optional)';

  @override
  String get trackerEnterAmount => 'Enter an amount to log.';

  @override
  String get trackerDetailTitle => 'Tracker';

  @override
  String get trackerNotFoundTitle => 'Tracker not found';

  @override
  String get trackerNotFoundMessage => 'This tracker may have been deleted.';

  @override
  String get deleteTrackerTitle => 'Delete tracker?';

  @override
  String deleteTrackerMessage(String title) {
    return '\"$title\" and its progress history will be permanently deleted.';
  }

  @override
  String get trackerNoEntriesTitle => 'No progress yet';

  @override
  String get trackerNoEntriesMessage =>
      'Tap “Log progress” to record your first step.';

  @override
  String get trackerHistory => 'History';

  @override
  String trackerProgressOf(String current, String target) {
    return '$current of $target';
  }

  @override
  String trackerRemaining(String amount) {
    return '$amount to go';
  }

  @override
  String get trackerComplete => 'All done! 🎉';

  @override
  String get trackerItemsLabel => 'Checklist';

  @override
  String get trackerItemHint => 'Add a step…';

  @override
  String get trackerAddItem => 'Add item';

  @override
  String get trackerRemoveItem => 'Remove item';

  @override
  String get trackerNoItemsMessage =>
      'Add a few checklist items to track this goal step by step.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get somethingWrong => 'Something went wrong.';

  @override
  String get quadrantDoFirst => 'Do First';

  @override
  String get quadrantSchedule => 'Schedule';

  @override
  String get quadrantDelegate => 'Delegate';

  @override
  String get quadrantEliminate => 'Eliminate';

  @override
  String get quadrantDoFirstSub => 'Important & Urgent';

  @override
  String get quadrantScheduleSub => 'Important · Not Urgent';

  @override
  String get quadrantDelegateSub => 'Not Important · Urgent';

  @override
  String get quadrantEliminateSub => 'Not Important · Not Urgent';

  @override
  String get myTasks => 'My Tasks';

  @override
  String get newTask => 'New Task';

  @override
  String get nothingHereTitle => 'Nothing here yet';

  @override
  String nothingHereMessage(String quadrant) {
    return 'Add your first \"$quadrant\" task and start earning points.';
  }

  @override
  String pointsEarned(int points) {
    return '🎉 +$points points! Great job.';
  }

  @override
  String get editTask => 'Edit Task';

  @override
  String get titleLabel => 'Title';

  @override
  String get titleHint => 'What needs to get done?';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get quadrantLabel => 'Quadrant';

  @override
  String get pointsLabel => 'Points';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get addDeadline => 'Add deadline (optional)';

  @override
  String get clearDeadline => 'Clear deadline';

  @override
  String get createTask => 'Create Task';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get couldNotSaveTask => 'Could not save task';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get remindersLabel => 'Reminders';

  @override
  String get reminderDefaultNote =>
      'You\'ll always be reminded 1 hour before the deadline. Add up to 3 more.';

  @override
  String get reminderNeedsDeadline => 'Set a deadline to add reminders.';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get removeReminder => 'Remove reminder';

  @override
  String get maxRemindersReached => 'You can add at most 3 custom reminders.';

  @override
  String get reminderOutOfRange =>
      'Pick a time in the future and before the deadline.';

  @override
  String get deadlineInPast => 'Deadline must be in the future.';

  @override
  String get task => 'Task';

  @override
  String completeWithPoints(int points) {
    return 'Complete  ·  +$points';
  }

  @override
  String get moveToQuadrant => 'Move to quadrant';

  @override
  String get completed => 'Completed';

  @override
  String get noDeadline => 'No deadline';

  @override
  String get overdue => 'Overdue';

  @override
  String get deleteTaskTitle => 'Delete task?';

  @override
  String get deleteTaskMessage =>
      'This cannot be undone. No points will change.';

  @override
  String get taskNoLongerExists => 'This task no longer exists.';

  @override
  String pointsBang(int points) {
    return '🎉 +$points points!';
  }

  @override
  String get rewards => 'Rewards';

  @override
  String get newReward => 'New Reward';

  @override
  String get redemptionHistory => 'Redemption History';

  @override
  String get yourBalance => 'Your balance';

  @override
  String pointsValue(int points) {
    return '$points points';
  }

  @override
  String get noRewardsTitle => 'No rewards yet';

  @override
  String get noRewardsMessage =>
      'Create rewards to treat yourself when you earn enough points.';

  @override
  String get redeem => 'Redeem';

  @override
  String needMore(int points) {
    return 'Need $points more';
  }

  @override
  String rewardRedeemed(String name) {
    return 'Enjoy! \"$name\" redeemed.';
  }

  @override
  String rewardDeleted(String name) {
    return '\"$name\" deleted.';
  }

  @override
  String get deleteRewardTitle => 'Delete reward?';

  @override
  String deleteRewardMessage(String name) {
    return 'This removes \"$name\".';
  }

  @override
  String get editReward => 'Edit Reward';

  @override
  String get rewardName => 'Reward name';

  @override
  String get rewardNameHint => 'e.g. Movie night';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get cost => 'Cost';

  @override
  String costValue(int cost) {
    return '$cost pts';
  }

  @override
  String get pointsUnit => 'pts';

  @override
  String costRange(int min, int max) {
    return 'Enter $min–$max points';
  }

  @override
  String get createReward => 'Create Reward';

  @override
  String get couldNotSaveReward => 'Could not save reward';

  @override
  String get noRedemptionsTitle => 'No redemptions yet';

  @override
  String get noRedemptionsMessage =>
      'Once you redeem a reward, it will show up here.';

  @override
  String get statistics => 'Statistics';

  @override
  String get dayStreak => 'Day streak';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get planDoneThisWeekLabel => 'Plan blocks done';

  @override
  String get pointsThisWeekLabel => 'Points this week';

  @override
  String get planCompletedLast7Days => 'Plan blocks completed in last 7 days';

  @override
  String get planWeekCompletionTitle => 'Weekly plan completion';

  @override
  String planWeekRatio(int done, int total) {
    return '$done of $total blocks done this week';
  }

  @override
  String get planWeekEmpty => 'Plan your days to see weekly progress here.';

  @override
  String get aiCoach => 'AI Assistant';

  @override
  String get newConversation => 'New conversation';

  @override
  String get setupCoachTitle => 'Set up your AI assistant';

  @override
  String get setupCoachMessage =>
      'Add an AI provider and API key in Settings to start chatting about your tasks.';

  @override
  String get askAnythingTitle => 'Ask me anything';

  @override
  String get askAnythingMessage =>
      'I can plan your day and manage tasks — e.g. \"Add \'Buy milk\' to Do First, 5 points\", \"Move the report to Schedule\", or \"Delete the gym task\".';

  @override
  String get askCoachHint => 'Ask your assistant…';

  @override
  String get stopGenerating => 'Stop';

  @override
  String get chatSuggestPlan => 'Plan my day';

  @override
  String get chatSuggestProgress => 'How am I doing?';

  @override
  String get chatSuggestPrioritize => 'What should I focus on?';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get apiKey => 'API Key';

  @override
  String aiConfigured(String provider) {
    return '$provider configured';
  }

  @override
  String get notConfigured => 'Not configured';

  @override
  String get dataSection => 'Data';

  @override
  String get exportData => 'Export data';

  @override
  String get exportDataDesc =>
      'Save a backup file of all your tasks, rewards and progress';

  @override
  String get importData => 'Import data';

  @override
  String get importDataDesc => 'Restore everything from a backup file';

  @override
  String get importWarning =>
      'This replaces all current tasks, rewards and progress with the backup. This can\'t be undone. Continue?';

  @override
  String get importSuccess => 'Data restored from backup';

  @override
  String get exportChooseMethod => 'How do you want to export?';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get saveToDeviceDesc => 'Pick a folder on this device';

  @override
  String get shareBackup => 'Share';

  @override
  String get shareBackupDesc => 'Send to another app (Drive, email, …)';

  @override
  String exportSavedTo(String path) {
    return 'Backup saved to $path';
  }

  @override
  String get help => 'Help';

  @override
  String get replayTutorial => 'Replay tutorial';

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
  String get provider => 'Provider';

  @override
  String get model => 'Model';

  @override
  String get apiKeyHint => 'Paste your secret key';

  @override
  String get apiKeyNote =>
      'Your key is stored encrypted on this device and sent only to the AI provider you choose.';

  @override
  String get removeAiConfig => 'Remove AI configuration';

  @override
  String get enterApiKey => 'Please enter an API key';

  @override
  String get aiConfiguredToast => 'AI assistant configured';

  @override
  String get aiConfigRemoved => 'AI configuration removed';

  @override
  String get addApiKey => 'Add API key';

  @override
  String get editApiKey => 'Edit API key';

  @override
  String get apiKeyLabel => 'Label';

  @override
  String get apiKeyLabelHint => 'e.g. Personal OpenAI';

  @override
  String get apiKeySaved => 'API key saved';

  @override
  String get testConnection => 'Test connection';

  @override
  String get testingConnection => 'Testing…';

  @override
  String get apiKeyValid => 'Connection successful — your key works';

  @override
  String get apiKeyDeleted => 'API key deleted';

  @override
  String get savedApiKeys => 'Saved API keys';

  @override
  String get noApiKeysTitle => 'No API keys yet';

  @override
  String get noApiKeysMessage =>
      'Add an API key to start using the AI assistant.';

  @override
  String get activeConfiguration => 'Active configuration';

  @override
  String get activeKey => 'Active';

  @override
  String keySelected(String name) {
    return 'Now using $name';
  }

  @override
  String get deleteApiKeyTitle => 'Delete API key';

  @override
  String deleteApiKeyMessage(String name) {
    return 'Delete \"$name\"? This can\'t be undone.';
  }

  @override
  String get removeAllKeysMessage =>
      'This removes every saved API key from this device.';

  @override
  String get tourSummaryTitle => 'Points & streak';

  @override
  String get tourSummaryBody =>
      'Your score at a glance: your total points and level. You earn points every time you complete a task. Your day streak (the flame) lives on the Daily Plan tab — it grows for each day you complete at least 90% of your plan, so keep it alive!';

  @override
  String get tourQuadrantsTitle => 'The Eisenhower Matrix';

  @override
  String get tourQuadrantsBody =>
      'Your tasks sit in four quadrants by importance and urgency: Do First, Schedule, Delegate, Eliminate. Tap a quadrant to open its tasks, and long-press a task then drag it to move it to another quadrant.';

  @override
  String get tourAddTitle => 'Add a task';

  @override
  String get tourAddBody =>
      'Tap + to create a task: choose its quadrant, set how many points it\'s worth (1–10) and an optional deadline, make it repeat daily/weekly/monthly, and add a checklist or extra reminders. Later, open the task and hit Complete to earn its points.';

  @override
  String get tourOrganizeTitle => 'Find & organise';

  @override
  String get tourOrganizeBody =>
      'Tap the calendar icon for an agenda that groups tasks by when they\'re due (overdue, today, this week…), or the search icon to search, filter by status and sort your tasks.';

  @override
  String get tourNavTitle => 'Explore everything';

  @override
  String get tourNavBody =>
      'This is the main menu — swipe the wheel to move between Tasks, Daily Plan, Rewards, the AI assistant, Statistics, Tracker and Settings. The item in the centre is the screen you\'re on.';

  @override
  String get tourPlanTitle => 'Plan your day';

  @override
  String get tourPlanBody =>
      'Build a time-blocked schedule for any day: tap + to add a block with a start/end time, colour and note, and get a reminder 10 minutes before it starts. Repeat a block as a habit, pin it to a place on the map, or attach a link. Tap a block to edit or delete it, double-tap to open its link, and hold it to open its place in Google Maps.';

  @override
  String get tourRewardsTitle => 'Reward yourself';

  @override
  String get tourRewardsBody =>
      'Turn points into motivation: tap + to create a reward and set its cost. Once you\'ve saved enough points, redeem it here — your balance is shown at the top and past redemptions are kept in the history.';

  @override
  String get tourAssistantTitle => 'Your AI assistant';

  @override
  String get tourAssistantBody =>
      'Chat in plain language to get things done: it can create, edit, complete and delete tasks, build your daily plan and habits, manage and redeem rewards, and answer questions about your points, streak and stats. Add your own API key in Settings to switch it on.';

  @override
  String get tourStatsTitle => 'Track your progress';

  @override
  String get tourStatsBody =>
      'See the bigger picture: your level and rank, unlocked achievements, current and longest streak, plan blocks completed per day this week and your weekly plan completion, plus the points your tasks earned. You can also buy a streak freeze here to protect your streak.';

  @override
  String get tourTrackerTitle => 'Progress trackers';

  @override
  String get tourTrackerBody =>
      'Break long-term goals into a checklist of milestones and tick them off one by one — like a student checking off chapters or a project\'s steps. Each tracker shows how many items are done.';

  @override
  String get tourTrackerAddTitle => 'Create a tracker';

  @override
  String get tourTrackerAddBody =>
      'Tap + to add a tracker: name it, pick a category, and list its checklist items. Then open it and tick each item off as you go — the ring and percentage fill up, and finishing them all is celebrated.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get letsGo => 'Let\'s go!';

  @override
  String get onboard1Title => 'Prioritise with the Eisenhower Matrix';

  @override
  String get onboard1Body =>
      'Sort tasks into four quadrants — Do First, Schedule, Delegate, Eliminate — so you always know what matters most.';

  @override
  String get onboard2Title => 'Earn points, avoid penalties';

  @override
  String get onboard2Body =>
      'Finish a task to earn its points. Miss a deadline and you lose half of them — so stay on track!';

  @override
  String get onboard3Title => 'Reward yourself';

  @override
  String get onboard3Body =>
      'Create custom rewards and redeem them with the points you earn. Productivity should feel good.';

  @override
  String get onboard4Title => 'Meet your AI assistant';

  @override
  String get onboard4Body =>
      'Add an API key in Settings and ask the assistant what to work on next, based on your real tasks.';

  @override
  String get navPlan => 'Plan';

  @override
  String get dailyPlanTitle => 'Daily Plan';

  @override
  String get planYesterday => 'Yesterday';

  @override
  String get planEmptyTitle => 'Your day is open';

  @override
  String get planEmptyHint =>
      'Add time blocks to plan your day — or ask the AI coach to build one for you.';

  @override
  String planProgressDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get addPlanEntry => 'Add time block';

  @override
  String get editPlanEntry => 'Edit time block';

  @override
  String get startTimeLabel => 'Start';

  @override
  String get endTimeLabel => 'End';

  @override
  String get setEndTime => 'Add end time';

  @override
  String get clearEndTime => 'Clear';

  @override
  String get colorLabel => 'Color';

  @override
  String get planNoteLabel => 'Note (optional)';

  @override
  String get planDeleteConfirm => 'Delete this time block?';

  @override
  String get pickDate => 'Pick date';

  @override
  String get planEndBeforeStart => 'End time must be after the start time.';

  @override
  String get planTimeInPast =>
      'You can\'t schedule a time that has already passed.';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaToday => 'Today';

  @override
  String get agendaTomorrow => 'Tomorrow';

  @override
  String get agendaThisWeek => 'This week';

  @override
  String get agendaLater => 'Later';

  @override
  String get agendaEmpty => 'No scheduled tasks';

  @override
  String get agendaEmptyHint =>
      'Tasks with a deadline show up here, grouped by day.';

  @override
  String get streakFreezeTitle => 'Streak freeze';

  @override
  String get streakFreezeDesc => 'Protects your streak from one missed day.';

  @override
  String streakFreezeOwned(int count) {
    return '$count owned';
  }

  @override
  String streakFreezeBuy(int cost) {
    return 'Buy · $cost pts';
  }

  @override
  String get streakFreezeMax => 'Max reached';

  @override
  String get streakFreezeBought => 'Streak freeze added!';

  @override
  String get notEnoughPointsShort => 'Not enough points';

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

  @override
  String get planRepeatLabel => 'Repeat';

  @override
  String get planRepeatNone => 'Does not repeat';

  @override
  String get planRepeatDaily => 'Daily';

  @override
  String get planRepeatWeekly => 'Weekly';

  @override
  String get planRepeatMonthly => 'Monthly';

  @override
  String planRepeatEveryDays(Object count) {
    return 'Every $count day(s)';
  }

  @override
  String planRepeatEveryWeeks(Object count) {
    return 'Every $count week(s)';
  }

  @override
  String planRepeatEveryMonths(Object count) {
    return 'Every $count month(s)';
  }

  @override
  String get planWeekdayMon => 'Mon';

  @override
  String get planWeekdayTue => 'Tue';

  @override
  String get planWeekdayWed => 'Wed';

  @override
  String get planWeekdayThu => 'Thu';

  @override
  String get planWeekdayFri => 'Fri';

  @override
  String get planWeekdaySat => 'Sat';

  @override
  String get planWeekdaySun => 'Sun';

  @override
  String get planRepeatPickWeekday => 'Pick at least one day of the week.';

  @override
  String get planRepeatNoEnd => 'Repeats with no end date';

  @override
  String planRepeatEndsOn(Object date) {
    return 'Ends on $date';
  }

  @override
  String get planRepeatSetEnd => 'Set end';

  @override
  String get planEditScopeTitle => 'Edit recurring plan';

  @override
  String get planEditScopeThis => 'This event only';

  @override
  String get planEditScopeFollowing => 'This and following events';

  @override
  String get planEditScopeAll => 'All events';

  @override
  String get planDeleteScopeTitle => 'Delete recurring plan';

  @override
  String get planDeleteScopeThis => 'Delete this day only';

  @override
  String get planDeleteScopeFollowing => 'Delete this and following';

  @override
  String get planDeleteSeries => 'Delete the whole series';

  @override
  String get planLocationLabel => 'Location';

  @override
  String get planLocationAdd => 'Add location';

  @override
  String get planLocationClear => 'Remove location';

  @override
  String get planLocationPickTitle => 'Pick location';

  @override
  String get planLocationNameHint => 'Place name or address';

  @override
  String get planLocationTapHint => 'Tap the map to drop a pin';

  @override
  String get planLocationSearchHint => 'Search a place or type a name';

  @override
  String get planLocationSearchNotFound => 'Place not found';

  @override
  String get planLocationUseCurrent => 'My location';

  @override
  String get planLocationConfirm => 'Use this location';

  @override
  String get planLocationOpenFailed => 'Couldn\'t open Google Maps';

  @override
  String get planLinkLabel => 'Link';

  @override
  String get planLinkHint => 'https://… (meeting, doc, ticket)';

  @override
  String get planLinkOpenFailed => 'Couldn\'t open the link';

  @override
  String get planLocationPermissionDenied => 'Location permission denied.';

  @override
  String get planLocationServiceOff => 'Location services are turned off.';

  @override
  String get planLocationError => 'Couldn\'t get your location.';

  @override
  String get navHealth => 'Health';

  @override
  String get bmiCardTitle => 'Your BMI';

  @override
  String get bmiNoProfileTitle => 'Track your health';

  @override
  String get bmiNoProfileMessage =>
      'Enter your gender, height and weight to see your BMI — the AI coach then puts together meal recommendations for your day.';

  @override
  String get bmiSetButton => 'Set my info';

  @override
  String get bmiFormTitle => 'Body info';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String get bmiInvalidInput => 'Enter a valid height and weight.';

  @override
  String get bmiUseLocationTitle => 'Use my location';

  @override
  String get bmiUseLocationSubtitle =>
      'Meal ideas match dishes common around where you live.';

  @override
  String get bmiCategoryUnderweight => 'Underweight';

  @override
  String get bmiCategoryNormal => 'Healthy';

  @override
  String get bmiCategoryOverweight => 'Overweight';

  @override
  String get bmiCategoryObese => 'Obese';

  @override
  String bmiBodySummary(String gender, String height, String weight) {
    return '$gender · $height cm · $weight kg';
  }

  @override
  String get healthMealsTitle => 'Meals for today';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String mealCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFat => 'Fat';

  @override
  String gramsValue(String grams) {
    return '$grams g';
  }

  @override
  String get healthTotalsTitle => 'Daily totals';

  @override
  String get mealsEmptyTitle => 'No meal plan yet';

  @override
  String get mealsEmptyMessage =>
      'Set your body info above and the AI coach will put together breakfast, lunch and dinner for you.';

  @override
  String get mealsGenerating => 'The AI coach is preparing your meals…';

  @override
  String get mealsRegenerate => 'New suggestions';

  @override
  String get mealsGenerated => 'Meal recommendations updated.';

  @override
  String get healthAiNotConfigured =>
      'Set up the AI assistant in Settings first — then meal recommendations can be generated.';

  @override
  String get healthLocationUnavailableTitle => 'Location unavailable';

  @override
  String get healthLocationServiceOffMessage =>
      'Location is turned off on this device, so meal ideas won\'t match your area. Generate without it?';

  @override
  String get healthLocationDeniedMessage =>
      'Location permission was denied, so meal ideas won\'t match your area. Generate without it?';

  @override
  String get healthGenerateAnyway => 'Generate anyway';

  @override
  String get healthChatHint =>
      'Want something different? Ask the AI coach, e.g. \"swap my lunch for something lighter\".';

  @override
  String get tourHealthTitle => 'Health & meals';

  @override
  String get tourHealthBody =>
      'Track your body and eat smarter: this tab shows your BMI and an AI-recommended meal plan for your day.';

  @override
  String get tourHealthBmiTitle => 'Start with your body info';

  @override
  String get tourHealthBmiBody =>
      'Enter your gender, height and weight to get your BMI — the AI coach then builds breakfast, lunch and dinner with calories and nutrition. Want changes? Just ask the coach in chat.';
}
