import 'package:flutter/material.dart';

class StatsRow extends StatelessWidget {
  final int done;
  final int total;
  final int xp;
  final String comfortLabel;

  const StatsRow({
    super.key,
    required this.done,
    required this.total,
    required this.xp,
    required this.comfortLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(value: '$done/$total', label: 'Rituels OK'),
        const SizedBox(width: 12),
        _StatCard(value: '$xp', label: 'XP Cumulés'),
        const SizedBox(width: 12),
        _StatCard(value: comfortLabel, label: 'Ambiance', small: true),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool small;

  const _StatCard({required this.value, required this.label, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                  fontSize: small ? 13 : 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                  letterSpacing: -0.3,
                )),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}