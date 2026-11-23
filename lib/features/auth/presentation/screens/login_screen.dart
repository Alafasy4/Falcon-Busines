import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../providers/auth/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(authControllerProvider.notifier).signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
      // GoRouter handles redirection via RouterNotifier
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber.withValues(alpha: 0.1),
              ),
            ).animate().fadeIn(duration: 1000.ms).scale(begin: const Offset(0.5, 0.5)),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Iconsax.flash_1,
                          size: 64,
                          color: AppColors.navy,
                        ).animate().fadeIn(duration: 600.ms).scale(),
                        
                        const SizedBox(height: 24),
                        
                        Text(
                          'Falcon Business',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                        
                        const SizedBox(height: 8),
                        
                        Text(
                          'Ingia ili kusimamia biashara yako',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.navy.withValues(alpha: 0.7),
                              ),
                        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                        const SizedBox(height: 40),

                        AppTextField(
                          label: 'Barua Pepe',
                          hint: 'jina@email.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Iconsax.direct_right,
                          validator: (value) => value == null || !value.contains('@') ? 'Barua pepe si sahihi' : null,
                        ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),

                        const SizedBox(height: 20),

                        AppTextField(
                          label: 'Nywila',
                          hint: '••••••••',
                          controller: _passwordController,
                          obscureText: true,
                          prefixIcon: Iconsax.lock,
                          validator: (value) => value == null || value.length < 6 ? 'Nywila iwe na herufi 6+' : null,
                        ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),

                        const SizedBox(height: 32),

                        PrimaryButton(
                          label: 'Ingia',
                          onPressed: _login,
                          isLoading: authState.isLoading,
                          icon: const Icon(Iconsax.login_1, size: 20),
                        ).animate().fadeIn(delay: 700.ms).scale(begin: const Offset(0.9, 0.9)),

                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Huna akaunti?',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: () => context.push('/register'),
                              child: Text(
                                'Jisajili',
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
    );
  }
}
