import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final dynamic user;

  const AppDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // 🎨 Charte Couleur Unifiée Light Premium
    //const Color bgLight = Color(0xFFF8FAFC); // Fond du tiroir
    const Color textDark = Color(0xFF1E293B); // Texte principal (Slate 800)
    const Color textMuted = Color(0xFF64748B); // Texte secondaire (Slate 50)
    const Color primaryIndigo = Color(0xFF4F46E5); // Indigo moderne accent

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔵 HEADER ÉPURÉ & PROFESSIONNEL (Style iOS/Notion)
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.only(top: 60, bottom: 24, left: 24, right: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: primaryIndigo.withOpacity(0.08),
                  child: const Icon(Icons.person_rounded,
                      size: 28, color: primaryIndigo),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user != null
                            ? (user['name'] ?? "Étudiant")
                            : "Étudiant",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user != null
                            ? (user['email'] ?? "Master RSI")
                            : "Master RSI",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🟡 MENU DE NAVIGATION SÉLECTIONNABLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                _buildDrawerItem(
                  icon: Icons.home_rounded,
                  title: "Accueil",
                  iconColor: primaryIndigo,
                  textColor: textDark,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 4),
                _buildDrawerItem(
                  icon: Icons.settings_suggest_rounded,
                  title: "Paramètres",
                  iconColor: textMuted,
                  textColor: textDark,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/parametres');
                  },
                ),
              ],
            ),
          ),

          const Spacer(), // 🔥 Pousse le bouton déconnexion vers le bas proprement

          const Divider(color: Color(0xFFF1F5F9), indent: 16, endIndent: 16),

          // 🔴 LOGOUT PREMIUM EN BAS COMPLET
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _buildDrawerItem(
              icon: Icons.logout_rounded,
              title: "Déconnexion",
              iconColor: const Color(0xFFEF4444),
              textColor: const Color(0xFFEF4444),
              tileBgColor: const Color(0xFFEF4444).withOpacity(0.05),
              onTap: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // 🛠️ Constructeur de lignes personnalisé pour un effet "Haut de gamme"
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color textColor,
    required VoidCallback onTap,
    Color? tileBgColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: tileBgColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        horizontalTitleGap: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: iconColor, size: 22),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
