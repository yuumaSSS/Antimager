/// Who authored a chat message.
enum ChatRole { user, assistant }

/// A single message in the chatbot conversation (PRD §6.5).
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  final ChatRole role;
  final String content;
  final DateTime timestamp;

  bool get isUser => role == ChatRole.user;
}
