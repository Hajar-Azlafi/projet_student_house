import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../models/user_model.dart';
import '../controllers/group_controller.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import '../blue_colors.dart';


class CreateGroupSheet extends StatefulWidget {
  final Function(GroupModel) onGroupCreated;

  const CreateGroupSheet({super.key, required this.onGroupCreated});

  @override
  State<CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<CreateGroupSheet>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final GroupController _groupController = GroupController();
  final UserService _userService = UserService();
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  List<UserModel> _users = const [];
  bool _isLoadingUsers = true;
  String? _usersError;
  final List<int> selectedUsers = [];

  bool get _isValid => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    _nameController.addListener(() => setState(() {}));
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoadingUsers = true;
      _usersError = null;
    });
    try {
      final currentUserId = await AuthService.getCurrentUserId();
      final users = await _userService.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = users.where((u) => u.id != currentUserId).toList();
        _isLoadingUsers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _usersError = e.toString();
        _isLoadingUsers = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _createGroup() {
    if (!_isValid) return;
    _groupController
        .createGroup(
          name: _nameController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? 'Aucune description'
              : _descController.text.trim(),
          members: selectedUsers,
        )
        .then((group) {
      widget.onGroupCreated(group);
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: isDark ? Blue.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(
              color: isDark ? Blue.darkBorder : Blue.border,
              width: 0.5,
            ),
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Blue.darkBorder : Blue.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Text(
                'Créer un groupe',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Blue.title,
                ),
              ),
              const SizedBox(height: 20),

              _buildInput(
                controller: _nameController,
                hint: 'Nom du groupe *',
                icon: Icons.group_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildInput(
                controller: _descController,
                hint: 'Description (optionnel)',
                icon: Icons.description_rounded,
                isDark: isDark,
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              Text(
                'Ajouter des membres',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Blue.title,
                ),
              ),
              const SizedBox(height: 10),

              if (_isLoadingUsers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                      child: CircularProgressIndicator(color: Blue.primary)),
                )
              else if (_usersError != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Impossible de charger les utilisateurs',
                      style: TextStyle(
                        color: isDark
                            ? Colors.red.shade200
                            : Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loadUsers,
                      style: TextButton.styleFrom(
                          foregroundColor: Blue.primary),
                      child: const Text('Réessayer'),
                    ),
                  ],
                )
              else if (_users.isEmpty)
                Text(
                  'Aucun utilisateur disponible',
                  style: TextStyle(
                      color: isDark ? Blue.light : Blue.medium),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _users.map((user) {
                    final selected = selectedUsers.contains(user.id);
                    final initials = _buildInitials(user.name);

                    return GestureDetector(
                      onTap: () => setState(() {
                        selected
                            ? selectedUsers.remove(user.id)
                            : selectedUsers.add(user.id);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? Blue.primary.withOpacity(0.12)
                              : (isDark
                                  ? Blue.darkBorder.withOpacity(0.3)
                                  : Blue.bg),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Blue.primary
                                : (isDark ? Blue.darkBorder : Blue.border),
                            width: selected ? 1.5 : 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: selected
                                  ? Blue.primary.withOpacity(0.2)
                                  : Blue.border.withOpacity(0.4),
                              child: Text(
                                initials,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Blue.primary
                                      : Blue.medium,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints:
                                  const BoxConstraints(maxWidth: 180),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Blue.title,
                                    ),
                                  ),
                                  Text(
                                    user.email,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Blue.light
                                          : Blue.medium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.check_circle_rounded,
                                  size: 14, color: Blue.primary),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: AnimatedOpacity(
                  opacity: _isValid ? 1.0 : 0.4,
                  duration: const Duration(milliseconds: 200),
                  child: ElevatedButton(
                    onPressed: _isValid ? _createGroup : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Blue.primary,
                      disabledBackgroundColor: Blue.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text(
                      'Créer le groupe',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final f = parts.first;
      return f.length >= 2
          ? f.substring(0, 2).toUpperCase()
          : f.toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Blue.darkBorder.withOpacity(0.3) : Blue.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Blue.darkBorder : Blue.border,
          width: 0.5,
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          color: isDark ? Colors.white : Blue.title,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: isDark ? Blue.light.withOpacity(0.5) : Blue.light,
            fontSize: 15,
          ),
          prefixIcon: Icon(icon,
              color: isDark ? Blue.light : Blue.medium, size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}