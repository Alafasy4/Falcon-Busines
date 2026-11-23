import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';

import 'package:falcon_business/core/services/connectivity_service.dart';
import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_header.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/utils/currency_formatter.dart';

import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import 'package:falcon_business/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:falcon_business/features/inventory/presentation/widgets/product_card.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_credit_summary.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_recent_sales.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_sales_overview.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_setup_guide.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_summary_card.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_cash_flow_chart.dart';
import 'package:falcon_business/features/dashboard/presentation/widgets/dashboard_low_stock_alert.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/reports/presentation/providers/reports_provider.dart';
import '../widgets/dashboard_quick_action.dart';

final isMasterDashboardProvider = NotifierProvider<IsMasterDashboardNotifier, bool>(IsMasterDashboardNotifier.new);

class IsMasterDashboardNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  void set(bool val) => state = val;
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessAsync = ref.watch(tenantBusinessProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final connectivity = ref.watch(connectivityProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: businessAsync.when(
        data: (business) {
          final businessName = business?.name ?? 'Falcon Business';
          final currency = business?.currency ?? 'TZS';

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dailySalesTotalProvider);
              ref.invalidate(reportSummaryProvider);
              ref.invalidate(masterReportSummaryProvider);
              ref.invalidate(inventoryValueProvider);
              ref.invalidate(productsProvider);
            },
            backgroundColor: AppColors.surface,
            color: AppColors.navy,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AppHeader(
                        title: businessName,
                        isHero: true,
                        bottom: DashboardHeader(businessName: businessName),
                      ),
                      Positioned(
                        bottom: -44,
                        left: AppSpacing.l,
                        right: AppSpacing.l,
                        child: _DashboardSummaryRow(isAdmin: isAdmin, currency: currency),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 60)),

                if (connectivity == ConnectivityStatus.isDisconnected)
                  SliverToBoxAdapter(child: _buildConnectivityWarning()),

                // Quick Actions
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  sliver: SliverToBoxAdapter(
                    child: _buildQuickActions(context),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),

                // Main Content
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const DashboardLowStockAlert(),
                      const DashboardSetupGuide(),

                      _buildSectionHeader(
                        title: 'Bidhaa za Hivi Karibuni',
                        onAction: () => context.push('/inventory'),
                        actionLabel: 'Zote',
                      ),
                      const SizedBox(height: AppSpacing.s),
                      _buildRecentProductsList(ref, currency, context),

                      const SizedBox(height: AppSpacing.xl),
                      const DashboardSalesOverview(),

                      const SizedBox(height: AppSpacing.xl),
                      if (isAdmin) ...[
                        const DashboardCashFlowChart(),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      const DashboardCreditSummary(),
                      const SizedBox(height: AppSpacing.xl),
                      const DashboardRecentSales(),
                      const SizedBox(height: 48),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: CircularProgressIndicator(
              color: AppColors.navy,
              strokeWidth: 3,
            ),
          ),
        ),
        error: (error, stack) => Center(child: Text('Error: $error', style: const TextStyle(color: AppColors.dangerText))),
      ),
    );
  }

  Widget _buildConnectivityWarning() {
    return Container(
      width: double.infinity,
      color: AppColors.amber,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s, horizontal: AppSpacing.l),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.flash_copy, size: 16, color: Colors.white),
          SizedBox(width: AppSpacing.s),
          Text(
            'Mode ya Nje ya Mtandao Iwashwa',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        DashboardQuickAction(
          icon: Iconsax.add_square_copy,
          label: 'UZA',
          color: AppColors.navy,
          onTap: () => context.push('/pos'),
        ),
        DashboardQuickAction(
          icon: Iconsax.receipt_2_1_copy,
          label: 'ODA',
          color: AppColors.navy,
          onTap: () => context.push('/merchant-orders'),
        ),
        DashboardQuickAction(
          icon: Iconsax.user_tag_copy,
          label: 'WATEJA',
          color: AppColors.navy,
          onTap: () => context.push('/customers'),
        ),
        DashboardQuickAction(
          icon: Iconsax.shop_copy,
          label: 'SOKONI',
          color: AppColors.navy,
          onTap: () => context.push('/marketplace'),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onAction,
    required String actionLabel,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(foregroundColor: AppColors.navy),
          child: Row(
            children: [
              Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 4),
              const Icon(Iconsax.arrow_right_3_copy, size: 14),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentProductsList(WidgetRef ref, String currency, BuildContext context) {
    return ref.watch(productsProvider).when(
      data: (products) {
        if (products.isEmpty) {
          return const AppCard(
            child: Center(
              child: Text('Hakuna bidhaa zilizoongezwa bado.', style: TextStyle(color: AppColors.textMuted)),
            ),
          );
        }
        return Column(
          children: products
              .take(3)
              .map((product) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: ProductCard(
                      product: product,
                      currency: currency,
                      onTap: () => context.push('/inventory/${product.id}'),
                    ),
                  ))
              .toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: CircularProgressIndicator(
            color: AppColors.navy,
            strokeWidth: 2,
          ),
        ),
      ),
      error: (e, _) => const Text('Imeshindwa kupakia bidhaa'),
    );
  }
}

class _DashboardSummaryRow extends ConsumerWidget {
  final bool isAdmin;
  final String currency;

  const _DashboardSummaryRow({required this.isAdmin, required this.currency});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMaster = ref.watch(isMasterDashboardProvider);
    final summaryAsync = ref.watch(isMaster ? masterReportSummaryProvider : reportSummaryProvider);

    return Row(
      children: [
        if (isAdmin)
          Expanded(
            child: DashboardSummaryCard(
              title: "Mauzo ya Leo",
              icon: Iconsax.chart_2_copy,
              color: AppColors.navy,
              value: summaryAsync.when(
                data: (summary) {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final todayData = summary.dailyData.where((d) => d.date.isAtSameMomentAs(today)).firstOrNull;
                  return CurrencyFormatter.formatCompact(todayData?.sales ?? 0, currency: currency);
                },
                loading: () => '...',
                error: (err, stack) => '0',
              ),
              percentage: summaryAsync.when(
                data: (summary) => '${summary.growth.toStringAsFixed(1)}%',
                loading: () => null,
                error: (err, stack) => null,
              ),
              isPositive: (summaryAsync.value?.growth ?? 0) >= 0,
            ),
          ),
        if (isAdmin) const SizedBox(width: AppSpacing.m),
        Expanded(
          child: DashboardSummaryCard(
            title: 'Oda Active',
            icon: Iconsax.box_copy,
            color: AppColors.amber,
            value: summaryAsync.when(
              data: (summary) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final todayData = summary.dailyData.where((d) => d.date.isAtSameMomentAs(today)).firstOrNull;
                return (todayData?.orders ?? 0).toString();
              },
              loading: () => '...',
              error: (err, stack) => '0',
            ),
          ),
        ),
      ],
    );
  }
}


