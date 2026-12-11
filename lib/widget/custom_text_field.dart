import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: Container(
        width: 70,
        margin: const EdgeInsets.only(bottom: 20, left: 10),
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home, color: Colors.white, size: 30),
            const SizedBox(height: 20),
            Icon(Icons.search, color: Colors.white60, size: 28),
            const SizedBox(height: 20),
            Icon(Icons.camera, color: Colors.white60, size: 28),
            const SizedBox(height: 20),
            Icon(Icons.person, color: Colors.white60, size: 28),
          ],
        ),
      ),
    );
  }
}