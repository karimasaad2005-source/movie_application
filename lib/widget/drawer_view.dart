import 'package:flutter/material.dart';
import 'package:movie_app/common/app_assets.dart';
import '../common/app_color.dart';
import 'drop_down_button.dart';



class DrawerView extends StatefulWidget {
  const DrawerView({super.key});

  @override
  State<DrawerView> createState() => _DrawerViewState();
}

List<String> themeItems = ['Dark', 'Light'];
String currentThemeValue = 'Light';
List<String> languageItems = ['Arabic', 'English'];
String currentLanguageValue = 'English';

class _DrawerViewState extends State<DrawerView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          alignment: Alignment.center,
          color: Color(0xff212121),
          width: double.infinity,
          height: 250,
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircleAvatar(
                    backgroundImage: AssetImage(AppAssets.avatar1),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Hello , \n John Safwat',
                  style: TextStyle(
                    color: AppColors.yellowColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              SizedBox(height: 24),

              ListTile(
                leading: Icon(Icons.language, color: AppColors.yellowColor),
                title: Text(
                  'Language',
                  style: TextStyle(
                    color: AppColors.yellowColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 12),
              DropDownButton(
                items: languageItems,
                value: currentLanguageValue,
                onChanged: (value) {
                  setState(() {
                    currentLanguageValue = value!;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}