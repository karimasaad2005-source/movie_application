import 'package:flutter/material.dart';
import '../../../../common/app_assets.dart';
import '../../../../common/app_color.dart';

class AvatarSelector extends StatelessWidget {
  const AvatarSelector({
    super.key,
    required this.selectedId,
    required this.onChanged,
  });

  final int selectedId;
  final ValueChanged<int> onChanged;

  static const List<String> _avatars = [
    AppAssets.avatar1,
    AppAssets.avatar2,
    AppAssets.avatar3,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_avatars.length, (index) {
        final id = index + 1;
        final isSelected = id == selectedId;
        return GestureDetector(
          onTap: () => onChanged(id),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isSelected ? 1 : 0.5,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.yellowColor
                      : Colors.transparent,
                  width: 3,
                ),
              ),
              child: CircleAvatar(
                radius: 36,
                backgroundImage: AssetImage(_avatars[index]),
              ),
            ),
          ),
        );
      }),
    );
  }
}