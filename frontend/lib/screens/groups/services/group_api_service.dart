import 'dart:convert';

import 'package:http/http.dart' as http;

class GroupApiService {
  static const String baseUrl = 'http://localhost:8000/api';

  Map<String, String> headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint, {String? token}) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers(token: token),
    );

    _checkResponse(response);
    return jsonDecode(response.body);
  }

  Future<dynamic> post(String endpoint, dynamic data, {String? token}) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers(token: token),
      body: jsonEncode(data),
    );

    _checkResponse(response);
    return jsonDecode(response.body);
  }

  Future<dynamic> delete(String endpoint, {String? token}) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers(token: token),
    );

    _checkResponse(response);
    return jsonDecode(response.body);
  }

  /// Vérifie la réponse HTTP et jette une exception en cas d'erreur
  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['message'] ?? 'Erreur serveur: ${response.statusCode}',
        );
      } catch (e) {
        throw Exception(
          'Erreur serveur: ${response.statusCode}. Vérifiez que le serveur Laravel est en cours d\'exécution.',
        );
      }
    }
  }
}
