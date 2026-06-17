import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/data/chat_history_repository.dart';
import 'package:antimager/features/chatbot/domain/entities/chat_message.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ChatHistoryRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ChatHistoryRepository(db.chatDao);
  });

  tearDown(() => db.close());

  test('appends and loads messages in order, preserving role', () async {
    await repo.append(ChatMessage(
      role: ChatRole.user,
      content: 'Hi',
      timestamp: DateTime(2026, 6, 17, 9),
    ));
    await repo.append(ChatMessage(
      role: ChatRole.assistant,
      content: 'Hello!',
      timestamp: DateTime(2026, 6, 17, 9, 0, 1),
    ));

    final loaded = await repo.load();
    expect(loaded.map((m) => m.content), ['Hi', 'Hello!']);
    expect(loaded.first.role, ChatRole.user);
    expect(loaded.last.role, ChatRole.assistant);
  });

  test('clear removes the whole conversation', () async {
    await repo.append(ChatMessage(
      role: ChatRole.user,
      content: 'Keep me? No.',
      timestamp: DateTime(2026, 6, 17, 9),
    ));
    await repo.clear();
    expect(await repo.load(), isEmpty);
  });
}
