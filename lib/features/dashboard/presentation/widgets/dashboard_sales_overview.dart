import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import 'package:falcon_business/features/sales/presentation/widgets/sales_chart_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class DashboardSalesOverview extends ConsumerWidget {
  const DashboardSalesOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyDataAsync = ref.watch(weeklySalesChartDataProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';

    return AppCard(
      onTap: () => context.push('/reports'),
      padding: const EdgeInsets.all(AppSpacing.l),
      radius: AppSpacing.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                ),
                child: const Icon(
                  Iconsax.chart_2_copy,
                  size: 20,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mwenendo wa Mauzo',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Takwimu za wiki hii',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Iconsax.arrow_right_3_copy,
                size: 14,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          weeklyDataAsync.when(
            data: (data) {
              final doubleData = data.map((e) => MapEntry(e.key, e.value / 100.0)).toList();
              return SizedBox(
                height: 180,
                child: SalesChartView(data: doubleData, currency: currency),
              );
            },
            loading: () => const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator(color: AppColors.navy, strokeWidth: 2)),
            ),
            error: (e, st) => SizedBox(
              height: 180,
              child: Center(child: Text('Hitilafu kupakia chati', style: TextStyle(color: AppColors.dangerText, fontSize: 12))),
            ),
          ),
        ],
      ),
    );
  }
}


