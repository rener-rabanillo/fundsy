import 'package:flutter/services.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_logo.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/usecases/send_chat_message.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Fundsy's profile picture: the app logo in a light-blue circle.
class FundsyAvatar extends StatelessWidget {
  const FundsyAvatar({super.key, this.size = AppSpacing.cardIcon});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: context.accent.withValues(alpha: 0.15)),
      child: AppLogo(height: size * 0.68),
    );
  }
}

/// The text of a message: 14px regular, so longer replies stay readable.
extension on BuildContext {
  TextStyle get messageStyle => textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w400, color: colors.onSurface);
}

const double _bubbleRadius = 20.0;
const double _bubbleTail = 4.0;
const double _avatarSize = 28.0;

/// One message. The user's are light-blue bubbles on the right; Fundsy's are
/// surface bubbles on the left, after its avatar. Long-press copies the text.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, this.showAvatar = true});

  final ChatMessage message;

  /// False for Fundsy's messages that follow another of its messages, so the
  /// avatar shows once per group.
  final bool showAvatar;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message.content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.chatCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;
    final bubble = GestureDetector(
      onLongPress: () => _copy(context),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? context.accent : context.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(_bubbleRadius),
            topRight: const Radius.circular(_bubbleRadius),
            bottomLeft: Radius.circular(isUser ? _bubbleRadius : _bubbleTail),
            bottomRight: Radius.circular(isUser ? _bubbleTail : _bubbleRadius),
          ),
        ),
        child: Text(message.content, style: context.messageStyle.copyWith(color: isUser ? context.onAccent : null)),
      ),
    );
    if (isUser) return Align(alignment: Alignment.centerRight, child: bubble);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        showAvatar ? const FundsyAvatar(size: _avatarSize) : const SizedBox(width: _avatarSize),
        const SizedBox(width: AppSpacing.cardIconGap),
        Flexible(child: bubble),
      ],
    );
  }
}

/// Fundsy's bubble with three bouncing dots while it writes a reply.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const dot = 8.0;
    return Semantics(
      liveRegion: true,
      label: context.l10n.chatTyping,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const FundsyAvatar(size: _avatarSize),
          const SizedBox(width: AppSpacing.cardIconGap),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(_bubbleRadius),
                topRight: Radius.circular(_bubbleRadius),
                bottomLeft: Radius.circular(_bubbleTail),
                bottomRight: Radius.circular(_bubbleRadius),
              ),
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                      child: Transform.translate(
                        offset: Offset(0, -3 * _bounce((_controller.value - i * 0.15) % 1.0)),
                        child: Container(
                          width: dot,
                          height: dot,
                          decoration: BoxDecoration(color: context.muted, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 0 → 1 → 0 over the first half of the cycle, still for the second.
  static double _bounce(double t) => t < 0.5 ? Curves.easeInOut.transform(1 - (2 * t - 1).abs()) : 0.0;
}

/// Under a message that got no reply: why, and a way to ask again.
class ChatReplyError extends StatelessWidget {
  const ChatReplyError({super.key, required this.reason, required this.onRetry});

  final String reason;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Symbols.error_rounded, size: 20, color: context.colors.error),
        const SizedBox(width: AppSpacing.cardIconGap),
        Expanded(
          child: Text(
            context.l10n.chatReplyFailed(reason),
            style: context.bodyText.copyWith(color: context.colors.error),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(
            context.l10n.commonTryAgain,
            style: context.textButtonStyle.copyWith(color: context.accentForeground),
          ),
        ),
      ],
    );
  }
}

/// The empty conversation: who Fundsy is and a few questions to start with.
class ChatWelcome extends StatelessWidget {
  const ChatWelcome({super.key, required this.firstName, required this.onSuggestion});

  final String firstName;

  /// Sends the tapped question; null disables the suggestions (offline).
  final ValueChanged<String>? onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = [
      l10n.chatSuggestionMonth,
      l10n.chatSuggestionSpending,
      l10n.chatSuggestionGoals,
      l10n.chatSuggestionWhoAreYou,
    ];
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - AppSpacing.page * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FundsyAvatar(size: 72),
              const SizedBox(height: 16),
              Text(l10n.chatWelcomeTitle(firstName), textAlign: TextAlign.center, style: context.headingStyle),
              const SizedBox(height: 4),
              Text(l10n.chatWelcomeBody, textAlign: TextAlign.center, style: context.cardLabelStyle),
              const SizedBox(height: AppSpacing.section),
              for (final suggestion in suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.listItem),
                  child: _Suggestion(
                    text: suggestion,
                    onTap: onSuggestion == null ? null : () => onSuggestion!(suggestion),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.card,
      borderRadius: BorderRadius.circular(AppSpacing.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.card, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(text, style: context.bodyText.copyWith(color: onTap == null ? context.muted : null)),
              ),
              const SizedBox(width: AppSpacing.cardIconGap),
              Icon(
                Symbols.arrow_upward_rounded,
                size: 18,
                color: onTap == null ? context.muted : context.accentForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The input row: only a text box and one round button. The button is the
/// microphone (dictation) while the box is empty or while listening, and
/// becomes Send once there's text.
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.listening,
    required this.canSend,
    required this.onSend,
    required this.onMic,
    this.note,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool listening;

  /// False while offline or while Fundsy is replying.
  final bool canSend;
  final VoidCallback onSend;
  final VoidCallback onMic;

  /// The small line under the input; the AI disclaimer by default.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final hasText = value.text.trim().isNotEmpty;
                final showSend = hasText && !listening;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        readOnly: listening,
                        minLines: 1,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        onTapOutside: unfocusOnTapOutside,
                        inputFormatters: [LengthLimitingTextInputFormatter(SendChatMessage.maxLength)],
                        style: context.messageStyle,
                        decoration: InputDecoration(
                          hintText: listening ? l10n.listeningEllipsis : l10n.chatInputHint,
                          filled: true,
                          fillColor: context.fieldFill,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_bubbleRadius + 4),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_bubbleRadius + 4),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(_bubbleRadius + 4),
                            borderSide: BorderSide(color: context.accent, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.cardIconGap),
                    _RoundButton(
                      tooltip: showSend ? l10n.chatSend : (listening ? l10n.stopListening : l10n.chatDictate),
                      icon: showSend ? Symbols.arrow_upward_rounded : Symbols.mic_rounded,
                      background: listening ? context.colors.error : context.primaryButton,
                      foreground: listening ? context.colors.onError : context.onPrimaryButton,
                      onPressed: showSend ? (canSend ? onSend : null) : onMic,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            Text(note ?? l10n.chatDisclaimer, textAlign: TextAlign.center, style: context.cardLabelStyle),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.tooltip,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 24,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: context.disabledButton,
        disabledForegroundColor: context.onDisabledButton,
      ),
      icon: Icon(icon, fill: 1.0),
    );
  }
}

/// In place of the input once the daily allowance is used up: why, and when
/// chatting comes back.
class ChatLimitReachedBar extends StatelessWidget {
  const ChatLimitReachedBar({super.key, required this.resetTime});

  /// When the allowance resets, already formatted ("3:45 PM").
  final String resetTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.card),
          decoration: BoxDecoration(color: context.fieldFill, borderRadius: BorderRadius.circular(AppSpacing.card)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TintedIcon(icon: Symbols.hourglass_top_rounded),
              const SizedBox(width: AppSpacing.cardIconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.chatLimitReachedTitle, style: context.cardTitleStyle),
                    Text(l10n.chatLimitReachedBody(resetTime), style: context.cardLabelStyle),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
