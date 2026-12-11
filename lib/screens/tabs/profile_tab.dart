import 'package:flutter/material.dart';


import '../../common/app_color.dart';


class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.blackColor,
      body: Center(
        child: Text(
          'Profile (coming soon)',
          style: TextStyle(color: AppColors.whiteColor),
        ),
      ),
    );
  }
}