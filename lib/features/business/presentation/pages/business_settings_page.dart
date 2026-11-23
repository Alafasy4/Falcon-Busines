import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/models/business.dart';
import '../providers/business_provider.dart';
import '../../../../core/services/language_service.dart';

class BusinessSettingsPage extends ConsumerStatefulWidget {
  const BusinessSettingsPage({super.key});

  @override
  ConsumerState<BusinessSettingsPage> createState() => _BusinessSettingsPageState();
}

class _BusinessSettingsPageState extends ConsumerState<BusinessSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;

  String _selectedCurrency = 'TZS';
  String? _selectedBusinessType;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  bool _isInitialized = false;

  final List<String> _currencies = ['TZS', 'USD', 'KES', 'UGX', 'RWF'];
  final List<String> _businessTypes = [
    'general_shop',
    'Retail Shop',
    'Wholesale',
    'Pharmacy',
    'Restaurant',
    'Service Provider',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Picha imechaguliwa!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu kuchagua picha: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _initializeFields(Business business) {
    if (_isInitialized) return;

    _nameController.text = business.name;
    _phoneController.text = business.phone ?? '';
    _emailController.text = business.email ?? '';
    _addressController.text = business.address ?? '';
    _selectedCurrency = business.currency;
    _selectedBusinessType = business.businessType;

    _isInitialized = true;
  }

  Future<void> _saveSettings(Business currentBusiness) async {
    if (!_formKey.currentState!.validate()) return;

    final updatedBusiness = Business(
      id: currentBusiness.id,
      name: _nameController.text.trim(),
      businessType: _selectedBusinessType,
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      currency: _selectedCurrency,
      salesChannel: currentBusiness.salesChannel,
      isActive: currentBusiness.isActive,
      createdAt: currentBusiness.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(tenantBusinessProvider.notifier).updateBusiness(
        updatedBusiness,
        logoFile: _imageFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mipangilio ya biashara imehifadhiwa!'),
            backgroundColor: AppColors.successBg,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imeshindwa kuhifadhi: $e'),
            backgroundColor: AppColors.dangerBg,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final businessAsync = ref.watch(tenantBusinessProvider);
    final isLoading = businessAsync.isLoading;
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: businessAsync.when(
        data: (business) {
          if (business == null) return const Center(child: Text('Biashara haikupatikana'));

          _initializeFields(business);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 180.0,
                floating: false,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.navy,
                elevation: 0,
                leading: Center(
                  child: IconButton(
                    icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.white, size: 20),
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: AppColors.navy,
                      ),
                      Positioned(
                        right: -50,
                        top: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.03),
                          ),
                        ),
                      ),
                    ],
                  ),
                  titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  title: Text(
                    'Mipangilio',
                    style: AppTextStyles.headlineMedium.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Profile/Logo Card
                        AppCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Center(
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.navy.withValues(alpha: 0.1), width: 4),
                                      ),
                                      child: CircleAvatar(
                                        radius: 54,
                                        backgroundColor: AppColors.background,
                                        backgroundImage: _imageFile != null
                                            ? FileImage(_imageFile!)
                                            : (business.logoUrl != null ? NetworkImage(business.logoUrl!) : null) as ImageProvider?,
                                        child: (_imageFile == null && business.logoUrl == null)
                                            ? const Icon(
                                                Iconsax.shop_copy,
                                                size: 48,
                                                color: AppColors.navy,
                                              )
                                            : null,
                                      ),
                                    ),
                                    if (isAdmin)
                                      Positioned(
                                        bottom: 4,
                                        right: 4,
                                        child: GestureDetector(
                                          onTap: _pickImage,
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppColors.amber,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 2),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.1),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: const Icon(Iconsax.camera_copy, size: 16, color: AppColors.navy),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                business.name,
                                style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                business.email ?? 'Hakuna barua pepe',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ).animate().fadeIn().slideY(begin: 0.1, end: 0),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Taarifa za Msingi'),
                        AppCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              AppTextField(
                                controller: _nameController,
                                label: 'Jina la Biashara',
                                hint: 'mfano: FalconBusiness Enterprise',
                                prefixIcon: Iconsax.shop_copy,
                                validator: (v) => v == null || v.isEmpty ? 'Jina linahitajika' : null,
                                enabled: isAdmin,
                              ),
                              const SizedBox(height: 20),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedBusinessType,
                                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                                dropdownColor: AppColors.surface,
                                decoration: _inputDecoration('Aina ya Biashara', icon: Iconsax.category_copy),
                                items: _businessTypes
                                    .map((type) => DropdownMenuItem(
                                          value: type,
                                          child: Text(type),
                                        ))
                                    .toList(),
                                onChanged: isAdmin ? (val) => setState(() => _selectedBusinessType = val) : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Mawasiliano'),
                        AppCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              AppTextField(
                                controller: _phoneController,
                                label: 'Namba ya Simu',
                                hint: '07XXXXXXXX',
                                prefixIcon: Iconsax.call_copy,
                                keyboardType: TextInputType.phone,
                                enabled: isAdmin,
                              ),
                              const SizedBox(height: 20),
                              AppTextField(
                                controller: _emailController,
                                label: 'Barua Pepe',
                                hint: 'info@FalconBusiness.co.tz',
                                prefixIcon: Iconsax.sms_copy,
                                keyboardType: TextInputType.emailAddress,
                                enabled: isAdmin,
                              ),
                              const SizedBox(height: 20),
                              AppTextField(
                                controller: _addressController,
                                label: 'Anwani / Mahali',
                                hint: 'Kariakoo, Dar es Salaam',
                                prefixIcon: Iconsax.location_copy,
                                maxLines: 2,
                                enabled: isAdmin,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Mipangilio ya Mfumo'),
                        AppCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: _selectedCurrency,
                                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                                dropdownColor: AppColors.surface,
                                decoration: _inputDecoration('Sarafu (Currency)', icon: Iconsax.money_3_copy),
                                items: _currencies
                                    .map((curr) => DropdownMenuItem(
                                          value: curr,
                                          child: Text(curr),
                                        ))
                                    .toList(),
                                onChanged: isAdmin ? (val) => setState(() => _selectedCurrency = val!) : null,
                              ),
                              const SizedBox(height: 20),
                              Consumer(
                                builder: (context, ref, child) {
                                  final language = ref.watch(languageProvider);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.navy.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Iconsax.language_square_copy, color: AppColors.navy, size: 20),
                                      ),
                                      title: Text(
                                        language == AppLanguage.swahili ? 'Kiswahili' : 'English',
                                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                      subtitle: Text(
                                        language == AppLanguage.swahili ? 'Badili kwenda Kiingereza' : 'Switch to Swahili',
                                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                                      ),
                                      trailing: Switch.adaptive(
                                        value: language == AppLanguage.swahili,
                                        activeThumbColor: AppColors.navy,
                                        onChanged: (val) {
                                          ref.read(languageProvider.notifier).toggleLanguage();
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Usimamizi wa Juu'),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _buildManagementTile(
                                icon: Iconsax.people_copy,
                                title: 'Watumiaji na Ruhusa',
                                subtitle: isAdmin ? 'Simamia wafanyakazi' : 'Angalia orodha',
                                onTap: () => context.push('/business/permissions'),
                              ),
                              if (isAdmin) ...[
                                const Divider(height: 1, indent: 70, color: AppColors.border),
                                _buildManagementTile(
                                  icon: Iconsax.note_2_copy,
                                  title: 'Audit Logs',
                                  subtitle: 'Kumbukumbu za matukio',
                                  iconColor: AppColors.amber,
                                  onTap: () => context.push('/business/audit-logs'),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 48),

                        if (isAdmin)
                          PrimaryButton(
                            label: 'Hifadhi Mabadiliko',
                            onPressed: () => _saveSettings(business),
                            isLoading: isLoading,
                            icon: const Icon(Iconsax.tick_circle_copy, color: AppColors.navy, size: 20),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Hitilafu: $e')),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w900,
          color: AppColors.textMuted.withValues(alpha: 0.6),
          letterSpacing: 1.5,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildManagementTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppColors.navy,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
      ),
      trailing: const Icon(Iconsax.arrow_right_3_copy, color: AppColors.textMuted, size: 18),
      onTap: onTap,
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, color: AppColors.navy.withValues(alpha: 0.5), size: 20) : null,
      labelStyle: AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted),
      hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.3), fontSize: 14),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.dangerText, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.dangerText, width: 1.5),
      ),
    );
  }
}


