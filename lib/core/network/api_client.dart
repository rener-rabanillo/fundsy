import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fundsy/core/constants/api_constants.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/core/network/token_store.dart';

/// The one configured HTTP client for the Fundsy server.
///
/// - Base URL and timeouts from [ApiConstants].
/// - Sends `Authorization: Bearer <access token>` on every call except the
///   ones made with `authenticated: false` (`/auth/*`).
/// - On a 401 `TOKEN_EXPIRED` / `INVALID_TOKEN` it refreshes the session once
///   (one refresh at a time, shared by concurrent calls) and retries the call.
///   When the refresh token itself is refused, the session is marked expired
///   (`TokenStore.expire`) and [sessionExpired] fires, so the app can ask the
///   user to log in again.
/// - Unwraps the server's envelope: methods return its `data` object, and
///   every failure is thrown as an [ApiException].
/// - Sends a request again when it got no answer from the API at all (the
///   connection was dropped or refused, or Render's proxy answered 502/503/504
///   with its own page): Render's free plan drops the request that arrives
///   while the service is going to sleep or waking up, and the next one gets
///   through. Up to [maxAttempts] tries, [retryDelays] apart. A receive
///   timeout isn't retried: the API may still be working on it.
/// - Logs method, path, status and duration in debug builds only; never
///   bodies, headers or tokens (financial data).
class ApiClient {
  ApiClient(
    this._tokens, {
    String baseUrl = ApiConstants.baseUrl,
    HttpClientAdapter? adapter,
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 5)],
  }) : _dio = Dio(_options(baseUrl)) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    // A separate client for /auth/refresh, so a refresh never runs through the
    // auth interceptor (and can't recurse into another refresh).
    _refreshDio = Dio(_options(baseUrl));
    if (adapter != null) _refreshDio.httpClientAdapter = adapter;
    _dio.interceptors.add(_AuthInterceptor(this));
    if (kDebugMode) {
      _dio.interceptors.add(_DebugLogInterceptor());
      _refreshDio.interceptors.add(_DebugLogInterceptor());
    }
  }

  static BaseOptions _options(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: ApiConstants.connectTimeout,
    sendTimeout: ApiConstants.sendTimeout,
    receiveTimeout: ApiConstants.receiveTimeout,
    contentType: Headers.jsonContentType,
    headers: {'User-Agent': userAgent},
    responseType: ResponseType.json,
    // Every status reaches the error handling below, which reads the envelope.
    validateStatus: (status) => status != null && status >= 200 && status < 300,
  );

  /// `Fundsy/1.0.0 (Android)`: no device model or other identifying detail.
  static String get userAgent {
    final os = Platform.operatingSystem;
    return '${ApiConstants.userAgentProduct} (${os.isEmpty ? 'unknown' : os[0].toUpperCase() + os.substring(1)})';
  }

  final TokenStore _tokens;
  final Dio _dio;

  /// The waits before the second, third… try of an unanswered request.
  final List<Duration> retryDelays;

  int get maxAttempts => retryDelays.length + 1;
  late final Dio _refreshDio;

  final StreamController<void> _sessionExpired = StreamController<void>.broadcast();

  /// Fires when the server refused the refresh token (signed out elsewhere,
  /// password reset, account deleted, or 30 days without use).
  Stream<void> get sessionExpired => _sessionExpired.stream;

  TokenStore get tokens => _tokens;

  Future<Map<String, Object?>> get(String path, {Map<String, Object?>? query, bool authenticated = true}) =>
      _send('GET', path, query: query, authenticated: authenticated);

  /// [receiveTimeout] overrides [ApiConstants.receiveTimeout] for calls that
  /// wait on slow work, such as an AI reply.
  Future<Map<String, Object?>> post(String path, {Object? body, bool authenticated = true, Duration? receiveTimeout}) =>
      _send('POST', path, body: body, authenticated: authenticated, receiveTimeout: receiveTimeout);

  Future<Map<String, Object?>> patch(String path, {Object? body, bool authenticated = true}) =>
      _send('PATCH', path, body: body, authenticated: authenticated);

  Future<Map<String, Object?>> delete(
    String path, {
    Map<String, Object?>? query,
    Object? body,
    bool authenticated = true,
  }) => _send('DELETE', path, body: body, query: query, authenticated: authenticated);

  Future<Map<String, Object?>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    required bool authenticated,
    Duration? receiveTimeout,
  }) async {
    try {
      final response = await _retrying(
        () => _dio.request<Object?>(
          path,
          data: body,
          queryParameters: query,
          options: Options(method: method, receiveTimeout: receiveTimeout, extra: {_authKey: authenticated}),
        ),
      );
      return _dataOf(response);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  /// Runs [request] again while it fails without an answer from the API
  /// ([neverAnswered]), up to [maxAttempts] times.
  Future<Response<Object?>> _retrying(Future<Response<Object?>> Function() request) async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await request();
      } on DioException catch (error) {
        if (attempt >= maxAttempts || !neverAnswered(error)) rethrow;
        await Future<void>.delayed(retryDelays[attempt - 1]);
      }
    }
  }

  /// True when the API itself never answered: nothing came back over the
  /// connection, or only the hosting proxy's own error page did. The request
  /// can be sent again as is.
  @visibleForTesting
  static bool neverAnswered(DioException error) {
    // Our own refusals (no session) and the refresh flow's failures.
    if (error.error is ApiException) return false;
    final response = error.response;
    if (response == null) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.connectionError ||
        DioExceptionType.sendTimeout ||
        // "Connection closed before full header was received" and the like.
        DioExceptionType.unknown => true,
        _ => false,
      };
    }
    final status = response.statusCode ?? 0;
    final isEnvelope = response.data is Map && (response.data as Map)['status'] == 'error';
    return (status == 502 || status == 503 || status == 504) && !isEnvelope;
  }

  static Map<String, Object?> _dataOf(Response<Object?> response) => switch (response.data) {
    {'status': 'success', 'data': final Map<String, Object?> data} => data,
    {'status': 'success'} => const {},
    final body => throw ApiException.fromResponse(response.statusCode, body),
  };

  static const String _authKey = 'fundsy_auth';
  static const String _retriedKey = 'fundsy_retried';

  Future<String?>? _refreshing;

  /// Renews the session and returns the new access token, or null when the
  /// server refused the refresh token (the session is over). Concurrent
  /// callers share one refresh, because the server rotates the refresh token
  /// and accepts each one only once.
  Future<String?> refreshSession() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<String?> _refresh() async {
    final current = await _tokens.read();
    if (current == null) return null;
    try {
      final response = await _retrying(
        () => _refreshDio.post<Object?>('/auth/refresh', data: {'refresh_token': current.refreshToken}),
      );
      final data = _dataOf(response);
      final tokens = AuthTokens.fromJson(data['tokens'] as Map<String, Object?>);
      await _tokens.write(tokens);
      return tokens.accessToken;
    } on DioException catch (error) {
      final failure = ApiException.fromDioException(error);
      if (failure.statusCode != 401) throw failure;
      // The background isolate may have rotated the token a moment ago: use
      // its new one instead of signing out.
      final latest = await _tokens.read();
      if (latest != null && latest.refreshToken != current.refreshToken) return latest.accessToken;
      await _tokens.expire();
      _sessionExpired.add(null);
      return null;
    }
  }

  void close() {
    _dio.close();
    _refreshDio.close();
    _sessionExpired.close();
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._client);

  final ApiClient _client;

  static const _refreshable = {'TOKEN_EXPIRED', 'INVALID_TOKEN'};

  bool _needsAuth(RequestOptions options) => options.extra[ApiClient._authKey] != false;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!_needsAuth(options)) return handler.next(options);
    final tokens = await _client.tokens.read();
    if (tokens == null) {
      return handler.reject(
        DioException(
          requestOptions: options,
          error: const ApiException(code: ApiException.notSignedIn, message: 'Not signed in.', statusCode: 401),
        ),
      );
    }
    options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException error, ErrorInterceptorHandler handler) async {
    final options = error.requestOptions;
    final failure = ApiException.fromDioException(error);
    final retryable =
        _needsAuth(options) &&
        options.extra[ApiClient._retriedKey] != true &&
        failure.statusCode == 401 &&
        _refreshable.contains(failure.code);
    if (!retryable) return handler.next(error);

    try {
      final accessToken = await _client.refreshSession();
      if (accessToken == null) return handler.next(error);
      options
        ..headers['Authorization'] = 'Bearer $accessToken'
        ..extra[ApiClient._retriedKey] = true;
      handler.resolve(await _client._dio.fetch<Object?>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on ApiException catch (refreshError) {
      handler.next(DioException(requestOptions: options, error: refreshError));
    }
  }
}

class _DebugLogInterceptor extends Interceptor {
  static const _startKey = 'fundsy_started';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, '${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    _log(error.requestOptions, '${error.response?.statusCode ?? error.type.name}');
    handler.next(error);
  }

  void _log(RequestOptions options, String outcome) {
    final started = options.extra[_startKey];
    final elapsed = started is DateTime ? DateTime.now().difference(started).inMilliseconds : null;
    // Path only: query strings and bodies may carry personal data.
    debugPrint('[api] ${options.method} ${options.path} → $outcome${elapsed == null ? '' : ' (${elapsed}ms)'}');
  }
}
