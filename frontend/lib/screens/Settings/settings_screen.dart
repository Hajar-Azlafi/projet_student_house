import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';

// Importation de tous les sous-widgets isolés
import 'widgets/security_dialog.dart';
import 'widgets/profile_card.dart';
import 'widgets/preferences_card.dart';
import 'widgets/support_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool notifications = true;
  bool darkMode = false;

  final Color bgLight = const Color(0xFFF8FAFC);
  final Color primaryIndigo = const Color(0xFF4F46E5);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      nameController.text = prefs.getString('name') ?? "";
      emailController.text = prefs.getString('email') ?? "";
      darkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  void saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', nameController.text);
    await prefs.setString('email', emailController.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil mis à jour "), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void toggleDark(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() => darkMode = value);
    if (mounted) {
      StudentHouseApp.of(context)?.changeTheme(value);
    }
  }



  void _openSecurityDialog() {
    showDialog(
      context: context,
      builder: (context) => SecurityDialog(
        primaryIndigo: primaryIndigo,
        textDark: darkMode ? Colors.white : const Color(0xFF1E293B),
        textMuted: const Color(0xFF64748B),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 1.2),
      ),
    );
  }

  Widget card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: darkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(darkMode ? 0.05 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color textDark = darkMode ? Colors.white : const Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: darkMode ? const Color(0xFF0F172A) : bgLight,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paramètres", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textDark)),
            const Text("Configuration globale & profil", style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          sectionTitle("Profil Utilisateur"),
          card(
            child: ProfileCard(
              nameController: nameController,
              emailController: emailController,
              onSave: saveProfile,
              darkMode: darkMode,
              primaryIndigo: primaryIndigo,
              textDark: textDark,
              bgLight: bgLight,
            ),
          ),
          
          sectionTitle("Préférences"),
          card(
            child: PreferencesCard(
              darkMode: darkMode,
              onDarkChanged: toggleDark,
              primaryIndigo: primaryIndigo,
              textDark: textDark,
            ),
          ),
          
          sectionTitle("Sécurité & Support"),
          card(
            child: SupportCard(
              onSecurityTap: _openSecurityDialog,
              primaryIndigo: primaryIndigo,
              textDark: textDark,
            ),
          ),
          
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 160,
              height: 40,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444).withOpacity(0.08),
                  foregroundColor: const Color(0xFFEF4444),
                  side: BorderSide(color: const Color(0xFFEF4444).withOpacity(0.15)),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                },
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text("Déconnexion", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.2)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}