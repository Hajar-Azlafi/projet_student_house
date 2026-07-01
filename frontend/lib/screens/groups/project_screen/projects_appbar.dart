import 'package:flutter/material.dart';
import '../blue_colors.dart';

// AppBar collapsible de l'écran Projets.

// Retourne un [SliverAppBar] à intégrer dans un [CustomScrollView].
// - `floating: false` + `pinned: true` → reste visible en défilant
// - `expandedHeight: 120` → espace pour le sous-titre
class ProjectsAppBar extends StatelessWidget {
  final bool isDark;

  const ProjectsAppBar({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(// AppBar avec effet de glissement et titre flexible
      expandedHeight: 120,//quand l'utilisateur est en haut
      floating: false,
      pinned: true,    // appbar reste affiché même quand la liste défile
      backgroundColor: isDark ? Blue.darkBg : Blue.bg,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.zero,// pas de padding par défaut pour le titre
        title: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nom de l'application
              Text(
                'Le Salon',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Blue.title,
                ),
              ),
              const SizedBox(height: 2),
              // Sous-titre descriptif
              Text(
                'Projets & Collaboration',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Blue.light : Blue.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}