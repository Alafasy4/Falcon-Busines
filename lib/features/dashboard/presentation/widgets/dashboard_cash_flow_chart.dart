import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../sales/presentation/providers/sales_provider.dart';
import '../../../business/presentation/providers/business_provider.dart';

class DashboardCashFlowChart extends ConsumerWidget {
  const DashboardCashFlowChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesHistoryProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';

    return AppCard(
      padding: const EdgeInsets.all(20),
      radius: AppSpacing.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mzunguko wa Pesa Leo',
            style: AppTextStyles.h3.copyWith(color: AppColors.navy),
          ),
          const SizedBox(height: 24),
          salesAsync.when(
            data: (sales) {
              final now = DateTime.now();
              final todaySales = sales.where((s) =>
                s.createdAt.day == now.day &&
                s.createdAt.month == now.month &&
                s.createdAt.year == now.year
              ).toList();

              double cash = 0;
              double credit = 0;

              for (var s in todaySales) {
                if (s.receivedAmount >= s.payableAmount) {
                  cash += s.payableAmount;
                } else {
                  cash += s.receivedAmount;
                  credit += (s.payableAmount - s.receivedAmount);
                }
              }

              if (cash == 0 && credit == 0) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Icon(Icons.pie_chart_outline_rounded, size: 48, color: AppColors.textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text(
                          'Hakuna mauzo ya leo bado',
                          style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 140,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 35,
                          sections: [
                            PieChartSectionData(
                              color: AppColors.amber,
                              value: cash,
                              title: '',
                              radius: 14,
                            ),
                            PieChartSectionData(
                              color: AppColors.chartInactive,
                              value: credit,
                              title: '',
                              radius: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LegendItem(
                          color: AppColors.amber,
                          label: 'Pesa Mkononi',
                          amount: CurrencyFormatter.format(cash, currency: currency), // Removed *100 if it was a bug, usually amounts are in base unit in sales provider
                        ),
                        const SizedBox(height: 16),
                        _LegendItem(
                          color: AppColors.chartInactive,
                          label: 'Mikopo ya Nje',
                          amount: CurrencyFormatter.format(credit, currency: currency),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String amount;

  const _LegendItem({required this.color, required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                style: AppTextStyles.subtitle.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


