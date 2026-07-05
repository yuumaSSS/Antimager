/// App-wide constants derived from the PRD business rules.
///
/// Keeping these in one place makes the gamification rules auditable and
/// avoids magic numbers scattered across repositories.
class AppConstants {
  AppConstants._();

  // ---- Task points (PRD §6.1, §6.2) ----
  /// Minimum game-points value a task can be worth.
  static const int minTaskPoints = 1;

  /// Maximum game-points value a task can be worth.
  static const int maxTaskPoints = 10;

  // ---- Rewards (PRD §6.3) ----
  /// Minimum point cost of a custom reward.
  static const int minRewardCost = 1;

  /// Maximum point cost of a custom reward.
  static const int maxRewardCost = 1000;

  // ---- History caps (PRD §6.9) ----
  /// Maximum number of completed tasks retained in history.
  static const int maxCompletedTaskHistory = 100;

  /// Maximum number of reward redemptions retained in history.
  static const int maxRewardRedemptionHistory = 50;

  // ---- Points floor (PRD §6.2) ----
  /// Total points can never drop below this value.
  static const int minTotalPoints = 0;

  // ---- Reminders (PRD §6.4) ----
  /// Default reminder lead time before a deadline.
  static const Duration defaultReminderLeadTime = Duration(hours: 1);

  /// Maximum number of user-defined reminders per task.
  static const int maxRemindersPerTask = 3;

  /// How far a reminder is pushed back when "Snooze" is tapped (PRD §6.4).
  static const Duration reminderSnooze = Duration(hours: 1);

  /// How long before a daily-plan entry's start time its reminder fires.
  static const Duration planReminderLead = Duration(minutes: 10);

  /// Catch-up window: the background poller still fires a plan reminder if it
  /// runs up to this long after the reminder's moment (e.g. after downtime),
  /// but not older — avoids surfacing very stale reminders.
  static const Duration planReminderGrace = Duration(hours: 1);

  // ---- Streak (gamification follow-up) ----
  /// Fraction of the day's plan entries that must be done for the day to count
  /// toward the streak.
  static const double planStreakCompletion = 0.9;

  // ---- Streak freeze (gamification follow-up) ----
  /// Point cost to buy one streak freeze.
  static const int streakFreezeCost = 50;

  /// Maximum streak freezes a user can stockpile.
  static const int maxStreakFreezes = 3;

  // ---- Statistics (PRD §6.8) ----
  /// Window (in days) for the weekly statistics view.
  static const int weeklyStatsWindowDays = 7;

  // ---- Chatbot (PRD §6.5) ----
  /// Most recent messages sent to the AI provider per turn. The full
  /// conversation is kept on-device and shown in the UI, but only this many
  /// trailing messages are sent so token cost and context size stay bounded.
  static const int maxChatHistoryMessages = 20;

  /// How many days of the daily plan (today + the following days) are put in
  /// the chatbot's context, so it can see and plan beyond today.
  static const int chatPlanContextDays = 7;
}
