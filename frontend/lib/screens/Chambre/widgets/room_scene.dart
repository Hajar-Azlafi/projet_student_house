import 'package:flutter/material.dart';

class RoomScene extends StatelessWidget {
  final List<dynamic> goals;

  const RoomScene({super.key, required this.goals});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 110,
            child: goals.isEmpty
                ? const Center(
                    child: Text('Chambre en attente de configuration...',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: goals.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (_, i) {
                      final g = goals[i];
                      return _RoomObjectWidget(
                        emoji: g['object_type'] ?? '📦',
                        label: (g['title'] as String).split(' ').take(2).join(' '),
                        isDone: g['status'] == 'completed',
                        progress: (g['progress'] ?? 0) as int,
                      );
                    },
                  ),
          ),
          Container(
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFFCBD5E1),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomObjectWidget extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isDone;
  final int progress;

  const _RoomObjectWidget({
    required this.emoji,
    required this.label,
    required this.isDone,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedScale(
          scale: isDone ? 1.1 : 0.9,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: ColorFiltered(
            colorFilter: isDone
                ? const ColorFilter.mode(Colors.transparent, BlendMode.saturation)
                : ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.dstIn),
            child: Text(emoji, style: const TextStyle(fontSize: 34)),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 44,
          height: 3,
          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(2)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress / 100,
            child: Container(
              decoration: BoxDecoration(
                color: isDone ? const Color(0xFF10B981) : const Color(0xFF4F46E5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
        const SizedBox(height: 12),
      ],
    );
  }
}