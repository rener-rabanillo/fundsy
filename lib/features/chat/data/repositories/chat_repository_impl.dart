import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:fundsy/features/chat/data/models/chat_message_model.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_reply.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';
import 'package:fundsy/features/chat/domain/repositories/chat_repository.dart';

/// The chat needs the server: it checks the connection first, so offline
/// fails at once instead of waiting on a request.
class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._remote, this._isOnline, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final ChatRemoteDatasource _remote;
  final Future<bool> Function() _isOnline;
  final DateTime Function() _clock;

  @override
  Future<ChatReply> reply(List<ChatMessage> conversation, {required DateTime now, required String languageCode}) async {
    await _ensureOnline();
    final data = await _remote.reply(ChatMessageModel.request(conversation, now: now, languageCode: languageCode));
    return ChatReply(
      message: ChatMessage.assistant(ChatMessageModel.replyText(data)!, sentAt: _clock()),
      usage: ChatMessageModel.usage(data),
    );
  }

  @override
  Future<ChatUsage> usage() async {
    await _ensureOnline();
    return ChatMessageModel.usage(await _remote.usage())!;
  }

  Future<void> _ensureOnline() async {
    if (!await _isOnline()) throw const ServiceUnavailableException('You’re offline.', offline: true);
  }
}
