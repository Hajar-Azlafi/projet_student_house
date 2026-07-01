import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Utilise 127.0.0.1 pour le Web, 10.0.2.2 pour l'émulateur Android
  static const String baseUrl = "http://127.0.0.1:8000/api";

  // Helper method to get auth token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Helper method to get auth headers with token
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    final headers = <String, String>{
      "Accept": "application/json",
      "Content-Type": "application/json",
    };
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  // =====================================================
  // MODULE : TASKS (Gestion des tâches - Bureau)
  // =====================================================

  Future<List<dynamic>> getTasks() async {
    final response = await http.get(
      Uri.parse("$baseUrl/tasks"),
      headers: await getAuthHeaders(), // FIX : Ajout du token d'authentification pour isoler l'utilisateur
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur GET tasks");
    }
  }

  Future<bool> addTask(String title, String priority, String dueDate) async {
    final response = await http.post(
      Uri.parse("$baseUrl/tasks"),
      headers: await getAuthHeaders(), //  FIX : Utilisation des en-têtes authentifiés
      body: jsonEncode({
        "title": title,
        "priority": priority,
        "due_date": dueDate,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateTask(int id, String title, String priority) async {
    final response = await http.put(
      Uri.parse("$baseUrl/tasks/$id"),
      headers: await getAuthHeaders(), // FIX : Utilisation des en-têtes authentifiés
      body: jsonEncode({
        "title": title,
        "priority": priority,
      }),
    );
    return response.statusCode == 200;
  }

  static Future<bool> toggleTaskStatus(int id, String newStatus) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/tasks/$id"),
        headers: await getAuthHeaders(), //  FIX : Utilisation des en-têtes authentifiés
        body: jsonEncode({
          "status": newStatus,
        }),
      );

      print("Status Code: ${response.statusCode}");
      print("Response body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("Erreur toggle: $e");
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/tasks/$id"),
      headers: await getAuthHeaders(), //  FIX : Utilisation des en-têtes authentifiés
    );
    return response.statusCode == 200;
  }

  // =====================================================
  // MODULE : PLANNING (Cuisine / Emploi du temps)
  // =====================================================

  static Future<void> generatePlanning(int userId, String date) async {
    final response = await http.post(
      Uri.parse("$baseUrl/generate-planning"),
      headers: await getAuthHeaders(), //  FIX : Envoi sécurisé des headers avec token
      body: jsonEncode({
        "user_id": userId,
        "date": date,
      }),
    );
    if (response.statusCode != 200) throw Exception("Erreur génération planning");
  }

  static Future<void> savePlanning(int userId, List planning) async { //  FIX : Ajout de userId en paramètre dynamique
    final response = await http.post(
      Uri.parse("$baseUrl/save-planning"),
      headers: await getAuthHeaders(), // FIX : Envoi sécurisé des headers avec token
      body: jsonEncode({
        "user_id": userId, 
        "planning": planning,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Échec de la sauvegarde du planning");
    }
  }

  static Future<List<dynamic>> getPlanningByDate(String date) async {
    final response = await http.post(
      Uri.parse("$baseUrl/planning-by-date"),
      headers: await getAuthHeaders(), // FIX : Envoi sécurisé des headers avec token
      body: jsonEncode({
        "date": date, // FIX : Plus besoin d'envoyer user_id en dur, Laravel lit le token !
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return []; 
    }
  }

  // =====================================================
  // MODULE : CHAMBRE (Goals / Objectifs)
  // =====================================================

  Future<List<dynamic>> getGoals() async {
    final response = await http.get(
      Uri.parse("$baseUrl/goals"),
      headers: await getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur GET goals (${response.statusCode})");
    }
  }

  Future<bool> addGoal(String title, String objectType, int xpValue, String frequency, {String? deadline}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/goals"),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'title': title,
          'object_type': objectType,
          'xp_value': xpValue,
          'frequency': frequency,
          if (deadline != null) 'deadline': deadline,
        }),
      );
      return response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateGoal(int id, int progress, String status) async {
    try {
      final response = await http.patch(
        Uri.parse("$baseUrl/goals/$id"),
        headers: await getAuthHeaders(),
        body: jsonEncode({
          'progress': progress,
          'status': status,
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getGoalsMood() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/goals/mood"),
        headers: await getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteGoal(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/goals/$id"),
        headers: await getAuthHeaders(),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // =====================================================
  // MODULE : TOIT (Statistiques)
  // =====================================================

  Future<Map<String, dynamic>> getStatistics(int userId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/statistics?user_id=$userId"),
      headers: await getAuthHeaders(), //  FIX : Authentification des requêtes statistiques
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur GET statistics");
    }
  }

  // =====================================================
  // MODULE : GARAGE (AI Solver - Gemini)
  // =====================================================

  static Future<Map<String, dynamic>> askAI(String prompt, int userId, {int? chatId}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/ask-ai"),
        headers: await getAuthHeaders(), //  FIX : Utilisation des headers globaux pour l'IA
        body: jsonEncode({
          "prompt": prompt,
          "chat_id": chatId,
          "user_id": userId,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(data);
      } else {
        throw Exception(data['answer'] ?? "Erreur ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Erreur Serveur : $e");
    }
  }

  static Future<List<dynamic>> getChatMessages(int chatId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/chats/$chatId/messages"),
        headers: await getAuthHeaders(), //  FIX : Ajout des headers sécurisés
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Erreur de chargement des messages");
      }
    } catch (e) {
      throw Exception("Erreur réseau historique : $e");
    }
  }

  // --- PROFIL & HISTORIQUE ---
  static Future<Map<String, dynamic>> getUserProfile() async {
    final response = await http.get(
      Uri.parse("$baseUrl/user-profile"),
      headers: await getAuthHeaders(), //  FIX : Ajout des headers sécurisés
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception("Erreur Profil");
  }

  static Future<List<dynamic>> getChatHistory() async {
    final response = await http.get(
      Uri.parse("$baseUrl/chat-history"),
      headers: await getAuthHeaders(), //  FIX : Ajout des headers sécurisés
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<bool> addStudyTime(int minutes, int userId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/add-study-time"),
      headers: await getAuthHeaders(), //  FIX : Ajout des headers sécurisés
      body: jsonEncode({"minutes": minutes, "user_id": userId}),
    );
    return response.statusCode == 200;
  }

  // --- MOT DE PASSE OUBLIÉ ---
  Future<Map<String, dynamic>?> requestPasswordReset(String email) async {
    final response = await http.post(
      Uri.parse("$baseUrl/forgot-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? data['error'] ?? "Une erreur est survenue.");
    }
  }

  Future<bool> confirmPasswordReset(String email, String token, String password, String passwordConfirmation) async {
    final response = await http.post(
      Uri.parse("$baseUrl/reset-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "token": token,
        "password": password,
        "password_confirmation": passwordConfirmation
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? data['message'] ?? "Code ou données invalides.");
    }
  }
}