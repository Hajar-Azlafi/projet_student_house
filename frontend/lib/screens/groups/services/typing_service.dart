import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class TypingService {
  static const String _base = 'http://localhost:8000/api';
  final String groupId;

  TypingService({required this.groupId});

  Future<void> setTyping(bool isTyping) async {
    try {
      final token = await AuthService.getStoredToken();
      await http.post(
        Uri.parse('$_base/groups/$groupId/typing'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'is_typing': isTyping}),
      );
    } catch (_) {}
  }

  /// Retourne le nom de l'utilisateur en train de taper (hors soi-même)
  Future<String?> getTypingUser({String? excludeId}) async {
    try {
      final token = await AuthService.getStoredToken();
      final res = await http.get(
        Uri.parse('$_base/groups/$groupId/typing'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (res.statusCode != 200) return null;
      final List data = jsonDecode(res.body);
      final others = data.where((u) => u['id'].toString() != excludeId).toList();
      if (others.isEmpty) return null;
      return others.first['name'] as String?;
    } catch (_) {
      return null;
    }
  }
}