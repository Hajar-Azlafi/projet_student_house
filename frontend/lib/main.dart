import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

//  Flux d'authentification et d'accès
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

//  Hub d'accueil central (Maison)
import 'screens/Dashboard/dashboard_screen.dart';

//  Les pièces fonctionnelles (Écrans modulaires)
import 'screens/Bureau/bureau_screen.dart';
import 'screens/Cuisine/planning_screen.dart';
import 'screens/Stats/stats_screen.dart';
import 'screens/Ai_Solver/ia_solver_screen.dart';
import 'screens/Chambre/goals_screen.dart';
import 'screens/Settings/settings_screen.dart';

//  Modules collaboratifs et de gestion (Salon - Réorganisés ✓)
import 'screens/groups/project_screen/projects_screen.dart';
import 'screens/groups/group_details/group_detail_screen.dart';
import 'screens/groups/models/group_model.dart';

void main() async {
  //  Crucial pour initialiser SharedPreferences avant le lancement du runApp()
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final bool initialDarkMode = prefs.getBool('darkMode') ?? false;

  runApp(StudentHouseApp(initialDarkMode: initialDarkMode));
}

class StudentHouseApp extends StatefulWidget {
  final bool initialDarkMode;
  const StudentHouseApp({super.key, required this.initialDarkMode});

  static _StudentHouseAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_StudentHouseAppState>();

  @override
  State<StudentHouseApp> createState() => _StudentHouseAppState();
}

class _StudentHouseAppState extends State<StudentHouseApp> {
  late bool isDark;

  @override
  void initState() {
    super.initState();
    isDark = widget.initialDarkMode;
  }

  // 🎯 Méthode globale appelée par SettingsScreen pour changer le thème à la volée
  void changeTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() {
      isDark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 Configuration des constantes de la Charte Graphique
    const Color bgLight = Color(0xFFF8FAFC);         // Gris ardoise clair (Slate 50)
    const Color textDark = Color(0xFF1E293B);        // Texte principal clair (Slate 800)
    const Color textMutedLight = Color(0xFF64748B);  // Texte grisé clair (Slate 500)

    const Color bgDark = Color(0xFF0F172A);          // Fond sombre ardoise profond (Slate 900)
    const Color surfaceDark = Color(0xFF1E293B);     // Cartes et tiroir sombres (Slate 800)
    const Color textMutedDark = Color(0xFF94A3B8);   // Texte grisé sombre (Slate 400)

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student House',

      // ☀️ THÈME CLAIR : Style Épuré, Lumineux & Universitaire Premium
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: bgLight,
        cardColor: Colors.white,
        dividerColor: const Color(0xFFE2E8F0),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: textDark,
          elevation: 0,
          centerTitle: false,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: textDark),
          bodyMedium: TextStyle(color: textMutedLight),
        ),
      ),

      // 🌙 THÈME SOMBRE : Style Métrique Pro, Code & Cyber Safe
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        cardColor: surfaceDark,
        dividerColor: Colors.white10,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: surfaceDark,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: textMutedDark),
        ),
      ),

      // Contrôle dynamique du mode selon SharedPreferences locaux
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      initialRoute: '/login',

      // 🗺️ REGISTRE DES ROUTES INDEXÉES STATIQUES
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/studies': (context) => const BureauScreen(),
        '/planning': (context) => const PlanningScreen(),
        '/stats': (context) => const StatsScreen(),
        '/ia-solver': (context) => const IASolverScreen(),
        '/groups': (context) => const ProjectsScreen(),
        '/goals': (context) => const GoalsScreen(),
        '/parametres': (context) => const SettingsScreen(),
      },

      // 🔄 GESTIONNAIRE INTERNE DES PASSAGES D'ARGUMENTS EN REQUÊTE DYNAMIQUE
      onGenerateRoute: (settings) {
        // ── /dashboard (Extraction sécurisée de l'objet User connecté) ──
        if (settings.name == '/dashboard') {
          final user = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => DashboardScreen(user: user),
            settings: settings,
          );
        }

        // ── /group-detail (Passage typé du modèle de données collaboratif) ──
        if (settings.name == '/group-detail') {
          final args = settings.arguments as Map<String, dynamic>?;
          final group = args?['group'] as GroupModel?;

          if (group == null) {
            return MaterialPageRoute(
              builder: (context) => const ProjectsScreen(),
              settings: settings,
            );
          }

          return MaterialPageRoute(
            builder: (context) => GroupDetailScreen(group: group),
            settings: settings,
          );
        }

        return null;
      },
    );
  }
}