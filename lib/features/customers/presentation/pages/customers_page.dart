import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:falcon_business/core/widgets/app_header.dart';
import 'package:falcon_business/core/widgets/app_avatar.dart';
import 'package:falcon_business/core/widgets/app_search_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../providers/customer_provider.dart';
import '../widgets/add_customer_dialog.dart';

class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});

  void _showAddCustomerDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddCustomerDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(filteredCustomersProvider);
    final totalDebt = ref.watch(totalDebtProvider);
    final business = ref.watch(tenantBusinessProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              title: 'Wateja & Madeni',
              isHero: true,
              bottom: _buildSummaryCard(
                context,
                title: 'Jumla ya Madeni',
                value: CurrencyFormatter.format(totalDebt,
                    currency: business?.currency ?? 'TZS'),
                color: AppColors.amber,
                icon: Iconsax.wallet_3_copy,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: AppSearchBar(
                hintText: 'Tafuta mteja...',
                onChanged: (val) => ref.read(customerSearchQueryProvider.notifier).setQuery(val),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.m)),

          // Customer List
          customersAsync.when(
            data: (customers) {
              if (customers.isEmpty) {
                return SliverFillRemaining(
                  child: _buildEmptyState(),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final customer = customers[index];
                      return _CustomerListTile(customer: customer, business: business);
                    },
                    childCount: customers.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppColors.navy))),
            error: (e, st) => SliverFillRemaining(child: Center(child: Text('Hitilafu: $e'))),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCustomerDialog(context),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusM)),
        child: const Icon(Iconsax.user_add_copy, size: 24),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      radius: AppSpacing.radiusL,
      hasShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: AppSpacing.m),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.user_tag_copy, size: 64, color: AppColors.textMuted.withValues(alpha: 0.2)),
          const SizedBox(height: AppSpacing.l),
          const Text(
            'Hakuna wateja waliopatikana',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: AppSpacing.s),
          const Text(
            'Bonyeza kitufe cha chini kuongeza mteja.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _CustomerListTile extends StatelessWidget {
  final dynamic customer;
  final dynamic business;

  const _CustomerListTile({required this.customer, required this.business});

  @override
  Widget build(BuildContext context) {
    final hasDebt = customer.debtAmount > 0;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.m),
      radius: AppSpacing.radiusM,
      onTap: () {
        context.push('/customers/${customer.id}');
      },
      child: Row(
        children: [
          AppAvatar(name: customer.name, size: 48),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Iconsax.call_copy, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      customer.phone ?? 'Hana namba',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasDebt)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                  ),
                  child: const Text(
                    'DAIWA',
                    style: TextStyle(
                      color: AppColors.dangerText,
                      fontWeight: FontWeight.w800,
                      fontSize: 9,
                    ),
                  ),
                ),
              Text(
                CurrencyFormatter.format(customer.debtAmount,
                    currency: business?.currency ?? 'TZS'),
                style: TextStyle(
                  color: hasDebt ? AppColors.dangerText : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}






