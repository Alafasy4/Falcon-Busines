import 'package:flutter/material.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';

class PrinterSetupDialog extends StatefulWidget {
  const PrinterSetupDialog({super.key});

  @override
  State<PrinterSetupDialog> createState() => _PrinterSetupDialogState();
}

class _PrinterSetupDialogState extends State<PrinterSetupDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusL)),
      backgroundColor: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Uchapishaji', style: AppTextStyles.titleLarge),
            const SizedBox(height: 16),
            Text(
              'Sehemu ya printa imezimwa kwa muda.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Funga',
                style: AppTextStyles.titleSmall.copyWith(color: AppColors.amber),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

