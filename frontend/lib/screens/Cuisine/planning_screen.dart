import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// Import des composants isolés
import 'widgets/timeline_card.dart';
import 'widgets/planning_empty_state.dart';
import 'widgets/planning_calendar.dart'; // 👈 Ton nouveau sous-widget calendrier

class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();
  List<dynamic> planning = [];
  bool isLoading = false;

  final Color primaryColor = const Color(0xFFD97706); 
  final Color accentColor = const Color(0xFFFBBF24); 
  final Color bgLight = const Color(0xFFFAFAF9);
  final Color cardColor = Colors.white;

  @override
  void initState() {
    super.initState();
    fetchPlanning(selectedDay);
  }

  void fetchPlanning(DateTime date) async {
    setState(() => isLoading = true);
    try {
      String formattedDate = date.toString().split(" ")[0];
      final data = await ApiService.getPlanningByDate(formattedDate);
      setState(() {
        planning = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print("Erreur de récupération : $e");
    }
  }

  void handleGenerate() async {
    setState(() => isLoading = true);
    try {
      String formattedDate = selectedDay.toString().split(" ")[0];
      await ApiService.generatePlanning(1, formattedDate);
      fetchPlanning(selectedDay);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Votre emploi du temps a été généré avec succès ! "),
            backgroundColor: primaryColor,
          ),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("L'optimiseur n'a pas pu générer le planning... "),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: primaryColor, 
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context), 
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Smart Planner",
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: 0.3),
                ),
                Text(
                  "Optimisation de vos objectifs ",
                  style: TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Colors.white70, size: 22),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Sélectionnez un jour et cliquez sur Générer pour planifier votre journée.")),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          //  COMPOSANT EXTRAIT : Le Calendrier de la Cuisine
          PlanningCalendar(
            focusedDay: focusedDay,
            selectedDay: selectedDay,
            primaryColor: primaryColor,
            onDaySelected: (selected, focused) {
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
              fetchPlanning(selected);
            },
          ),
          
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : planning.isEmpty
                    ? const PlanningEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        itemCount: planning.length,
                        itemBuilder: (context, index) {
                          return TimelineCard(
                            item: planning[index],
                            cardColor: cardColor,
                            accentColor: accentColor,
                            bgLight: bgLight,
                            primaryColor: primaryColor,
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading ? null : handleGenerate,
        icon: Icon(isLoading ? Icons.hourglass_empty_rounded : Icons.bolt_rounded, color: Colors.white),
        label: Text(
          isLoading ? "Génération..." : "Générer avec l'IA",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        backgroundColor: primaryColor,
        elevation: 3,
      ),
    );
  }
}