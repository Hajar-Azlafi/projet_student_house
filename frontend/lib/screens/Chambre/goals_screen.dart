import 'package:flutter/material.dart';
import '../../services/api_service.dart';

import 'widgets/room_scene.dart';
import 'widgets/stats_row.dart';
import 'widgets/goal_card.dart';
import 'widgets/add_ritual_sheet.dart';

class RoomObject {
  final String emoji;
  final String name;
  final int xpBase;

  const RoomObject({
    required this.emoji,
    required this.name,
    required this.xpBase,
  });
}

const List<RoomObject> kRoomObjects = [
  RoomObject(emoji: '📚', name: 'Bibliothèque', xpBase: 30),
  RoomObject(emoji: '💡', name: 'Lampe', xpBase: 50),
  RoomObject(emoji: '🪴', name: 'Plante', xpBase: 20),
  RoomObject(emoji: '🕯️', name: 'Bougie', xpBase: 25),
  RoomObject(emoji: '🎧', name: 'Casque', xpBase: 15),
  RoomObject(emoji: '🖊️', name: 'Stylo', xpBase: 20),
  RoomObject(emoji: '🏋️', name: 'Haltère', xpBase: 40),
  RoomObject(emoji: '☕', name: 'Tasse', xpBase: 15),
];

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _goals = [];
  Map<String, dynamic> _workspaceMood = {}; // Reçoit la logique unifiée de Laravel
  bool _loading = true;

  final Color cardColor = Colors.white;
  final Color primaryIndigo = const Color(0xFF4F46E5);
  final Color textDark = const Color(0xFF1E293B);
  final Color textMuted = const Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _loadWorkspaceData();
  }

  // Chargement combiné des listes et des analyses du serveur
  Future<void> _loadWorkspaceData() async {
    setState(() => _loading = true);
    try {
      final goalsData = await _apiService.getGoals();
      final moodData = await _apiService.getGoalsMood(); // Consomme la route /api/goals/mood

      setState(() {
        _goals = goalsData;
        _workspaceMood = moodData ?? {
          'mood': 'Tranquille',
          'phrase': '"Synchronisation du cluster..."',
          'comfort_label': 'En ordre',
          'xp_total': 0,
          'done': 0,
          'total': 0,
        };
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      print("Erreur chargement Chambre: $e");
    }
  }

  Future<void> _toggleGoal(dynamic goal) async {
    final isDone = goal['status'] == 'completed';
    final newStatus = isDone ? 'active' : 'completed';
    final newProgress = isDone ? 0 : 100;

    final success = await _apiService.updateGoal(goal['id'], newProgress, newStatus);
    if (success) _loadWorkspaceData(); // Recharge l'ensemble pour recalculer le mood en BDD
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddRitualSheet(
        onAdded: _loadWorkspaceData,
        apiService: _apiService,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Les variables d'état proviennent désormais directement du dictionnaire Laravel
    final String currentMood = _workspaceMood['mood'] ?? 'TRANQUILLE';
    final String currentPhrase = _workspaceMood['phrase'] ?? '...';
    final String comfortLabel = _workspaceMood['comfort_label'] ?? 'En ordre';
    final int doneCount = _workspaceMood['done'] ?? 0;
    final int totalXp = _workspaceMood['xp_total'] ?? 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textDark),
          onPressed: () => Navigator.pop(context), // Flèche de retour unifiée
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ma Chambre', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textDark)),
            Text('Gestion des objectifs d\'environnement', style: TextStyle(fontSize: 11, color: textMuted)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: primaryIndigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryIndigo.withOpacity(0.15)),
              ),
              child: Center(
                child: Text(
                  currentMood.toUpperCase().trim(), //  Libellé officiel du serveur
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryIndigo, letterSpacing: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: primaryIndigo))
          : RefreshIndicator(
              onRefresh: _loadWorkspaceData,
              color: primaryIndigo,
              backgroundColor: cardColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RoomScene(goals: _goals),
                    const SizedBox(height: 16),
                    _MoodPhrase(phrase: currentPhrase), //  Injecté depuis la BDD
                    const SizedBox(height: 24),
                    Text("MÉTRIQUES DU WORKSPACE", style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    StatsRow(
                      done: doneCount, 
                      total: _goals.length, 
                      xp: totalXp, 
                      comfortLabel: comfortLabel, //  Injecté depuis la BDD
                    ),
                    const SizedBox(height: 24),
                    Text("LISTE DES RITUELS ACTIFS", style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    if (_goals.isEmpty)
                      _EmptyState(onAdd: _openAddSheet)
                    else
                      ...(_goals.map((g) => GoalCard(goal: g, onTap: () => _toggleGoal(g)))),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryIndigo,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add_rounded, size: 22, color: Colors.white),
        label: const Text('Nouveau rituel', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.2)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.widgets_rounded, size: 44, color: Color(0xFF94A3B8)),
          const SizedBox(height: 14),
          const Text('Espace en attente', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          const Text('Ajoute un rituel pour commencer à équiper la pièce.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white, foregroundColor: const Color(0xFF1E293B),
              elevation: 0, side: const BorderSide(color: Color(0xFFE2E8F0)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Configurer la pièce', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _MoodPhrase extends StatelessWidget {
  final String phrase;
  const _MoodPhrase({required this.phrase});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF4F46E5).withOpacity(0.05),
        border: const Border(left: BorderSide(color: Color(0xFF4F46E5), width: 3)),
        borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
      ),
      child: Text(
        phrase,
        style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF4338CA), fontWeight: FontWeight.w500),
      ),
    );
  }
}