import 'package:flutter/material.dart';

class MatchBadge extends StatelessWidget {
  final int percentage;
  const MatchBadge({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final badgeColor = percentage >= 90 ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 14, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            "AI Match $percentage%",
            style: TextStyle(
              color: badgeColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
