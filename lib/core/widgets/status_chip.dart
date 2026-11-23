import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum StatusVariant { success, warning, danger }

class StatusChip extends StatelessWidget {
  final String label;
  final StatusVariant variant;

  const StatusChip({
    super.key,
    required this.label,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (variant) {
      case StatusVariant.success:
        bgColor = AppColors.successBg;
        textColor = AppColors.successText;
        break;
      case StatusVariant.warning:
        bgColor = AppColors.warningBg;
        textColor = AppColors.warningText;
        break;
      case StatusVariant.danger:
        bgColor = AppColors.dangerBg;
        textColor = AppColors.dangerText;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
