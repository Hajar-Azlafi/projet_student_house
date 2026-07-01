import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// Import des composants isolés
import 'widgets/gamified_header.dart';
import 'widgets/modern_stat_card.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final ApiService _apiService = ApiService();

  final Color bgDark = const Color(0xFF0F172A);
  final Color surfaceDark = const Color(0xFF1E293B);
  final Color goldAccent = const Color(0xFFF59E0B);
  final Color neonBlue = const Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    //  1. Extraction de l'ID utilisateur connecté passé dans les arguments de route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final int userId = args?['id'] ?? 1;

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context), // Revenir au Dashboard
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tableau de Bord",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 0.5),
            ),
            Text(
              "Vos accomplissements en temps réel",
              style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        //  TRANSMISSION : Passage de l'userId à ton API service
        future: _apiService.getStatistics(userId), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: neonBlue, strokeWidth: 3),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text(
                "Aucune donnée disponible",
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            );
          }

          //  2. CONSOMMATION DES CALCULS OFFICIELS DE LARAVEL (Anti-DRY)
          final stats = snapshot.data!;
          final tasks = stats['tasks_completed'] ?? 0;
          final minutes = stats['study_minutes'] ?? stats['study_minutes'] ?? 0;
          final messages = stats['messages_sent'] ?? 0;
          final int score = stats['score'] ?? 0; //  Récupération directe du score calculé par Laravel !

          double hours = minutes / 60;
          
          // Calculs de paliers d'expérience basés sur le score officiel
          int level = (score ~/ 100) + 1;
          int progressInLevel = score % 100;

          String getTitle(int s) {
            if (s > 500) return "Légende du RSI ";
            if (s > 200) return "Maître du Travail ";
            if (s > 50) return "Expert Étudiant ";
            return "Débutant Motivé ";
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                const SizedBox(height: 10),
                
                // Header Gamifié connecté aux calculs du serveur
                GamifiedHeader(
                  level: level,
                  progress: progressInLevel,
                  title: getTitle(score),
                  surfaceDark: surfaceDark,
                  goldAccent: goldAccent,
                ),

                const SizedBox(height: 32),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 16),
                    child: Text(
                      "MÉTRIQUES GLOBALES",
                      style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                  ),
                ),

                // Grille de cartes dynamiques
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ModernStatCard(label: "Tâches", value: "$tasks", icon: Icons.check_circle_outline_rounded, accentColor: const Color(0xFF34D399), surfaceDark: surfaceDark),
                    ModernStatCard(label: "Heures", value: "${hours.toStringAsFixed(1)}h", icon: Icons.alarm_rounded, accentColor: const Color(0xFFFB923C), surfaceDark: surfaceDark),
                    ModernStatCard(label: "Messages", value: "$messages", icon: Icons.chat_bubble_outline_rounded, accentColor: const Color(0xFFC084FC), surfaceDark: surfaceDark),
                    ModernStatCard(label: "Score Global", value: "$score", icon: Icons.workspace_premium_rounded, accentColor: neonBlue, surfaceDark: surfaceDark),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}