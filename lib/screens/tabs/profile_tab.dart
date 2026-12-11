import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/app_assets.dart';
import '../../common/app_color.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/favorites/data/favorites_repository.dart';
import '../../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../../features/history/presentation/widgets/history_list.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/data/user_profile.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/screens/update_profile_screen.dart';
import 'details_screen.dart';

const List<String> kAvatars = [
  AppAssets.avatar1,
  AppAssets.avatar2,
  AppAssets.avatar3,
];

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ProfileBloc(context.read<ProfileRepository>())
            ..add(ProfileStarted()),
        ),
        BlocProvider(
          create: (context) => AuthBloc(context.read<AuthRepository>()),
        ),
        BlocProvider(
          create: (context) =>
          FavoritesCubit(context.read<FavoritesRepository>())..load(),
        ),
      ],
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.blackColor,
        body: SafeArea(
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) => switch (state) {
              ProfileLoading() => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.yellowColor,
                ),
              ),
              ProfileFailure() => _buildError(context, state.message),
              ProfileLoaded() => _buildContent(context, state.profile),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 60),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.whiteColor)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<ProfileBloc>().add(ProfileStarted()),
            child: const Text('Retry'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, UserProfile profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              CircleAvatar(
                radius: 52,
                backgroundImage: AssetImage(kAvatars[profile.avaterId - 1]),
              ),
              const SizedBox(height: 16),
              Text(
                profile.name,
                style: const TextStyle(
                  color: AppColors.whiteColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                profile.email,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                profile.phone,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              _ActionButton(
                label: 'Edit Profile',
                onPressed: () {
                  final bloc = context.read<ProfileBloc>();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: bloc,
                        child: const UpdateProfileScreen(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ActionButton(
                label: 'Reset Password',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResetPasswordScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ActionButton(
                label: 'Logout',
                filled: false,
                onPressed: () =>
                    context.read<AuthBloc>().add(const LogoutRequested()),
              ),
              const SizedBox(height: 32),
              const _WatchList(),
              const SizedBox(height: 24),
              const HistoryList(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatchList extends StatelessWidget {
  const _WatchList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Watch List',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, state) => switch (state) {
            FavoritesLoading() => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.yellowColor,
                ),
              ),
            ),
            FavoritesFailure() => Column(
              children: [
                Text(
                  state.message,
                  style: const TextStyle(color: Colors.white70),
                ),
                TextButton(
                  onPressed: () => context.read<FavoritesCubit>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
            FavoritesLoaded() => state.items.isEmpty
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Your Watch List is empty',
                  style: TextStyle(color: Colors.white60),
                ),
              ),
            )
                : SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: state.items.length,
                itemBuilder: (context, i) {
                  final item = state.items[i];
                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailsScreen(
                            movieId: int.tryParse(item.movieId) ?? 0,
                            posterUrl: item.imageUrl,
                            title: item.name,
                          ),
                        ),
                      );
                      // The user may have removed it from Details.
                      if (context.mounted) {
                        context.read<FavoritesCubit>().load();
                      }
                    },
                    child: Container(
                      width: 120,
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                item.imageUrl,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.grey[800],
                                  child: const Center(
                                    child: Icon(
                                      Icons.movie,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          },
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
          filled ? AppColors.yellowColor : Colors.transparent,
          foregroundColor:
          filled ? AppColors.blackColor : AppColors.yellowColor,
          side: filled
              ? null
              : const BorderSide(color: AppColors.yellowColor),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}