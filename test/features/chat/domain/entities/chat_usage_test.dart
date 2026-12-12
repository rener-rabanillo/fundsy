import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

void main() {
  final now = DateTime(2026, 12, 12, 10);
  final later = now.add(const Duration(hours: 5));

  test('remaining tokens and share', () {
    const usage = ChatUsage(limitTokens: 10000, usedTokens: 2500);
    expect(usage.remainingTokens, 7500);
    expect(usage.remainingShare, 0.75);
  });

  test('going over the limit leaves nothing, never a negative amount', () {
    final usage = ChatUsage(limitTokens: 10000, usedTokens: 12000, resetsAt: later);
    expect(usage.remainingTokens, 0);
    expect(usage.remainingShare, 0.0);
  });

  test('used up until the reset time, then usable again', () {
    final usage = ChatUsage(limitTokens: 10000, usedTokens: 10000, resetsAt: later);
    expect(usage.isExhaustedAt(now), isTrue);
    expect(usage.isExhaustedAt(later.subtract(const Duration(seconds: 1))), isTrue);
    expect(usage.isExhaustedAt(later), isFalse);
  });

  test('tokens left means not used up', () {
    expect(ChatUsage(limitTokens: 10000, usedTokens: 9999, resetsAt: later).isExhaustedAt(now), isFalse);
    expect(const ChatUsage(limitTokens: 10000, usedTokens: 0).isExhaustedAt(now), isFalse);
  });

  test('exhausted() is used up until its reset time', () {
    final usage = ChatUsage.exhausted(resetsAt: later);
    expect(usage.isExhaustedAt(now), isTrue);
    expect(usage.isExhaustedAt(later), isFalse);
  });
}
