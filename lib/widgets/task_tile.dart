import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/date_formatter.dart';
import '../widgets/priority_badge.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),

      child: ListTile(
        onTap: onTap,

        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => onToggle(),
        ),

        title: Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isDone
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),

            PriorityBadge( 
              priority: task.priority,
            ),
          ],
        ),

        subtitle: Text(
          DateFormatter.formatDateTime(task.dateTime),
        ),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
      ),
    );
  }
}