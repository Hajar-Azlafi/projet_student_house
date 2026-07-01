import 'package:flutter/material.dart';

class ProfileCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final VoidCallback onSave;
  final bool darkMode;
  final Color primaryIndigo;
  final Color textDark;
  final Color bgLight;

  const ProfileCard({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.onSave,
    required this.darkMode,
    required this.primaryIndigo,
    required this.textDark,
    required this.bgLight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        CircleAvatar(
          radius: 36,
          backgroundColor: primaryIndigo.withOpacity(0.08),
          child: Icon(Icons.person_rounded, color: primaryIndigo, size: 36),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: nameController,
          style: TextStyle(color: textDark),
          decoration: InputDecoration(
            labelText: "Nom complet",
            labelStyle: const TextStyle(color: Color(0xFF64748B)),
            prefixIcon: const Icon(Icons.person_outline_rounded),
            filled: true,
            fillColor: darkMode ? const Color(0xFF0F172A) : bgLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: emailController,
          style: TextStyle(color: textDark),
          decoration: InputDecoration(
            labelText: "Adresse Email",
            labelStyle: const TextStyle(color: Color(0xFF64748B)),
            prefixIcon: const Icon(Icons.mail_outline_rounded),
            filled: true,
            fillColor: darkMode ? const Color(0xFF0F172A) : bgLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryIndigo,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          icon: const Icon(Icons.save_rounded, size: 18),
          label: const Text("Enregistrer les modifications", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}