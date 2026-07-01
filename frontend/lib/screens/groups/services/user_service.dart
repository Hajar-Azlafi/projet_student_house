import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';
import '../models/user_model.dart';

class UserService {
  static const String _baseUrl = 'http://localhost:8000/api';

  Future<List<UserModel>> fetchUsers() async {
    final token = await AuthService.getStoredToken();
    final response = await http.get(
      Uri.parse('$_baseUrl/users'),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erreur récupération utilisateurs: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}