import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../providers/auth/auth_controller.dart';
import '../../../../features/business/presentation/providers/business_provider.dart';
import '../../../../core/widgets/app_text_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BusinessOnboardingPage extends ConsumerStatefulWidget {
  const BusinessOnboardingPage({super.key});

  @override
  ConsumerState<BusinessOnboardingPage> createState() => _BusinessOnboardingPageState();
}

class _BusinessOnboardingPageState extends ConsumerState<BusinessOnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  String _salesChannel = 'offline';
  String _currency = 'TZS';

  @override
  void initState() {
    super.initState();
    final saved = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['business_name'];
    if (saved is String) _nameController.text = saved;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateBusiness() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError('Jina la biashara linahitajika');
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).createBusiness(
            name: name,
            phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
            address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
            salesChannel: _salesChannel,
            currency: _currency,
          );

      // Refresh providers
      ref.invalidate(userBusinessesMembershipProvider);
      ref.invalidate(selectedBusinessIdProvider);
    } catch (e) {
      if (!mounted) return;
      _showError('Imeshindikana kusajili biashara: ${e.toString()}');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sanidi Biashara Yako', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.navy,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Karibu Falcon Business!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tafadhali jaza taarifa za biashara yako ili kuanza safari yako ya kidijitali.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.navy.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 32),

                AppTextField(
                  label: 'Jina la Biashara*',
                  hint: 'mfano: Mangi General Store',
                  controller: _nameController,
                  prefixIcon: Iconsax.shop,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  label: 'Namba ya Simu (Optional)',
                  hint: 'mfano: 0712345678',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Iconsax.call,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  label: 'Barua Pepe (Optional)',
                  hint: 'mfano: biashara@falcon.co.tz',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Iconsax.direct_right,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  label: 'Anwani ya Biashara (Optional)',
                  hint: 'mfano: Kariakoo, Dar es Salaam',
                  controller: _addressController,
                  prefixIcon: Iconsax.location,
                ),
                const SizedBox(height: 24),

                Text(
                  'Sarafu ya Biashara (Currency)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildChoiceChip(
                        label: 'TZS',
                        isSelected: _currency == 'TZS',
                        onTap: () => setState(() => _currency = 'TZS'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildChoiceChip(
                        label: 'KES',
                        isSelected: _currency == 'KES',
                        onTap: () => setState(() => _currency = 'KES'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildChoiceChip(
                        label: 'USD',
                        isSelected: _currency == 'USD',
                        onTap: () => setState(() => _currency = 'USD'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  'Mfumo wa Mauzo (Sales Channel)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _buildSalesChannelOption(
                  value: 'offline',
                  title: 'Dukani Pekee (Offline)',
                  subtitle: 'Mauzo ya ana kwa ana dukani',
                  icon: Iconsax.shop_add,
                ),
                _buildSalesChannelOption(
                  value: 'online',
                  title: 'Mtandaoni Pekee (Online)',
                  subtitle: 'Mauzo kupitia tovuti/App pekee',
                  icon: Iconsax.global,
                ),
                _buildSalesChannelOption(
                  value: 'hybrid',
                  title: 'Mseto (Hybrid)',
                  subtitle: 'Dukani na Mtandaoni kwa pamoja',
                  icon: Iconsax.refresh_2,
                ),

                const SizedBox(height: 40),

                PrimaryButton(
                  label: 'Tengeneza Biashara',
                  onPressed: _handleCreateBusiness,
                  isLoading: authState.isLoading,
                  icon: const Icon(Iconsax.tick_circle, size: 20),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
          border: Border.all(
            color: isSelected ? AppColors.navy : AppColors.chartInactive,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.navy,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSalesChannelOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _salesChannel == value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => _salesChannel = value),
        borderRadius: BorderRadius.circular(AppSpacing.radiusM),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.navy.withValues(alpha: 0.05) : Colors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusM),
            border: Border.all(
              color: isSelected ? AppColors.navy : AppColors.chartInactive,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.navy : AppColors.navy.withValues(alpha: 0.5),
                size: 28,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.navy.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Iconsax.tick_circle,
                  color: AppColors.navy,
                )
              else
                Icon(
                  Iconsax.minus,
                  color: AppColors.chartInactive,
                ),
            ],
          ),
        ),
      ),
    );
  }
}


