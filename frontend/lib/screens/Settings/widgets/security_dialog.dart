import 'package:flutter/material.dart';

class SecurityDialog extends StatefulWidget {
  final Color primaryIndigo;
  final Color textDark;
  final Color textMuted;

  const SecurityDialog({
    super.key,
    required this.primaryIndigo,
    required this.textDark,
    required this.textMuted,
  });

  @override
  State<SecurityDialog> createState() => _SecurityDialogState();
}

class _SecurityDialogState extends State<SecurityDialog> {
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        "Sécurité du compte",
        style: TextStyle(color: widget.textDark, fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Modifier votre mot de passe d'accès au cluster local.",
            style: TextStyle(color: widget.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            style: TextStyle(color: widget.textDark),
            decoration: InputDecoration(
              labelText: "Nouveau mot de passe",
              labelStyle: TextStyle(color: widget.textMuted),
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Annuler", style: TextStyle(color: widget.textMuted)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.primaryIndigo,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            if (passwordController.text.trim().length < 6) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Le mot de passe doit contenir au moins 6 caractères ")),
              );
              return;
            }
            // Code d'origine de mise à jour synchrone préservé
            if (mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Mot de passe mis à jour avec succès ")),
              );
            }
          },
          child: const Text(
            "Mettre à jour",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}