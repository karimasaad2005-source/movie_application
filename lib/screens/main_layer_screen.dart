import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/common/app_assets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/screens/tabs/home_screen.dart';
import 'package:movie_app/screens/tabs/profile_tab.dart';
import 'package:movie_app/screens/tabs/search_tab.dart';
import '../common/app_color.dart';
import '../cubit/profile_screen_cubit.dart';
import 'tabs/browse_tab.dart';

class MainLayer extends StatefulWidget {
  static const String routeName = '/MainLayer';
  const MainLayer({super.key});

  @override
  State<MainLayer> createState() => _MainLayerState();
}

class _MainLayerState extends State<MainLayer> {
  int currentTap = 0;

  List<Widget> tabs = [
    HomeScreen(),
    SearchScreen(),
    BrowsePage(),
    ProfileScreen(),
    // MultiBlocProvider(
    //   providers: [
    //     BlocProvider(create: (context) => ProfileCubit()..getUser()),
    //     BlocProvider(create: (_) => AddFavoriteCubit()..getAllFavoriteData()),
    //   ],
    //   child: ProfileTab(),
    // ),
  ];


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProfileCubit()..getUser(),
        ),
      ],
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: tabs[currentTap],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentTap,
          backgroundColor: AppColors.grayColor,
          selectedItemColor: Colors.yellow,
          unselectedItemColor: Colors.white,
          onTap: (value) {
            setState(() {
              currentTap = value;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.homeIcon,
                width: 24,
                height: 24,
                colorFilter:ColorFilter.mode( currentTap == 0 ? Colors.yellow : Colors.white,BlendMode.srcIn)
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.searchIcon,
                width: 24,
                height: 24,
                colorFilter:ColorFilter.mode( currentTap == 1 ? Colors.yellow : Colors.white,BlendMode.srcIn)
              ),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.browseIcon,
                width: 24,
                height: 24,
                colorFilter:ColorFilter.mode(currentTap == 2 ? Colors.yellow : Colors.white,BlendMode.srcIn)
              ),
              label: 'Browse',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                AppAssets.profileIcon,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(currentTap == 3 ? Colors.yellow : Colors.white,BlendMode.srcIn)
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}