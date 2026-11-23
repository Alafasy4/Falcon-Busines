import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final bool hasShadow;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double? borderWidth;
  final Color? borderColor;
  final Clip? clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius,
    this.hasShadow = false,
    this.onTap,
    this.backgroundColor,
    this.borderWidth,
    this.borderColor,
    this.clipBehavior,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? AppSpacing.radiusL;
    
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(effectiveRadius),
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.10),
                  offset: const Offset(0, 6),
                  blurRadius: 20,
                ),
              ]
            : null,
      ),
      child: Material(
        color: backgroundColor ?? AppColors.surface,
        // Tunatumia Clip.none kama default ili kuruhusu ListTile kufanya kazi bila errors
        clipBehavior: clipBehavior ?? Clip.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(effectiveRadius),
          side: BorderSide(
            color: borderColor ?? AppColors.border,
            width: borderWidth ?? 1.0,
          ),
        ),
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                child: Padding(
                  padding: padding ?? const EdgeInsets.all(AppSpacing.l),
                  child: child,
                ),
              )
            : Padding(
                padding: padding ?? const EdgeInsets.all(AppSpacing.l),
                child: child,
              ),
      ),
    );
  }
}
