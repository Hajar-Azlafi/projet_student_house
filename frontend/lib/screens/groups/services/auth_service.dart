import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:8000/api';
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';

  /// Headers standards pour les requêtes API
  static Map<String, String> _getHeaders({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Récupère le token stocké
  static Future<String?> getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  /// Récupère l'utilisateur stocké
  static Future<Map<String, dynamic>?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(userKey);
    if (userJson == null) return null;
    return jsonDecode(userJson) as Map<String, dynamic>;
  }

  /// LOGIN - Vérifie le status code AVANT de décoder le JSON
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      // Vérifier le status code AVANT de décoder
      if (response.statusCode != 200) {
        // Si ce n'est pas 200, on essaie de décoder le message d'erreur
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(
            errorData['message'] ?? 'Erreur de connexion: ${response.statusCode}',
          );
        } catch (e) {
          // Si le décodage échoue (HTML reçu), c'est une erreur serveur
          throw Exception(
            'Erreur serveur: ${response.statusCode}. Vérifiez que le serveur Laravel est en cours d\'exécution.',
          );
        }
      }

      // Décoder la réponse réussie
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Stocker le token et l'utilisateur
      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, data['token'] as String);
        await prefs.setString(userKey, jsonEncode(data['user']));
      }

      return data;
    } catch (e) {
      print('Login Error: $e');
      rethrow;
    }
  }

  /// REGISTER
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      print('Register Response Status: ${response.statusCode}');
      print('Register Response Body: ${response.body}');

      // Vérifier le status code AVANT de décoder
      if (response.statusCode != 201) {
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(
            errorData['message'] ?? 'Erreur d\'inscription: ${response.statusCode}',
          );
        } catch (e) {
          throw Exception(
            'Erreur serveur: ${response.statusCode}. Vérifiez que le serveur Laravel est en cours d\'exécution.',
          );
        }
      }

      // Décoder la réponse réussie
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Stocker automatiquement le token après inscription
      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, data['token'] as String);
        await prefs.setString(userKey, jsonEncode(data['user']));
      }

      return data;
    } catch (e) {
      print('Register Error: $e');
      rethrow;
    }
  }

  /// LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
  }

  /// Vérifie si l'utilisateur est authentifié
  static Future<bool> isAuthenticated() async {
    final token = await getStoredToken();
    return token != null && token.isNotEmpty;
  }
  /// Récupère l'ID de l'utilisateur connecté
  static Future<int?> getCurrentUserId() async {
    final user = await getStoredUser(); // utilise getStoredUser() déjà existant
    return user?['id'] as int?;
  }
}