import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String text;
  final IconData icon;

  const EmptyState({
    super.key,
    required this.text,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 72,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 16),

            Text(
              text,

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}