import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/common/app_assets.dart';
import 'package:movie_app/screens/onboard/onboarding1.dart';
import 'package:firebase_core/firebase_core.dart';
import 'bloc/browse_bloc.dart';
import 'bloc/browse_event.dart';
import 'firebase_options.dart';
import 'repository/movie_repository.dart';




void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => MovieRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
            BrowseBloc(movieRepository: MovieRepository())..add(FetchBrowse()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Onboarding1()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Spacer(flex: 2),
            Image.asset(
              AppAssets.splashScreenLogo,
              height: 118,
              width: 121,
              fit: BoxFit.cover,
            ),
            Spacer(flex: 3),
            Image.asset(
              AppAssets.routeLogo,
              width: 180,
              height: 76,
            ),
            SizedBox(height: 10),
            Image.asset(
              AppAssets.textLogo,
              width: 244,
              height: 38,
            ),
            Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}