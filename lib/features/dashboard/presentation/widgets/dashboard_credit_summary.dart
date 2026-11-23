import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/utils/currency_formatter.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class DashboardCreditSummary extends ConsumerWidget {
  const DashboardCreditSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';
    final totalCreditAsync = ref.watch(totalCreditProvider);
    final collectedAsync = ref.watch(creditCollectedProvider);

    return AppCard(
      padding: const EdgeInsets.all(16),
      radius: AppSpacing.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.chartInactive.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Iconsax.wallet_3_copy,
                      color: AppColors.navy,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Mikopo ya Nje',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
              if (totalCreditAsync.value != null && totalCreditAsync.value! > 0)
                Text(
                  'Inahitaji Ufuatiliaji',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CreditInfoItem(
                    label: 'Jumla ya Deni',
                    value: totalCreditAsync.when(
                      data: (total) => CurrencyFormatter.format(total, currency: currency),
                      loading: () => '...',
                      error: (err, stack) => '0',
                    ),
                    valueColor: Colors.red,
                    icon: Iconsax.arrow_up_copy,
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.border,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                Expanded(
                  child: _CreditInfoItem(
                    label: 'Imekusanywa',
                    value: collectedAsync.when(
                      data: (val) => CurrencyFormatter.format(val, currency: currency),
                      loading: () => '...',
                      error: (err, stack) => '0',
                    ),
                    valueColor: Colors.green,
                    icon: Iconsax.arrow_down_copy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditInfoItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final IconData icon;

  const _CreditInfoItem({
    required this.label,
    required this.value,
    this.valueColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 12, color: valueColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                value,
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}


