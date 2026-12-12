import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:fundsy/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

class _FakeRemote implements ChatRemoteDatasource {
  Map<String, Object?>? request;
  int usageCalls = 0;

  static const Map<String, Object?> _usage = {
    'limit_tokens': 10000,
    'used_tokens': 4000,
    'remaining_tokens': 6000,
    'resets_at': '2026-12-13T02:00:00.000Z',
  };

  @override
  Future<Map<String, Object?>> reply(Map<String, Object?> request) async {
    this.request = request;
    return {
      'message': {'role': 'assistant', 'content': 'I’m Fundsy, your personal finance companion.'},
      'usage': _usage,
    };
  }

  @override
  Future<Map<String, Object?>> usage() async {
    usageCalls++;
    return {'usage': _usage};
  }
}

void main() {
  final now = DateTime(2026, 12, 12, 10);
  final repliedAt = DateTime(2026, 12, 12, 10, 0, 5);
  final usage = ChatUsage(limitTokens: 10000, usedTokens: 4000, resetsAt: DateTime.utc(2026, 12, 13, 2).toLocal());

  test('returns the server reply as an assistant message, with the allowance left', () async {
    final remote = _FakeRemote();
    final repository = ChatRepositoryImpl(remote, () async => true, clock: () => repliedAt);
    final reply = await repository.reply(
      [ChatMessage.user('Who are you?', sentAt: now)],
      now: now,
      languageCode: 'en',
    );
    expect(reply.message, ChatMessage.assistant('I’m Fundsy, your personal finance companion.', sentAt: repliedAt));
    expect(reply.usage, usage);
    expect(remote.request!['messages'], [
      {'role': 'user', 'content': 'Who are you?'},
    ]);
  });

  test('reads the allowance', () async {
    final repository = ChatRepositoryImpl(_FakeRemote(), () async => true);
    expect(await repository.usage(), usage);
  });

  test('fails at once when offline, without calling the server', () async {
    final remote = _FakeRemote();
    final repository = ChatRepositoryImpl(remote, () async => false);
    final offline = throwsA(isA<ServiceUnavailableException>().having((error) => error.offline, 'offline', isTrue));
    await expectLater(
      repository.reply(
        [ChatMessage.user('Hi', sentAt: now)],
        now: now,
        languageCode: 'en',
      ),
      offline,
    );
    await expectLater(repository.usage(), offline);
    expect(remote.request, isNull);
    expect(remote.usageCalls, 0);
  });
}
