/// How much of the assistant chat's daily allowance the user has used. The
/// server meters AI tokens (prompt + reply) per 24-hour window, which starts
/// with the first message and resets 24 hours later.
class ChatUsage {
  const ChatUsage({required this.limitTokens, required this.usedTokens, this.resetsAt});

  /// Used up until [resetsAt] (when the server refused a message and its
  /// numbers aren't known).
  const ChatUsage.exhausted({required DateTime this.resetsAt}) : limitTokens = 1, usedTokens = 1;

  final int limitTokens;
  final int usedTokens;

  /// When the window ends, in local time; null before the first message.
  final DateTime? resetsAt;

  int get remainingTokens => usedTokens >= limitTokens ? 0 : limitTokens - usedTokens;

  /// 0–1, for showing the allowance left as a share rather than a token count.
  double get remainingShare => limitTokens <= 0 ? 0.0 : remainingTokens / limitTokens;

  /// No more messages until [resetsAt]. A window that has ended counts as
  /// reset, even before the server has been asked again.
  bool isExhaustedAt(DateTime now) => remainingTokens == 0 && resetsAt != null && now.isBefore(resetsAt!);

  @override
  bool operator ==(Object other) =>
      other is ChatUsage &&
      other.limitTokens == limitTokens &&
      other.usedTokens == usedTokens &&
      other.resetsAt == resetsAt;

  @override
  int get hashCode => Object.hash(limitTokens, usedTokens, resetsAt);
}
