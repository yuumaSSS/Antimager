import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/chat_message_table.dart';

part 'chat_dao.g.dart';

/// Data-access object for the persisted chatbot conversation.
@DriftAccessor(tables: [ChatMessages])
class ChatDao extends DatabaseAccessor<AppDatabase> with _$ChatDaoMixin {
  ChatDao(super.db);

  /// All messages in insertion order (oldest first).
  Future<List<ChatMessageRow>> getAll() {
    return (select(chatMessages)
          ..orderBy([(m) => OrderingTerm.asc(m.id)]))
        .get();
  }

  Future<void> insertMessage(ChatMessagesCompanion message) =>
      into(chatMessages).insert(message);

  /// Clears the whole conversation.
  Future<void> clear() => delete(chatMessages).go();
}
