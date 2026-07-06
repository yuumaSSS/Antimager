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
  String get navTracker => 'トラッカー';

  @override
  String get newTracker => '新しいトラッカー';

  @override
  String get editTracker => 'トラッカーを編集';

  @override
  String get noTrackersTitle => 'トラッカーがありません';

  @override
  String get noTrackersMessage =>
      '目標の進捗を記録するトラッカーを作成しましょう。読んだ章、集めたアイテムなど、忘れたくない進捗を残せます。';

  @override
  String get trackerTitleHint => '例：生物の教科書を読む';

  @override
  String get trackerCategoryLabel => 'カテゴリー';

  @override
  String get trackerCategoryStudy => '勉強';

  @override
  String get trackerCategoryGaming => 'ゲーム';

  @override
  String get trackerCategoryFitness => 'フィットネス';

  @override
  String get trackerCategoryWork => '仕事';

  @override
  String get trackerCategoryOther => 'その他';

  @override
  String get trackerTargetLabel => '目標';

  @override
  String get trackerTargetHint => '任意';

  @override
  String get trackerUnitLabel => '単位';

  @override
  String get trackerUnitHint => '例：章';

  @override
  String get trackerStartValueLabel => '開始値';

  @override
  String get trackerStartValueHint => 'すでに進んでいる？任意';

  @override
  String get trackerNoteLabel => 'メモ（任意）';

  @override
  String get trackerLogProgress => '進捗を記録';

  @override
  String get trackerAddProgress => '進捗を追加';

  @override
  String get trackerEntryNoteLabel => 'メモ（任意）';

  @override
  String get trackerEnterAmount => '記録する数量を入力してください。';

  @override
  String get trackerDetailTitle => 'トラッカー';

  @override
  String get trackerNotFoundTitle => 'トラッカーが見つかりません';

  @override
  String get trackerNotFoundMessage => 'このトラッカーは削除された可能性があります。';

  @override
  String get deleteTrackerTitle => 'トラッカーを削除しますか？';

  @override
  String deleteTrackerMessage(String title) {
    return '「$title」と進捗履歴が完全に削除されます。';
  }

  @override
  String get trackerNoEntriesTitle => 'まだ進捗がありません';

  @override
  String get trackerNoEntriesMessage => '「進捗を記録」をタップして最初の一歩を記録しましょう。';

  @override
  String get trackerHistory => '履歴';

  @override
  String trackerProgressOf(String current, String target) {
    return '$target 中 $current';
  }

  @override
  String trackerRemaining(String amount) {
    return '残り $amount';
  }

  @override
  String get trackerComplete => 'すべて完了！🎉';

  @override
  String get trackerItemsLabel => 'チェックリスト';

  @override
  String get trackerItemHint => 'ステップを追加…';

  @override
  String get trackerAddItem => '項目を追加';

  @override
  String get trackerRemoveItem => '項目を削除';

  @override
  String get trackerNoItemsMessage => 'チェックリスト項目をいくつか追加して、この目標を一歩ずつ追跡しましょう。';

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
  String rewardDeleted(String name) {
    return '「$name」を削除しました。';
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
  String get pointsUnit => 'ポイント';

  @override
  String costRange(int min, int max) {
    return '$min〜$max ポイントを入力';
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
  String get planDoneThisWeekLabel => '完了したプランブロック';

  @override
  String get pointsThisWeekLabel => '今週のポイント';

  @override
  String get planCompletedLast7Days => '過去7日間に完了したプランブロック';

  @override
  String get planWeekCompletionTitle => '今週のプラン達成度';

  @override
  String planWeekRatio(int done, int total) {
    return '今週 $done / $total ブロック完了';
  }

  @override
  String get planWeekEmpty => 'デイリープランを立てると、ここに週間の進捗が表示されます。';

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
  String get stopGenerating => '停止';

  @override
  String get chatSuggestPlan => '今日の計画を立てて';

  @override
  String get chatSuggestProgress => '私の調子はどう？';

  @override
  String get chatSuggestPrioritize => '何に集中すべき？';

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
  String get exportChooseMethod => 'どの方法でエクスポートしますか？';

  @override
  String get saveToDevice => '端末に保存';

  @override
  String get saveToDeviceDesc => 'この端末のフォルダを選択';

  @override
  String get shareBackup => '共有';

  @override
  String get shareBackupDesc => '他のアプリに送る（ドライブ、メールなど）';

  @override
  String exportSavedTo(String path) {
    return 'バックアップを $path に保存しました';
  }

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
  String get tourSummaryBody =>
      'スコアがひと目で分かります。合計ポイントとレベルです。タスクを完了するたびにポイントが貯まります。連続日数（炎）はデイリープランのタブにあり、その日のプランを90%以上こなすと伸びます——途切れさせないようにしましょう！';

  @override
  String get tourQuadrantsTitle => 'アイゼンハワー・マトリクス';

  @override
  String get tourQuadrantsBody =>
      'タスクは重要度と緊急度で4つの領域に分かれます：すぐやる・計画する・任せる・やめる。領域をタップするとそのタスクが開き、タスクを長押ししてドラッグすると別の領域へ移動できます。';

  @override
  String get tourAddTitle => 'タスクを追加';

  @override
  String get tourAddBody =>
      '＋をタップしてタスクを作成：領域を選び、ポイント（1〜10）と任意の期限を設定し、毎日/毎週/毎月の繰り返しにしたり、チェックリストや追加リマインダーを付けられます。後でタスクを開いて「完了」をタップするとポイントが入ります。';

  @override
  String get tourOrganizeTitle => '検索と整理';

  @override
  String get tourOrganizeBody =>
      'カレンダーアイコンで期限ごと（期限切れ・今日・今週…）にまとめたアジェンダを表示、検索アイコンでタスクの検索・状態での絞り込み・並べ替えができます。';

  @override
  String get tourNavTitle => 'すべてを見る';

  @override
  String get tourNavBody =>
      'これがメインメニューです——ホイールをスワイプしてタスク、デイリープラン、ごほうび、AIアシスタント、統計、トラッカー、設定を切り替えます。中央の項目が今いる画面です。';

  @override
  String get tourPlanTitle => '一日を計画する';

  @override
  String get tourPlanBody =>
      '任意の日のタイムブロックを作成：+ をタップして開始/終了時刻・色・メモ付きのブロックを追加すると、開始10分前に通知されます。ブロックは習慣として繰り返したり、地図上の場所に固定したり、リンクを添付したりできます。タップで編集・削除、ダブルタップでリンクを開き、長押しで Google マップの場所を開きます。';

  @override
  String get tourRewardsTitle => '自分にご褒美を';

  @override
  String get tourRewardsBody =>
      'ポイントをやる気に変えましょう：＋でごほうびを作り、必要ポイントを設定します。ポイントが貯まったらここで交換——残高は上部に表示され、交換履歴も保存されます。';

  @override
  String get tourAssistantTitle => 'あなたの AI アシスタント';

  @override
  String get tourAssistantBody =>
      '普通の言葉でチャットするだけで多くのことができます：タスクの作成・編集・完了・削除、デイリープランや習慣づくり、ごほうびの管理・交換、ポイントや連続日数・統計の質問に対応します。設定で自分のAPIキーを追加すると使えます。';

  @override
  String get tourStatsTitle => '進捗を確認';

  @override
  String get tourStatsBody =>
      '全体像を把握：レベルとランク、解除した実績、現在と最長の連続日数、今週の日別に完了したプランブロックと週間のプラン達成度、そしてタスクで得たポイントが分かります。ここで連続日数を守るストリークフリーズも購入できます。';

  @override
  String get tourTrackerTitle => '進捗トラッカー';

  @override
  String get tourTrackerBody =>
      '長期的な目標をマイルストーンのチェックリストに分け、一つずつチェックしていきます——学生なら章を、プロジェクトなら各ステップを。各トラッカーは完了した項目数を表示します。';

  @override
  String get tourTrackerAddTitle => 'トラッカーを作成';

  @override
  String get tourTrackerAddBody =>
      '＋をタップしてトラッカーを追加：名前を付け、カテゴリーを選び、チェックリスト項目を並べます。開いて各項目をチェックすると——リングとパーセントが満ち、すべて完了すると祝福されます。';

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
  String get navPlan => 'プラン';

  @override
  String get dailyPlanTitle => 'デイリープラン';

  @override
  String get planYesterday => '昨日';

  @override
  String get planEmptyTitle => '今日はまだ空です';

  @override
  String get planEmptyHint => 'タイムブロックを追加して一日を計画しましょう — またはAIコーチに作ってもらいましょう。';

  @override
  String planProgressDone(int done, int total) {
    return '$done / $total 完了';
  }

  @override
  String get addPlanEntry => 'タイムブロックを追加';

  @override
  String get editPlanEntry => 'タイムブロックを編集';

  @override
  String get startTimeLabel => '開始';

  @override
  String get endTimeLabel => '終了';

  @override
  String get setEndTime => '終了時刻を追加';

  @override
  String get clearEndTime => 'クリア';

  @override
  String get colorLabel => '色';

  @override
  String get planNoteLabel => 'メモ（任意）';

  @override
  String get planDeleteConfirm => 'このタイムブロックを削除しますか？';

  @override
  String get pickDate => '日付を選択';

  @override
  String get planEndBeforeStart => '終了時刻は開始時刻より後にしてください。';

  @override
  String get planTimeInPast => '過ぎた時刻は予定できません。';

  @override
  String get agendaTitle => 'アジェンダ';

  @override
  String get agendaToday => '今日';

  @override
  String get agendaTomorrow => '明日';

  @override
  String get agendaThisWeek => '今週';

  @override
  String get agendaLater => '後で';

  @override
  String get agendaEmpty => '予定されたタスクはありません';

  @override
  String get agendaEmptyHint => '期限のあるタスクが日付ごとにここに表示されます。';

  @override
  String get streakFreezeTitle => 'ストリークフリーズ';

  @override
  String get streakFreezeDesc => '1日休んでもストリークを守ります。';

  @override
  String streakFreezeOwned(int count) {
    return '$count 個所持';
  }

  @override
  String streakFreezeBuy(int cost) {
    return '購入 · $cost ポイント';
  }

  @override
  String get streakFreezeMax => '上限に達しました';

  @override
  String get streakFreezeBought => 'ストリークフリーズを追加しました！';

  @override
  String get notEnoughPointsShort => 'ポイントが足りません';

  @override
  String get dropToMove => '象限にドロップして移動';

  @override
  String movedToQuadrant(String quadrant) {
    return '$quadrant に移動しました';
  }

  @override
  String get recurrenceLabel => '繰り返し';

  @override
  String get recurrenceNone => '繰り返さない';

  @override
  String get recurrenceDaily => '毎日';

  @override
  String get recurrenceWeekly => '毎週';

  @override
  String get recurrenceMonthly => '毎月';

  @override
  String get recurringNote => '完了すると次回分が自動的に作成されます。';

  @override
  String get subtasksLabel => 'チェックリスト';

  @override
  String get addSubtask => '項目を追加';

  @override
  String get subtaskHint => 'チェックリスト項目';

  @override
  String get removeSubtask => '項目を削除';

  @override
  String subtaskProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get searchAndFilter => '検索とフィルター';

  @override
  String get searchTasksHint => 'タスクを検索…';

  @override
  String get noMatchingTasks => '一致するタスクがありません';

  @override
  String get noMatchingTasksHint => '別のキーワードやフィルターをお試しください。';

  @override
  String get sortLabel => '並び替え';

  @override
  String get sortDeadline => '期限';

  @override
  String get sortPoints => 'ポイント';

  @override
  String get sortRecent => '新しい順';

  @override
  String get filterStatus => 'ステータス';

  @override
  String get filterAll => 'すべて';

  @override
  String get statusActiveLabel => '進行中';

  @override
  String get statusCompletedLabel => '完了';

  @override
  String get statusArchivedLabel => 'アーカイブ済み';

  @override
  String levelTitle(int level) {
    return 'レベル $level';
  }

  @override
  String levelProgress(int points, int target, int next) {
    return 'レベル $next まで $points / $target ポイント';
  }

  @override
  String get maxLevelReached => '最大レベルに到達しました！';

  @override
  String get achievementsTitle => '実績';

  @override
  String get achievementUnlocked => '実績を解除しました！';

  @override
  String get achievementLocked => '未解除';

  @override
  String achievementsProgress(int unlocked, int total) {
    return '$unlocked / $total 解除済み';
  }

  @override
  String get achFirstTaskName => '最初の一歩';

  @override
  String get achFirstTaskDesc => '最初のタスクを完了する。';

  @override
  String get achTenTasksName => '軌道に乗る';

  @override
  String get achTenTasksDesc => 'タスクを10個完了する。';

  @override
  String get achFiftyTasksName => '生産性マシン';

  @override
  String get achFiftyTasksDesc => 'タスクを50個完了する。';

  @override
  String get achHundredTasksName => 'センチュリオン';

  @override
  String get achHundredTasksDesc => 'タスクを100個完了する。';

  @override
  String get achStreak3Name => '好調';

  @override
  String get achStreak3Desc => '3日連続を達成する。';

  @override
  String get achStreak7Name => '止まらない';

  @override
  String get achStreak7Desc => '7日連続を達成する。';

  @override
  String get achStreak30Name => '習慣の達人';

  @override
  String get achStreak30Desc => '30日連続を達成する。';

  @override
  String get achPoints500Name => 'ポイントコレクター';

  @override
  String get achPoints500Desc => '累計500ポイント獲得する。';

  @override
  String get achPoints1000Name => 'ポイントの貯め込み屋';

  @override
  String get achPoints1000Desc => '累計1000ポイント獲得する。';

  @override
  String get planRepeatLabel => '繰り返し';

  @override
  String get planRepeatNone => '繰り返さない';

  @override
  String get planRepeatDaily => '毎日';

  @override
  String get planRepeatWeekly => '毎週';

  @override
  String get planRepeatMonthly => '毎月';

  @override
  String planRepeatEveryDays(Object count) {
    return '$count日ごと';
  }

  @override
  String planRepeatEveryWeeks(Object count) {
    return '$count週間ごと';
  }

  @override
  String planRepeatEveryMonths(Object count) {
    return '$countか月ごと';
  }

  @override
  String get planWeekdayMon => '月';

  @override
  String get planWeekdayTue => '火';

  @override
  String get planWeekdayWed => '水';

  @override
  String get planWeekdayThu => '木';

  @override
  String get planWeekdayFri => '金';

  @override
  String get planWeekdaySat => '土';

  @override
  String get planWeekdaySun => '日';

  @override
  String get planRepeatPickWeekday => '曜日を1つ以上選択してください。';

  @override
  String get planRepeatNoEnd => '終了日なしで繰り返す';

  @override
  String planRepeatEndsOn(Object date) {
    return '$date に終了';
  }

  @override
  String get planRepeatSetEnd => '終了を設定';

  @override
  String get planEditScopeTitle => '繰り返し予定を編集';

  @override
  String get planEditScopeThis => 'この予定のみ';

  @override
  String get planEditScopeFollowing => 'この予定以降';

  @override
  String get planEditScopeAll => 'すべての予定';

  @override
  String get planDeleteScopeTitle => '繰り返し予定を削除';

  @override
  String get planDeleteScopeThis => 'この日のみ削除';

  @override
  String get planDeleteScopeFollowing => 'この日以降を削除';

  @override
  String get planDeleteSeries => 'シリーズ全体を削除';

  @override
  String get planLocationLabel => '場所';

  @override
  String get planLocationAdd => '場所を追加';

  @override
  String get planLocationClear => '場所を削除';

  @override
  String get planLocationPickTitle => '場所を選択';

  @override
  String get planLocationNameHint => '場所の名前または住所';

  @override
  String get planLocationTapHint => '地図をタップしてピンを置く';

  @override
  String get planLocationSearchHint => '場所を検索または名前を入力';

  @override
  String get planLocationSearchNotFound => '場所が見つかりません';

  @override
  String get planLocationUseCurrent => '現在地';

  @override
  String get planLocationConfirm => 'この場所を使う';

  @override
  String get planLocationOpenFailed => 'Google マップを開けませんでした';

  @override
  String get planLinkLabel => 'リンク';

  @override
  String get planLinkHint => 'https://…（会議・ドキュメントなど）';

  @override
  String get planLinkOpenFailed => 'リンクを開けませんでした';

  @override
  String get planLocationPermissionDenied => '位置情報の権限が拒否されました。';

  @override
  String get planLocationServiceOff => '位置情報サービスがオフです。';

  @override
  String get planLocationError => '現在地を取得できませんでした。';

  @override
  String get navHealth => 'ヘルス';

  @override
  String get bmiCardTitle => 'あなたのBMI';

  @override
  String get bmiNoProfileTitle => '健康を記録しよう';

  @override
  String get bmiNoProfileMessage =>
      '性別・身長・体重を入力するとBMIが表示され、AIコーチが1日の食事プランを提案します。';

  @override
  String get bmiSetButton => '情報を入力';

  @override
  String get bmiFormTitle => 'からだの情報';

  @override
  String get genderLabel => '性別';

  @override
  String get genderMale => '男性';

  @override
  String get genderFemale => '女性';

  @override
  String get heightLabel => '身長（cm）';

  @override
  String get weightLabel => '体重（kg）';

  @override
  String get bmiInvalidInput => '有効な身長と体重を入力してください。';

  @override
  String get bmiUseLocationTitle => '現在地を使う';

  @override
  String get bmiUseLocationSubtitle => '住んでいる地域でよく食べられる料理をおすすめします。';

  @override
  String get bmiCategoryUnderweight => 'やせ型';

  @override
  String get bmiCategoryNormal => '標準';

  @override
  String get bmiCategoryOverweight => '太り気味';

  @override
  String get bmiCategoryObese => '肥満';

  @override
  String bmiBodySummary(String gender, String height, String weight) {
    return '$gender · $height cm · $weight kg';
  }

  @override
  String get healthMealsTitle => '今日の食事';

  @override
  String get mealBreakfast => '朝食';

  @override
  String get mealLunch => '昼食';

  @override
  String get mealDinner => '夕食';

  @override
  String mealCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get macroProtein => 'たんぱく質';

  @override
  String get macroCarbs => '炭水化物';

  @override
  String get macroFat => '脂質';

  @override
  String gramsValue(String grams) {
    return '$grams g';
  }

  @override
  String get healthTotalsTitle => '1日の合計';

  @override
  String get mealsEmptyTitle => '食事プランはまだありません';

  @override
  String get mealsEmptyMessage => '上でからだの情報を入力すると、AIコーチが朝食・昼食・夕食を提案します。';

  @override
  String get mealsGenerating => 'AIコーチが食事を準備しています…';

  @override
  String get mealsRegenerate => '別の提案';

  @override
  String get mealsGenerated => '食事の提案を更新しました。';

  @override
  String get healthAiNotConfigured =>
      '先に設定でAIアシスタントを設定してください。その後、食事の提案を作成できます。';

  @override
  String get healthLocationUnavailableTitle => '位置情報が利用できません';

  @override
  String get healthLocationServiceOffMessage =>
      '端末の位置情報サービスがオフのため、食事の提案が地域に合わなくなります。位置情報なしで作成しますか？';

  @override
  String get healthLocationDeniedMessage =>
      '位置情報の権限が拒否されているため、食事の提案が地域に合わなくなります。位置情報なしで作成しますか？';

  @override
  String get healthGenerateAnyway => 'そのまま作成';

  @override
  String get healthChatHint => '変えたいときはAIコーチに頼んでください。例：「昼食をもっと軽いものにして」';

  @override
  String get tourHealthTitle => 'ヘルスと食事';

  @override
  String get tourHealthBody =>
      'からだを記録して、かしこく食べましょう。このタブではBMIとAIおすすめの1日の食事プランが見られます。';

  @override
  String get tourHealthBmiTitle => 'まずはからだの情報から';

  @override
  String get tourHealthBmiBody =>
      '性別・身長・体重を入力するとBMIが表示され、AIコーチがカロリーと栄養つきの朝・昼・夕食を提案します。変えたいときはチャットで頼めます。';
}
