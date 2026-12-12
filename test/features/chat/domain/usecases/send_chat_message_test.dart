import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_reply.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';
import 'package:fundsy/features/chat/domain/repositories/chat_repository.dart';
import 'package:fundsy/features/chat/domain/usecases/send_chat_message.dart';

class _FakeChatRepository implements ChatRepository {
  List<ChatMessage>? sent;
  String? language;

  @override
  Future<ChatReply> reply(List<ChatMessage> conversation, {required DateTime now, required String languageCode}) async {
    sent = conversation;
    language = languageCode;
    return ChatReply(message: ChatMessage.assistant('Hi, I’m Fundsy.', sentAt: now));
  }

  @override
  Future<ChatUsage> usage() async => const ChatUsage(limitTokens: 10000, usedTokens: 0);
}

void main() {
  final now = DateTime(2026, 12, 12, 10);
  late _FakeChatRepository repository;
  late SendChatMessage send;

  setUp(() {
    repository = _FakeChatRepository();
    send = SendChatMessage(repository);
  });

  test('sends the conversation and returns the reply', () async {
    final conversation = [ChatMessage.user('Who are you?', sentAt: now)];
    final reply = await send(conversation, now: now, languageCode: 'fil');
    expect(reply.message.role, ChatRole.assistant);
    expect(reply.message.content, 'Hi, I’m Fundsy.');
    expect(repository.sent, conversation);
    expect(repository.language, 'fil');
  });

  test('sends only the latest messages', () async {
    final conversation = [
      for (var i = 0; i < 30; i++)
        i.isEven ? ChatMessage.user('q$i', sentAt: now) : ChatMessage.assistant('a$i', sentAt: now),
      ChatMessage.user('last', sentAt: now),
    ];
    await send(conversation, now: now, languageCode: 'en');
    expect(repository.sent, hasLength(SendChatMessage.historyLength));
    expect(repository.sent!.last.content, 'last');
  });

  test('refuses a conversation that does not end with a user message', () {
    expect(() => send(const [], now: now, languageCode: 'en'), throwsArgumentError);
    expect(
      () => send(
        [ChatMessage.assistant('Hello', sentAt: now)],
        now: now,
        languageCode: 'en',
      ),
      throwsArgumentError,
    );
    expect(repository.sent, isNull);
  });

  test('refuses blank and too long messages', () {
    expect(
      () => send(
        [ChatMessage.user('   ', sentAt: now)],
        now: now,
        languageCode: 'en',
      ),
      throwsArgumentError,
    );
    expect(
      () => send(
        [ChatMessage.user('x' * (SendChatMessage.maxLength + 1), sentAt: now)],
        now: now,
        languageCode: 'en',
      ),
      throwsArgumentError,
    );
    expect(repository.sent, isNull);
  });
}
