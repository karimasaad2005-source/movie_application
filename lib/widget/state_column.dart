import 'package:flutter/material.dart';
import '../../../common/app_color.dart';

Widget buildStatColumn(String count, String label) {
  return Column(
    children: [
      Text(
        count,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.yellowColor,
        ),
      ),
      SizedBox(height: 4),
      Text(
        label,
        style: TextStyle(fontSize: 14, color: Colors.grey),
      ),
    ],
  );
}