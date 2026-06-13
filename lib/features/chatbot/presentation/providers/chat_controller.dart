import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_chat_message.dart';
import 'chatbot_providers.dart';

/// Immutable UI state for the chat screen.
class ChatState {
  const ChatState({
    this.messages = const [],
    this.isSending = false,
    this.error,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final String? error;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    String? Function()? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      error: error != null ? error() : this.error,
    );
  }
}

/// Drives the chatbot conversation (PRD §6.5).
///
/// The conversation lives in memory for the session; it is not persisted, and
/// it only ever sees active tasks as context (never deleted history).
class ChatController extends StateNotifier<ChatState> {
  ChatController(this._sendMessage) : super(const ChatState());

  final SendChatMessage _sendMessage;

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final userMessage = ChatMessage(
      role: ChatRole.user,
      content: trimmed,
      timestamp: DateTime.now(),
    );
    final history = [...state.messages, userMessage];

    state = state.copyWith(
      messages: history,
      isSending: true,
      error: () => null,
    );

    final result = await _sendMessage(history);
    result.fold(
      (failure) => state = state.copyWith(
        isSending: false,
        error: () => failure.message,
      ),
      (reply) => state = state.copyWith(
        messages: [
          ...history,
          ChatMessage(
            role: ChatRole.assistant,
            content: reply,
            timestamp: DateTime.now(),
          ),
        ],
        isSending: false,
      ),
    );
  }

  /// Clears the current conversation.
  void reset() => state = const ChatState();
}

/// Provider for the chat controller.
final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(ref.watch(sendChatMessageProvider));
});
