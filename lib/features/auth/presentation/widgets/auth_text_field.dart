import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../common/app_color.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.svgIcon,
    this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
  });

  final TextEditingController controller;
  final String hint;
  final String? svgIcon;
  final IconData? icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isPassword;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  Widget? _buildPrefix() {
    if (widget.svgIcon != null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: SvgPicture.asset(
          widget.svgIcon!,
          colorFilter: const ColorFilter.mode(
            AppColors.whiteColor,
            BlendMode.srcIn,
          ),
        ),
      );
    }
    if (widget.icon != null) {
      return Icon(widget.icon, color: AppColors.whiteColor);
    }
    return null;
  }

  OutlineInputBorder _border([Color color = Colors.transparent]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword && _obscure,
      style: const TextStyle(color: AppColors.whiteColor),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: AppColors.grayColor,
        prefixIcon: _buildPrefix(),
        suffixIcon: widget.isPassword
            ? IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure ? Icons.visibility_off : Icons.visibility,
            color: AppColors.whiteColor,
          ),
        )
            : null,
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(AppColors.yellowColor),
        errorBorder: _border(AppColors.redColor),
        focusedErrorBorder: _border(AppColors.redColor),
        errorStyle: const TextStyle(color: AppColors.redColor),
      ),
    );
  }
}