import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../domain/models/customer.dart';
import '../../data/services/customer_service.dart';
import '../providers/customer_provider.dart';
import '../../../../services/mpesa/mpesa_provider.dart';

class RecordPaymentDialog extends ConsumerStatefulWidget {
  final Customer customer;

  const RecordPaymentDialog({super.key, required this.customer});

  @override
  ConsumerState<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends ConsumerState<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedMethod = 'cash';
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final business = ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;

    setState(() => _isLoading = true);

    try {
      if (_selectedMethod == 'mobile') {
        final phone = widget.customer.phone;
        if (phone == null || phone.isEmpty) {
          throw Exception('Mteja hana namba ya simu iliyosajiliwa');
        }

        final mpesaService = ref.read(mpesaServiceProvider);
        await mpesaService.stkPush(
          phoneNumber: phone.replaceAll('+', '').trim(),
          amount: amount,
          accountReference: 'DEBT-PAYMENT',
          transactionDesc: 'Settling debt for ${widget.customer.name}',
        );

        // Kwenye mobile payment, tunarekodi kama "mobile" badala ya "cash"
      }

      await CustomerService.recordPayment(
        businessId: business.id,
        customerId: widget.customer.id,
        amount: amount,
        paymentMethod: _selectedMethod,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      // Refresh data
      ref.invalidate(customersProvider);
      ref.invalidate(debtPaymentsProvider(widget.customer.id));

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Malipo yamehifadhiwa kikamilifu')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = ref.watch(tenantBusinessProvider).value;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 450),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rekodi Malipo',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.navy,
                        )),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border, height: 32),
                Text(
                  'Mteja: ${widget.customer.name}',
                  style: AppTextStyles.subtitle.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Deni lililopo: ${CurrencyFormatter.format(widget.customer.debtAmount * 100, currency: business?.currency ?? 'TZS')}',
                  style: AppTextStyles.caption.copyWith(color: Colors.red),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _amountController,
                  label: 'Kiasi Kilicholipwa*',
                  hint: '0.00',
                  prefixIcon: Icons.payments_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Kiasi kinahitajika';
                    final val = double.tryParse(value);
                    if (val == null || val <= 0) return 'Ingiza kiasi sahihi';
                    if (val > (widget.customer.debtAmount + 0.01)) return 'Kiasi kimezidi deni';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Njia ya Malipo*',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildMethodOption(
                      id: 'cash',
                      label: 'Taslimu',
                      icon: Icons.money_rounded,
                    ),
                    const SizedBox(width: 12),
                    _buildMethodOption(
                      id: 'mobile',
                      label: 'Simu',
                      icon: Icons.phone_android_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _noteController,
                  label: 'Maelezo (Hiari)',
                  hint: 'Mf. Malipo ya mwezi wa tisa',
                  prefixIcon: Icons.note_rounded,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Hifadhi Malipo',
                  onPressed: _isLoading ? null : _submit,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodOption({
    required String id,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedMethod == id;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.amber.withValues(alpha: 0.1) : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.amber : AppColors.border,
              width: isSelected ? 1.5 : 0.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.navy : AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected ? AppColors.navy : AppColors.textMuted,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}


