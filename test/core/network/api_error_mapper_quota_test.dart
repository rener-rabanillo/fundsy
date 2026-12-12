import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';

void main() {
  test('AI_QUOTA_EXCEEDED becomes QuotaExceededException with the local reset time', () {
    final error = ApiErrorMapper.toAppException(
      const ApiException(
        code: 'AI_QUOTA_EXCEEDED',
        message: 'The daily chat token limit has been reached.',
        statusCode: 429,
        details: {'resets_at': '2026-12-13T02:00:00.000Z', 'retry_after_seconds': 3600},
      ),
    );
    expect(error, isA<QuotaExceededException>());
    error as QuotaExceededException;
    expect(error.code, AppErrorCode.chatQuotaExceeded);
    expect(error.resetsAt, DateTime.utc(2026, 12, 13, 2).toLocal());
    expect(error.args['resetsAt'], error.resetsAt);
  });

  test('without resets_at, the reset is retry_after_seconds from now', () {
    final before = DateTime.now();
    final error = ApiErrorMapper.toAppException(
      const ApiException(
        code: 'AI_QUOTA_EXCEEDED',
        message: 'Limit reached.',
        statusCode: 429,
        details: {'retry_after_seconds': 60},
      ),
    ) as QuotaExceededException;
    expect(error.resetsAt.difference(before).inSeconds, inInclusiveRange(59, 61));
  });

  test('the hourly rate limit stays TOO_MANY_REQUESTS', () {
    final error = ApiErrorMapper.toAppException(
      const ApiException(code: 'TOO_MANY_REQUESTS', message: 'Rate limited.', statusCode: 429),
    );
    expect(error.code, AppErrorCode.tooManyRequests);
  });
}
