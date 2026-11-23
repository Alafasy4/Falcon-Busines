import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/utils/currency_formatter.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/sales/domain/models/sale.dart';
import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

class DashboardRecentSales extends ConsumerWidget {
  const DashboardRecentSales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesHistoryProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Mauzo ya Hivi Karibuni',
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.navy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.push('/sales-history'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.amber,
                  textStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Tazama Zote'),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 10),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          salesAsync.when(
            data: (sales) {
              if (sales.isEmpty) {
                return _buildEmptyState();
              }

              // Hakikisha mpangilio wa muda (Chronological Sort) na chukua 5 za kwanza
              final recentSales = [...sales]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              final displaySales = recentSales.take(5).toList();
              
              final timeFormat = DateFormat('HH:mm');

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displaySales.length,
                separatorBuilder: (context, index) => const Divider(
                  color: AppColors.border,
                  height: 24,
                ),
                itemBuilder: (context, index) {
                  final sale = displaySales[index];
                  final paymentType = sale.paymentMethod;
                  final itemCount = sale.items.fold(0, (sum, item) => sum + item.quantity);

                  return InkWell(
                    onTap: () => context.push('/sales-history/${sale.id}'),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        // Payment Method Badge
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: paymentType.color.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            paymentType.icon,
                            color: paymentType.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Sale Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                paymentType.displayName,
                                style: AppTextStyles.subtitle.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$itemCount bidhaa • ${timeFormat.format(sale.createdAt)}',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Amount
                        Text(
                          CurrencyFormatter.format(sale.payableAmount / 100.0, currency: currency),
                          style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(color: AppColors.amber, strokeWidth: 2),
              ),
            ),
            error: (e, st) => Center(
              child: Text('Hitilafu kupakia mauzo', style: AppTextStyles.caption.copyWith(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Center(
        child: Column(
          children: [
            Icon(Iconsax.receipt_item_copy, size: 48, color: AppColors.textMuted.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text(
              'Bado haujafanya mauzo leo.',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
