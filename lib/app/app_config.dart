/// Central configuration placeholders for the SafeRide Bus App.
///
/// Phase 1 runs purely with local dummy data and local device persistence.
/// Populate [apiBaseUrl], [apiKey], and [mapsApiKey] in Phase 4 when real
/// backend endpoints and credentials are provided.
class AppConfig {
  const AppConfig._();

  static const String appName = 'SafeRide Bus';
  static const String appSubtitle = 'School Bus Conductor & Driver Portal';
  static const String appVersion = '1.0.0 (Phase 1)';

  // Future backend & service placeholders — intentionally blank in Phase 1.
  static const String apiBaseUrl = '';
  static const String apiKey = '';
  static const String mapsApiKey = '';

  static const bool isDemoMode = true;
}
