/// Configuration de l'API backend.
///
/// IMPORTANT : Même API que React (frontend).
/// Les professionnels voient les mêmes informations sur le site web et sur mobile.
/// Pour le dev local : http://10.0.2.2:8000 (Android) ou http://localhost:8000 (iOS).
class ApiConfig {
  ApiConfig._();

  /// URL de base de l'API (sans slash final).
  /// Doit être identique à VITE_API_URL du frontend (.env).
  static const String baseUrl = 'https://api.makena.pro';

  /// Token Mapbox en secours si l'API ne le fournit pas.
  /// Préférer la valeur retournée par GET /api/site-settings (mapbox_access_token).
  /// En build : --dart-define=MAPBOX_ACCESS_TOKEN=votre_token
  static const String mapboxAccessTokenFallback = String.fromEnvironment(
    'MAPBOX_ACCESS_TOKEN',
    defaultValue: '',
  );
}
