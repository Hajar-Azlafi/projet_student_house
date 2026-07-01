import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

import 'widgets/app_drawer.dart';
import '../Cuisine/planning_screen.dart';
import '../Stats/stats_screen.dart';
import '../Ai_Solver/ia_solver_screen.dart';
import '../Chambre/goals_screen.dart';
import '../Bureau/bureau_screen.dart';
import '../focus/focus_screen.dart';
import '../groups/project_screen/projects_screen.dart'; 
import '../../services/focus_manager.dart';

import 'widgets/dashboard_card.dart';

class DashboardScreen extends StatelessWidget {
  final dynamic user;

  const DashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Extraction sécurisée du nom avec repli par défaut (fallback)
    final String userName = user != null ? (user['name'] ?? 'Etudiant') : 'Etudiant';
    
    // Extraction de l'ID unique pour le cloisonnement des modules descendants
    final int currentUserId = user != null ? (user['id'] ?? 1) : 1;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color titleColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final Color subtitleColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final Color primaryIconColor = isDark ? Colors.white : const Color(0xFF4F46E5);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: AppDrawer(user: user),
      body: Stack(
        children: [
          // ── FIL DE DÉFILEMENT DU WORKSPACE ───────────────────
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 130, left: 20, right: 20, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bonjour $userName",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Prête pour tes objectifs du jour ?",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: subtitleColor,
                  ),
                ),
                const SizedBox(height: 30),
                
                //  REFACTORISATION CARD : Retrait du "const" global pour propager la session "user"
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.9,
                  children: [
                    DashboardCard(icon: Icons.school_rounded, roomName: "Bureau", subTitle: "Mes Études", color: const Color(0xFF3B82F6), page: const BureauScreen()),
                    DashboardCard(icon: Icons.calendar_month_rounded, roomName: "Cuisine", subTitle: "Planning", color: const Color(0xFFF59E0B), page: const PlanningScreen()),
                    DashboardCard(icon: Icons.smart_toy_rounded, roomName: "Garage", subTitle: "IA Solver", color: const Color(0xFFEF4444), page: const IASolverScreen()),
                    DashboardCard(icon: Icons.groups_rounded, roomName: "Salon", subTitle: "Projets", color: const Color(0xFF185FA5), page: const ProjectsScreen()), 
                    DashboardCard(icon: Icons.bed_rounded, roomName: "Chambre", subTitle: "Objectifs", color: const Color(0xFF8B5CF6), page: const GoalsScreen()),
                    DashboardCard(icon: Icons.leaderboard_rounded, roomName: "Toit", subTitle: "Statistiques", color: const Color(0xFF6366F1), page: const StatsScreen()),
                  ],
                ),
              ],
            ),
          ),

          // ── HEADER FLUIDE EFFECT BLUR (GLASSMORPHISM) ───────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor.withOpacity(0.8),
                    border: Border(bottom: BorderSide(color: theme.dividerColor, width: 1)),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          Builder(
                            builder: (context) => IconButton(
                              icon: Icon(Icons.menu_rounded, color: primaryIconColor, size: 28),
                              onPressed: () => Scaffold.of(context).openDrawer(),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              "Student House",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: primaryIconColor),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              //  BOUTON MINUTEUR FOCUS (Dynamisé avec transmission d'ID ✓)
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                icon: Stack(
                                  children: [
                                    Icon(Icons.timer_outlined, color: primaryIconColor, size: 26),
                                    if (StudyTimerManager().isRunning)
                                      Positioned(
                                        right: 0, top: 0,
                                        child: Container(
                                          width: 8, height: 8,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF10B981), 
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                onPressed: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    //  INJECTION CRUCIALE : Passage de l'ID réel au constructeur du panneau
                                    builder: (context) => FocusScreen(userId: currentUserId),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}