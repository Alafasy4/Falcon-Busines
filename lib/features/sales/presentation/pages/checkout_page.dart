import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../providers/cart_provider.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../../customers/domain/models/customer.dart';
import '../../../customers/presentation/widgets/add_customer_dialog.dart';

import '../../domain/models/sale.dart';
import '../../domain/models/sale_item.dart';
import '../providers/sales_provider.dart';
import '../widgets/printing/printer_setup_dialog.dart';
import '../../data/services/printer_service.dart';
import '../../../../providers/auth/auth_provider.dart';
import '../../../../services/payments/payment_service.dart';
import '../widgets/payment_method_selector.dart';
import 'receipt_page.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final TextEditingController _receivedController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  String _selectedMethod = 'cash';
  bool _isLoading = false;
  String? _phoneError;

  void _validatePhone(String value) {
    if (_selectedMethod != 'mobile') {
      setState(() => _phoneError = null);
      return;
    }

    // Tanzania Phone Regex: Inaanza na 0, 255, au +255 ikifuatiwa na 6 au 7, kisha tarakimu 8
    final regex = RegExp(r'^(\+255|255|0)[67]\d{8}$');
    if (value.isEmpty) {
      setState(() => _phoneError = 'Tafadhali weka namba ya simu');
    } else if (!regex.hasMatch(value.trim())) {
      setState(() => _phoneError = 'Namba siyo sahihi (mf. 07XXXXXXXX)');
    } else {
      setState(() => _phoneError = null);
    }
  }

  @override
  void initState() {
    super.initState();
    // Pre-fill phone number if customer is selected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final customer = ref.read(selectedCustomerProvider);
      if (customer?.phone != null) {
        _phoneController.text = customer!.phone!;
      }
    });
  }

  @override
  void dispose() {
    _receivedController.dispose();
    _phoneController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final business = ref.watch(tenantBusinessProvider).value;

    final discountRaw = double.tryParse(_discountController.text) ?? 0.0;
    final discount = (discountRaw * 100).round();
    final total = subtotal - discount;

    final receivedRaw = double.tryParse(_receivedController.text) ?? 0.0;
    final received = (receivedRaw * 100).round();
    final change = (received > total && total > 0) ? received - total : 0;
    final selectedCustomer = ref.watch(selectedCustomerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, size: 24, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Kamilisha Mauzo'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.printer_copy, color: Colors.white),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const PrinterSetupDialog(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Customer Selection Section
            _buildSectionHeader('MTEJA', Iconsax.user_add_copy),
            const SizedBox(height: AppSpacing.s),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.m),
              onTap: () async {
                final customer = await showModalBottomSheet<Customer>(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (context) => const _CustomerPickerSheet(),
                );
                if (customer != null) {
                  ref.read(selectedCustomerProvider.notifier).selectAt(customer);
                  _phoneController.text = customer.phone ?? '';
                }
              },
              child: Row(
                children: [
                  AppAvatar(
                    name: selectedCustomer?.name ?? '?',
                    size: 48,
                    backgroundColor: selectedCustomer != null ? AppColors.navy.withValues(alpha: 0.1) : AppColors.avatarBg,
                    textColor: selectedCustomer != null ? AppColors.navy : AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedCustomer?.name ?? 'Chagua Mteja',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: selectedCustomer != null ? FontWeight.bold : FontWeight.w500,
                            color: selectedCustomer != null ? AppColors.textPrimary : AppColors.textMuted,
                          ),
                        ),
                        if (selectedCustomer != null)
                          Text(
                            selectedCustomer.phone ?? 'Hana namba ya simu',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          )
                        else
                          Text(
                            'Tafuta au ongeza mteja mpya',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          ),
                      ],
                    ),
                  ),
                  if (selectedCustomer != null)
                    IconButton(
                      icon: const Icon(Iconsax.close_circle_copy, size: 20, color: AppColors.dangerText),
                      onPressed: () {
                        ref.read(selectedCustomerProvider.notifier).selectAt(null);
                        _phoneController.clear();
                      },
                    )
                  else
                    const Icon(Iconsax.arrow_right_3_copy, color: AppColors.textMuted, size: 18),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // 2. Order Summary Card
            _buildSectionHeader('MUHTASARI WA AGIZO', Iconsax.receipt_2_copy),
            const SizedBox(height: AppSpacing.s),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...cart.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.m),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${item.quantity} x ${CurrencyFormatter.format(item.product.sellingPrice, currency: business?.currency ?? 'TZS')}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(item.subtotal, currency: business?.currency ?? 'TZS'),
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      )),
                  const Divider(color: AppColors.border, height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jumla Ndogo',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                      ),
                      Text(
                        CurrencyFormatter.format(subtotal / 100.0, currency: business?.currency ?? 'TZS'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Punguzo',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                      Container(
                        width: 120,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _discountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                            hintText: '0',
                          ),
                          onChanged: (v) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                      border: Border.all(color: AppColors.navy.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'KIASI CHA KULIPA',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.navy,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(total > 0 ? total / 100.0 : 0, currency: business?.currency ?? 'TZS'),
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Payment Method Section
            PaymentMethodSelector(
              selectedMethod: _selectedMethod,
              hasCustomer: selectedCustomer != null,
              onMethodSelected: (method) {
                setState(() {
                  _selectedMethod = method;
                  if (method == 'mobile') {
                    _receivedController.text = (total / 100.0).toString();
                  } else if (method == 'credit') {
                    _receivedController.text = '0';
                  }
                });
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            // Input Section
            _buildSectionHeader(
              _selectedMethod == 'mobile' ? 'TAARIFA ZA MALIPO' : 'MALIPO',
              _selectedMethod == 'mobile' ? Iconsax.mobile_copy : Iconsax.wallet_3_copy,
            ),
            const SizedBox(height: AppSpacing.s),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                children: [
                  if (_selectedMethod == 'mobile') ...[
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Namba ya Simu',
                        prefixIcon: const Icon(Iconsax.call_copy, color: AppColors.navy, size: 20),
                        hintText: '07XXXXXXXX',
                        errorText: _phoneError,
                      ),
                      onChanged: _validatePhone,
                    ),
                    const SizedBox(height: AppSpacing.l),
                  ],
                  Text(
                    'KIASI KILICHOPOKELEWA',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    controller: _receivedController,
                    keyboardType: TextInputType.number,
                    enabled: _selectedMethod != 'mobile',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixText: '${business?.currency ?? 'TZS'} ',
                      prefixStyle: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textMuted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                    ),
                    onChanged: (v) => setState(() {}),
                  ),
                  if (received > 0 && _selectedMethod != 'credit' && _selectedMethod != 'mobile') ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.m),
                      child: Divider(color: AppColors.border),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Chenji ya kurudisha', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted)),
                        Text(
                          CurrencyFormatter.format(change, currency: business?.currency ?? 'TZS'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: change >= 0 ? AppColors.successText : AppColors.dangerText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            PrimaryButton(
              label: _selectedMethod == 'mobile' ? 'Tuma Ombi la Malipo' : 'Kamilisha Mauzo',
              isLoading: _isLoading,
              icon: Icon(_selectedMethod == 'mobile' ? Iconsax.direct_send_copy : Iconsax.tick_square_copy, color: AppColors.navy),
              onPressed: (total > 0) ? () async {
                // 1. Validations
                if (received < total && selectedCustomer == null && _selectedMethod != 'mobile') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tafadhali chagua mteja ili kuweka deni la kiasi kilichobaki.'),
                      backgroundColor: AppColors.amber,
                    ),
                  );
                  return;
                }

                if (_selectedMethod == 'mobile' && (_phoneError != null || _phoneController.text.isEmpty)) {
                  setState(() => _phoneError = 'Weka namba sahihi ya simu');
                  return;
                }

                // 2. Check Connectivity
                final connectivityResult = await Connectivity().checkConnectivity();
                if (connectivityResult.contains(ConnectivityResult.none)) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Huna mtandao! Tafadhali washa data ili kukamilisha mauzo.'),
                      backgroundColor: AppColors.dangerText,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }

                final user = ref.read(currentUserProvider);
                if (business == null || user == null) return;

                setState(() => _isLoading = true);

                try {
                  if (_selectedMethod == 'mobile') {
                    final paymentService = ref.read(paymentServiceProvider);
                    final phone = _phoneController.text.trim();

                    final response = await paymentService.payWithMpesa(
                      phone: phone,
                      amount: total / 100.0,
                      reference: business.name,
                    );

                    if (!response.success) {
                      throw Exception(response.message);
                    }

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(response.message),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }

                  final sale = Sale(
                    id: '',
                    businessId: business.id,
                    userId: user.id,
                    customerId: selectedCustomer?.id,
                    totalAmount: subtotal,
                    discountAmount: discount,
                    payableAmount: total > 0 ? total : 0,
                    receivedAmount: _selectedMethod == 'mobile' ? total : received,
                    changeAmount: _selectedMethod == 'mobile' ? 0 : change,
                    paymentMethod: _selectedMethod == 'cash'
                        ? PaymentMethod.cash
                        : (_selectedMethod == 'mobile'
                            ? PaymentMethod.mobileMoney
                            : (_selectedMethod == 'card' ? PaymentMethod.card : PaymentMethod.credit)),
                    status: _selectedMethod == 'mobile' ? 'pending' : 'completed',
                    items: cart.map((item) => SaleItem(
                      productId: item.product.id,
                      productName: item.product.name,
                      quantity: item.quantity,
                      unitPrice: item.product.sellingPrice,
                      subtotal: item.subtotal,
                      buyingPrice: item.product.costPrice,
                      discountAmount: 0,
                    )).toList(),
                    createdAt: DateTime.now(),
                  );

                  final savedSale = await ref.read(salesHistoryProvider.notifier).addSale(sale);

                  ref.read(cartProvider.notifier).clear();
                  ref.read(selectedCustomerProvider.notifier).selectAt(null);

                  if (_selectedMethod != 'mobile') {
                    await PrinterService.printReceipt(
                      savedSale,
                      business.name,
                      business.currency,
                    );
                  }

                  if (!context.mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReceiptPage(sale: savedSale),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Kosa: ${e.toString().replaceAll('Exception:', '').trim()}'),
                      backgroundColor: AppColors.dangerText
                    ),
                  );
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              } : null,
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.xs),
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _CustomerPickerSheet extends ConsumerWidget {
  const _CustomerPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(filteredCustomersProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXL)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.m),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Chagua Mteja', style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Iconsax.close_square_copy),
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: TextField(
              onChanged: (val) => ref.read(customerSearchQueryProvider.notifier).setQuery(val),
              decoration: const InputDecoration(
                hintText: 'Tafuta kwa jina au namba...',
                prefixIcon: Icon(Iconsax.search_normal_copy, color: AppColors.navy, size: 20),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                  itemCount: customers.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s),
                        child: ListTile(
                          leading: Container(
                            height: 40,
                            width: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.navy,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Iconsax.add_copy, color: Colors.white, size: 20),
                          ),
                          title: Text('Ongeza Mteja Mpya', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.navy, fontWeight: FontWeight.bold)),
                          onTap: () {
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (context) => const AddCustomerDialog(),
                            );
                          },
                        ),
                      );
                    }
                    final customer = customers[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: ListTile(
                        leading: AppAvatar(
                          name: customer.name,
                          size: 40,
                        ),
                        title: Text(customer.name, style: Theme.of(context).textTheme.bodyLarge),
                        subtitle: Text(customer.phone ?? 'Hana namba', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
                        trailing: customer.debtAmount > 0
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  CurrencyFormatter.format(customer.debtAmount / 100.0, currency: 'TZS'),
                                  style: const TextStyle(color: AppColors.dangerText, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              )
                            : const Icon(Iconsax.arrow_right_3_copy, size: 16, color: AppColors.textMuted),
                        onTap: () => Navigator.pop(context, customer),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.navy)),
              error: (e, st) => Center(child: Text('Hitilafu: $e')),
            ),
          ),
        ],
      ),
    );
  }
}



