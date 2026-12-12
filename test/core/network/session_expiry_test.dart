import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/core/network/token_store.dart';

/// Answers every request with [respond] (path → status and body).
class _Server implements HttpClientAdapter {
  _Server(this.respond);

  final (int, Map<String, Object?>) Function(String path) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = respond(options.path);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _error(String code) => {
  'status': 'error',
  'error': {'code': code, 'message': code},
};

const _tokens = AuthTokens(accessToken: 'access', refreshToken: 'refresh');

void main() {
  group('MemoryTokenStore', () {
    test('expire forgets the tokens and remembers the expiry', () async {
      final store = MemoryTokenStore(_tokens);

      await store.expire();

      expect(await store.read(), isNull);
      expect(await store.isExpired(), isTrue);
    });

    test('a new session or a log out forgets the expiry', () async {
      final store = MemoryTokenStore(_tokens);
      await store.expire();
      await store.write(_tokens);
      expect(await store.isExpired(), isFalse);

      await store.expire();
      await store.clear();
      expect(await store.isExpired(), isFalse);
    });
  });

  group('ApiClient', () {
    test('a refused refresh marks the session expired and says so', () async {
      final store = MemoryTokenStore(_tokens);
      final client = ApiClient(
        store,
        baseUrl: 'http://fundsy.test/api/v1',
        adapter: _Server(
          (path) => path == '/auth/refresh' ? (401, _error('INVALID_REFRESH_TOKEN')) : (401, _error('TOKEN_EXPIRED')),
        ),
      );
      var expiredEvents = 0;
      client.sessionExpired.listen((_) => expiredEvents++);

      await expectLater(client.get('/user'), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);

      expect(await store.read(), isNull);
      expect(await store.isExpired(), isTrue);
      expect(expiredEvents, 1);
      client.close();
    });

    test('a refresh that fails for another reason (server down) keeps the session', () async {
      final store = MemoryTokenStore(_tokens);
      final client = ApiClient(
        store,
        baseUrl: 'http://fundsy.test/api/v1',
        adapter: _Server(
          (path) => path == '/auth/refresh' ? (503, _error('SERVICE_UNAVAILABLE')) : (401, _error('TOKEN_EXPIRED')),
        ),
      );

      await expectLater(client.get('/user'), throwsA(isA<ApiException>()));

      expect(await store.read(), isNotNull);
      expect(await store.isExpired(), isFalse);
      client.close();
    });
  });
}
