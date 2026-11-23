import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

class DashboardSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? percentage;
  final bool isPositive;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;

  const DashboardSummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.percentage,
    this.isPositive = true,
    this.onTap,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = color ?? AppColors.navy;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.l),
      radius: AppSpacing.radiusL,
      hasShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                ),
                child: Icon(
                  icon ?? Icons.analytics_outlined,
                  size: 20,
                  color: accentColor,
                ),
              ),
              if (percentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPositive ? AppColors.successBg : AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                  ),
                  child: Text(
                    percentage!,
                    style: TextStyle(
                      color: isPositive ? AppColors.successText : AppColors.dangerText,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.navy,
                fontSize: 22,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


