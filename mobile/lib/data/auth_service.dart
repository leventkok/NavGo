import 'package:dio/dio.dart';
import 'package:navgo_mobile/core/constants/api_constants.dart';
import 'package:navgo_mobile/data/auth_session.dart';
import 'package:navgo_mobile/data/auth_token_store.dart';

/// Handshake → login/register → bind. No silent demo accounts.
class AuthService {
  AuthService({Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? defaultApiBaseUrl(),
                connectTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 60),
                sendTimeout: const Duration(seconds: 60),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  final Dio _dio;

  /// Clears local session and notifies the router (e.g. after API 401).
  static Future<void> invalidateSession() async {
    await AuthTokenStore.clear();
    AuthSession.notifyChanged();
  }

  /// Attaches a Dio interceptor that invalidates the session on 401.
  static void attachUnauthorizedInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (err, handler) async {
          if (err.response?.statusCode == 401) {
            await invalidateSession();
          }
          handler.next(err);
        },
      ),
    );
  }

  static bool isUnauthorized(Object error) {
    if (error is DioException && error.response?.statusCode == 401) {
      return true;
    }
    return false;
  }

  Future<bool> hasSession() async {
    final token = await AuthTokenStore.readToken();
    return token != null && token.isNotEmpty;
  }

  /// Returns cached blended token or throws if the user must sign in.
  Future<String> requireToken() async {
    final token = await AuthTokenStore.readToken();
    if (token == null || token.isEmpty) {
      throw StateError('auth_required');
    }
    return token;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _handshakeLoginBind(
      email: email.trim().toLowerCase(),
      password: password,
      registerIfNeeded: false,
    );
    AuthSession.notifyChanged();
  }

  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    await _handshakeLoginBind(
      email: email.trim().toLowerCase(),
      password: password,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      registerIfNeeded: true,
    );
    AuthSession.notifyChanged();
  }

  Future<void> logout() async {
    await AuthTokenStore.clear();
    AuthSession.notifyChanged();
  }

  /// Updates password for the signed-in user (`POST /api/v1/me/password`).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await requireToken();
    await _dio.post(
      '/api/v1/me/password',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<void> _handshakeLoginBind({
    required String email,
    required String password,
    String firstName = '',
    String lastName = '',
    required bool registerIfNeeded,
  }) async {
    final hs = await _dio.post('/api/v1/auth/handshake', data: {});
    final handshakeId = hs.data['handshake_id'] as String;
    final barrier = hs.data['barrier'] as String;
    final channelPath = hs.data['channel_path'] as String?;

    if (registerIfNeeded) {
      await _dio.post(
        '/api/v1/auth/register',
        data: {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          'handshake_id': handshakeId,
        },
      );
    }

    final loginRes = await _dio.post(
      '/api/v1/auth/login',
      data: {
        'email': email,
        'password': password,
        'handshake_id': handshakeId,
      },
    );

    final userToken = loginRes.data['token'] as String;
    final bind = await _dio.post(
      '/api/v1/auth/bind',
      data: {
        'handshake_id': handshakeId,
        'barrier': barrier,
      },
      options: Options(headers: {'Authorization': 'Bearer $userToken'}),
    );

    final blended = bind.data['token'] as String;
    await AuthTokenStore.save(
      blendedToken: blended,
      channelPath: channelPath ?? (bind.data['channel_path'] as String? ?? ''),
      barrier: barrier,
      handshakeId: handshakeId,
      email: email,
    );
  }

  /// Maps Dio/API errors to a short user-facing code for i18n.
  static String errorCode(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      var message = '';
      if (data is Map) {
        message = '${data['message'] ?? data['error'] ?? ''}'.toLowerCase();
      }
      if (status == 401 || message.contains('invalid') || message.contains('unauthorized')) {
        return 'invalidCredentials';
      }
      if (status == 409 || message.contains('already exists')) {
        return 'emailTaken';
      }
      if (status == 400 || message.contains('validation')) {
        return 'validation';
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'connection';
      }
    }
    if (error is StateError && error.message == 'auth_required') {
      return 'authRequired';
    }
    if (error is StateError && error.message == 'not_supported') {
      return 'notSupported';
    }
    return 'generic';
  }
}
