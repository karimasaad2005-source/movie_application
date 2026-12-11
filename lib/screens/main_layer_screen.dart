import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../common/app_assets.dart';
import '../common/app_color.dart';
import 'tabs/browse_tab.dart';
import 'tabs/home_screen.dart';
import 'tabs/profile_tab.dart';
import 'tabs/search_tab.dart';

class MainLayer extends StatefulWidget {
  static const String routeName = '/MainLayer';
  const MainLayer({super.key});

  @override
  State<MainLayer> createState() => _MainLayerState();
}

class _MainLayerState extends State<MainLayer> {
  int currentTap = 0;

  final List<Widget> tabs = const [
    HomeScreen(),
    SearchScreen(),
    BrowsePage(),
    ProfileTab(),
  ];

  Widget _icon(String asset, int index) {
    return SvgPicture.asset(
      asset,
      width: 24,
      height: 24,
      colorFilter: ColorFilter.mode(
        currentTap == index ? Colors.yellow : Colors.white,
        BlendMode.srcIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: tabs[currentTap],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTap,
        backgroundColor: AppColors.grayColor,
        selectedItemColor: Colors.yellow,
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (value) => setState(() => currentTap = value),
        items: [
          BottomNavigationBarItem(
            icon: _icon(AppAssets.homeIcon, 0),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: _icon(AppAssets.searchIcon, 1),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: _icon(AppAssets.browseIcon, 2),
            label: 'Browse',
          ),
          BottomNavigationBarItem(
            icon: _icon(AppAssets.profileIcon, 3),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}