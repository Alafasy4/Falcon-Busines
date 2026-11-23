import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../providers/auth/auth_provider.dart';
import '../../../sales/presentation/providers/cart_provider.dart';
import '../../../orders/domain/models/order.dart';
import '../../../orders/domain/models/order_item.dart';
import '../../../orders/data/services/order_service.dart';
import '../../../../services/payments/payment_service.dart';
import '../../../../services/payments/payment_gateway.dart';

class MarketplaceCheckoutPage extends ConsumerStatefulWidget {
  const MarketplaceCheckoutPage({super.key});

  @override
  ConsumerState<MarketplaceCheckoutPage> createState() => _MarketplaceCheckoutPageState();
}

class _MarketplaceCheckoutPageState extends ConsumerState<MarketplaceCheckoutPage> {
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String _paymentMethod = 'cash'; // Default payment

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cartItems = ref.read(cartProvider);
    final totalAmount = ref.read(cartTotalProvider);
    final user = ref.read(currentUserProvider);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tafadhali ingia kwenye akaunti kwanza')),
      );
      return;
    }

    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weka anuani ya kufikishiwa bidhaa')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (cartItems.isEmpty) return;

      final businessId = cartItems.first.product.businessId;
      final orderRef = 'FalconBusiness-${DateTime.now().millisecondsSinceEpoch}';
      PaymentResponse? paymentResult;

      // Ikiwa ni M-Pesa au AzamPay, fanya malipo kwanza
      if (_paymentMethod == 'mpesa' || _paymentMethod == 'azampay') {
        if (_phoneController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tafadhali weka namba ya simu ya malipo')),
          );
          return;
        }

        final paymentService = ref.read(paymentServiceProvider);

        if (_paymentMethod == 'mpesa') {
          paymentResult = await paymentService.payWithMpesa(
            phone: _phoneController.text.trim(),
            amount: totalAmount.toDouble(), // Ondoa scaling ya 100 kwa kuwa bei sasa ni raw
            reference: orderRef,
          );
        } else {
          paymentResult = await paymentService.payWithAzamPay(
            phone: _phoneController.text.trim(),
            amount: totalAmount.toDouble(), // Ondoa scaling ya 100
            reference: orderRef,
          );
        }

        if (!paymentResult.success) {
          throw Exception(paymentResult.message);
        }
      }

      final order = Order(
        id: '',
        businessId: businessId,
        customerId: user.id,
        status: OrderStatus.pending,
        totalAmount: totalAmount,
        deliveryAddress: _addressController.text,
        paymentMethod: _paymentMethod,
        paymentStatus: 'pending',
        paymentRef: orderRef,
        items: cartItems
            .map((item) => OrderItem(
                  productId: item.product.id,
                  productName: item.product.name,
                  quantity: item.quantity,
                  unitPrice: item.product.sellingPrice,
                  subtotal: item.subtotal,
                ))
            .toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await OrderService.createOrder(order);

      // Safisha kapu baada ya oda kukamilika
      ref.read(cartProvider.notifier).clear();

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusL),
            ),
            title: const Icon(Icons.check_circle, color: AppColors.online, size: 60),
            content: const Text(
              'Oda yako imetumwa kwa muuzaji! Utajulishwa pindi itakapokubaliwa.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.navy),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text(
                  'SAWA',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imeshindwa kutuma oda: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final totalAmount = ref.watch(cartTotalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          'Kamilisha Oda',
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.navy),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Taarifa za Ufikishaji',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  children: [
                    TextField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: 'Anuani ya Ufikishaji (mf. Mlimani City, Dar)',
                        labelStyle: const TextStyle(color: AppColors.textMuted),
                        prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.navy),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.navy),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Namba ya Simu',
                        labelStyle: const TextStyle(color: AppColors.textMuted),
                        prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.navy),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.navy),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Njia ya Malipo',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  _buildPaymentMethodOption(
                      'cash', 'Lipia Unapopokea (Cash)', Icons.payments_outlined),
                  const SizedBox(height: 8),
                  _buildPaymentMethodOption(
                      'mpesa', 'Lipia kwa M-Pesa', Icons.account_balance_wallet_outlined),
                  const SizedBox(height: 8),
                  _buildPaymentMethodOption(
                      'azampay', 'Lipia kwa AzamPay', Icons.qr_code_scanner_outlined),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Muhtasari wa Oda',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  children: [
                    ...cartItems.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '${item.product.name} x${item.quantity}',
                                  style: const TextStyle(color: AppColors.textInactive),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                CurrencyFormatter.format(item.subtotal, currency: 'TZS'),
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )),
                    const Divider(color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Jumla',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMuted,
                              ),
                        ),
                        Text(
                          CurrencyFormatter.format(totalAmount, currency: 'TZS'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              PrimaryButton(
                label: 'Tuma Oda',
                isLoading: _isLoading,
                onPressed: _placeOrder,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String value, String label, IconData icon) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: RadioListTile<String>(
        value: value,
        groupValue: _paymentMethod,
        onChanged: (val) => setState(() => _paymentMethod = val!),
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w600,
          ),
        ),
        secondary: Icon(icon, color: AppColors.navy),
        activeColor: AppColors.amber,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
