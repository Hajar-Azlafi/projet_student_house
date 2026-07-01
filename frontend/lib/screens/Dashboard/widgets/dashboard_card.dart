import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Bureau/bureau_screen.dart';
import '../../Cuisine/planning_screen.dart';
import '../../Ai_Solver/ia_solver_screen.dart';
import '../../Chambre/goals_screen.dart';
import '../../Stats/stats_screen.dart';
import '../../groups/project_screen/projects_screen.dart';

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String roomName;
  final String subTitle;
  final Color color;
  final Widget page;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.roomName,
    required this.subTitle,
    required this.color,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Détermination dynamique de l'ID de routage d'origine
    String routeName = '/dashboard';
    if (page is BureauScreen) routeName = '/studies';
    if (page is PlanningScreen) routeName = '/planning';
    if (page is StatsScreen) routeName = '/stats';
    if (page is IASolverScreen) routeName = '/ia-solver';
    if (page is ProjectsScreen) routeName = '/groups';
    if (page is GoalsScreen) routeName = '/goals';

    return InkWell(
      onTap: () => Navigator.pushNamed(context, routeName),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor.withOpacity(isDark ? 0.05 : 1.0)),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.2) : const Color(0xFFE0E5EC).withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              roomName,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: isDark ? Colors.white : const Color(0xFF1A1C24),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w400,
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}