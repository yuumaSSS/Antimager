import 'package:antimager/core/constants/app_constants.dart';
import 'package:antimager/features/chatbot/domain/entities/chat_message.dart';
import 'package:antimager/features/chatbot/domain/usecases/send_chat_message.dart';
import 'package:flutter_test/flutter_test.dart';

ChatMessage _msg(ChatRole role, String content) =>
    ChatMessage(role: role, content: content, timestamp: DateTime(2026, 6, 17));

void main() {
  test('keeps a short conversation unchanged', () {
    final history = [
      _msg(ChatRole.user, 'hi'),
      _msg(ChatRole.assistant, 'hello'),
    ];
    expect(SendChatMessage.boundedHistory(history), history);
  });

  test('trims to the most recent N messages', () {
    final history = [
      for (var i = 0; i < AppConstants.maxChatHistoryMessages + 6; i++)
        _msg(i.isEven ? ChatRole.user : ChatRole.assistant, 'm$i'),
    ];

    final result = SendChatMessage.boundedHistory(history);

    expect(
      result.length,
      lessThanOrEqualTo(AppConstants.maxChatHistoryMessages),
    );
    // The very last message is preserved.
    expect(result.last.content, history.last.content);
    // The window starts on a user turn.
    expect(result.first.role, ChatRole.user);
  });

  test('drops a leading assistant message so the window starts on a user turn',
      () {
    final history = [
      _msg(ChatRole.assistant, 'leading assistant'),
      _msg(ChatRole.user, 'u'),
      _msg(ChatRole.assistant, 'a'),
    ];
    final result = SendChatMessage.boundedHistory(history);
    expect(result.first.role, ChatRole.user);
    expect(result, hasLength(2));
  });
}
