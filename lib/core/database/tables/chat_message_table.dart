import 'package:drift/drift.dart';

/// A persisted chatbot message (PRD §6.5 follow-up).
///
/// The conversation is stored on-device so it survives app restarts. Rows are
/// ordered by [id] (insertion order). This is device-local conversational data,
/// deliberately excluded from backup like `app_settings`.
@DataClassName('ChatMessageRow')
class ChatMessages extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'user' or 'assistant'.
  TextColumn get role => text()();

  TextColumn get content => text()();

  DateTimeColumn get timestamp => dateTime()();
}
