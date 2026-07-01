import '../models/group_model.dart';
import '../services/group_api_service.dart';
import '../services/auth_service.dart';

class GroupController {
  GroupController({GroupApiService? apiService})
      : _apiService = apiService ?? GroupApiService();

  final GroupApiService _apiService;

  Future<String?> _getToken() async {
    return await AuthService.getStoredToken();
  }

  Future<List<GroupModel>> fetchGroups() async {
    final token = await _getToken();
    final data = await _apiService.get('/groups', token: token);
    return (data as List)
        .map((json) => GroupModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<GroupModel> createGroup({
    required String name,
    required String description,
    List<int> members = const [],
  }) async {
    final token = await _getToken();
    final data = await _apiService.post('/groups', {
      'name': name,
      'description': description,
      'members': members,
    }, token: token);
    return GroupModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteGroup(String id) async {
    final token = await _getToken();
    await _apiService.delete('/groups/$id', token: token);
  }

  Future<List<MemberModel>> fetchMembers(String groupId) async {
    final token = await _getToken();
    final data = await _apiService.get('/groups/$groupId/members', token: token);
    return (data as List)
        .map((json) => MemberModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<MessageModel>> fetchMessages(String groupId, {int? afterId}) async {
    final token = await _getToken();
    final query = afterId != null ? '?after_id=$afterId' : '';
    final data = await _apiService.get('/groups/$groupId/messages$query', token: token);
    return (data as List)
        .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> markGroupRead(String groupId) async {
    final token = await _getToken();
    await _apiService.post('/groups/$groupId/read', {}, token: token);
  }

  Future<MessageModel> sendMessage({
    required String groupId,
    required String content,
    String type = 'text',
    String? fileName,
    String? fileId, 
  }) async {
    final token = await _getToken();
    final data = await _apiService.post('/messages', {
      'group_id': groupId,
      'content': content,
      'type': type,
      if (fileName != null) 'file_name': fileName,
      if (fileId != null) 'file_id': fileId, 
    }, token: token);
    return MessageModel.fromJson(data as Map<String, dynamic>);
  }

  Future<List<SharedFileModel>> fetchFiles(String groupId) async {
    final token = await _getToken();
    final data = await _apiService.get('/groups/$groupId/files', token: token);
    return (data as List)
        .map((json) => SharedFileModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<SharedFileModel> uploadFile({
    required String groupId,
    required String name,
  }) async {
    final token = await _getToken();
    final data = await _apiService.post('/files', {
      'group_id': groupId,
      'name': name,
    }, token: token);
    return SharedFileModel.fromJson(data as Map<String, dynamic>);
  }
  Future<void> leaveGroup(String groupId) async {
  final token = await _getToken();
  await _apiService.post('/groups/$groupId/leave', {}, token: token);
}

}