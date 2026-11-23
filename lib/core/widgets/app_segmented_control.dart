import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppSegmentedControl extends StatelessWidget {
  final List<String> children;
  final int selectedIndex;
  final Function(int) onValueChanged;

  const AppSegmentedControl({
    super.key,
    required this.children,
    required this.selectedIndex,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputTrack,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(children.length, (index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onValueChanged(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.navy : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                children[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textInactive,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
