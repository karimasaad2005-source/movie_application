import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/browse_bloc.dart';
import 'bloc/browse_event.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/splash/presentation/splash_screen.dart';
import 'features/favorites/data/favorites_repository.dart';
import 'features/profile/data/profile_repository.dart';
import 'repository/movie_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MovieApp());
}

class MovieApp extends StatefulWidget {
  const MovieApp({super.key});

  @override
  State<MovieApp> createState() => _MovieAppState();
}

class _MovieAppState extends State<MovieApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final TokenStorage _tokenStorage;
  late final DioClient _dioClient;
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _dioClient = DioClient(
      tokenStorage: _tokenStorage,
      onUnauthorized: _backToSplash,
    );
    _authRepository = AuthRepository(
      dioClient: _dioClient,
      tokenStorage: _tokenStorage,
    );
  }

  /// Called when the server says the token is invalid (401).
  void _backToSplash() {
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SplashScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<DioClient>.value(value: _dioClient),
        RepositoryProvider<MovieRepository>(
          create: (_) => MovieRepository(dioClient: _dioClient),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => ProfileRepository(dioClient: _dioClient),
        ),
        RepositoryProvider<FavoritesRepository>(
          create: (_) => FavoritesRepository(dioClient: _dioClient),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => BrowseBloc(
              movieRepository: context.read<MovieRepository>(),
            )..add(FetchBrowse()),
          ),
        ],
        child: MaterialApp(
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}