import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/focus_manager.dart';

class FocusScreen extends StatefulWidget {
  final int userId; // Reçu dynamiquement du Dashboard d'accueil

  const FocusScreen({super.key, required this.userId});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  // Pattern Singleton : Branchement immédiat sur l'unique instance globale du chrono
  final timerManager = StudyTimerManager();

  @override
  void initState() {
    super.initState();
    // Inscription à l'écouteur de flux (Observer Pattern)
    timerManager.addListener(_updateUI);
  }

  @override
  void dispose() {
    // Désabonnement explicite pour prémunir le système contre les fuites de mémoire (RAM)
    timerManager.removeListener(_updateUI);
    super.dispose();
  }

  // Notifie le framework qu'un rafraîchissement de la vue graphique est requis
  void _updateUI() => setState(() {});

  // Convertit un cumul de secondes en une chaîne de caractères typée (MM:SS)
  String _formatTime(int totalSeconds) {
    int mins = totalSeconds ~/ 60;
    int secs = totalSeconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Encoche d'alignement visuelle du panneau coulissant inférieur
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "SESSION DE CONCENTRATION",
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 40),

          // ─── RENDU DU CERCLE PROGRESSIF POMODORO ───
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  // Modulo de progression synchronisé sur les paliers de 60 secondes
                  value: (timerManager.seconds % 60) / 60,
                  strokeWidth: 10,
                  backgroundColor: Colors.white10,
                  color: Colors.cyanAccent,
                ),
              ),
              Text(
                _formatTime(timerManager.seconds),
                style: const TextStyle(
                  fontSize: 50,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),
          const Text(
            "“ Travaille dur en silence, laisse le succès faire du bruit. ”",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 50),

          // ─── CONTRÔLEURS ET PASSERELLE RÉSEAU ASYNCHRONE ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Réinitialisation complète du minuteur
              _buildActionButton(
                Icons.refresh, 
                "Restart", 
                Colors.white24, 
                timerManager.reset,
              ),

              // Alternance dynamique selon l'état d'activité courant (Play / Stop)
              timerManager.isRunning
                  ? _buildActionButton(
                      Icons.stop_circle, 
                      "Stop", 
                      Colors.redAccent, 
                      () async {
                        int mins = timerManager.seconds ~/ 60;
                        timerManager.stop();
                        
                        // Envoi persistant uniquement si au moins 1 minute s'est écoulée
                        if (mins > 0) {
                          // Transmission de l'ID utilisateur réel extrait de la session
                          await ApiService.addStudyTime(mins, widget.userId);
                        }
                        
                        if (mounted) Navigator.pop(context);
                      },
                    )
                  : _buildActionButton(
                      Icons.play_circle_fill, 
                      "Start",
                      Colors.greenAccent, 
                      timerManager.start,
                    ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Factorisation de la vue unifiée des boutons d'action
  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, size: 50, color: color), 
          onPressed: onTap,
        ),
        Text(
          label, 
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}