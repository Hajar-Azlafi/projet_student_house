import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  final dynamic task;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;
  final String Function(String) formatDate;
  final bool isOverdue;

  const TaskCard({
    super.key,
    required this.task,
    required this.onDelete,
    required this.onToggleStatus,
    required this.formatDate,
    required this.isOverdue,
  });

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case "high":
        return const Color(0xFFEF4444);
      case "medium":
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF10B981);
    }
  }

  Widget _buildPriorityBadge(String p) {
    final color = _getPriorityColor(p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        p.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = task['status'] == 'completed';
    final bool overdue = task['due_date'] != null && isOverdue && !isDone;
    final colorPriority = _getPriorityColor(task['priority']);
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: overdue ? Colors.red.withOpacity(0.4) : theme.dividerColor,
          width: overdue ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDone ? 0.01 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: Icon(
                isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: isDone ? const Color(0xFF10B981) : colorPriority,
                size: 26,
              ),
              onPressed: onToggleStatus,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    task['title'] ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? theme.textTheme.bodyMedium?.color : theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildPriorityBadge(task['priority'] ?? 'medium'),
                      const SizedBox(width: 8),
                      if (task['due_date'] != null)
                        Row(
                          children: [
                            Icon(
                              Icons.alarm_rounded,
                              size: 14,
                              color: overdue ? Colors.red : theme.textTheme.bodyMedium?.color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatDate(task['due_date']),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: overdue ? FontWeight.bold : FontWeight.normal,
                                color: overdue ? Colors.red : theme.textTheme.bodyMedium?.color,
                              ),
                            ),
                          ],
                        ),
                    ],
                  )
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.withOpacity(0.6), size: 22),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}