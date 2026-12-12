import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:fundsy/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';
import 'package:fundsy/features/chat/domain/repositories/chat_repository.dart';
import 'package:fundsy/features/chat/domain/usecases/get_chat_usage.dart';
import 'package:fundsy/features/chat/domain/usecases/send_chat_message.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(
    ApiChatRemoteDatasource(ref.watch(apiClientProvider)),
    ref.read(connectionMonitorProvider.notifier).isOnline,
  ),
);

final sendChatMessageProvider = Provider<SendChatMessage>((ref) => SendChatMessage(ref.watch(chatRepositoryProvider)));

final getChatUsageProvider = Provider<GetChatUsage>((ref) => GetChatUsage(ref.watch(chatRepositoryProvider)));

/// Chatting needs the server, so sending is only offered while the device is
/// online (the connection monitor confirms real internet access).
final chatAvailableProvider = Provider<bool>((ref) => ref.watch(connectionMonitorProvider) != ConnectionStatus.offline);

/// The conversation on screen.
class ChatState {
  const ChatState({this.messages = const [], this.waiting = false, this.error, this.usage});

  /// Oldest first.
  final List<ChatMessage> messages;

  /// True while Fundsy is writing a reply.
  final bool waiting;

  /// Why the last message got no reply (shown with a retry), or null.
  final Object? error;

  /// The daily allowance, once the server has told; null until then.
  final ChatUsage? usage;

  bool get isEmpty => messages.isEmpty;

  /// The allowance is used up: no more messages until it resets.
  bool get limitReached => usage?.isExhaustedAt(DateTime.now()) ?? false;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? waiting,
    Object? error,
    bool clearError = false,
    ChatUsage? usage,
  }) => ChatState(
    messages: messages ?? this.messages,
    waiting: waiting ?? this.waiting,
    error: clearError ? null : (error ?? this.error),
    usage: usage ?? this.usage,
  );
}

/// Keeps the conversation while the app runs, so leaving the chat and coming
/// back continues it. It isn't stored anywhere, and it starts over when the
/// user signs out (it watches the signed-in state). It also follows the daily
/// allowance: loaded when the chat opens, updated by every reply, and asked
/// again when a used-up allowance resets.
class ChatController extends Notifier<ChatState> {
  /// Each send gets a number, so a reply that arrives after the user started
  /// a new conversation is dropped.
  int _turn = 0;
  Timer? _resetTimer;

  @override
  ChatState build() {
    ref.watch(authControllerProvider);
    ref.onDispose(() => _resetTimer?.cancel());
    _turn++;
    return const ChatState();
  }

  /// Asks the server for the allowance (when the chat opens). Failures are
  /// ignored: sending reports them anyway.
  Future<void> refreshUsage() async {
    try {
      final usage = await ref.read(getChatUsageProvider)();
      if (ref.mounted) _setUsage(usage);
    } on AppException {
      // Offline or server unavailable: the input says so on its own.
    }
  }

  /// Adds the user's [text] and asks Fundsy to reply. Ignored while a reply
  /// is pending, once the allowance is used up, or when [text] is blank.
  Future<void> send(String text, {required String languageCode}) async {
    final content = text.trim();
    if (content.isEmpty || state.waiting || state.limitReached) return;
    final messages = [...state.messages, ChatMessage.user(content, sentAt: DateTime.now())];
    state = state.copyWith(messages: messages, waiting: true, clearError: true);
    await _reply(messages, languageCode);
  }

  /// Asks again for a reply to the last message, after an error.
  Future<void> retry({required String languageCode}) async {
    if (state.waiting || state.limitReached || state.error == null || state.isEmpty || !state.messages.last.isUser) {
      return;
    }
    state = state.copyWith(waiting: true, clearError: true);
    await _reply(state.messages, languageCode);
  }

  /// Starts a new conversation (the allowance stays as it is).
  void clear() {
    _turn++;
    state = ChatState(usage: state.usage);
  }

  Future<void> _reply(List<ChatMessage> messages, String languageCode) async {
    final turn = ++_turn;
    try {
      final reply = await ref.read(sendChatMessageProvider)(messages, now: DateTime.now(), languageCode: languageCode);
      if (turn != _turn || !ref.mounted) return;
      state = state.copyWith(messages: [...messages, reply.message], waiting: false);
      if (reply.usage case final usage?) _setUsage(usage);
    } on QuotaExceededException catch (error) {
      if (turn != _turn || !ref.mounted) return;
      // The question stays on screen; it can be sent again after the reset.
      state = state.copyWith(messages: messages, waiting: false, error: error);
      _setUsage(ChatUsage.exhausted(resetsAt: error.resetsAt));
    } catch (error) {
      if (turn != _turn || !ref.mounted) return;
      state = state.copyWith(messages: messages, waiting: false, error: error);
    }
  }

  /// Stores [usage] and, while it is used up, asks again once it resets, so
  /// the input unlocks by itself.
  void _setUsage(ChatUsage usage) {
    state = state.copyWith(usage: usage);
    _resetTimer?.cancel();
    final resetsAt = usage.resetsAt;
    if (!usage.isExhaustedAt(DateTime.now()) || resetsAt == null) return;
    _resetTimer = Timer(resetsAt.difference(DateTime.now()) + const Duration(seconds: 2), () {
      if (!ref.mounted) return;
      // The window has ended: unlock now (limitReached compares with the
      // clock), then fetch the fresh numbers.
      state = state.copyWith();
      refreshUsage();
    });
  }
}

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(ChatController.new);
