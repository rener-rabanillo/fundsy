import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';
import 'package:fundsy/features/chat/domain/repositories/chat_repository.dart';

/// How much of today's chat allowance is left.
class GetChatUsage {
  const GetChatUsage(this._repository);

  final ChatRepository _repository;

  Future<ChatUsage> call() => _repository.usage();
}
