import 'package:flutter/material.dart';
import '../blue_colors.dart';

// Champ de recherche stylisé pour filtrer les groupes.
// Widget **sans état** (stateless) : reçoit le [controller] du parent
// et le colorie selon le thème [isDark].
// La logique de filtrage reste dans le parent (via le listener du controller).
class GroupSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;

  const GroupSearchBar({
    super.key,
    required this.controller,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Blue.darkCard : Blue.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Blue.darkBorder : Blue.border,
          width: 0.5,
        ),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: isDark ? Colors.white : Blue.title,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: 'Rechercher un groupe...',
          hintStyle: TextStyle(
            // Opacité réduite pour l'indice en mode sombre
            color: isDark
                ? Blue.light.withOpacity(0.5)
                : Blue.light,
            fontSize: 15,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? Blue.light : Blue.medium,
          ),
          border: InputBorder.none,          // pas de soulignement Material
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}