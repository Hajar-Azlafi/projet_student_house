import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/group_model.dart';
import 'auth_service.dart';

class FileUploadService {
  static const String baseUrl = 'http://localhost:8000/api';

  Future<List<SharedFileModel>> fetchFiles(String groupId) async {
    final token = await AuthService.getStoredToken();
    final res = await http.get(
      Uri.parse('$baseUrl/groups/$groupId/files'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode != 200) throw Exception('Erreur ${res.statusCode}');
    final List data = jsonDecode(res.body);
    return data.map((j) => SharedFileModel.fromJson(j)).toList();
  }

  Future<SharedFileModel> uploadFile({
    required String groupId,
    required String fileName,
    required Uint8List fileBytes, // ← bytes au lieu de filePath (fonctionne Web + Mobile)
  }) async {
    final token = await AuthService.getStoredToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/files'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.fields['group_id'] = groupId;

    // fromBytes fonctionne sur toutes les plateformes (Web, Android, iOS, Desktop)
    request.files.add(http.MultipartFile.fromBytes(
      'file',
      fileBytes,
      filename: fileName,
    ));

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 201) {
      throw Exception('Upload échoué (${streamed.statusCode}): $body');
    }

    return SharedFileModel.fromJson(jsonDecode(body));
  }
}