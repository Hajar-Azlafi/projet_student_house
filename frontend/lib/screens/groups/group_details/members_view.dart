import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../controllers/group_controller.dart';

class MembersView extends StatefulWidget {
  final GroupModel group;

  const MembersView({super.key, required this.group});

  @override
  State<MembersView> createState() => _MembersViewState();
}

class _MembersViewState extends State<MembersView> {
  final GroupController _groupController = GroupController();
  List<MemberModel> members = [];
  bool isLoading = true;
  bool isLeaving = false;

  @override
  void initState() {
    super.initState();
    fetchMembers();
  }

  Future<void> fetchMembers() async {
    try {
      final data = await _groupController.fetchMembers(widget.group.id);
      if (!mounted) return;
      setState(() {
        members = data;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> _leaveGroup() async {
    // ── Confirmation ──
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Quitter le groupe'),
        content: Text(
          'Tu vas quitter "${widget.group.name}". Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => isLeaving = true);

    try {
      await _groupController.leaveGroup(widget.group.id);
      if (!mounted) return;
      // Retour à la liste des groupes
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLeaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // ── Liste des membres ──
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: member.avatarColor,
                  child: Text(
                    member.initials,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  member.isCurrentUser ? '${member.name} (Moi)' : member.name,
                  style: TextStyle(
                    fontWeight: member.isCurrentUser
                        ? FontWeight.w700
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(member.role),
                trailing: member.isAdmin
                    ? const Icon(Icons.star, color: Colors.orange)
                    : null,
              );
            },
          ),
        ),

        // ── Bouton Quitter ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isLeaving ? null : _leaveGroup,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
                elevation: 0,
                side: BorderSide(color: Colors.red.shade200),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: isLeaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.red),
                    )
                  : const Icon(Icons.exit_to_app_rounded),
              label: Text(
                isLeaving ? 'Départ en cours...' : 'Quitter le groupe',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}