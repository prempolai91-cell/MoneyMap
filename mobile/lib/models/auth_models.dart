enum ProfileType { personal, business }

class CurrencyModel {
  final String code;
  final String name;
  final String symbol;
  final int minorUnit;
  final bool isActive;

  const CurrencyModel({
    required this.code,
    required this.name,
    required this.symbol,
    required this.minorUnit,
    required this.isActive,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      code: json['code'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      minorUnit: json['minor_unit'] as int,
      isActive: json['is_active'] as bool,
    );
  }
}

class HealthModel {
  final String status;
  final String service;
  final String database;
  final String defaultCurrency;

  const HealthModel({
    required this.status,
    required this.service,
    required this.database,
    required this.defaultCurrency,
  });

  factory HealthModel.fromJson(Map<String, dynamic> json) {
    return HealthModel(
      status: json['status'] as String,
      service: json['service'] as String,
      database: json['database'] as String,
      defaultCurrency: json['default_currency'] as String,
    );
  }
}

class UserSettingsModel {
  final String defaultCurrency;
  final ProfileType activeProfileType;
  final String theme;
  final bool publicProfileEnabled;

  const UserSettingsModel({
    required this.defaultCurrency,
    required this.activeProfileType,
    required this.theme,
    required this.publicProfileEnabled,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      defaultCurrency: json['default_currency'] as String,
      activeProfileType: (json['active_profile_type'] as String) == 'business'
          ? ProfileType.business
          : ProfileType.personal,
      theme: json['theme'] as String,
      publicProfileEnabled: json['public_profile_enabled'] as bool,
    );
  }
}

class FinancialProfileModel {
  final String id;
  final String userId;
  final ProfileType profileType;
  final String name;
  final String? businessName;
  final String baseCurrency;
  final bool isDefault;
  final bool isActive;

  const FinancialProfileModel({
    required this.id,
    required this.userId,
    required this.profileType,
    required this.name,
    required this.businessName,
    required this.baseCurrency,
    required this.isDefault,
    required this.isActive,
  });

  factory FinancialProfileModel.fromJson(Map<String, dynamic> json) {
    return FinancialProfileModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      profileType: (json['profile_type'] as String) == 'business'
          ? ProfileType.business
          : ProfileType.personal,
      name: json['name'] as String,
      businessName: json['business_name'] as String?,
      baseCurrency: json['base_currency'] as String,
      isDefault: json['is_default'] as bool,
      isActive: json['is_active'] as bool,
    );
  }
}

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final List<FinancialProfileModel> profiles;
  final UserSettingsModel? settings;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.profiles,
    this.settings,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawProfiles = (json['profiles'] as List<dynamic>? ?? [])
        .map((item) => FinancialProfileModel.fromJson(item as Map<String, dynamic>))
        .toList();
    final rawSettings = json['settings'] as Map<String, dynamic>?;
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      profiles: rawProfiles,
      settings: rawSettings != null ? UserSettingsModel.fromJson(rawSettings) : null,
    );
  }
}

class TokenPairModel {
  final String accessToken;
  final String refreshToken;

  const TokenPairModel({
    required this.accessToken,
    required this.refreshToken,
  });

  factory TokenPairModel.fromJson(Map<String, dynamic> json) {
    return TokenPairModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );
  }
}

class AuthResponseModel {
  final TokenPairModel tokens;
  final UserModel user;

  const AuthResponseModel({required this.tokens, required this.user});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      tokens: TokenPairModel.fromJson(json['tokens'] as Map<String, dynamic>),
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
