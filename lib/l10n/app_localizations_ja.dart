// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navTasks => 'タスク';

  @override
  String get navRewards => 'ごほうび';

  @override
  String get navCoach => 'アシスタント';

  @override
  String get navStats => '統計';

  @override
  String get navSettings => '設定';

  @override
  String get save => '保存';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get edit => '編集';

  @override
  String get retry => '再試行';

  @override
  String get somethingWrong => '問題が発生しました。';

  @override
  String get quadrantDoFirst => 'すぐやる';

  @override
  String get quadrantSchedule => '予定する';

  @override
  String get quadrantDelegate => '任せる';

  @override
  String get quadrantEliminate => 'やめる';

  @override
  String get quadrantDoFirstSub => '重要・緊急';

  @override
  String get quadrantScheduleSub => '重要・緊急でない';

  @override
  String get quadrantDelegateSub => '重要でない・緊急';

  @override
  String get quadrantEliminateSub => '重要でない・緊急でない';

  @override
  String get myTasks => 'マイタスク';

  @override
  String get newTask => '新しいタスク';

  @override
  String get nothingHereTitle => 'まだ何もありません';

  @override
  String nothingHereMessage(String quadrant) {
    return '最初の「$quadrant」タスクを追加して、ポイントを貯めましょう。';
  }

  @override
  String pointsEarned(int points) {
    return '🎉 +$points ポイント！よくできました。';
  }

  @override
  String get editTask => 'タスクを編集';

  @override
  String get titleLabel => 'タイトル';

  @override
  String get titleHint => '何をやりますか？';

  @override
  String get descriptionOptional => '説明（任意）';

  @override
  String get quadrantLabel => '象限';

  @override
  String get pointsLabel => 'ポイント';

  @override
  String get titleRequired => 'タイトルは必須です';

  @override
  String get addDeadline => '締め切りを追加（任意）';

  @override
  String get clearDeadline => '締め切りを消す';

  @override
  String get createTask => 'タスクを作成';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get couldNotSaveTask => 'タスクを保存できませんでした';

  @override
  String get copiedToClipboard => 'クリップボードにコピーしました';

  @override
  String get remindersLabel => 'リマインダー';

  @override
  String get reminderDefaultNote => '締め切りの1時間前に必ず通知します。さらに最大3件追加できます。';

  @override
  String get reminderNeedsDeadline => 'リマインダーを追加するには締め切りを設定してください。';

  @override
  String get addReminder => 'リマインダーを追加';

  @override
  String get removeReminder => 'リマインダーを削除';

  @override
  String get maxRemindersReached => 'カスタムリマインダーは最大3件までです。';

  @override
  String get reminderOutOfRange => '未来かつ締め切りより前の時刻を選んでください。';

  @override
  String get deadlineInPast => '締め切りは未来の日時にしてください。';

  @override
  String get task => 'タスク';

  @override
  String completeWithPoints(int points) {
    return '完了  ·  +$points';
  }

  @override
  String get moveToQuadrant => '象限を移動';

  @override
  String get completed => '完了';

  @override
  String get noDeadline => '締め切りなし';

  @override
  String get overdue => '期限切れ';

  @override
  String get deleteTaskTitle => 'タスクを削除しますか？';

  @override
  String get deleteTaskMessage => 'この操作は取り消せません。ポイントは変わりません。';

  @override
  String get taskNoLongerExists => 'このタスクは存在しません。';

  @override
  String pointsBang(int points) {
    return '🎉 +$points ポイント！';
  }

  @override
  String get rewards => 'ごほうび';

  @override
  String get newReward => '新しいごほうび';

  @override
  String get redemptionHistory => '交換履歴';

  @override
  String get yourBalance => 'あなたの残高';

  @override
  String pointsValue(int points) {
    return '$points ポイント';
  }

  @override
  String get noRewardsTitle => 'まだごほうびがありません';

  @override
  String get noRewardsMessage => 'ごほうびを作って、十分なポイントが貯まったら自分にごほうびを。';

  @override
  String get redeem => '交換';

  @override
  String needMore(int points) {
    return 'あと $points ポイント';
  }

  @override
  String rewardRedeemed(String name) {
    return 'お楽しみください！「$name」を交換しました。';
  }

  @override
  String get deleteRewardTitle => 'ごほうびを削除しますか？';

  @override
  String deleteRewardMessage(String name) {
    return '「$name」を削除します。';
  }

  @override
  String get editReward => 'ごほうびを編集';

  @override
  String get rewardName => 'ごほうびの名前';

  @override
  String get rewardNameHint => '例：映画鑑賞';

  @override
  String get nameRequired => '名前は必須です';

  @override
  String get cost => '必要ポイント';

  @override
  String costValue(int cost) {
    return '$cost ポイント';
  }

  @override
  String get createReward => 'ごほうびを作成';

  @override
  String get couldNotSaveReward => 'ごほうびを保存できませんでした';

  @override
  String get noRedemptionsTitle => 'まだ交換履歴がありません';

  @override
  String get noRedemptionsMessage => 'ごほうびを交換すると、ここに表示されます。';

  @override
  String get statistics => '統計';

  @override
  String get dayStreak => '連続日数';

  @override
  String get bestStreak => '最高連続';

  @override
  String get doneThisWeek => '今週の完了';

  @override
  String get pointsThisWeekLabel => '今週のポイント';

  @override
  String get completedLast7Days => '過去7日間の完了数';

  @override
  String get quadrantDistribution => '象限の分布';

  @override
  String get distributionEmpty => 'タスクを完了すると分布が表示されます。';

  @override
  String get aiCoach => 'AI アシスタント';

  @override
  String get newConversation => '新しい会話';

  @override
  String get setupCoachTitle => 'AI アシスタントを設定';

  @override
  String get setupCoachMessage => '設定でAIプロバイダーとAPIキーを追加すると、タスクについて話せます。';

  @override
  String get askAnythingTitle => 'なんでも聞いて';

  @override
  String get askAnythingMessage =>
      '一日の計画やタスク管理ができます — 例：「『牛乳を買う』をすぐやるに5ポイントで追加」「レポートを予定するへ移動」「ジムのタスクを削除」。';

  @override
  String get askCoachHint => 'アシスタントに質問…';

  @override
  String get appearance => '外観';

  @override
  String get language => '言語';

  @override
  String get themeSystem => 'システムに従う';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get apiKey => 'API キー';

  @override
  String aiConfigured(String provider) {
    return '$provider を設定済み';
  }

  @override
  String get notConfigured => '未設定';

  @override
  String get dataSection => 'データ';

  @override
  String get exportData => 'データをエクスポート';

  @override
  String get exportDataDesc => 'すべてのタスク・報酬・進捗のバックアップファイルを保存';

  @override
  String get importData => 'データをインポート';

  @override
  String get importDataDesc => 'バックアップファイルからすべて復元';

  @override
  String get importWarning => '現在のすべてのタスク・報酬・進捗をバックアップで置き換えます。元に戻せません。続行しますか？';

  @override
  String get importSuccess => 'バックアップからデータを復元しました';

  @override
  String get help => 'ヘルプ';

  @override
  String get replayTutorial => 'チュートリアルをもう一度';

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
  String get provider => 'プロバイダー';

  @override
  String get model => 'モデル';

  @override
  String get apiKeyHint => 'シークレットキーを貼り付け';

  @override
  String get apiKeyNote => 'キーはこの端末に暗号化して保存され、選択したAIプロバイダーにのみ送信されます。';

  @override
  String get removeAiConfig => 'AI 設定を削除';

  @override
  String get enterApiKey => 'API キーを入力してください';

  @override
  String get aiConfiguredToast => 'AI アシスタントを設定しました';

  @override
  String get aiConfigRemoved => 'AI 設定を削除しました';

  @override
  String get addApiKey => 'API キーを追加';

  @override
  String get editApiKey => 'API キーを編集';

  @override
  String get apiKeyLabel => 'ラベル';

  @override
  String get apiKeyLabelHint => '例：個人用 OpenAI';

  @override
  String get apiKeySaved => 'API キーを保存しました';

  @override
  String get testConnection => '接続をテスト';

  @override
  String get testingConnection => 'テスト中…';

  @override
  String get apiKeyValid => '接続成功 — キーは有効です';

  @override
  String get apiKeyDeleted => 'API キーを削除しました';

  @override
  String get savedApiKeys => '保存済みの API キー';

  @override
  String get noApiKeysTitle => 'API キーがまだありません';

  @override
  String get noApiKeysMessage => 'API キーを追加して AI アシスタントを使い始めましょう。';

  @override
  String get activeConfiguration => '現在の設定';

  @override
  String get activeKey => '使用中';

  @override
  String keySelected(String name) {
    return '$name を使用します';
  }

  @override
  String get deleteApiKeyTitle => 'API キーを削除';

  @override
  String deleteApiKeyMessage(String name) {
    return '「$name」を削除しますか？この操作は元に戻せません。';
  }

  @override
  String get removeAllKeysMessage => 'この端末に保存されたすべての API キーを削除します。';

  @override
  String get tourSummaryTitle => 'ポイントと連続記録';

  @override
  String get tourSummaryBody => 'タスクを完了してポイントを獲得し、毎日の連続記録を維持しましょう。';

  @override
  String get tourQuadrantsTitle => 'アイゼンハワー・マトリクス';

  @override
  String get tourQuadrantsBody => 'タスクを4つの象限に分けて、何を最初にすべきか常に把握できます。';

  @override
  String get tourAddTitle => 'タスクを追加';

  @override
  String get tourAddBody => 'ここをタップしてタスクを作成し、象限・ポイント・期限・カスタムリマインダーを設定します。';

  @override
  String get tourNavTitle => 'すべてを見る';

  @override
  String get tourNavBody => 'タスク、報酬、AI コーチ、統計、設定を切り替えられます。';

  @override
  String get tourRewardsTitle => '自分にご褒美を';

  @override
  String get tourRewardsBody => '獲得したポイントを、ここで作る自分だけの報酬に使えます。';

  @override
  String get tourAssistantTitle => 'あなたの AI アシスタント';

  @override
  String get tourAssistantBody =>
      'チャットで一日を計画し、タスクや報酬の作成・編集・削除、ポイント・連続記録・統計の確認ができます。';

  @override
  String get tourStatsTitle => '進捗を確認';

  @override
  String get tourStatsBody => '連続記録、週ごとの完了数、タスクの内訳を確認できます。';

  @override
  String get skip => 'スキップ';

  @override
  String get next => '次へ';

  @override
  String get letsGo => 'はじめよう！';

  @override
  String get onboard1Title => 'アイゼンハワー・マトリクスで優先順位を';

  @override
  String get onboard1Body =>
      'タスクを4つの象限（すぐやる・予定する・任せる・やめる）に分けて、何が一番大事かを常に把握しましょう。';

  @override
  String get onboard2Title => 'ポイントを稼ぎ、減点を避ける';

  @override
  String get onboard2Body => 'タスクを完了するとポイント獲得。締め切りを過ぎると半分失います — だから計画的に！';

  @override
  String get onboard3Title => '自分にごほうびを';

  @override
  String get onboard3Body => '好きなごほうびを作り、貯めたポイントで交換しましょう。生産性は楽しくあるべきです。';

  @override
  String get onboard4Title => 'AI アシスタントに会おう';

  @override
  String get onboard4Body => '設定でAPIキーを追加し、実際のタスクに基づいて次に何をすべきかアシスタントに聞きましょう。';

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
