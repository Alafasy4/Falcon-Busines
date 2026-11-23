import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../domain/models/sale.dart';
import '../providers/sales_provider.dart';

class SaleDetailPage extends ConsumerWidget {
  final String saleId;

  const SaleDetailPage({
    super.key,
    required this.saleId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesHistoryProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: salesAsync.when(
        data: (sales) {
          final sale = sales.firstWhere(
            (s) => s.id == saleId,
            orElse: () => throw Exception('Mauzo hayakupatikana'),
          );

          return CustomScrollView(
            slivers: [
              // Premium Sliver App Bar
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: AppColors.navy,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Iconsax.arrow_left_copy, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: Text(
                    'Maelezo ya Mauzo',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.navy,
                          AppColors.navy.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        Icon(
                          Iconsax.receipt_2_copy,
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Iconsax.share_copy, color: Colors.white),
                    onPressed: () {
                      // TODO: Implement share
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.xl),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Amount Summary Card
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Text(
                            'Kiasi Halisi',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            CurrencyFormatter.format(sale.payableAmount / 100.0, currency: currency),
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildStatusBadge(context, sale.status),
                        ],
                      ),
                    ).animate().fadeIn().scale(delay: 100.ms),

                    const SizedBox(height: 24),

                    // Transaction Info
                    _buildSectionHeader(context, 'Taarifa za Muamala'),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        children: [
                          _buildInfoRow(context, Iconsax.calendar_1_copy, 'Tarehe',
                              DateFormat('dd MMM yyyy, HH:mm').format(sale.createdAt)),
                          const Divider(height: 32, color: AppColors.border),
                          _buildInfoRow(context, sale.paymentMethod.icon, 'Njia ya Malipo',
                              sale.paymentMethod.displayName.toUpperCase(),
                              isBold: true, color: sale.paymentMethod.color),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.1, delay: 200.ms),

                    const SizedBox(height: 24),

                    // Items Section
                    _buildSectionHeader(context, 'Bidhaa Zilizouzwa'),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        children: [
                          ...sale.items.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Iconsax.box_copy, size: 20, color: AppColors.textMuted),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            '${item.quantity} x ${CurrencyFormatter.format(item.unitPrice, currency: currency)}',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.format(item.subtotal, currency: currency),
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              )),
                          const Divider(height: 32, color: AppColors.border),
                          _buildPriceRow(context, 'Jumla Kuu', sale.totalAmount / 100.0, currency),
                          if (sale.discountAmount > 0) ...[
                            const SizedBox(height: 12),
                            _buildPriceRow(context, 'Punguzo', sale.discountAmount / 100.0, currency, isDiscount: true),
                          ],
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.navy.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: _buildPriceRow(context, 'KIASI HALISI', sale.payableAmount / 100.0, currency,
                                isTotal: true, color: AppColors.navy),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.1, delay: 300.ms),

                    const SizedBox(height: 24),

                    // Payment Breakdown
                    _buildSectionHeader(context, 'Mchanganuo wa Malipo'),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        children: [
                          _buildPriceRow(context, 'Kiasi Kilichopokelewa', sale.receivedAmount / 100.0, currency),
                          const Divider(height: 32, color: AppColors.border),
                          _buildPriceRow(context, 'Chenji', sale.changeAmount / 100.0, currency, color: AppColors.successText),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.1, delay: 400.ms),

                    const SizedBox(height: 40),

                    // Actions
                    PrimaryButton(
                      label: 'Chapisha Risiti',
                      icon: const Icon(Iconsax.printer_copy, color: AppColors.navy),
                      onPressed: () {
                        // TODO: Implement printing
                      },
                    ).animate().fadeIn().scale(delay: 500.ms),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Tuma Risiti (WhatsApp)',
                      icon: const Icon(Iconsax.message_2_copy, color: AppColors.navy),
                      onPressed: () {
                        // TODO: Implement WhatsApp sharing
                      },
                    ).animate().fadeIn().scale(delay: 600.ms),

                    const SizedBox(height: 60),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.navy)),
        error: (error, stack) => Center(child: Text('Hitilafu: $error', style: const TextStyle(color: AppColors.dangerText))),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(BuildContext context, String label, double amount, String currency,
      {bool isDiscount = false, bool isTotal = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: (isTotal ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.bodyMedium)?.copyWith(
            color: isTotal ? AppColors.textPrimary : AppColors.textMuted,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
          ),
        ),
        Text(
          '${isDiscount ? "-" : ""}${CurrencyFormatter.format(amount, currency: currency)}',
          style: (isTotal ? Theme.of(context).textTheme.titleLarge : Theme.of(context).textTheme.bodyLarge)?.copyWith(
            color: isDiscount ? AppColors.dangerText : (color ?? AppColors.textPrimary),
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final isCompleted = status.toLowerCase() == 'completed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: (isCompleted ? AppColors.successText : AppColors.dangerText).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: (isCompleted ? AppColors.successText : AppColors.dangerText).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isCompleted ? AppColors.successText : AppColors.dangerText,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: isCompleted ? AppColors.successText : AppColors.dangerText,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}



