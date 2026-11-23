import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppSearchBar extends StatelessWidget {
  final String hintText;
  final Function(String)? onChanged;
  final VoidCallback? onScanPressed;
  final TextEditingController? controller;

  const AppSearchBar({
    super.key,
    this.hintText = 'Tafuta...',
    this.onChanged,
    this.onScanPressed,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              fillColor: Colors.white,
              filled: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                borderSide: const BorderSide(color: AppColors.navy, width: 2),
              ),
            ),
          ),
        ),
        if (onScanPressed != null) ...[
          const SizedBox(width: AppSpacing.s),
          GestureDetector(
            onTap: onScanPressed,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                color: AppColors.navy,
                size: 24,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
