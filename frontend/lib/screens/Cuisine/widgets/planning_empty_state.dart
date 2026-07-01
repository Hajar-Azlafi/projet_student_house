import 'package:flutter/material.dart';

class PlanningEmptyState extends StatelessWidget {
  const PlanningEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
            child: Icon(Icons.calendar_today_rounded, size: 36, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 12),
          Text(
            "Aucun événement planifié",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            "Cliquez sur 'Générer avec l'IA' pour organiser votre journée",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}