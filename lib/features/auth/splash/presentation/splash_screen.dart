import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/screens/onboard/onboarding_screen.dart';

import '../../../../common/app_assets.dart';
import '../../../../common/app_color.dart';
import '../../../../screens/main_layer_screen.dart';
import '../../data/auth_repository.dart';
import '../../presentation/bloc/auth_bloc.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(context.read<AuthRepository>())
        ..add(const AuthCheckRequested()),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatefulWidget {
  const _SplashView();

  @override
  State<_SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<_SplashView> {
  static const _minDuration = Duration(seconds: 3);
  late final Future<void> _minDelay = Future<void>.delayed(_minDuration);

  Future<void> _onStateChanged(BuildContext context, AuthState state) async {
    final Widget? next = switch (state) {
      AuthAuthenticated() => const MainLayer(),
      AuthUnauthenticated() => const OnboardingScreen(),
      _ => null,
    };
    if (next == null) return;

    await _minDelay; // keep the logo visible for a moment
    if (!context.mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: _onStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.blackColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              Image.asset(
                AppAssets.splashScreenLogo,
                height: 118,
                width: 121,
                fit: BoxFit.cover,
              ),
              const Spacer(flex: 3),
              Image.asset(AppAssets.routeLogo, width: 180, height: 76),
              const SizedBox(height: 10),
              Image.asset(AppAssets.textLogo, width: 244, height: 38),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}