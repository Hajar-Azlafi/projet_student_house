import 'package:flutter/material.dart';

class SupportCard extends StatelessWidget {
  final VoidCallback onSecurityTap;
  final Color primaryIndigo;
  final Color textDark;

  const SupportCard({
    super.key,
    required this.onSecurityTap,
    required this.primaryIndigo,
    required this.textDark,
  });

  @override
  Widget build(BuildContext context) {
    const Color textMuted = Color(0xFF64748B);

    return Column(
      children: [
        ListTile(
          leading: Icon(Icons.shield_outlined, color: primaryIndigo),
          title: Text("Mise à jour sécurité", style: TextStyle(color: textDark, fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: const Text("Modifier le mot de passe d'accès", style: TextStyle(color: textMuted, fontSize: 11)),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: textMuted),
          onTap: onSecurityTap,
        ),
        const Divider(height: 1, indent: 56),
        ListTile(
          leading: Icon(Icons.support_agent_rounded, color: primaryIndigo),
          title: Text("Centre d'assistance IA", style: TextStyle(color: textDark, fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: const Text("Ouvrir une session de diagnostic", style: TextStyle(color: textMuted, fontSize: 11)),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: textMuted),
          onTap: () => Navigator.pushNamed(context, '/ia-solver'),
        ),
      ],
    );
  }
}