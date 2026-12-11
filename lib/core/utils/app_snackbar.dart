import 'package:flutter/material.dart';
import '../../common/app_color.dart';

void showAppSnackBar(
    BuildContext context,
    String message, {
      bool isError = false,
    }) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.redColor : AppColors.greenColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
}