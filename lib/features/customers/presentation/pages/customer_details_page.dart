import '../../../../core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../../sales/presentation/providers/sales_provider.dart';
import '../../../sales/domain/models/sale.dart';
import '../providers/customer_provider.dart';
import '../widgets/record_payment_dialog.dart';
import '../../domain/models/customer.dart';

class CustomerDetailsPage extends ConsumerStatefulWidget {
  final String customerId;

  const CustomerDetailsPage({super.key, required this.customerId});

  @override
  ConsumerState<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends ConsumerState<CustomerDetailsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);
    final salesAsync = ref.watch(salesHistoryProvider);
    final paymentsAsync = ref.watch(debtPaymentsProvider(widget.customerId));
    final business = ref.watch(tenantBusinessProvider).value;

    return customersAsync.when(
      data: (customers) {
        final customer = customers.firstWhere(
          (c) => c.id == widget.customerId,
          orElse: () => Customer(
            id: '',
            businessId: '',
            name: 'Mteja',
            createdAt: DateTime.now(),
          ),
        );

        final customerSales = salesAsync.maybeWhen(
          data: (sales) => sales.where((s) => s.customerId == widget.customerId).toList(),
          orElse: () => [],
        );

        final totalSpent = customerSales.fold(0.0, (sum, s) => sum + s.payableAmount);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: 120.0,
                floating: false,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: AppColors.background,
                elevation: 0,
                leading: Center(
                  child: IconButton(
                    icon: const Icon(Iconsax.arrow_left_2_copy, color: AppColors.textPrimary, size: 20),
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 64, bottom: 16),
                  centerTitle: false,
                  title: Text(
                    'Maelezo ya Mteja',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: _buildProfileHeader(customer),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabDelegate(
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'Mauzo'),
                      Tab(text: 'Malipo'),
                    ],
                    labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5),
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textMuted,
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    dividerColor: Colors.transparent,
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildFinanceCard(
                            'Manunuzi',
                            CurrencyFormatter.format(totalSpent / 100.0, currency: business?.currency ?? 'TZS'),
                            AppColors.primary,
                            Iconsax.shopping_cart_copy,
                          ),
                          const SizedBox(width: 12),
                          _buildFinanceCard(
                            'Deni la Sasa',
                            CurrencyFormatter.format(customer.debtAmount, currency: business?.currency ?? 'TZS'),
                            customer.debtAmount > 0 ? AppColors.error : AppColors.success,
                            Iconsax.wallet_3_copy,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Hatua za Haraka'),
                      const SizedBox(height: 12),
                      _buildActionButtons(context, customer),
                      const SizedBox(height: 40),
                      _buildSectionHeader('Historia ya Mauzo'),
                      const SizedBox(height: 12),
                      if (customerSales.isEmpty)
                        _buildEmptyHistory('Hakuna historia ya mauzo bado.')
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: customerSales.length,
                          itemBuilder: (context, index) {
                            final sale = customerSales[index];
                            return _SaleListTile(sale: sale, business: business);
                          },
                        ),
                    ],
                  ),
                ),

                paymentsAsync.when(
                  data: (payments) {
                    if (payments.isEmpty) {
                      return _buildEmptyHistory('Hakuna historia ya malipo bado.');
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: payments.length,
                      itemBuilder: (context, index) {
                        final payment = payments[index];
                        return _PaymentListTile(payment: payment, business: business);
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Hitilafu kupakia malipo: $e', style: const TextStyle(color: AppColors.error))),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Hitilafu: $e'))),
    );
  }

  Widget _buildProfileHeader(dynamic customer) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      radius: 24,
      borderWidth: 1,
      borderColor: AppColors.border.withValues(alpha: 0.6),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Iconsax.call_copy, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 8),
                    Text(
                      customer.phone ?? 'Hana namba ya simu',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(20),
        radius: 20,
        borderWidth: 1,
        borderColor: AppColors.border.withValues(alpha: 0.6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.money(
                AppTextStyles.titleLarge.copyWith(color: color, fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.labelMedium.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        fontSize: 11,
      ),
    );
  }

  Widget _buildEmptyHistory(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Iconsax.document_text_copy, size: 48, color: AppColors.textMuted.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Customer customer) {
    return Row(
      children: [
        _ActionButton(
          icon: Iconsax.call_copy,
          label: 'Piga Simu',
          onTap: () {},
        ),
        const SizedBox(width: 12),
        _ActionButton(
          icon: Iconsax.money_send_copy,
          label: 'Lipa Deni',
          color: AppColors.primary,
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => RecordPaymentDialog(customer: customer),
            );
          },
        ),
        const SizedBox(width: 12),
        _ActionButton(
          icon: Iconsax.sms_copy,
          label: 'Sms',
          onTap: () {},
        ),
      ],
    );
  }
}

class _SaleListTile extends StatelessWidget {
  final dynamic sale;
  final dynamic business;

  const _SaleListTile({required this.sale, required this.business});

  @override
  Widget build(BuildContext context) {
    final saleObj = sale as Sale;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      radius: 16,
      borderWidth: 1,
      borderColor: AppColors.border.withValues(alpha: 0.4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: saleObj.paymentMethod.color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(saleObj.paymentMethod.icon, color: saleObj.paymentMethod.color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saleObj.paymentMethod.displayName,
                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  saleObj.createdAt.toString().split(' ')[0],
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(saleObj.payableAmount / 100.0, currency: business?.currency ?? 'TZS'),
            style: AppTextStyles.money(
              AppTextStyles.titleMedium.copyWith(
                color: saleObj.paymentMethod.color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentListTile extends StatelessWidget {
  final dynamic payment;
  final dynamic business;

  const _PaymentListTile({required this.payment, required this.business});

  @override
  Widget build(BuildContext context) {
    final method = payment.paymentMethod == 'mobile'
        ? PaymentMethod.mobileMoney
        : (payment.paymentMethod == 'card' ? PaymentMethod.card : PaymentMethod.cash);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      radius: 16,
      borderWidth: 1,
      borderColor: AppColors.border.withValues(alpha: 0.4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: method.color.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(method.icon, color: method.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CurrencyFormatter.format(payment.amount, currency: business?.currency ?? 'TZS'),
                  style: AppTextStyles.money(
                    AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${method.displayName} • ${payment.createdAt.toString().split(' ')[0]}',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (payment.note != null)
            const Icon(Iconsax.note_copy, color: AppColors.textMuted, size: 18),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = color == AppColors.primary;

    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        radius: 16,
        backgroundColor: isPrimary ? AppColors.primary : AppColors.surface,
        borderWidth: isPrimary ? 0 : 1,
        borderColor: AppColors.border.withValues(alpha: 0.6),
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, color: isPrimary ? Colors.white : AppColors.primary, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isPrimary ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverTabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabDelegate oldDelegate) => false;
}




