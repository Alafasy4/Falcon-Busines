import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/utils/currency_formatter.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../providers/inventory_provider.dart';
import '../providers/stock_provider.dart';
import '../../domain/models/stock_movement.dart';

class ProductDetailPage extends ConsumerWidget {
  final String productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final businessAsync = ref.watch(tenantBusinessProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final currency = businessAsync.value?.currency ?? 'TZS';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: productsAsync.when(
        data: (products) {
          final product = products.firstWhere(
            (p) => p.id == productId,
            orElse: () => throw Exception('Bidhaa haikupatikana'),
          );

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Cinematic Header
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.background,
                leading: Center(
                  child: IconButton(
                    icon: const Icon(Iconsax.arrow_left_2_copy, color: AppColors.navy, size: 20),
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ),
                actions: [
                  if (isAdmin)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: IconButton(
                        icon: const Icon(Iconsax.edit_2_copy, color: AppColors.navy, size: 20),
                        onPressed: () => context.push('/inventory/$productId/edit', extra: product),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glow Background
                      Positioned(
                        top: 40,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.amber.withValues(alpha: 0.1),
                                blurRadius: 100,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 60),
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                              border: Border.all(
                                color: AppColors.border.withValues(alpha: 0.5),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Iconsax.box_copy,
                              size: 48,
                              color: product.stockQuantity <= product.lowStockThreshold
                                  ? Colors.red
                                  : AppColors.amber,
                            ),
                          ).animate().scale(duration: 600.ms, curve: Curves.fastOutSlowIn),
                          const SizedBox(height: 24),
                          Text(
                            product.name,
                            style: AppTextStyles.h2.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(delay: 200.ms),
                          const SizedBox(height: 12),
                          _buildStatusBadge(product.isActive),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Metrics Card
                      AppCard(
                        radius: AppSpacing.radiusL,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              'Bei ya Kuuza',
                              CurrencyFormatter.format(product.sellingPrice, currency: currency),
                              valueStyle: AppTextStyles.h2.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w900,
                                ),
                            ),
                            const Divider(height: 40, color: AppColors.border),
                            _buildInfoRow(
                              'Bei ya Kununua',
                              CurrencyFormatter.format(product.costPrice, currency: currency),
                              valueStyle: AppTextStyles.subtitle.copyWith(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                            ),
                            const Divider(height: 40, color: AppColors.border),
                            _buildInfoRow(
                              'Kiasi Kilichopo',
                              '${product.stockQuantity.toInt()} Pcs',
                              valueStyle: AppTextStyles.subtitle.copyWith(
                                color: product.stockQuantity <= product.lowStockThreshold
                                    ? Colors.red
                                    : Colors.green,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 32),

                      // Actions Grid
                      if (isAdmin)
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                label: 'Stock In/Out',
                                icon: Iconsax.refresh_2,
                                color: AppColors.amber,
                                onTap: () => context.push('/inventory/$productId/adjust-stock', extra: product),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildActionCard(
                                label: 'Barcode',
                                icon: Iconsax.barcode_copy,
                                color: AppColors.navy,
                                onTap: () {}, // Future: Show barcode modal
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 400.ms),

                      const SizedBox(height: 32),

                      // History Section
                      _buildSectionHeader('Historia ya Stoki'),
                      _buildStockHistory(ref, productId, isAdmin)
                          .animate().fadeIn(delay: 500.ms),

                      const SizedBox(height: 32),

                      // Details Section
                      _buildSectionHeader('Utambulisho'),
                      AppCard(
                        radius: AppSpacing.radiusL,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            _buildInfoRow('SKU', product.sku ?? '—'),
                            const Divider(height: 32, color: AppColors.border),
                            _buildInfoRow('Barcode', product.barcode ?? '—'),
                          ],
                        ),
                      ).animate().fadeIn(delay: 600.ms),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Hitilafu: $error')),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {TextStyle? valueStyle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
        Text(
          value,
          style: valueStyle ?? AppTextStyles.subtitle.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 24),
      radius: AppSpacing.radiusL,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    final statusColor = isActive ? Colors.green : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isActive ? 'INAUZWA' : 'HAIUZWI',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w900,
              color: statusColor,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockHistory(WidgetRef ref, String productId, bool isAdmin) {
    final historyAsync = ref.watch(stockMovementsProvider(productId));

    return historyAsync.when(
      data: (movements) {
        if (movements.isEmpty) {
          return const AppCard(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Hakuna historia ya stock bado')),
          );
        }

        return AppCard(
          padding: const EdgeInsets.all(20),
          radius: AppSpacing.radiusL,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: movements.length > 5 ? 5 : movements.length,
            separatorBuilder: (context, index) => const Divider(height: 32, color: AppColors.border),
            itemBuilder: (context, index) {
              final move = movements[index];
              final isAddition = move.type == StockMovementType.addition;
              final isReduction = move.type == StockMovementType.reduction;
              final moveColor = isAddition
                  ? Colors.green
                  : isReduction
                      ? Colors.red
                      : AppColors.amber;

              return Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: moveColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isAddition
                          ? Iconsax.add_circle_copy
                          : isReduction
                              ? Iconsax.minus_cirlce_copy
                              : Iconsax.refresh_copy,
                      size: 20,
                      color: moveColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          move.reason ?? 'Marekebisho',
                          style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${move.createdAt.day}/${move.createdAt.month}/${move.createdAt.year}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isAddition ? "+" : isReduction ? "-" : ""}${move.quantity.toInt()}',
                    style: AppTextStyles.subtitle.copyWith(
                      fontWeight: FontWeight.w900,
                      color: moveColor,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Text('Hitilafu: $e'),
    );
  }
}



