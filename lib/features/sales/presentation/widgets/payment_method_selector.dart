import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PaymentMethodSelector extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodSelected;
  final bool hasCustomer;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
    this.hasCustomer = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Iconsax.wallet_check_copy, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 8),
            Text(
              'NJIA YA MALIPO',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MethodCard(
                icon: Iconsax.money_3_copy,
                label: 'Cash',
                isSelected: selectedMethod == 'cash',
                onTap: () => onMethodSelected('cash'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MethodCard(
                icon: Iconsax.mobile_copy,
                label: 'M-Pesa',
                isSelected: selectedMethod == 'mobile',
                onTap: () => onMethodSelected('mobile'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MethodCard(
                icon: Iconsax.card_copy,
                label: 'Kadi',
                isSelected: selectedMethod == 'card',
                onTap: () => onMethodSelected('card'),
              ),
            ),
            if (hasCustomer) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _MethodCard(
                  icon: Iconsax.wallet_2_copy,
                  label: 'Deni',
                  isSelected: selectedMethod == 'credit',
                  onTap: () => onMethodSelected('credit'),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MethodCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


