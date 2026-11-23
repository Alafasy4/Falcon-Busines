import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/sync_pill.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../inventory/presentation/providers/inventory_provider.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../../customers/presentation/widgets/add_customer_dialog.dart';
import '../../../inventory/presentation/widgets/scan/barcode_scanner_dialog.dart';
import '../providers/cart_provider.dart';
import 'checkout_page.dart';

class PosPage extends ConsumerStatefulWidget {
  const PosPage({super.key});

  @override
  ConsumerState<PosPage> createState() => _PosPageState();
}

class _PosPageState extends ConsumerState<PosPage> {
  final TextEditingController _searchController = TextEditingController();
  int _saleTypeIndex = 0; // 0 for Rejareja, 1 for Jumla

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCustomerPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _CustomerPickerSheet(),
    );
  }

  Future<void> _scanBarcode() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const BarcodeScannerDialog(),
    );

    if (result != null && result.isNotEmpty) {
      _searchController.text = result;
      ref.read(productSearchQueryProvider.notifier).updateQuery(result);
      _processBarcodeResult();
    }
  }

  void _processBarcodeResult() {
    final products = ref.read(filteredProductsProvider).value;
    if (products != null && products.length == 1) {
      final product = products.first;
      if (product.stockQuantity > 0) {
        ref.read(cartProvider.notifier).addProduct(product);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} imeongezwa'),
            backgroundColor: AppColors.navy,
            duration: const Duration(milliseconds: 500),
          ),
        );
        _searchController.clear();
        ref.read(productSearchQueryProvider.notifier).clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(filteredProductsProvider);
    final cartCount = ref.watch(cartCountProvider);
    final cartTotal = ref.watch(cartTotalProvider);
    final selectedCustomer = ref.watch(selectedCustomerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: 'Mauzo mapya',
        trailing: const SyncPill(),
        bottom: AppSearchBar(
          controller: _searchController,
          hintText: 'Tafuta bidhaa au jina',
          onScanPressed: _scanBarcode,
          onChanged: (val) {
            ref.read(productSearchQueryProvider.notifier).updateQuery(val);
          },
        ),
        bottomHeight: 60,
      ),
      body: Column(
        children: [
          // Row: Customer and Toggle
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _showCustomerPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.user_copy, size: 16, color: AppColors.navy),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedCustomer != null 
                                  ? 'Mteja: ${selectedCustomer.name}'
                                  : 'Chagua Mteja',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                AppSegmentedControl(
                  children: const ['Rejareja', 'Jumla'],
                  selectedIndex: _saleTypeIndex,
                  onValueChanged: (val) => setState(() => _saleTypeIndex = val),
                ),
              ],
            ),
          ),

          // Product List
          Expanded(
            child: productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Iconsax.box_copy, size: 64, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        const Text(
                          'Bado hujaongeza bidhaa. Anza hapa',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: 'Ongeza Bidhaa',
                          onPressed: () {}, // Navigate to add product
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final isLowStock = product.stockQuantity <= product.lowStockThreshold;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.m),
                      child: AppCard(
                        onTap: () {
                          if (product.stockQuantity > 0) {
                            ref.read(cartProvider.notifier).addProduct(product);
                            HapticFeedback.lightImpact();
                          }
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.avatarBg,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                              ),
                              child: const Icon(Iconsax.box_copy, color: AppColors.navy),
                            ),
                            const SizedBox(width: AppSpacing.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Stoo: ${product.stockQuantity.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.format(product.sellingPrice),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navy,
                                  ),
                                ),
                                if (isLowStock)
                                  const StatusChip(
                                    label: 'Kidogo',
                                    variant: StatusVariant.warning,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Hitilafu: $e')),
            ),
          ),
        ],
      ),
      bottomNavigationBar: cartCount > 0
          ? Container(
              padding: const EdgeInsets.all(AppSpacing.l),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jumla ($cartCount bidhaa)',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(cartTotal / 100.0),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.l),
                    Expanded(
                      flex: 1,
                      child: PrimaryButton(
                        label: 'Lipa sasa',
                        height: 52,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CheckoutPage()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _CustomerPickerSheet extends ConsumerWidget {
  const _CustomerPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chagua Mteja',
                style: TextStyle(
                  fontSize: 22,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                icon: const Icon(Iconsax.user_add_copy, color: AppColors.navy),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddCustomerDialog(),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                if (customers.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.user_copy, size: 48, color: AppColors.textMuted),
                        SizedBox(height: 16),
                        Text(
                          'Hakuna wateja. Ongeza mteja mpya.',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: customers.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    return AppCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () {
                        ref.read(selectedCustomerProvider.notifier).selectAt(customer);
                        Navigator.pop(context);
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.avatarBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Iconsax.user_copy, color: AppColors.navy, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (customer.phone != null)
                                  Text(
                                    customer.phone!,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Iconsax.arrow_right_3_copy, size: 16, color: AppColors.textMuted),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Hitilafu: $e', style: const TextStyle(color: AppColors.dangerText))),
            ),
          ),
        ],
      ),
    );
  }
}



