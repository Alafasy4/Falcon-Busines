import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../inventory/presentation/providers/inventory_provider.dart';

class DashboardLowStockAlert extends ConsumerWidget {
  const DashboardLowStockAlert({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockAsync = ref.watch(lowStockProductsProvider);

    return lowStockAsync.when(
      data: (products) {
        if (products.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: AppCard(
            onTap: () => context.push('/inventory'),
            backgroundColor: AppColors.dangerBg.withValues(alpha: 0.5),
            borderColor: AppColors.dangerText.withValues(alpha: 0.2),
            padding: const EdgeInsets.all(AppSpacing.l),
            radius: AppSpacing.radiusL,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s),
                  decoration: BoxDecoration(
                    color: AppColors.dangerText.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                  ),
                  child: const Icon(Iconsax.warning_2_copy, color: AppColors.dangerText, size: 20),
                ),
                const SizedBox(width: AppSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TAHADHARI YA STOKI',
                        style: TextStyle(
                          color: AppColors.dangerText,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Bidhaa ${products.length} zimepungua sana stoki.',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Iconsax.arrow_right_3_copy, color: AppColors.dangerText, size: 16),
              ],
            ),
          ),
        ).animate().shake(delay: 500.ms, duration: 500.ms);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}


