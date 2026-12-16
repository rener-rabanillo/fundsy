import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:fundsy/core/speech/dictation.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/auth/presentation/widgets/session_expired.dart';
import 'package:fundsy/features/chat/presentation/providers/chat_providers.dart';
import 'package:fundsy/features/chat/presentation/widgets/chat_widgets.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';
import 'package:fundsy/features/search/presentation/providers/search_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/chat`: a conversation with Fundsy, the user's personal finance
/// assistant. The server answers from the user's own synced data. The input
/// is a text box and a microphone for dictation (it turns into Send once
/// there's text); dictated words fill the box and are sent once the user
/// stops speaking.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _listening = false;

  /// The box's text when dictation started; dictated words are added to it.
  String _textBeforeDictation = '';

  late final Dictation _dictation;

  @override
  void initState() {
    super.initState();
    _dictation = Dictation(
      ref.read(speechToTextProvider),
      onWords: (words) => setState(() => _setText(_withDictated(words))),
      onListening: (listening) {
        if (mounted && listening != _listening) setState(() => _listening = listening);
      },
      onFinished: _onDictationFinished,
      onError: _onSpeechError,
    );
    // How much of today's allowance is left, so a used-up one locks the input
    // before anything is typed.
    Future.microtask(() => ref.read(chatControllerProvider.notifier).refreshUsage());
  }

  @override
  void dispose() {
    _dictation.dispose();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _languageCode => Localizations.localeOf(context).languageCode;

  /// Whether a message can go out now (online, signed in, no reply pending,
  /// allowance left).
  bool get _canSend {
    final chat = ref.read(chatControllerProvider);
    return ref.read(chatAvailableProvider) && !ref.read(sessionExpiredProvider) && !chat.waiting && !chat.limitReached;
  }

  void _send([String? text]) {
    final message = (text ?? _controller.text).trim();
    if (message.isEmpty) return;
    if (_dictation.isActive) _dictation.cancel();
    _controller.clear();
    setState(() => _listening = false);
    ref.read(chatControllerProvider.notifier).send(message, languageCode: _languageCode);
  }

  void _setText(String text) => _controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  String _withDictated(String words) => [_textBeforeDictation, words].where((part) => part.isNotEmpty).join(' ');

  /// The user stopped speaking: the words stay in the box and are sent, unless
  /// sending isn't possible right now (then they wait in the box).
  void _onDictationFinished(String words) {
    if (!mounted || words.isEmpty) return;
    final message = _withDictated(words);
    _setText(message);
    if (_canSend) {
      _send(message);
    } else {
      setState(() {});
    }
  }

  Future<void> _toggleDictation() async {
    if (_dictation.isActive) {
      // Stopping early still sends the words heard so far.
      await _dictation.stop();
      return;
    }
    _focus.unfocus();
    _textBeforeDictation = _controller.text.trimRight();
    try {
      // Ends after 60 s at most, or after 4 s without speech.
      final available = await _dictation.start(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 4),
      );
      if (!available && mounted) _message(context.l10n.chatVoiceUnavailable);
    } catch (_) {
      if (mounted) _message(context.l10n.chatVoiceStopped);
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    _message(switch (error.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => context.l10n.voiceNoMatch,
      'error_permission' || 'error_insufficient_permissions' => context.l10n.chatVoiceAllowMic,
      'error_network' || 'error_network_timeout' => context.l10n.chatVoiceNeedsConnection,
      _ => context.l10n.chatVoiceStopped,
    });
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = ref.watch(chatControllerProvider);
    final online = ref.watch(chatAvailableProvider);
    // The server refused the session: chatting needs the user to log in again.
    final sessionExpired = ref.watch(sessionExpiredProvider);
    final fullName = ref.watch(profileProvider).value?.name.trim() ?? '';
    final firstName = fullName.isEmpty ? l10n.greetingFallbackName : fullName.split(RegExp(r'\s+')).first;
    final limitReached = chat.limitReached;
    final canSend = online && !sessionExpired && !chat.waiting && !limitReached;
    // Not during build: cancelling updates this widget's state.
    if (limitReached && _dictation.isActive) Future.microtask(_dictation.cancel);
    // Under a third of the allowance left: say how much, instead of the disclaimer.
    final usage = chat.usage;
    final note = usage != null && !limitReached && usage.remainingShare < 1 / 3
        ? l10n.chatAllowanceLow('${(usage.remainingShare * 100).ceil()}')
        : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0.0,
        title: Row(
          children: [
            const FundsyAvatar(),
            const SizedBox(width: AppSpacing.cardIconGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.chatAssistantName,
                    style: context.headingStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    l10n.chatAssistantTagline,
                    style: context.cardLabelStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!chat.isEmpty)
            IconButton(
              tooltip: l10n.chatNewConversation,
              onPressed: () => ref.read(chatControllerProvider.notifier).clear(),
              icon: const Icon(Symbols.edit_square_rounded),
            ),
        ],
      ),
      body: ResponsiveCenter(
        child: Column(
          children: [
            Expanded(
              child: chat.isEmpty
                  ? ChatWelcome(firstName: firstName, onSuggestion: canSend ? _send : null)
                  : _Conversation(
                      state: chat,
                      onRetry: online && !sessionExpired && !limitReached
                          ? () => ref.read(chatControllerProvider.notifier).retry(languageCode: _languageCode)
                          : null,
                    ),
            ),
            if (!online) const _OfflineBanner(),
            if (sessionExpired) SessionExpiredBanner(message: l10n.chatSessionExpired),
            if (limitReached)
              ChatLimitReachedBar(resetTime: chatResetTime(usage?.resetsAt))
            else
              ChatInputBar(
                controller: _controller,
                focusNode: _focus,
                listening: _listening,
                canSend: canSend,
                onSend: _send,
                onMic: _toggleDictation,
                note: note,
              ),
          ],
        ),
      ),
    );
  }
}

/// The messages, newest at the bottom (the list is reversed, so it stays
/// scrolled to the latest message), then the typing indicator or the error.
class _Conversation extends StatelessWidget {
  const _Conversation({required this.state, required this.onRetry});

  final ChatState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    final error = state.error;
    final footer = <Widget>[
      if (state.waiting) const TypingIndicator(),
      if (error != null) ChatReplyError(reason: appErrorMessage(context, error), onRetry: onRetry),
    ];
    final count = messages.length + footer.length;
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      itemCount: count,
      itemBuilder: (context, index) {
        // Index 0 is the bottom of the screen.
        if (index < footer.length) {
          return Padding(padding: const EdgeInsets.only(top: 12), child: footer[footer.length - 1 - index]);
        }
        final position = messages.length - 1 - (index - footer.length);
        final message = messages[position];
        final previous = position > 0 ? messages[position - 1] : null;
        final next = position < messages.length - 1 ? messages[position + 1] : null;
        // Messages from the same side sit closer together; Fundsy's avatar
        // shows on the last message of each of its groups.
        final sameAsPrevious = previous != null && previous.role == message.role;
        return Padding(
          padding: EdgeInsets.only(top: position == 0 ? 0 : (sameAsPrevious ? 4 : 12)),
          child: ChatBubble(message: message, showAvatar: next == null || next.role != message.role),
        );
      },
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: context.colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Symbols.cloud_off_rounded, size: 20, color: context.colors.onErrorContainer),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Text(
              context.l10n.chatOffline,
              style: context.bodyText.copyWith(color: context.colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
