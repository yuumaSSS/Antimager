import '../../../core/database/app_database.dart';
import '../../../core/database/daos/chat_dao.dart';
import '../domain/entities/chat_message.dart';

/// Persists the chatbot conversation so it survives app restarts (PRD §6.5
/// follow-up). Backed by [ChatDao]; device-local, not part of backup.
class ChatHistoryRepository {
  ChatHistoryRepository(this._dao);

  final ChatDao _dao;

  /// Loads the saved conversation in order (oldest first).
  Future<List<ChatMessage>> load() async {
    final rows = await _dao.getAll();
    return rows.map(_toEntity).toList();
  }

  /// Appends one message to the stored conversation.
  Future<void> append(ChatMessage message) {
    return _dao.insertMessage(
      ChatMessagesCompanion.insert(
        role: message.role.name,
        content: message.content,
        timestamp: message.timestamp,
      ),
    );
  }

  /// Clears the whole conversation.
  Future<void> clear() => _dao.clear();

  ChatMessage _toEntity(ChatMessageRow row) {
    return ChatMessage(
      role: row.role == ChatRole.assistant.name
          ? ChatRole.assistant
          : ChatRole.user,
      content: row.content,
      timestamp: row.timestamp,
    );
  }
}
