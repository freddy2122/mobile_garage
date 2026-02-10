import 'package:shared_preferences/shared_preferences.dart';

/// Stockage du token et des infos utilisateur connecté.
class AuthStorage {
  static const _keyToken = 'garage_token';
  static const _keyUserName = 'garage_user_name';

  /// Enregistrer le token et le nom après connexion.
  static Future<void> saveToken(String token, [String? userName]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    if (userName != null) await prefs.setString(_keyUserName, userName);
  }

  /// Récupérer le token.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Récupérer le nom utilisateur.
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  /// Supprimer le token et les infos (déconnexion).
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserName);
  }

  /// Vérifier si l'utilisateur est connecté.
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
