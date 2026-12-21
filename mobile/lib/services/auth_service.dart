import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:moneymap_mobile/core/config/api_config.dart';
import 'package:moneymap_mobile/core/network/api_client.dart';
import 'package:moneymap_mobile/core/storage/secure_storage.dart';
import 'package:moneymap_mobile/models/auth_models.dart';

class AuthController extends ChangeNotifier {
  final ApiClient _api;
  final SecureTokenStorage _storage;

  UserModel? _user;
  HealthModel? _health;
  ProfileType _activeProfileType = ProfileType.personal;
  bool _loading = true;
  bool _isDarkMode = false;
  String? _sessionPassword;

  AuthController({ApiClient? apiClient, SecureTokenStorage? storage})
      : _api = apiClient ?? ApiClient(),
        _storage = storage ?? SecureTokenStorage();

  UserModel? get user => _user;
  HealthModel? get health => _health;
  String get baseUrl => _api.baseUrl;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _loading;
  bool get isDarkMode => _isDarkMode;
  String? get sessionPassword => _sessionPassword;
  ProfileType get activeProfileType => _activeProfileType;

  FinancialProfileModel? get personalProfile {
    final profiles = _user?.profiles ?? [];
    for (final p in profiles) {
      if (p.profileType == ProfileType.personal) return p;
    }
    return null;
  }

  FinancialProfileModel? get businessProfile {
    final profiles = _user?.profiles ?? [];
    for (final p in profiles) {
      if (p.profileType == ProfileType.business) return p;
    }
    return null;
  }

  FinancialProfileModel? get activeProfile =>
      _activeProfileType == ProfileType.business ? businessProfile : personalProfile;

  void switchProfile(ProfileType type) {
    _activeProfileType = type;
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    if (_isDarkMode == dark) return;
    _isDarkMode = dark;
    notifyListeners();
  }

  Future<void> setServerUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      await _storage.clearServerUrl();
      _api.baseUrl = ApiConfig.baseUrl;
    } else {
      await _storage.saveServerUrl(trimmed);
      _api.baseUrl = trimmed;
    }
    notifyListeners();
    unawaited(refreshHealth());
  }

  Future<void> warmup() async {
    if (_health != null) return;
    await refreshHealth();
  }

  Future<void> refreshHealth() async {
    try {
      final json = await _api.getJson(
        '/health',
        timeout: ApiClient.fastTimeout,
      );
      _health = HealthModel.fromJson(json);
      notifyListeners();
    } catch (_) {
      _health = null;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    final tokens = await _storage.readTokens();
    final accessToken = tokens.accessToken;
    final refreshToken = tokens.refreshToken;

    Future<void> loadUser() async {
      if (accessToken == null || accessToken.isEmpty) return;
      try {
        final data = await _api.getJson(
          '/auth/me',
          accessToken: accessToken,
          timeout: ApiClient.defaultTimeout,
        );
        _user = UserModel.fromJson(data);
      } on ApiException catch (err) {
        if (err.statusCode == 401 && refreshToken != null && refreshToken.isNotEmpty) {
          final refreshedJson = await _api.postJson(
            '/auth/refresh',
            body: {'refresh_token': refreshToken},
            timeout: ApiClient.defaultTimeout,
          );
          final tokenPair = TokenPairModel.fromJson(refreshedJson);
          await _storage.saveTokens(
            accessToken: tokenPair.accessToken,
            refreshToken: tokenPair.refreshToken,
          );
          final data = await _api.getJson(
            '/auth/me',
            accessToken: tokenPair.accessToken,
            timeout: ApiClient.defaultTimeout,
          );
          _user = UserModel.fromJson(data);
        }
      } catch (_) {
        // Keep existing user state if offline
      }
    }

    await Future.wait([
      loadUser(),
      refreshHealth(),
    ]);
    notifyListeners();
  }

  Future<List<CurrencyModel>> fetchCurrencies() async {
    final raw = await _api.getJsonList(
      '/currencies',
      timeout: ApiClient.fastTimeout,
    );
    return raw
        .map((item) => CurrencyModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> restoreSession() async {
    _loading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _storage.readTokens(),
        _storage.readServerUrl(),
      ]);
      final tokens = results[0] as ({String? accessToken, String? refreshToken});
      final savedServerUrl = results[1] as String?;
      if (savedServerUrl != null && savedServerUrl.trim().isNotEmpty) {
        _api.baseUrl = savedServerUrl;
      }

      final accessToken = tokens.accessToken;
      final refreshToken = tokens.refreshToken;

      if (accessToken != null && accessToken.isNotEmpty) {
        try {
          final data = await _api.getJson(
            '/auth/me',
            accessToken: accessToken,
            timeout: ApiClient.fastTimeout,
          );
          _user = UserModel.fromJson(data);
          unawaited(refreshHealth());
          return;
        } on ApiException catch (err) {
          if (err.statusCode != 401 || refreshToken == null || refreshToken.isEmpty) {
            rethrow;
          }
        }
      }

      if (refreshToken != null && refreshToken.isNotEmpty) {
        final refreshedJson = await _api.postJson(
          '/auth/refresh',
          body: {'refresh_token': refreshToken},
          timeout: ApiClient.fastTimeout,
        );
        final tokenPair = TokenPairModel.fromJson(refreshedJson);
        await _storage.saveTokens(
          accessToken: tokenPair.accessToken,
          refreshToken: tokenPair.refreshToken,
        );
        final data = await _api.getJson(
          '/auth/me',
          accessToken: tokenPair.accessToken,
          timeout: ApiClient.fastTimeout,
        );
        _user = UserModel.fromJson(data);
        unawaited(refreshHealth());
      }
    } catch (_) {
      await _storage.clearTokens();
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String baseCurrency = 'INR',
    String? businessName,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName.trim(),
      'email': email.trim(),
      'password': password,
      'base_currency': baseCurrency,
    };
    if (businessName != null && businessName.trim().isNotEmpty) {
      payload['business_name'] = businessName.trim();
    }

    final json = await _api.postJson('/auth/register', body: payload);
    final auth = AuthResponseModel.fromJson(json);
    await _storage.saveTokens(
      accessToken: auth.tokens.accessToken,
      refreshToken: auth.tokens.refreshToken,
    );
    _user = auth.user;
    _sessionPassword = password;
    _activeProfileType = ProfileType.personal;
    notifyListeners();
    unawaited(refreshHealth());
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.postJson(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    final auth = AuthResponseModel.fromJson(json);
    await _storage.saveTokens(
      accessToken: auth.tokens.accessToken,
      refreshToken: auth.tokens.refreshToken,
    );
    _user = auth.user;
    _sessionPassword = password;
    notifyListeners();
    unawaited(refreshHealth());
  }

  Future<List<({String email, String password})>> getSavedCredentials() =>
      _storage.readSavedCredentials();

  Future<void> saveLoginCredential({
    required String email,
    required String password,
  }) =>
      _storage.saveLoginCredential(email: email, password: password);

  Future<void> removeSavedCredential(String email) =>
      _storage.removeSavedCredential(email);

  Future<void> logout() async {
    final token = await _storage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      try {
        await _api.postJson('/auth/logout', accessToken: token);
      } catch (_) {}
    }
    await _storage.clearTokens();
    _user = null;
    _sessionPassword = null;
    notifyListeners();
  }
}
