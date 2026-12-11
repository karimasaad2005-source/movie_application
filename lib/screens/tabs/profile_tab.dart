import 'package:flutter/material.dart';
import 'package:movie_app/common/app_color.dart';
import 'package:movie_app/screens/tabs/update_profile.dart';

import '../../auth/login_screen.dart';
import '../../model/movie_model.dart';
import '../../serviers/user_service.dart';

void main() {
  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie App',
      debugShowCheckedModeBanner: false,
      home: const ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  User? _currentUser;
  List<Movie> _watchlist = [];
  List<Movie> _history = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }


  String _getInitial() {
    if (_currentUser?.name != null && _currentUser!.name.isNotEmpty) {
      return _currentUser!.name[0].toUpperCase();
    }
    return 'U';
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      final user = await _userService.getCurrentUser();
      final watchlist = await _userService.getWatchlist();
      final history = await _userService.getHistory();

      setState(() {
        _currentUser = user;
        _watchlist = watchlist;
        _history = history;
        _isLoading = false;
      });


      if (_currentUser == null) {
        _currentUser = User(
          id: '1',
          name: 'John Safwat',
          email: 'john@example.com',
        );

        await _userService.saveUser(_currentUser!);
        await _addSampleMovies();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading data: $e');
    }
  }

  Future<void> _addSampleMovies() async {
    final sampleWatchlist = [
      Movie(
        id: 436270,
        title: 'Black Adam',
        posterPath: '/pFlaoHTZeyNkG83vxsAJiGzfSsa.jpg',
        rating: 7.2,
        releaseDate: '2022-10-19',
        summary: '',
        largeCoverImage: '',
        genres: [],
        year: 2022,
      ),
      Movie(
        id: 634649,
        title: 'Spider-Man: No Way Home',
        posterPath: '/1g0dhYtq4irTY1GPXvft6k4YLjm.jpg',
        rating: 8.1,
        releaseDate: '2021-12-15',
        summary: '',
        largeCoverImage: '',
        genres: [],
        year: 2021,
      ),
      Movie(
        id: 414906,
        title: 'The Batman',
        posterPath: '/74xTEgt7R36Fpooo50r9T25onhq.jpg',
        rating: 7.8,
        releaseDate: '2022-03-01',
        summary: '',
        largeCoverImage: '',
        genres: [],
        year: 2022,
      ),
    ];

    final sampleHistory = [
      Movie(
        id: 299536,
        title: 'Avengers: Infinity War',
        posterPath: '/7WsyChQLEftFiDOVTGkv3hFEpBf.jpg',
        rating: 8.3,
        releaseDate: '2018-04-25',
        summary: '',
        largeCoverImage: '',
        genres: [],
        year: 2018,
      ),
      Movie(
        id: 299534,
        title: 'Avengers: Endgame',
        posterPath: '/or06FN3Dka5tukK1e9sl16pB3iy.jpg',
        rating: 8.4,
        releaseDate: '2019-04-24',
        summary: '',
        largeCoverImage: '',
        genres: [],
        year: 2019,
      ),
    ];

    try {
      for (var movie in sampleWatchlist) {
        await _userService.addToWatchlist(movie);
      }

      for (var movie in sampleHistory) {
        await _userService.addToHistory(movie);
      }

      final watchlist = await _userService.getWatchlist();
      final history = await _userService.getHistory();

      setState(() {
        _watchlist = watchlist;
        _history = history;
      });
    } catch (e) {
      _showError('Error adding sample movies: $e');
    }
  }

  Future<void> _removeFromWatchlist(Movie movie) async {
    try {
      await _userService.removeFromWatchlist(movie.id);
      final watchlist = await _userService.getWatchlist();
      setState(() {
        _watchlist = watchlist;
      });
      _showSuccess('Removed from Watch List');
    } catch (e) {
      _showError('Error removing movie: $e');
    }
  }

  Future<void> _moveToHistory(Movie movie) async {
    try {
      await _userService.removeFromWatchlist(movie.id);
      await _userService.addToHistory(movie);

      final watchlist = await _userService.getWatchlist();
      final history = await _userService.getHistory();

      setState(() {
        _watchlist = watchlist;
        _history = history;
      });

      _showSuccess('Moved to History');
    } catch (e) {
      _showError('Error moving movie: $e');
    }
  }

  Future<void> _removeFromHistory(Movie movie) async {
    try {
      await _userService.removeFromHistory(movie.id);
      final history = await _userService.getHistory();
      setState(() {
        _history = history;
      });
      _showSuccess('Removed from History');
    } catch (e) {
      _showError('Error removing movie: $e');
    }
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _userService.logout();
        _showSuccess('Logged out successfully');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      } catch (e) {
        _showError('Error logging out: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.blackColor,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.yellowColor,
          ),
        ),
      );
    }

    if (_currentUser == null) {
      return Scaffold(
        backgroundColor: AppColors.blackColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_circle,
                size: 100,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              const Text(
                'Please login to continue',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.yellowColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  'Login',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUserData,
          color: AppColors.yellowColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Profile Header
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.yellowColor,
                          image: _currentUser?.avatarUrl != null
                              ? DecorationImage(
                            image: NetworkImage(_currentUser!.avatarUrl!),
                            fit: BoxFit.cover,
                          )
                              : null,
                        ),
                        child: _currentUser?.avatarUrl == null
                            ? Center(
                          child: Text(
                            _getInitial(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        )
                            : null,
                      ),
                      const SizedBox(width: 20),
                      // Stats
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatColumn(
                              '${_watchlist.length}',
                              'Wish List',
                            ),
                            _buildStatColumn(
                              '${_history.length}',
                              'History',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // User Info
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentUser!.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentUser!.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const UpdateProfile(),
                              ),
                            );

                            if (result == true) {
                              _loadUserData();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.yellowColor,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.redColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Exit',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.logout,
                              size: 18,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Tabs
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 0),
                          child: Column(
                            children: [
                              Text(
                                'Watch List',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: _selectedTab == 0
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: _selectedTab == 0
                                      ? Colors.white
                                      : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: _selectedTab == 0
                                      ? AppColors.yellowColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 1),
                          child: Column(
                            children: [
                              Text(
                                'History',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: _selectedTab == 1
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: _selectedTab == 1
                                      ? Colors.white
                                      : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: _selectedTab == 1
                                      ? AppColors.yellowColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Movies Grid
                  _selectedTab == 0
                      ? _buildMoviesGrid(_watchlist, true)
                      : _buildMoviesGrid(_history, false),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.yellowColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMoviesGrid(List<Movie> movies, bool isWatchlist) {
    if (movies.isEmpty) {
      return SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isWatchlist ? Icons.bookmark_border : Icons.history,
                size: 80,
                color: Colors.grey.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                isWatchlist
                    ? 'No movies in watch list'
                    : 'No watched movies yet',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return _buildMovieCard(movie, isWatchlist);
      },
    );
  }

  Widget _buildMovieCard(Movie movie, bool isWatchlist) {
    return GestureDetector(
      onLongPress: () => _showMovieOptions(movie, isWatchlist),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF1E1E1E),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Movie Poster
              Image.network(
                movie.fullPosterUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF2A2A2A),
                    child: const Center(
                      child: Icon(
                        Icons.movie,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.yellowColor,
                      strokeWidth: 2,
                    ),
                  );
                },
              ),

              // Rating Badge
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppColors.yellowColor,
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMovieOptions(Movie movie, bool isWatchlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Movie Title
            Text(
              movie.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),

            // Mark as Watched (only for watchlist)
            if (isWatchlist) ...[
              ListTile(
                leading: const Icon(
                  Icons.check_circle,
                  color: AppColors.yellowColor,
                ),
                title: const Text(
                  'Mark as Watched',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _moveToHistory(movie);
                },
              ),
            ],

            // Remove
            ListTile(
              leading: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
              title: const Text(
                'Remove',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                if (isWatchlist) {
                  _removeFromWatchlist(movie);
                } else {
                  _removeFromHistory(movie);
                }
              },
            ),

            const SizedBox(height: 10),

            // Cancel
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}