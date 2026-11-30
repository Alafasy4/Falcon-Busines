import '../../../../features/business/presentation/providers/business_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../providers/auth/auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final businessCreated =
      await ref.read(authControllerProvider.notifier).register(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (businessCreated) {
        ref.invalidate(userBusinessesMembershipProvider);
        ref.invalidate(selectedBusinessIdProvider);
        _showMessage('Akaunti imetengenezwa! Karibu FalconBusiness.', isError: false);
      } else {
        _showMessage(
          'Tumekutumia barua pepe. Ithibitishe, kisha uingie ili kukamilisha kusanidi biashara yako.',
          isError: false,
        );
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Usajili umeshindikana: $error');
    }
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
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
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.navy.withValues(alpha: 0.05),
              ),
            ).animate().fadeIn(duration: 1000.ms).scale(begin: const Offset(0.5, 0.5)),
          ),

          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Iconsax.arrow_left_2, color: AppColors.navy),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Anza Sasa',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: AppColors.navy,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
                              const SizedBox(height: 12),
                              Text(
                                'Jisajili ili uanze safari ya kidijitali katika kusimamia biashara yako.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.navy.withValues(alpha: 0.7),
                                    ),
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

                              const SizedBox(height: 40),

                              AppTextField(
                                label: 'Jina la Biashara',
                                hint: 'FalconBusiness Emporium',
                                controller: _nameController,
                                prefixIcon: Iconsax.shop,
                                validator: (value) => value == null || value.isEmpty ? 'Jina linahitajika' : null,
                              ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),

                              const SizedBox(height: 20),

                              AppTextField(
                                label: 'Barua Pepe',
                                hint: 'jina@biashara.co.tz',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Iconsax.direct_right,
                                validator: (value) => value == null || !value.contains('@') ? 'Barua pepe si sahihi' : null,
                              ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),

                              const SizedBox(height: 20),

                              AppTextField(
                                label: 'Nywila',
                                hint: '••••••••',
                                controller: _passwordController,
                                obscureText: true,
                                prefixIcon: Iconsax.lock,
                                validator: (value) => value == null || value.length < 6 ? 'Nywila iwe na herufi 6+' : null,
                              ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),

                              const SizedBox(height: 20),

                              AppTextField(
                                label: 'Thibitisha Nywila',
                                hint: '••••••••',
                                controller: _confirmPasswordController,
                                obscureText: true,
                                prefixIcon: Iconsax.lock_1,
                                validator: (value) => value != _passwordController.text ? 'Nywila hazifanani' : null,
                              ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),

                              const SizedBox(height: 40),

                              PrimaryButton(
                                label: 'Jisajili Sasa',
                                onPressed: _register,
                                isLoading: authState.isLoading,
                                icon: const Icon(Iconsax.user_add, size: 20),
                              ).animate().fadeIn(delay: 700.ms).scale(begin: const Offset(0.9, 0.9)),

                              const SizedBox(height: 32),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Tayari una akaunti?',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      'Ingia',
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                            color: AppColors.navy,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              ).animate().fadeIn(delay: 800.ms),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


