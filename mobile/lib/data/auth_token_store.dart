import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists blended session material from handshake/bind.
class AuthTokenStore {
  AuthTokenStore._();

  static const _storage = FlutterSecureStorage();

  static const _kToken = 'navgo_blended_token';
  static const _kChannel = 'navgo_channel_path';
  static const _kBarrier = 'navgo_barrier';
  static const _kHandshake = 'navgo_handshake_id';
  static const _kEmail = 'navgo_auth_email';

  static Future<void> save({
    required String blendedToken,
    required String channelPath,
    required String barrier,
    required String handshakeId,
    String email = '',
  }) async {
    await _storage.write(key: _kToken, value: blendedToken);
    await _storage.write(key: _kChannel, value: channelPath);
    await _storage.write(key: _kBarrier, value: barrier);
    await _storage.write(key: _kHandshake, value: handshakeId);
    if (email.isNotEmpty) {
      await _storage.write(key: _kEmail, value: email);
    }
  }

  static Future<String?> readToken() async {
    try {
      return await _storage.read(key: _kToken);
    } catch (_) {
      return null;
    }
  }

  /// Reads `user_id` from the blended JWT payload (no signature verify).
  static Future<String?> readUserId() async {
    final token = await readToken();
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final normalized = base64Url.normalize(parts[1]);
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalized))) as Map;
      final id = '${payload['user_id'] ?? ''}';
      return id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> readEmail() async {
    try {
      return await _storage.read(key: _kEmail);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kChannel);
    await _storage.delete(key: _kBarrier);
    await _storage.delete(key: _kHandshake);
    await _storage.delete(key: _kEmail);
  }
}
