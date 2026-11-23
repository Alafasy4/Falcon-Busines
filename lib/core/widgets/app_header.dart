import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool isHero;
  final Widget? bottom;
  final double? bottomHeight;

  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.isHero = false,
    this.bottom,
    this.bottomHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: AppSpacing.l,
        right: AppSpacing.l,
        bottom: isHero ? 72 : 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.navy,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          subtitle!,
                          style: const TextStyle(
                            color: AppColors.headerSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              trailing,
            ].whereType<Widget>().toList(),
          ),
          if (bottom != null) ...[
            const SizedBox(height: AppSpacing.l),
            bottom!,
          ],
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        (isHero ? 72 : 20) + 60 + (bottomHeight ?? 0) + (subtitle != null ? 20 : 0),
      );
}
