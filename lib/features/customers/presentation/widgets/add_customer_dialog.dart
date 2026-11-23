import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../domain/models/customer.dart';
import '../../data/services/customer_service.dart';
import '../providers/customer_provider.dart';

class AddCustomerDialog extends ConsumerStatefulWidget {
  const AddCustomerDialog({super.key});

  @override
  ConsumerState<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends ConsumerState<AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _debtController = TextEditingController(text: '0');
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _debtController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final businessState = ref.read(tenantBusinessProvider);
    final businessId = businessState.value?.id;

    if (businessId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hitilafu: Taarifa za biashara hazijapatikana.')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim();
      final email = _emailController.text.trim().isEmpty ? null : _emailController.text.trim();
      final openingDebt = double.tryParse(_debtController.text.trim()) ?? 0.0;

      final customer = Customer(
        id: '',
        businessId: businessId,
        name: name,
        phone: phone,
        email: email,
        debtAmount: openingDebt,
        createdAt: DateTime.now(),
      );

      await CustomerService.createCustomer(customer);
      ref.invalidate(customersProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mteja $name amesajiliwa kikamilifu'),
            backgroundColor: AppColors.successBg,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception:', '').trim()),
            backgroundColor: AppColors.dangerBg,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    Text('Sajili Mteja Mpya',
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.navy,
                      )),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _nameController,
                  label: 'Jina la Mteja*',
                  hint: 'Mf. Juma Hamisi',
                  prefixIcon: Icons.person_rounded,
                  validator: (value) => value == null || value.isEmpty ? 'Jina linahitajika' : null,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _phoneController,
                  label: 'Namba ya Simu',
                  hint: '07XXXXXXXX',
                  prefixIcon: Icons.phone_android_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _debtController,
                  label: 'Deni la Awali (Kama lipo)',
                  hint: '0.00',
                  prefixIcon: Icons.money_off_rounded,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _emailController,
                  label: 'Barua Pepe (Hiari)',
                  hint: 'mteja@barua.com',
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 32),

                PrimaryButton(
                  label: 'Hifadhi Mteja',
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

}


