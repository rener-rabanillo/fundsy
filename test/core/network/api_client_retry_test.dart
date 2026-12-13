import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/core/network/token_store.dart';

/// Plays one scripted outcome per request: a status and body, or a thrown
/// transport error (the connection dropped).
class _Script implements HttpClientAdapter {
  _Script(this.outcomes);

  final List<Object> outcomes;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final outcome = outcomes[calls++];
    if (outcome is Exception) throw outcome;
    final (status, body) = outcome as (int, Object);
    return ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [body is String ? 'text/html' : Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _ok = (
  200,
  {
    'status': 'success',
    'data': <String, Object?>{'ok': true},
  },
);
const _tokens = AuthTokens(accessToken: 'access', refreshToken: 'refresh');

ApiClient _client(_Script script) => ApiClient(
  MemoryTokenStore(_tokens),
  baseUrl: 'http://fundsy.test/api/v1',
  adapter: script,
  retryDelays: const [Duration.zero, Duration.zero],
);

void main() {
  test('a dropped connection is sent again and the second try gets through', () async {
    final script = _Script([const HttpException('Connection closed before full header was received'), _ok]);
    expect(await _client(script).post('/auth/login', body: const {}, authenticated: false), {'ok': true});
    expect(script.calls, 2);
  });

  test("the proxy's own 502/503/504 page is retried", () async {
    final script = _Script([(503, '<html>waking up</html>'), (502, '<html>bad gateway</html>'), _ok]);
    expect(await _client(script).get('/user'), {'ok': true});
    expect(script.calls, 3);
  });

  test('gives up after the last try', () async {
    final script = _Script([
      const SocketException('refused'),
      const SocketException('refused'),
      const SocketException('refused'),
    ]);
    await expectLater(
      _client(script).get('/user'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.networkError)),
    );
    expect(script.calls, 3);
  });

  test("the API's own answers are never retried, errors included", () async {
    final script = _Script([
      (
        503,
        {
          'status': 'error',
          'error': {'code': 'AI_UNAVAILABLE', 'message': 'x'},
        },
      ),
    ]);
    await expectLater(_client(script).post('/ai/chat', body: const {}), throwsA(isA<ApiException>()));
    expect(script.calls, 1);

    final refused = _Script([
      (
        401,
        {
          'status': 'error',
          'error': {'code': 'INVALID_CREDENTIALS', 'message': 'x'},
        },
      ),
    ]);
    await expectLater(
      _client(refused).post('/auth/login', body: const {}, authenticated: false),
      throwsA(isA<ApiException>()),
    );
    expect(refused.calls, 1);
  });

  test('a session refresh that gets no answer is retried too', () async {
    final script = _Script([
      (
        401,
        {
          'status': 'error',
          'error': {'code': 'TOKEN_EXPIRED', 'message': 'x'},
        },
      ),
      const HttpException('Connection closed'),
      (
        200,
        {
          'status': 'success',
          'data': {
            'tokens': {'access_token': 'new', 'refresh_token': 'new-refresh', 'expires_in': 900},
          },
        },
      ),
      _ok,
    ]);
    expect(await _client(script).get('/user'), {'ok': true});
    expect(script.calls, 4);
  });
}
