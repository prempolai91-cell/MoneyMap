class ApiConfig {
  /// Override with --dart-define=MONEYMAP_API_BASE_URL=https://api.example.com/api/v1
  static const String baseUrl = String.fromEnvironment(
    'MONEYMAP_API_BASE_URL',
    defaultValue: 'https://moneymap-api-mhxf.onrender.com/api/v1',
  );
}
