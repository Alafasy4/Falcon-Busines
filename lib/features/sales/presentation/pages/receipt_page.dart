import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../domain/models/sale.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../providers/sales_provider.dart';
import '../../../../core/services/language_service.dart';

class ReceiptPage extends ConsumerWidget {
  final Sale sale;

  const ReceiptPage({super.key, required this.sale});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(tenantBusinessProvider).value;
    final l10n = ref.watch(l10nProvider);

    // Listen to real-time updates for this specific sale
    final salesAsync = ref.watch(salesHistoryProvider);
    final currentSale = salesAsync.when(
      data: (sales) => sales.firstWhere((s) => s.id == sale.id, orElse: () => sale),
      loading: () => sale,
      error: (_, _) => sale,
    );

    final isPending = currentSale.status == 'pending';
    final isCompleted = currentSale.status == 'completed';
    final isFailed = currentSale.status == 'failed';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.close_circle_copy, color: Colors.white),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        title: Text(l10n.receipt),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          children: [
            AppCard(
              hasShadow: true,
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                children: [
                  if (isPending) ...[
                    Container(
                      height: 80,
                      width: 80,
                      padding: const EdgeInsets.all(AppSpacing.l),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        shape: BoxShape.circle,
                      ),
                      child: const CircularProgressIndicator(
                        strokeWidth: 4,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.amber),
                      ),
                    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                    const SizedBox(height: AppSpacing.l),
                    Text(
                      l10n.pendingPayment,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.warningText),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      l10n.completeTransactionOnPhone,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ] else if (isFailed) ...[
                    const Icon(Iconsax.danger_copy, color: AppColors.dangerText, size: 64)
                        .animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      l10n.paymentFailed,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.dangerText),
                    ),
                  ] else ...[
                    const Icon(Iconsax.tick_circle_copy, color: AppColors.successText, size: 64)
                        .animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      l10n.salesCompleted,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.successText),
                    ),
                  ],

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.l),
                    child: Divider(color: AppColors.border),
                  ),

                  // Business Info
                  Text(
                    business?.name ?? 'FalconBusiness',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (business?.phone != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      business!.phone!,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  // Sale Items Header
                  Row(
                    children: [
                      Text(
                        l10n.item.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.price.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),

                  // Sale Items
                  ...currentSale.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productName,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${l10n.quantityShort}: ${item.quantity}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(item.subtotal / 100.0, currency: business?.currency ?? 'TZS'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  )),

                  const Divider(color: AppColors.border, height: AppSpacing.xl),

                  // Totals
                  _buildTotalRow(context, l10n.subtotal, (currentSale.totalAmount - currentSale.taxAmount) / 100.0, business?.currency ?? 'TZS'),
                  if (currentSale.taxAmount > 0)
                    _buildTotalRow(context, l10n.tax, currentSale.taxAmount / 100.0, business?.currency ?? 'TZS'),
                  if (currentSale.discountAmount > 0)
                    _buildTotalRow(context, l10n.discount, (-currentSale.discountAmount) / 100.0, business?.currency ?? 'TZS', isDiscount: true),

                  const SizedBox(height: AppSpacing.m),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.grandTotal,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      Text(
                        CurrencyFormatter.format(currentSale.payableAmount / 100.0, currency: business?.currency ?? 'TZS'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: isCompleted ? AppColors.successText : AppColors.textPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.l),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: currentSale.paymentMethod.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                      border: Border.all(
                        color: currentSale.paymentMethod.color.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          currentSale.paymentMethod.icon,
                          size: 18,
                          color: currentSale.paymentMethod.color,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          currentSale.paymentMethod.displayName.toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: currentSale.paymentMethod.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: AppSpacing.xxl),

            // Actions
            if (isCompleted)
              PrimaryButton(
                onPressed: () async {
                  final businessName = business?.name ?? 'FalconBusiness';
                  final currency = business?.currency ?? 'TZS';
                  final lang = ref.read(languageProvider);

                  try {
                    final bytes = await PdfService.generateReceipt(
                      currentSale,
                      businessName,
                      currency,
                      language: lang,
                    );

                    final filename = 'Receipt_${DateTime.now().millisecondsSinceEpoch}.pdf';
                    await PdfService.sharePdf(bytes, filename);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Imeshindwa kutengeneza risiti: $e'),
                          backgroundColor: AppColors.dangerText,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Iconsax.share_copy, color: AppColors.navy),
                label: l10n.shareReceipt,
              ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: AppSpacing.m),

            SecondaryButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              label: isCompleted ? l10n.newSale : l10n.goBack,
              icon: Icon(isCompleted ? Iconsax.add_square_copy : Iconsax.arrow_left_2_copy, color: AppColors.navy),
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, String label, double amount, String currency, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
          Text(
            CurrencyFormatter.format(amount, currency: currency),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDiscount ? AppColors.dangerText : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}



