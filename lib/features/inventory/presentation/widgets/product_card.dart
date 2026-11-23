import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final String currency;
  final VoidCallback? onTap;
  final int index;

  const ProductCard({
    super.key,
    required this.product,
    this.currency = 'TZS',
    this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.stockQuantity <= product.lowStockThreshold;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.l),
      radius: AppSpacing.radiusL,
      hasShadow: false,
      child: Row(
        children: [
          // Visual Indicator & Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.avatarBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusM),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (product.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                    child: Image.network(
                      product.imageUrl!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Iconsax.box_copy,
                        color: AppColors.navy,
                        size: 22,
                      ),
                    ),
                  )
                else
                  Icon(
                    Iconsax.box_copy,
                    color: isLowStock ? AppColors.dangerText : AppColors.navy,
                    size: 22,
                  ),
                if (isLowStock)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: RepaintBoundary(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.dangerText,
                          shape: BoxShape.circle,
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                       .scale(duration: 800.ms, curve: Curves.easeInOut)
                       .then()
                       .scale(duration: 800.ms, curve: Curves.easeInOut),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.l),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      product.sku ?? 'Hakuna SKU',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isLowStock ? AppColors.dangerBg : AppColors.successBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${product.stockQuantity.toInt()} baki',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isLowStock ? AppColors.dangerText : AppColors.successText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Pricing
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(product.sellingPrice, currency: currency),
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const Icon(Iconsax.arrow_right_3_copy, size: 14, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
    ).animate()
     .fadeIn(duration: 300.ms, delay: (index * 40).ms);
  }
}


