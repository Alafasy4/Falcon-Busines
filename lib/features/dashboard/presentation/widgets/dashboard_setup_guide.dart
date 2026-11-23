import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class DashboardSetupGuide extends ConsumerWidget {
  const DashboardSetupGuide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final salesAsync = ref.watch(salesHistoryProvider);
    final customersCountAsync = ref.watch(totalCustomersProvider);

    final hasProducts = productsAsync.value?.isNotEmpty ?? false;
    final hasSales = salesAsync.value?.isNotEmpty ?? false;
    final hasCustomers = (customersCountAsync.value ?? 0) > 0;

    if (hasProducts && hasSales && hasCustomers) {
      return const SizedBox.shrink();
    }

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Iconsax.magicpen_copy,
                  color: AppColors.amber,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Karibu kwenye FalconBusiness! 🦅',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Kamilisha hatua hizi kuanza kuuza',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SetupItem(
            title: 'Ongeza Bidhaa',
            subtitle: 'Weka bidhaa zako kwenye mfumo',
            icon: Iconsax.box_add_copy,
            isCompleted: hasProducts,
            onTap: () => context.push('/inventory/add'),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 36),
            child: Divider(height: 24, color: AppColors.border),
          ),
          _SetupItem(
            title: 'Fanya Mauzo ya Kwanza',
            subtitle: 'Tumia POS kufanya mauzo ya haraka',
            icon: Iconsax.shop_add_copy,
            isCompleted: hasSales,
            onTap: () => context.push('/pos'),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 36),
            child: Divider(height: 24, color: AppColors.border),
          ),
          _SetupItem(
            title: 'Sajili Mteja wa Kwanza',
            subtitle: 'Fuatilia mauzo na madeni ya wateja',
            icon: Iconsax.user_add_copy,
            isCompleted: hasCustomers,
            onTap: () => context.push('/customers/add'),
          ),
        ],
      ),
    );
  }
}

class _SetupItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isCompleted;
  final VoidCallback onTap;

  const _SetupItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isCompleted ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green.withValues(alpha: 0.08)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Iconsax.tick_circle_copy : icon,
                color: isCompleted ? Colors.green : AppColors.textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.subtitle.copyWith(
                      color: isCompleted ? AppColors.textMuted : AppColors.navy,
                      fontWeight: isCompleted ? FontWeight.w500 : FontWeight.w700,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (!isCompleted)
              const Icon(
                Iconsax.arrow_right_3_copy,
                color: AppColors.textMuted,
                size: 14,
              ),
          ],
        ),
      ),
    );
  }
}


