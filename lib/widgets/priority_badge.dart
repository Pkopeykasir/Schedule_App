import 'package:flutter/material.dart';
import '../models/task.dart';

class PriorityBadge extends StatelessWidget {
  final Priority priority;

  const PriorityBadge({
    super.key,
    required this.priority,
  });

  Color getPriorityColor() {
    switch (priority) {
      case Priority.low:
        return Colors.green;

      case Priority.medium:
        return Colors.orange;

      case Priority.high:
        return Colors.red;
    }
  }

  String getPriorityText() {
    switch (priority) {
      case Priority.low:
        return 'Низкий';

      case Priority.medium:
        return 'Средний';

      case Priority.high:
        return 'Высокий';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),

      decoration: BoxDecoration(
        color: getPriorityColor().withOpacity(0.15),

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: getPriorityColor(),
        ),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Container(
            width: 8,
            height: 8,

            decoration: BoxDecoration(
              color: getPriorityColor(),
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 6),

          Text(
            getPriorityText(),

            style: TextStyle(
              color: getPriorityColor(),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}