import 'package:flutter/material.dart';

class StatsBanner extends StatelessWidget {
  final int pendingCount;
  final int completedCount;
  final Color primaryColor;

  const StatsBanner({
    super.key,
    required this.pendingCount,
    required this.completedCount,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem("En attente", "$pendingCount", Colors.white70, Colors.white),
          Container(width: 1, height: 40, color: Colors.white24),
          _buildStatItem("Complétées", "$completedCount", Colors.white70, const Color(0xFF34D399)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String count, Color labelColor, Color countColor) {
    return Column(
      children: [
        Text(count, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: countColor)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 13, color: labelColor)),
      ],
    );
  }
}