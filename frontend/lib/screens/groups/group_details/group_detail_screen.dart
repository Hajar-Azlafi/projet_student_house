import 'dart:convert';
import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:file_picker/file_picker.dart' as fp;
import '../models/group_model.dart';
import '../controllers/group_controller.dart';
import 'chat_view/chat_view.dart';
import 'files_view.dart';
import 'members_view.dart';
import '../services/auth_service.dart';

class GroupDetailScreen extends StatefulWidget {
  final GroupModel group;

  const GroupDetailScreen({super.key, required this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen>
    with TickerProviderStateMixin {
  final GroupController _groupController = GroupController();
  late TabController _tabController;
  late GroupModel _group;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _group = widget.group;
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markGroupRead();
    });
  }

  Future<void> _markGroupRead() async {
    try {
      await _groupController.markGroupRead(_group.id);
    } catch (_) {
      // Ignore failures ici, pas critique pour l'ouverture du groupe.
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadAvatar() async {
    final result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    if (picked.bytes == null) return;

    setState(() => _isUploadingAvatar = true);

    try {
      final token = await AuthService.getStoredToken();
      final uri = 'http://localhost:8000/api/groups/${_group.id}/avatar';

      final formData = html.FormData();
      final blob = html.Blob([picked.bytes!]);
      formData.appendBlob('avatar', blob, picked.name);

      final xhr = html.HttpRequest();
      xhr.open('POST', uri);
      xhr.setRequestHeader('Authorization', 'Bearer $token');
      xhr.setRequestHeader('Accept', 'application/json');

      final completer = xhr.onLoad.first;
      xhr.send(formData);
      await completer;

      if (!mounted) return;

      if (xhr.status == 200) {
        final data =
            jsonDecode(xhr.responseText ?? '{}') as Map<String, dynamic>;
        final newAvatarUrl = data['avatar_url'] as String?;
        setState(() {
          _group = GroupModel(
            id: _group.id,
            name: _group.name,
            description: _group.description,
            emoji: _group.emoji,
            color: _group.color,
            memberCount: _group.memberCount,
            lastMessage: _group.lastMessage,
            lastActivityTime: _group.lastActivityTime,
            unreadCount: _group.unreadCount,
            progress: _group.progress,
            members: _group.members,
            isAdmin: _group.isAdmin,
            avatarUrl: newAvatarUrl != null
                ? '$newAvatarUrl?t=${DateTime.now().millisecondsSinceEpoch}'
                : null,
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de groupe mise à jour '),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur ${xhr.status}: ${xhr.responseText}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _group.isAdmin;

    // hauteur totale = appBar(56) + avatar(80) + spacing(8) + nom(24) + spacing(8) + tabBar(48)
    const double expandedHeight = 224;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: expandedHeight,
            pinned: true,
            backgroundColor: _group.color,
            flexibleSpace: FlexibleSpaceBar(
              //  Pas de titre ici — on le met dans le background
              titlePadding: EdgeInsets.zero,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_group.color, _group.color.withOpacity(0.75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                //  padding top = hauteur appBar condensée (56) pour ne pas être sous la flèche retour
                padding: const EdgeInsets.only(top: 56, bottom: 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── Avatar ──
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.2),
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: ClipOval(
                            child: _group.avatarUrl != null
                                ? Image.network(
                                    _group.avatarUrl!,
                                    fit: BoxFit.cover,
                                    headers: const {
                                      'Cache-Control': 'no-cache',
                                    },
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(
                                        _group.emoji,
                                        style: const TextStyle(fontSize: 32),
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      _group.emoji,
                                      style: const TextStyle(fontSize: 32),
                                    ),
                                  ),
                          ),
                        ),
                        if (isAdmin)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _isUploadingAvatar
                                  ? null
                                  : _pickAndUploadAvatar,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: _group.color,
                                    width: 1.5,
                                  ),
                                ),
                                child: _isUploadingAvatar
                                    ? const Padding(
                                        padding: EdgeInsets.all(5),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt_rounded,
                                        size: 14,
                                        color: Colors.black87,
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ── Nom ──
                    Text(
                      _group.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            //  TabBar dans le bottom du SliverAppBar — toujours en dessous du nom
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              tabs: const [
                Tab(text: "Chat"),
                Tab(text: "Fichiers"),
                Tab(text: "Membres"),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            ChatView(group: _group),
            FilesView(group: _group),
            MembersView(group: _group),
          ],
        ),
      ),
    );
  }
}
