import 'package:flutter/material.dart';

// Palette de couleurs utilisée 
// Centraliser les couleurs ici permet de les modifier en un seul endroit
// sans avoir à chercher les valeurs hexadécimales dans chaque widget.
class Blue {
  Blue._(); // Constructeur privé → classe non instanciable

  // ── Mode clair ────────────────────────────────────────────
  // Arrière-plan général (clair)
  static const bg = Color(0xFFEFF6FF);

  // Surface des cartes (clair)
  static const card = Color(0xFFFFFFFF);

  // Bordure subtile des éléments (clair)
  static const border = Color(0xFFB5D4F4);

  // Couleur principale de la marque
  static const primary = Color(0xFF185FA5);

  // Bleu intermédiaire (icônes, accents)
  static const medium = Color(0xFF378ADD);

  // Bleu clair (textes secondaires)
  static const light = Color(0xFF85B7EB);

  // Titres en mode clair
  static const title = Color(0xFF0C447C);

  // ── Mode sombre ───────────────────────────────────────────
  // Arrière-plan général (sombre)
  static const darkBg = Color(0xFF0B1829);

  // Surface des cartes (sombre)
  static const darkCard = Color(0xFF112240);

  // Bordure en mode sombre
  static const darkBorder = Color(0xFF1E3A5F);
}