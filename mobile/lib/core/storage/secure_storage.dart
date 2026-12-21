import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  static const _accessTokenKey = 'moneymap_access_token';
  static const _refreshTokenKey = 'moneymap_refresh_token';
  static const _serverUrlKey = 'moneymap_server_url';
  static const _savedCredentialsKey = 'moneymap_saved_credentials';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }

  Future<({String? accessToken, String? refreshToken})> readTokens() async {
    final results = await Future.wait([
      _storage.read(key: _accessTokenKey),
      _storage.read(key: _refreshTokenKey),
    ]);
    return (accessToken: results[0], refreshToken: results[1]);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
    ]);
  }

  Future<void> saveServerUrl(String url) =>
      _storage.write(key: _serverUrlKey, value: url);

  Future<String?> readServerUrl() => _storage.read(key: _serverUrlKey);

  Future<void> clearServerUrl() => _storage.delete(key: _serverUrlKey);

  Future<List<({String email, String password})>> readSavedCredentials() async {
    try {
      final raw = await _storage.read(key: _savedCredentialsKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final items = <({String email, String password})>[];
      for (final entry in decoded) {
        if (entry is Map) {
          final email = entry['email']?.toString() ?? '';
          final password = entry['password']?.toString() ?? '';
          if (email.isNotEmpty && password.isNotEmpty) {
            items.add((email: email, password: password));
          }
        }
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLoginCredential({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || password.isEmpty) return;
    final existing = await readSavedCredentials();
    final updated = <Map<String, String>>[
      {'email': normalizedEmail, 'password': password},
      for (final item in existing)
        if (item.email.toLowerCase() != normalizedEmail.toLowerCase())
          {'email': item.email, 'password': item.password},
    ];
    await _storage.write(
      key: _savedCredentialsKey,
      value: jsonEncode(updated),
    );
  }

  Future<void> removeSavedCredential(String email) async {
    final existing = await readSavedCredentials();
    final remaining = <Map<String, String>>[
      for (final item in existing)
        if (item.email.toLowerCase() != email.trim().toLowerCase())
          {'email': item.email, 'password': item.password},
    ];
    if (remaining.isEmpty) {
      await _storage.delete(key: _savedCredentialsKey);
    } else {
      await _storage.write(
        key: _savedCredentialsKey,
        value: jsonEncode(remaining),
      );
    }
  }
}
