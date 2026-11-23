import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/sales/presentation/widgets/sales_chart_view.dart';
import 'package:falcon_business/features/sales/presentation/providers/sales_provider.dart';
import '../../../../core/services/language_service.dart';
import '../providers/reports_provider.dart';
import '../widgets/expense_pie_chart.dart';
import '../../domain/models/expense.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportSummaryAsync = ref.watch(reportSummaryProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';
    final period = ref.watch(reportPeriodProvider);

    final isAdmin = ref.watch(isAdminProvider);
    final l10n = ref.watch(l10nProvider);

    if (!isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.reports),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Iconsax.lock_copy, size: 64, color: AppColors.navy.withValues(alpha: 0.2)),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.permissionRequired,
                  style: AppTextStyles.headlineLarge.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.noPermissionReport,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180.0,
            floating: false,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.navy,
            elevation: 0,
            leading: Center(
              child: IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.white, size: 20),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  padding: const EdgeInsets.all(10),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.navy,
                    ),
                  ),
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                ],
              ),
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              title: Text(
                '${l10n.reports} & Uchambuzi',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            actions: [
              reportSummaryAsync.when(
                data: (summary) => _HeaderActionButton(
                  icon: Iconsax.document_download_copy,
                  onTap: () async {
                    final businessName = business?.name ?? 'FalconBusiness Business';
                    final currency = business?.currency ?? 'TZS';
                    final lang = ref.read(languageProvider);
                    try {
                      final bytes = await PdfService.generateReport(
                        summary,
                        businessName,
                        currency,
                        period,
                        language: lang,
                      );
                      final filename =
                          'Report_${DateFormat('yyyyMMdd').format(period.start)}_${DateFormat('yyyyMMdd').format(period.end)}.pdf';
                      await PdfService.sharePdf(bytes, filename);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Imeshindwa kutengeneza ripoti: $e')),
                        );
                      }
                    }
                  },
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              _HeaderActionButton(
                icon: Iconsax.calendar_1_copy,
                onTap: () async {
                  final newRange = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now(),
                    initialDateRange: period,
                    builder: (context, child) => Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: AppColors.navy,
                          onPrimary: Colors.white,
                          surface: AppColors.surface,
                          onSurface: AppColors.textPrimary,
                        ),
                      ),
                      child: child!,
                    ),
                  );
                  if (newRange != null) {
                    ref.read(reportPeriodProvider.notifier).setRange(newRange);
                  }
                },
              ),
              const SizedBox(width: 12),
            ],
          ),
          SliverToBoxAdapter(
            child: reportSummaryAsync.when(
              data: (summary) => Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPeriodBadge(period),
                    const SizedBox(height: 24),
                    _buildMainProfitCard(summary, currency, l10n, context),
                    const SizedBox(height: 32),
                    _buildSectionHeader(context, l10n.keyIndicators),
                    _buildMetricsGrid(summary, currency, l10n, context),
                    const SizedBox(height: 40),
                    _buildSectionHeader(context, l10n.salesTrend),
                    _buildSalesTrend(ref, currency),
                    const SizedBox(height: 40),
                    _buildSectionHeader(context, l10n.salesAnalytics),
                    _buildProductAnalytics(summary, currency, l10n),
                    const SizedBox(height: 40),
                    _buildSectionHeader(context, l10n.dailyBreakdown),
                    _buildDailyBreakdown(summary, currency, l10n, ref, context),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 100),
                child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
              ),
              error: (e, _) => Center(child: Text('Hitilafu: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodBadge(DateTimeRange period) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.timer_1_copy, size: 16, color: AppColors.navy),
          const SizedBox(width: 10),
          Text(
            '${DateFormat('dd MMM').format(period.start)} - ${DateFormat('dd MMM yyyy').format(period.end)}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainProfitCard(dynamic summary, String currency, L10n l10n, BuildContext context) {
    final isProfit = summary.netProfit >= 0;
    return AppCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Text(
            isProfit ? l10n.netProfit.toUpperCase() : l10n.netLoss,
            style: AppTextStyles.labelLarge.copyWith(
              letterSpacing: 2.0,
              color: AppColors.textMuted.withValues(alpha: 0.6),
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            CurrencyFormatter.format(summary.netProfit, currency: currency),
            style: AppTextStyles.money(
              AppTextStyles.displayLarge.copyWith(
                color: isProfit ? AppColors.successText : AppColors.dangerText,
                fontWeight: FontWeight.w900,
                fontSize: 36,
                letterSpacing: -1,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(color: AppColors.border, thickness: 1),
          ),
          Row(
            children: [
              Expanded(
                child: _buildSimpleMetric(
                  context,
                  l10n.grossProfit.toUpperCase(),
                  CurrencyFormatter.formatCompact(summary.totalProfit, currency: currency),
                  AppColors.navy,
                  Iconsax.graph_copy,
                ),
              ),
              Container(width: 1, height: 45, color: AppColors.border),
              Expanded(
                child: _buildSimpleMetric(
                  context,
                  l10n.expenses.toUpperCase(),
                  CurrencyFormatter.formatCompact(summary.totalExpenses, currency: currency),
                  AppColors.dangerText,
                  Iconsax.receipt_item_copy,
                  onTap: () => context.push('/expenses'),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildSimpleMetric(BuildContext context, String label, String value, Color color, IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: AppColors.textMuted.withValues(alpha: 0.5)),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.money(
              AppTextStyles.titleLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 20),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w900,
          color: AppColors.textMuted.withValues(alpha: 0.6),
          letterSpacing: 1.5,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(dynamic summary, String currency, L10n l10n, BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _MetricCard(
          title: l10n.totalSales,
          value: CurrencyFormatter.formatCompact(summary.totalSales, currency: currency),
          icon: Iconsax.moneys_copy,
          color: AppColors.navy,
        ),
        _MetricCard(
          title: l10n.creditSales,
          value: CurrencyFormatter.formatCompact(summary.totalCreditSales, currency: currency),
          icon: Iconsax.wallet_3_copy,
          color: AppColors.amber,
        ),
        _MetricCard(
          title: l10n.orderCount,
          value: summary.totalOrders.toString(),
          icon: Iconsax.shopping_cart_copy,
          color: AppColors.navy,
        ),
        _MetricCard(
          title: l10n.costOfGoods,
          value: CurrencyFormatter.formatCompact(summary.totalCost, currency: currency),
          icon: Iconsax.box_copy,
          color: AppColors.textMuted,
        ),
      ],
    );
  }

  Widget _buildSalesTrend(WidgetRef ref, String currency) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: ref.watch(weeklySalesChartDataProvider).when(
        data: (data) {
          final doubleData = data.map((e) => MapEntry(e.key, e.value / 100.0)).toList();
          return SizedBox(
            height: 220,
            child: SalesChartView(data: doubleData, currency: currency),
          );
        },
        loading: () => const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => Text('Error: $e'),
      ),
    );
  }

  Widget _buildProductAnalytics(dynamic summary, String currency, L10n l10n) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: summary.salesByCategory.isEmpty
          ? Center(child: Text(l10n.noSalesYet))
          : ExpensePieChart(
              expenses: summary.salesByCategory.entries
                  .map((e) => Expense(
                        id: '',
                        businessId: '',
                        category: e.key,
                        amount: e.value,
                        createdAt: DateTime.now(),
                      ))
                  .toList(),
              currency: currency,
            ),
    );
  }

  Widget _buildDailyBreakdown(dynamic summary, String currency, L10n l10n, WidgetRef ref, BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: summary.dailyData.length,
        separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
        itemBuilder: (context, index) {
          final day = summary.dailyData.reversed.toList()[index];
          final lang = ref.watch(languageProvider);
          final locale = lang == AppLanguage.swahili ? 'sw' : 'en';

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.calendar_copy, color: AppColors.navy, size: 20),
            ),
            title: Text(
              DateFormat('EEEE, dd MMM', locale).format(day.date),
              style: AppTextStyles.titleMedium.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              '${l10n.orders} ${day.orders}',
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w500),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(day.sales, currency: currency),
                  style: AppTextStyles.money(
                    AppTextStyles.titleMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.profit}: ${CurrencyFormatter.formatCompact(day.profit, currency: currency)}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: day.profit >= 0 ? AppColors.successText : AppColors.dangerText,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          padding: const EdgeInsets.all(10),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.headlineSmall.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title.toUpperCase(),
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted.withValues(alpha: 0.6),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
