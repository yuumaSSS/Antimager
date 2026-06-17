import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/chat_history_repository.dart';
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
/// The conversation is persisted on-device via [ChatHistoryRepository] so it
/// survives app restarts; it is loaded on creation. The context still only ever
/// sees active tasks (never deleted history).
class ChatController extends StateNotifier<ChatState> {
  ChatController(this._sendMessage, this._history) : super(const ChatState()) {
    _load();
  }

  final SendChatMessage _sendMessage;
  final ChatHistoryRepository _history;

  /// Bumped whenever a send is superseded (stopped or reset), so a late reply
  /// from an abandoned request is ignored.
  int _generation = 0;

  Future<void> _load() async {
    final saved = await _history.load();
    if (saved.isEmpty) return;
    // Don't clobber anything the user typed while loading.
    state = state.copyWith(messages: [...saved, ...state.messages]);
  }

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
    await _history.append(userMessage);
    await _run(history);
  }

  /// Re-requests a reply for the last user message after a failure, without
  /// re-typing it. No-op unless the conversation currently ends on a user turn
  /// (i.e. the previous attempt produced no reply).
  Future<void> retry() async {
    if (state.isSending) return;
    final history = state.messages;
    if (history.isEmpty || history.last.role != ChatRole.user) return;

    state = state.copyWith(isSending: true, error: () => null);
    await _run(history);
  }

  /// Sends [history] to the model and folds the result into state. The user
  /// turn is assumed to already be appended/persisted by the caller.
  Future<void> _run(List<ChatMessage> history) async {
    final generation = _generation;
    final result = await _sendMessage(history);

    // Abandoned by stop()/reset() while in flight — drop the reply.
    if (generation != _generation) return;

    result.fold(
      (failure) => state = state.copyWith(
        isSending: false,
        error: () => failure.message,
      ),
      (reply) {
        final assistantMessage = ChatMessage(
          role: ChatRole.assistant,
          content: reply,
          timestamp: DateTime.now(),
        );
        state = state.copyWith(
          messages: [...history, assistantMessage],
          isSending: false,
        );
        _history.append(assistantMessage);
      },
    );
  }

  /// Stops waiting for the current reply (the request may still finish in the
  /// background, but its result is discarded).
  void stop() {
    if (!state.isSending) return;
    _generation++;
    state = state.copyWith(isSending: false);
  }

  /// Clears the current conversation (in memory and on disk).
  void reset() {
    _generation++;
    state = const ChatState();
    _history.clear();
  }
}

/// Provider for the chat controller.
final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(
    ref.watch(sendChatMessageProvider),
    ref.watch(chatHistoryRepositoryProvider),
  );
});
