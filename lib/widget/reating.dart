import 'package:flutter/material.dart';

class RatingBadge extends StatelessWidget {
  final String text;
  const RatingBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2326).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(width: 6),
          const Icon(Icons.star, size: 12, color: Color(0xFFF3C04A)),
        ],
      ),
    );
  }
}