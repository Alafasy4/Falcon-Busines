import 'package:falcon_business/core/services/connectivity_service.dart';
import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_avatar.dart';
import 'package:falcon_business/core/widgets/sync_pill.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class DashboardHeader extends ConsumerWidget {
  final String businessName;

  const DashboardHeader({
    super.key,
    required this.businessName,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Habari za asubuhi';
    if (hour < 17) return 'Habari za mchana';
    return 'Habari za jioni';
  }

  void _showBusinessSwitcher(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> memberships,
    String? currentBusinessId,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXL)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Badili Biashara',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ...memberships.map((m) {
                final business = m['businesses'] as Map<String, dynamic>;
                final id = m['business_id'] as String;
                final isSelected = id == currentBusinessId;
                final name = business['name'] as String;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: AppAvatar(name: name),
                  title: Text(
                    name,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.navy : AppColors.textPrimary,
                    ),
                  ),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.amber) : null,
                  onTap: () {
                    ref.read(selectedBusinessIdProvider.notifier).set(id);
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipsAsync = ref.watch(userBusinessesMembershipProvider);
    final selectedBusinessId = ref.watch(selectedBusinessIdProvider);
    final connectivity = ref.watch(connectivityProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Avatar
            AppAvatar(
              name: businessName,
              size: 44,
              backgroundColor: const Color(0xFFE8EEF5),
              textColor: AppColors.navy,
            ),
            const SizedBox(width: 12),
            // Greeting and Shop Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(
                      color: Color(0xFFB8C7D9),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  GestureDetector(
                    onTap: membershipsAsync.maybeWhen(
                      data: (memberships) => memberships.length > 1
                          ? () => _showBusinessSwitcher(context, ref, memberships, selectedBusinessId)
                          : null,
                      orElse: () => null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            businessName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down, color: AppColors.amber, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Actions
            _HeaderIcon(
              icon: Iconsax.notification_copy,
              semanticsLabel: 'Arifa',
              onTap: () {},
            ),
            const SizedBox(width: 8),
            _HeaderIcon(
              icon: Iconsax.setting_2_copy,
              semanticsLabel: 'Mipangilio',
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SyncPill(
          isOnline: connectivity != ConnectivityStatus.isDisconnected,
        ),
      ],
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onTap;

  const _HeaderIcon({
    required this.icon,
    required this.semanticsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}


