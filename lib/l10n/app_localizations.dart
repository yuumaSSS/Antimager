import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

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
    Locale('id'),
    Locale('ja'),
    Locale('zh'),
  ];

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @navCoach.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get navCoach;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navTracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get navTracker;

  /// No description provided for @newTracker.
  ///
  /// In en, this message translates to:
  /// **'New tracker'**
  String get newTracker;

  /// No description provided for @editTracker.
  ///
  /// In en, this message translates to:
  /// **'Edit tracker'**
  String get editTracker;

  /// No description provided for @noTrackersTitle.
  ///
  /// In en, this message translates to:
  /// **'No trackers yet'**
  String get noTrackersTitle;

  /// No description provided for @noTrackersMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a tracker to follow your progress toward a goal — chapters studied, items farmed, anything you don\'t want to lose track of.'**
  String get noTrackersMessage;

  /// No description provided for @trackerTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read Biology textbook'**
  String get trackerTitleHint;

  /// No description provided for @trackerCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get trackerCategoryLabel;

  /// No description provided for @trackerCategoryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get trackerCategoryStudy;

  /// No description provided for @trackerCategoryGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get trackerCategoryGaming;

  /// No description provided for @trackerCategoryFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get trackerCategoryFitness;

  /// No description provided for @trackerCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get trackerCategoryWork;

  /// No description provided for @trackerCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get trackerCategoryOther;

  /// No description provided for @trackerTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get trackerTargetLabel;

  /// No description provided for @trackerTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get trackerTargetHint;

  /// No description provided for @trackerUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get trackerUnitLabel;

  /// No description provided for @trackerUnitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. chapters'**
  String get trackerUnitHint;

  /// No description provided for @trackerStartValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting value'**
  String get trackerStartValueLabel;

  /// No description provided for @trackerStartValueHint.
  ///
  /// In en, this message translates to:
  /// **'Already partway? Optional'**
  String get trackerStartValueHint;

  /// No description provided for @trackerNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get trackerNoteLabel;

  /// No description provided for @trackerLogProgress.
  ///
  /// In en, this message translates to:
  /// **'Log progress'**
  String get trackerLogProgress;

  /// No description provided for @trackerAddProgress.
  ///
  /// In en, this message translates to:
  /// **'Add progress'**
  String get trackerAddProgress;

  /// No description provided for @trackerEntryNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get trackerEntryNoteLabel;

  /// No description provided for @trackerEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to log.'**
  String get trackerEnterAmount;

  /// No description provided for @trackerDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get trackerDetailTitle;

  /// No description provided for @trackerNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker not found'**
  String get trackerNotFoundTitle;

  /// No description provided for @trackerNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This tracker may have been deleted.'**
  String get trackerNotFoundMessage;

  /// No description provided for @deleteTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete tracker?'**
  String get deleteTrackerTitle;

  /// No description provided for @deleteTrackerMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and its progress history will be permanently deleted.'**
  String deleteTrackerMessage(String title);

  /// No description provided for @trackerNoEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No progress yet'**
  String get trackerNoEntriesTitle;

  /// No description provided for @trackerNoEntriesMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap “Log progress” to record your first step.'**
  String get trackerNoEntriesMessage;

  /// No description provided for @trackerHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get trackerHistory;

  /// No description provided for @trackerProgressOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String trackerProgressOf(String current, String target);

  /// No description provided for @trackerRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String trackerRemaining(String amount);

  /// No description provided for @trackerComplete.
  ///
  /// In en, this message translates to:
  /// **'All done! 🎉'**
  String get trackerComplete;

  /// No description provided for @trackerItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get trackerItemsLabel;

  /// No description provided for @trackerItemHint.
  ///
  /// In en, this message translates to:
  /// **'Add a step…'**
  String get trackerItemHint;

  /// No description provided for @trackerAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get trackerAddItem;

  /// No description provided for @trackerRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get trackerRemoveItem;

  /// No description provided for @trackerNoItemsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a few checklist items to track this goal step by step.'**
  String get trackerNoItemsMessage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWrong;

  /// No description provided for @quadrantDoFirst.
  ///
  /// In en, this message translates to:
  /// **'Do First'**
  String get quadrantDoFirst;

  /// No description provided for @quadrantSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get quadrantSchedule;

  /// No description provided for @quadrantDelegate.
  ///
  /// In en, this message translates to:
  /// **'Delegate'**
  String get quadrantDelegate;

  /// No description provided for @quadrantEliminate.
  ///
  /// In en, this message translates to:
  /// **'Eliminate'**
  String get quadrantEliminate;

  /// No description provided for @quadrantDoFirstSub.
  ///
  /// In en, this message translates to:
  /// **'Important & Urgent'**
  String get quadrantDoFirstSub;

  /// No description provided for @quadrantScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'Important · Not Urgent'**
  String get quadrantScheduleSub;

  /// No description provided for @quadrantDelegateSub.
  ///
  /// In en, this message translates to:
  /// **'Not Important · Urgent'**
  String get quadrantDelegateSub;

  /// No description provided for @quadrantEliminateSub.
  ///
  /// In en, this message translates to:
  /// **'Not Important · Not Urgent'**
  String get quadrantEliminateSub;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasks;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get newTask;

  /// No description provided for @nothingHereTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHereTitle;

  /// No description provided for @nothingHereMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first \"{quadrant}\" task and start earning points.'**
  String nothingHereMessage(String quadrant);

  /// No description provided for @pointsEarned.
  ///
  /// In en, this message translates to:
  /// **'🎉 +{points} points! Great job.'**
  String pointsEarned(int points);

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to get done?'**
  String get titleHint;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @quadrantLabel.
  ///
  /// In en, this message translates to:
  /// **'Quadrant'**
  String get quadrantLabel;

  /// No description provided for @pointsLabel.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get pointsLabel;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @addDeadline.
  ///
  /// In en, this message translates to:
  /// **'Add deadline (optional)'**
  String get addDeadline;

  /// No description provided for @clearDeadline.
  ///
  /// In en, this message translates to:
  /// **'Clear deadline'**
  String get clearDeadline;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @couldNotSaveTask.
  ///
  /// In en, this message translates to:
  /// **'Could not save task'**
  String get couldNotSaveTask;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @remindersLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersLabel;

  /// No description provided for @reminderDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll always be reminded 1 hour before the deadline. Add up to 3 more.'**
  String get reminderDefaultNote;

  /// No description provided for @reminderNeedsDeadline.
  ///
  /// In en, this message translates to:
  /// **'Set a deadline to add reminders.'**
  String get reminderNeedsDeadline;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @maxRemindersReached.
  ///
  /// In en, this message translates to:
  /// **'You can add at most 3 custom reminders.'**
  String get maxRemindersReached;

  /// No description provided for @reminderOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future and before the deadline.'**
  String get reminderOutOfRange;

  /// No description provided for @deadlineInPast.
  ///
  /// In en, this message translates to:
  /// **'Deadline must be in the future.'**
  String get deadlineInPast;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @completeWithPoints.
  ///
  /// In en, this message translates to:
  /// **'Complete  ·  +{points}'**
  String completeWithPoints(int points);

  /// No description provided for @moveToQuadrant.
  ///
  /// In en, this message translates to:
  /// **'Move to quadrant'**
  String get moveToQuadrant;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get noDeadline;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @deleteTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get deleteTaskTitle;

  /// No description provided for @deleteTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. No points will change.'**
  String get deleteTaskMessage;

  /// No description provided for @taskNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This task no longer exists.'**
  String get taskNoLongerExists;

  /// No description provided for @pointsBang.
  ///
  /// In en, this message translates to:
  /// **'🎉 +{points} points!'**
  String pointsBang(int points);

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @newReward.
  ///
  /// In en, this message translates to:
  /// **'New Reward'**
  String get newReward;

  /// No description provided for @redemptionHistory.
  ///
  /// In en, this message translates to:
  /// **'Redemption History'**
  String get redemptionHistory;

  /// No description provided for @yourBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get yourBalance;

  /// No description provided for @pointsValue.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String pointsValue(int points);

  /// No description provided for @noRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No rewards yet'**
  String get noRewardsTitle;

  /// No description provided for @noRewardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create rewards to treat yourself when you earn enough points.'**
  String get noRewardsMessage;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeem;

  /// No description provided for @needMore.
  ///
  /// In en, this message translates to:
  /// **'Need {points} more'**
  String needMore(int points);

  /// No description provided for @rewardRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Enjoy! \"{name}\" redeemed.'**
  String rewardRedeemed(String name);

  /// No description provided for @rewardDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted.'**
  String rewardDeleted(String name);

  /// No description provided for @deleteRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reward?'**
  String get deleteRewardTitle;

  /// No description provided for @deleteRewardMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{name}\".'**
  String deleteRewardMessage(String name);

  /// No description provided for @editReward.
  ///
  /// In en, this message translates to:
  /// **'Edit Reward'**
  String get editReward;

  /// No description provided for @rewardName.
  ///
  /// In en, this message translates to:
  /// **'Reward name'**
  String get rewardName;

  /// No description provided for @rewardNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Movie night'**
  String get rewardNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @costValue.
  ///
  /// In en, this message translates to:
  /// **'{cost} pts'**
  String costValue(int cost);

  /// No description provided for @pointsUnit.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pointsUnit;

  /// No description provided for @costRange.
  ///
  /// In en, this message translates to:
  /// **'Enter {min}–{max} points'**
  String costRange(int min, int max);

  /// No description provided for @createReward.
  ///
  /// In en, this message translates to:
  /// **'Create Reward'**
  String get createReward;

  /// No description provided for @couldNotSaveReward.
  ///
  /// In en, this message translates to:
  /// **'Could not save reward'**
  String get couldNotSaveReward;

  /// No description provided for @noRedemptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No redemptions yet'**
  String get noRedemptionsTitle;

  /// No description provided for @noRedemptionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Once you redeem a reward, it will show up here.'**
  String get noRedemptionsMessage;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get dayStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @planDoneThisWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan blocks done'**
  String get planDoneThisWeekLabel;

  /// No description provided for @pointsThisWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Points this week'**
  String get pointsThisWeekLabel;

  /// No description provided for @planCompletedLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Plan blocks completed in last 7 days'**
  String get planCompletedLast7Days;

  /// No description provided for @planWeekCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly plan completion'**
  String get planWeekCompletionTitle;

  /// No description provided for @planWeekRatio.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} blocks done this week'**
  String planWeekRatio(int done, int total);

  /// No description provided for @planWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Plan your days to see weekly progress here.'**
  String get planWeekEmpty;

  /// No description provided for @aiCoach.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiCoach;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newConversation;

  /// No description provided for @setupCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your AI assistant'**
  String get setupCoachTitle;

  /// No description provided for @setupCoachMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an AI provider and API key in Settings to start chatting about your tasks.'**
  String get setupCoachMessage;

  /// No description provided for @askAnythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything'**
  String get askAnythingTitle;

  /// No description provided for @askAnythingMessage.
  ///
  /// In en, this message translates to:
  /// **'I can plan your day and manage tasks — e.g. \"Add \'Buy milk\' to Do First, 5 points\", \"Move the report to Schedule\", or \"Delete the gym task\".'**
  String get askAnythingMessage;

  /// No description provided for @askCoachHint.
  ///
  /// In en, this message translates to:
  /// **'Ask your assistant…'**
  String get askCoachHint;

  /// No description provided for @stopGenerating.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopGenerating;

  /// No description provided for @chatSuggestPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get chatSuggestPlan;

  /// No description provided for @chatSuggestProgress.
  ///
  /// In en, this message translates to:
  /// **'How am I doing?'**
  String get chatSuggestProgress;

  /// No description provided for @chatSuggestPrioritize.
  ///
  /// In en, this message translates to:
  /// **'What should I focus on?'**
  String get chatSuggestPrioritize;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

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

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get apiKey;

  /// No description provided for @aiConfigured.
  ///
  /// In en, this message translates to:
  /// **'{provider} configured'**
  String aiConfigured(String provider);

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get notConfigured;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @exportDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Save a backup file of all your tasks, rewards and progress'**
  String get exportDataDesc;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @importDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore everything from a backup file'**
  String get importDataDesc;

  /// No description provided for @importWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces all current tasks, rewards and progress with the backup. This can\'t be undone. Continue?'**
  String get importWarning;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored from backup'**
  String get importSuccess;

  /// No description provided for @exportChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'How do you want to export?'**
  String get exportChooseMethod;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @saveToDeviceDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick a folder on this device'**
  String get saveToDeviceDesc;

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareBackup;

  /// No description provided for @shareBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Send to another app (Drive, email, …)'**
  String get shareBackupDesc;

  /// No description provided for @exportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {path}'**
  String exportSavedTo(String path);

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @replayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay tutorial'**
  String get replayTutorial;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Antimager · Carpe Diem'**
  String get aboutTagline;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get langIndonesian;

  /// No description provided for @langMandarin.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get langMandarin;

  /// No description provided for @langJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get langJapanese;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get langArabic;

  /// No description provided for @provider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get provider;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your secret key'**
  String get apiKeyHint;

  /// No description provided for @apiKeyNote.
  ///
  /// In en, this message translates to:
  /// **'Your key is stored encrypted on this device and sent only to the AI provider you choose.'**
  String get apiKeyNote;

  /// No description provided for @removeAiConfig.
  ///
  /// In en, this message translates to:
  /// **'Remove AI configuration'**
  String get removeAiConfig;

  /// No description provided for @enterApiKey.
  ///
  /// In en, this message translates to:
  /// **'Please enter an API key'**
  String get enterApiKey;

  /// No description provided for @aiConfiguredToast.
  ///
  /// In en, this message translates to:
  /// **'AI assistant configured'**
  String get aiConfiguredToast;

  /// No description provided for @aiConfigRemoved.
  ///
  /// In en, this message translates to:
  /// **'AI configuration removed'**
  String get aiConfigRemoved;

  /// No description provided for @addApiKey.
  ///
  /// In en, this message translates to:
  /// **'Add API key'**
  String get addApiKey;

  /// No description provided for @editApiKey.
  ///
  /// In en, this message translates to:
  /// **'Edit API key'**
  String get editApiKey;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Personal OpenAI'**
  String get apiKeyLabelHint;

  /// No description provided for @apiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved'**
  String get apiKeySaved;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @testingConnection.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get testingConnection;

  /// No description provided for @apiKeyValid.
  ///
  /// In en, this message translates to:
  /// **'Connection successful — your key works'**
  String get apiKeyValid;

  /// No description provided for @apiKeyDeleted.
  ///
  /// In en, this message translates to:
  /// **'API key deleted'**
  String get apiKeyDeleted;

  /// No description provided for @savedApiKeys.
  ///
  /// In en, this message translates to:
  /// **'Saved API keys'**
  String get savedApiKeys;

  /// No description provided for @noApiKeysTitle.
  ///
  /// In en, this message translates to:
  /// **'No API keys yet'**
  String get noApiKeysTitle;

  /// No description provided for @noApiKeysMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an API key to start using the AI assistant.'**
  String get noApiKeysMessage;

  /// No description provided for @activeConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Active configuration'**
  String get activeConfiguration;

  /// No description provided for @activeKey.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeKey;

  /// No description provided for @keySelected.
  ///
  /// In en, this message translates to:
  /// **'Now using {name}'**
  String keySelected(String name);

  /// No description provided for @deleteApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete API key'**
  String get deleteApiKeyTitle;

  /// No description provided for @deleteApiKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This can\'t be undone.'**
  String deleteApiKeyMessage(String name);

  /// No description provided for @removeAllKeysMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes every saved API key from this device.'**
  String get removeAllKeysMessage;

  /// No description provided for @tourSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Points & streak'**
  String get tourSummaryTitle;

  /// No description provided for @tourSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Your score at a glance: your total points and level. You earn points every time you complete a task. Your day streak (the flame) lives on the Daily Plan tab — it grows for each day you complete at least 90% of your plan, so keep it alive!'**
  String get tourSummaryBody;

  /// No description provided for @tourQuadrantsTitle.
  ///
  /// In en, this message translates to:
  /// **'The Eisenhower Matrix'**
  String get tourQuadrantsTitle;

  /// No description provided for @tourQuadrantsBody.
  ///
  /// In en, this message translates to:
  /// **'Your tasks sit in four quadrants by importance and urgency: Do First, Schedule, Delegate, Eliminate. Tap a quadrant to open its tasks, and long-press a task then drag it to move it to another quadrant.'**
  String get tourQuadrantsBody;

  /// No description provided for @tourAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get tourAddTitle;

  /// No description provided for @tourAddBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create a task: choose its quadrant, set how many points it\'s worth (1–10) and an optional deadline, make it repeat daily/weekly/monthly, and add a checklist or extra reminders. Later, open the task and hit Complete to earn its points.'**
  String get tourAddBody;

  /// No description provided for @tourOrganizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find & organise'**
  String get tourOrganizeTitle;

  /// No description provided for @tourOrganizeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the calendar icon for an agenda that groups tasks by when they\'re due (overdue, today, this week…), or the search icon to search, filter by status and sort your tasks.'**
  String get tourOrganizeBody;

  /// No description provided for @tourNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore everything'**
  String get tourNavTitle;

  /// No description provided for @tourNavBody.
  ///
  /// In en, this message translates to:
  /// **'This is the main menu — swipe the wheel to move between Tasks, Daily Plan, Rewards, the AI assistant, Statistics, Tracker and Settings. The item in the centre is the screen you\'re on.'**
  String get tourNavBody;

  /// No description provided for @tourPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get tourPlanTitle;

  /// No description provided for @tourPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Build a time-blocked schedule for any day: tap + to add a block with a start/end time, colour and note, and get a reminder 10 minutes before it starts. Repeat a block as a habit, pin it to a place on the map, or attach a link. Tap a block to edit or delete it, double-tap to open its link, and hold it to open its place in Google Maps.'**
  String get tourPlanBody;

  /// No description provided for @tourRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reward yourself'**
  String get tourRewardsTitle;

  /// No description provided for @tourRewardsBody.
  ///
  /// In en, this message translates to:
  /// **'Turn points into motivation: tap + to create a reward and set its cost. Once you\'ve saved enough points, redeem it here — your balance is shown at the top and past redemptions are kept in the history.'**
  String get tourRewardsBody;

  /// No description provided for @tourAssistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI assistant'**
  String get tourAssistantTitle;

  /// No description provided for @tourAssistantBody.
  ///
  /// In en, this message translates to:
  /// **'Chat in plain language to get things done: it can create, edit, complete and delete tasks, build your daily plan and habits, manage and redeem rewards, and answer questions about your points, streak and stats. Add your own API key in Settings to switch it on.'**
  String get tourAssistantBody;

  /// No description provided for @tourStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get tourStatsTitle;

  /// No description provided for @tourStatsBody.
  ///
  /// In en, this message translates to:
  /// **'See the bigger picture: your level and rank, unlocked achievements, current and longest streak, plan blocks completed per day this week and your weekly plan completion, plus the points your tasks earned. You can also buy a streak freeze here to protect your streak.'**
  String get tourStatsBody;

  /// No description provided for @tourTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress trackers'**
  String get tourTrackerTitle;

  /// No description provided for @tourTrackerBody.
  ///
  /// In en, this message translates to:
  /// **'Break long-term goals into a checklist of milestones and tick them off one by one — like a student checking off chapters or a project\'s steps. Each tracker shows how many items are done.'**
  String get tourTrackerBody;

  /// No description provided for @tourTrackerAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a tracker'**
  String get tourTrackerAddTitle;

  /// No description provided for @tourTrackerAddBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a tracker: name it, pick a category, and list its checklist items. Then open it and tick each item off as you go — the ring and percentage fill up, and finishing them all is celebrated.'**
  String get tourTrackerAddBody;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get letsGo;

  /// No description provided for @onboard1Title.
  ///
  /// In en, this message translates to:
  /// **'Prioritise with the Eisenhower Matrix'**
  String get onboard1Title;

  /// No description provided for @onboard1Body.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks into four quadrants — Do First, Schedule, Delegate, Eliminate — so you always know what matters most.'**
  String get onboard1Body;

  /// No description provided for @onboard2Title.
  ///
  /// In en, this message translates to:
  /// **'Earn points, avoid penalties'**
  String get onboard2Title;

  /// No description provided for @onboard2Body.
  ///
  /// In en, this message translates to:
  /// **'Finish a task to earn its points. Miss a deadline and you lose half of them — so stay on track!'**
  String get onboard2Body;

  /// No description provided for @onboard3Title.
  ///
  /// In en, this message translates to:
  /// **'Reward yourself'**
  String get onboard3Title;

  /// No description provided for @onboard3Body.
  ///
  /// In en, this message translates to:
  /// **'Create custom rewards and redeem them with the points you earn. Productivity should feel good.'**
  String get onboard3Body;

  /// No description provided for @onboard4Title.
  ///
  /// In en, this message translates to:
  /// **'Meet your AI assistant'**
  String get onboard4Title;

  /// No description provided for @onboard4Body.
  ///
  /// In en, this message translates to:
  /// **'Add an API key in Settings and ask the assistant what to work on next, based on your real tasks.'**
  String get onboard4Body;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @dailyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Plan'**
  String get dailyPlanTitle;

  /// No description provided for @planYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get planYesterday;

  /// No description provided for @planEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day is open'**
  String get planEmptyTitle;

  /// No description provided for @planEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add time blocks to plan your day — or ask the AI coach to build one for you.'**
  String get planEmptyHint;

  /// No description provided for @planProgressDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planProgressDone(int done, int total);

  /// No description provided for @addPlanEntry.
  ///
  /// In en, this message translates to:
  /// **'Add time block'**
  String get addPlanEntry;

  /// No description provided for @editPlanEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit time block'**
  String get editPlanEntry;

  /// No description provided for @startTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endTimeLabel;

  /// No description provided for @setEndTime.
  ///
  /// In en, this message translates to:
  /// **'Add end time'**
  String get setEndTime;

  /// No description provided for @clearEndTime.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearEndTime;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @planNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get planNoteLabel;

  /// No description provided for @planDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this time block?'**
  String get planDeleteConfirm;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @planEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after the start time.'**
  String get planEndBeforeStart;

  /// No description provided for @planTimeInPast.
  ///
  /// In en, this message translates to:
  /// **'You can\'t schedule a time that has already passed.'**
  String get planTimeInPast;

  /// No description provided for @agendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get agendaTitle;

  /// No description provided for @agendaToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get agendaToday;

  /// No description provided for @agendaTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get agendaTomorrow;

  /// No description provided for @agendaThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get agendaThisWeek;

  /// No description provided for @agendaLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get agendaLater;

  /// No description provided for @agendaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scheduled tasks'**
  String get agendaEmpty;

  /// No description provided for @agendaEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tasks with a deadline show up here, grouped by day.'**
  String get agendaEmptyHint;

  /// No description provided for @streakFreezeTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak freeze'**
  String get streakFreezeTitle;

  /// No description provided for @streakFreezeDesc.
  ///
  /// In en, this message translates to:
  /// **'Protects your streak from one missed day.'**
  String get streakFreezeDesc;

  /// No description provided for @streakFreezeOwned.
  ///
  /// In en, this message translates to:
  /// **'{count} owned'**
  String streakFreezeOwned(int count);

  /// No description provided for @streakFreezeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy · {cost} pts'**
  String streakFreezeBuy(int cost);

  /// No description provided for @streakFreezeMax.
  ///
  /// In en, this message translates to:
  /// **'Max reached'**
  String get streakFreezeMax;

  /// No description provided for @streakFreezeBought.
  ///
  /// In en, this message translates to:
  /// **'Streak freeze added!'**
  String get streakFreezeBought;

  /// No description provided for @notEnoughPointsShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get notEnoughPointsShort;

  /// No description provided for @dropToMove.
  ///
  /// In en, this message translates to:
  /// **'Drop on a quadrant to move'**
  String get dropToMove;

  /// No description provided for @movedToQuadrant.
  ///
  /// In en, this message translates to:
  /// **'Moved to {quadrant}'**
  String movedToQuadrant(String quadrant);

  /// No description provided for @recurrenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get recurrenceLabel;

  /// No description provided for @recurrenceNone.
  ///
  /// In en, this message translates to:
  /// **'Don\'t repeat'**
  String get recurrenceNone;

  /// No description provided for @recurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurrenceDaily;

  /// No description provided for @recurrenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @recurringNote.
  ///
  /// In en, this message translates to:
  /// **'When completed, the next occurrence is created automatically.'**
  String get recurringNote;

  /// No description provided for @subtasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get subtasksLabel;

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addSubtask;

  /// No description provided for @subtaskHint.
  ///
  /// In en, this message translates to:
  /// **'Checklist item'**
  String get subtaskHint;

  /// No description provided for @removeSubtask.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeSubtask;

  /// No description provided for @subtaskProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String subtaskProgress(int done, int total);

  /// No description provided for @searchAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Search & filter'**
  String get searchAndFilter;

  /// No description provided for @searchTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks…'**
  String get searchTasksHint;

  /// No description provided for @noMatchingTasks.
  ///
  /// In en, this message translates to:
  /// **'No matching tasks'**
  String get noMatchingTasks;

  /// No description provided for @noMatchingTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or filter.'**
  String get noMatchingTasksHint;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortLabel;

  /// No description provided for @sortDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get sortDeadline;

  /// No description provided for @sortPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get sortPoints;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortRecent;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActiveLabel;

  /// No description provided for @statusCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompletedLabel;

  /// No description provided for @statusArchivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchivedLabel;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelTitle(int level);

  /// No description provided for @levelProgress.
  ///
  /// In en, this message translates to:
  /// **'{points} / {target} pts to level {next}'**
  String levelProgress(int points, int target, int next);

  /// No description provided for @maxLevelReached.
  ///
  /// In en, this message translates to:
  /// **'Max level reached!'**
  String get maxLevelReached;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked!'**
  String get achievementUnlocked;

  /// No description provided for @achievementLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achievementLocked;

  /// No description provided for @achievementsProgress.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsProgress(int unlocked, int total);

  /// No description provided for @achFirstTaskName.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get achFirstTaskName;

  /// No description provided for @achFirstTaskDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first task.'**
  String get achFirstTaskDesc;

  /// No description provided for @achTenTasksName.
  ///
  /// In en, this message translates to:
  /// **'Getting things done'**
  String get achTenTasksName;

  /// No description provided for @achTenTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete 10 tasks.'**
  String get achTenTasksDesc;

  /// No description provided for @achFiftyTasksName.
  ///
  /// In en, this message translates to:
  /// **'Productivity machine'**
  String get achFiftyTasksName;

  /// No description provided for @achFiftyTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete 50 tasks.'**
  String get achFiftyTasksDesc;

  /// No description provided for @achHundredTasksName.
  ///
  /// In en, this message translates to:
  /// **'Centurion'**
  String get achHundredTasksName;

  /// No description provided for @achHundredTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete 100 tasks.'**
  String get achHundredTasksDesc;

  /// No description provided for @achStreak3Name.
  ///
  /// In en, this message translates to:
  /// **'On a roll'**
  String get achStreak3Name;

  /// No description provided for @achStreak3Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 3-day streak.'**
  String get achStreak3Desc;

  /// No description provided for @achStreak7Name.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get achStreak7Name;

  /// No description provided for @achStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak.'**
  String get achStreak7Desc;

  /// No description provided for @achStreak30Name.
  ///
  /// In en, this message translates to:
  /// **'Habit master'**
  String get achStreak30Name;

  /// No description provided for @achStreak30Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 30-day streak.'**
  String get achStreak30Desc;

  /// No description provided for @achPoints500Name.
  ///
  /// In en, this message translates to:
  /// **'Point collector'**
  String get achPoints500Name;

  /// No description provided for @achPoints500Desc.
  ///
  /// In en, this message translates to:
  /// **'Earn 500 total points.'**
  String get achPoints500Desc;

  /// No description provided for @achPoints1000Name.
  ///
  /// In en, this message translates to:
  /// **'Point hoarder'**
  String get achPoints1000Name;

  /// No description provided for @achPoints1000Desc.
  ///
  /// In en, this message translates to:
  /// **'Earn 1000 total points.'**
  String get achPoints1000Desc;

  /// No description provided for @planRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get planRepeatLabel;

  /// No description provided for @planRepeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get planRepeatNone;

  /// No description provided for @planRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get planRepeatDaily;

  /// No description provided for @planRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planRepeatWeekly;

  /// No description provided for @planRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planRepeatMonthly;

  /// No description provided for @planRepeatEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count} day(s)'**
  String planRepeatEveryDays(Object count);

  /// No description provided for @planRepeatEveryWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} week(s)'**
  String planRepeatEveryWeeks(Object count);

  /// No description provided for @planRepeatEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} month(s)'**
  String planRepeatEveryMonths(Object count);

  /// No description provided for @planWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get planWeekdayMon;

  /// No description provided for @planWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get planWeekdayTue;

  /// No description provided for @planWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get planWeekdayWed;

  /// No description provided for @planWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get planWeekdayThu;

  /// No description provided for @planWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get planWeekdayFri;

  /// No description provided for @planWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get planWeekdaySat;

  /// No description provided for @planWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get planWeekdaySun;

  /// No description provided for @planRepeatPickWeekday.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day of the week.'**
  String get planRepeatPickWeekday;

  /// No description provided for @planRepeatNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Repeats with no end date'**
  String get planRepeatNoEnd;

  /// No description provided for @planRepeatEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String planRepeatEndsOn(Object date);

  /// No description provided for @planRepeatSetEnd.
  ///
  /// In en, this message translates to:
  /// **'Set end'**
  String get planRepeatSetEnd;

  /// No description provided for @planEditScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring plan'**
  String get planEditScopeTitle;

  /// No description provided for @planEditScopeThis.
  ///
  /// In en, this message translates to:
  /// **'This event only'**
  String get planEditScopeThis;

  /// No description provided for @planEditScopeFollowing.
  ///
  /// In en, this message translates to:
  /// **'This and following events'**
  String get planEditScopeFollowing;

  /// No description provided for @planEditScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get planEditScopeAll;

  /// No description provided for @planDeleteScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring plan'**
  String get planDeleteScopeTitle;

  /// No description provided for @planDeleteScopeThis.
  ///
  /// In en, this message translates to:
  /// **'Delete this day only'**
  String get planDeleteScopeThis;

  /// No description provided for @planDeleteScopeFollowing.
  ///
  /// In en, this message translates to:
  /// **'Delete this and following'**
  String get planDeleteScopeFollowing;

  /// No description provided for @planDeleteSeries.
  ///
  /// In en, this message translates to:
  /// **'Delete the whole series'**
  String get planDeleteSeries;

  /// No description provided for @planLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get planLocationLabel;

  /// No description provided for @planLocationAdd.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get planLocationAdd;

  /// No description provided for @planLocationClear.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get planLocationClear;

  /// No description provided for @planLocationPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick location'**
  String get planLocationPickTitle;

  /// No description provided for @planLocationNameHint.
  ///
  /// In en, this message translates to:
  /// **'Place name or address'**
  String get planLocationNameHint;

  /// No description provided for @planLocationTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin'**
  String get planLocationTapHint;

  /// No description provided for @planLocationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a place or type a name'**
  String get planLocationSearchHint;

  /// No description provided for @planLocationSearchNotFound.
  ///
  /// In en, this message translates to:
  /// **'Place not found'**
  String get planLocationSearchNotFound;

  /// No description provided for @planLocationUseCurrent.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get planLocationUseCurrent;

  /// No description provided for @planLocationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get planLocationConfirm;

  /// No description provided for @planLocationOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Google Maps'**
  String get planLocationOpenFailed;

  /// No description provided for @planLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get planLinkLabel;

  /// No description provided for @planLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://… (meeting, doc, ticket)'**
  String get planLinkHint;

  /// No description provided for @planLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get planLinkOpenFailed;

  /// No description provided for @planLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get planLocationPermissionDenied;

  /// No description provided for @planLocationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off.'**
  String get planLocationServiceOff;

  /// No description provided for @planLocationError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location.'**
  String get planLocationError;

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get navHealth;

  /// No description provided for @bmiCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Your BMI'**
  String get bmiCardTitle;

  /// No description provided for @bmiNoProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your health'**
  String get bmiNoProfileTitle;

  /// No description provided for @bmiNoProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your gender, height and weight to see your BMI — the AI coach then puts together meal recommendations for your day.'**
  String get bmiNoProfileMessage;

  /// No description provided for @bmiSetButton.
  ///
  /// In en, this message translates to:
  /// **'Set my info'**
  String get bmiSetButton;

  /// No description provided for @bmiFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Body info'**
  String get bmiFormTitle;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightLabel;

  /// No description provided for @bmiInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid height and weight.'**
  String get bmiInvalidInput;

  /// No description provided for @bmiUseLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get bmiUseLocationTitle;

  /// No description provided for @bmiUseLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meal ideas match dishes common around where you live.'**
  String get bmiUseLocationSubtitle;

  /// No description provided for @bmiCategoryUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiCategoryUnderweight;

  /// No description provided for @bmiCategoryNormal.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get bmiCategoryNormal;

  /// No description provided for @bmiCategoryOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiCategoryOverweight;

  /// No description provided for @bmiCategoryObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiCategoryObese;

  /// No description provided for @bmiBodySummary.
  ///
  /// In en, this message translates to:
  /// **'{gender} · {height} cm · {weight} kg'**
  String bmiBodySummary(String gender, String height, String weight);

  /// No description provided for @healthMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Meals for today'**
  String get healthMealsTitle;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealCalories.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String mealCalories(int kcal);

  /// No description provided for @macroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get macroProtein;

  /// No description provided for @macroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get macroCarbs;

  /// No description provided for @macroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get macroFat;

  /// No description provided for @gramsValue.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String gramsValue(String grams);

  /// No description provided for @healthTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily totals'**
  String get healthTotalsTitle;

  /// No description provided for @mealsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No meal plan yet'**
  String get mealsEmptyTitle;

  /// No description provided for @mealsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Set your body info above and the AI coach will put together breakfast, lunch and dinner for you.'**
  String get mealsEmptyMessage;

  /// No description provided for @mealsGenerating.
  ///
  /// In en, this message translates to:
  /// **'The AI coach is preparing your meals…'**
  String get mealsGenerating;

  /// No description provided for @mealsRegenerate.
  ///
  /// In en, this message translates to:
  /// **'New suggestions'**
  String get mealsRegenerate;

  /// No description provided for @mealsGenerated.
  ///
  /// In en, this message translates to:
  /// **'Meal recommendations updated.'**
  String get mealsGenerated;

  /// No description provided for @healthAiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Set up the AI assistant in Settings first — then meal recommendations can be generated.'**
  String get healthAiNotConfigured;

  /// No description provided for @healthLocationUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get healthLocationUnavailableTitle;

  /// No description provided for @healthLocationServiceOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this device, so meal ideas won\'t match your area. Generate without it?'**
  String get healthLocationServiceOffMessage;

  /// No description provided for @healthLocationDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied, so meal ideas won\'t match your area. Generate without it?'**
  String get healthLocationDeniedMessage;

  /// No description provided for @healthGenerateAnyway.
  ///
  /// In en, this message translates to:
  /// **'Generate anyway'**
  String get healthGenerateAnyway;

  /// No description provided for @healthChatHint.
  ///
  /// In en, this message translates to:
  /// **'Want something different? Ask the AI coach, e.g. \"swap my lunch for something lighter\".'**
  String get healthChatHint;

  /// No description provided for @tourHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health & meals'**
  String get tourHealthTitle;

  /// No description provided for @tourHealthBody.
  ///
  /// In en, this message translates to:
  /// **'Track your body and eat smarter: this tab shows your BMI and an AI-recommended meal plan for your day.'**
  String get tourHealthBody;

  /// No description provided for @tourHealthBmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your body info'**
  String get tourHealthBmiTitle;

  /// No description provided for @tourHealthBmiBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your gender, height and weight to get your BMI — the AI coach then builds breakfast, lunch and dinner with calories and nutrition. Want changes? Just ask the coach in chat.'**
  String get tourHealthBmiBody;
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
      <String>['ar', 'en', 'id', 'ja', 'zh'].contains(locale.languageCode);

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
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
