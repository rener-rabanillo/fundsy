/// Who wrote a chat message.
enum ChatRole { user, assistant }

/// One message of a conversation with Fundsy, the assistant. Conversations
/// live in memory only: they aren't stored on the device or the server.
class ChatMessage {
  const ChatMessage({required this.role, required this.content, required this.sentAt});

  const ChatMessage.user(this.content, {required this.sentAt}) : role = ChatRole.user;

  const ChatMessage.assistant(this.content, {required this.sentAt}) : role = ChatRole.assistant;

  final ChatRole role;
  final String content;
  final DateTime sentAt;

  bool get isUser => role == ChatRole.user;

  @override
  bool operator ==(Object other) =>
      other is ChatMessage && other.role == role && other.content == content && other.sentAt == sentAt;

  @override
  int get hashCode => Object.hash(role, content, sentAt);
}
