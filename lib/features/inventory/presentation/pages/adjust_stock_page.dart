import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/models/product.dart';
import '../../domain/models/stock_movement.dart';
import '../providers/stock_provider.dart';

class AdjustStockPage extends ConsumerStatefulWidget {
  final Product product;
  const AdjustStockPage({super.key, required this.product});

  @override
  ConsumerState<AdjustStockPage> createState() => _AdjustStockPageState();
}

class _AdjustStockPageState extends ConsumerState<AdjustStockPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  final _costPriceController = TextEditingController();
  StockMovementType _selectedType = StockMovementType.addition;

  @override
  void initState() {
    super.initState();
    _costPriceController.text = (widget.product.costPrice / 100.0).toString();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    _costPriceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final inputQuantity = double.parse(_quantityController.text);
      final newCostPriceRaw = double.tryParse(_costPriceController.text) ?? 0.0;
      final newCostPrice = (newCostPriceRaw * 100).round();

      double quantityToSubmit = inputQuantity;

      if (_selectedType == StockMovementType.adjustment) {
        quantityToSubmit = inputQuantity - widget.product.stockQuantity;
        if (quantityToSubmit == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Idadi uliyoingiza ni sawa na iliyopo sasa.')),
          );
          return;
        }
      }

      await ref.read(stockNotifierProvider.notifier).adjustStock(
            productId: widget.product.id,
            businessId: widget.product.businessId,
            quantity: quantityToSubmit,
            type: _selectedType,
            reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
            referenceType: 'manual',
            newCostPrice: _selectedType == StockMovementType.addition ? newCostPrice : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stock imerekebishwa kwa mafanikio'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(stockNotifierProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: AppColors.background,
            elevation: 0,
            leadingWidth: 70,
            leading: Center(
              child: IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy, color: AppColors.navy, size: 22),
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Rekebisha Stoki',
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.navy,
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 70, bottom: 16),
              centerTitle: false,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Product Header Card
                    AppCard(
                      radius: AppSpacing.radiusL,
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(Iconsax.box_copy, color: AppColors.amber),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.product.name,
                                  style: AppTextStyles.subtitle.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Kiwango kilichopo sasa: ${widget.product.stockQuantity.toInt()}',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: -0.1, end: 0),

                    const SizedBox(height: 32),
                    _buildSectionHeader('AINA YA MAREKEBISHO'),
                    const SizedBox(height: 16),

                    // Custom Toggle for Movement Type
                    Row(
                      children: [
                        Expanded(
                          child: _TypeToggle(
                            label: 'Ongeza',
                            icon: Iconsax.add_circle_copy,
                            isSelected: _selectedType == StockMovementType.addition,
                            onTap: () => setState(() => _selectedType = StockMovementType.addition),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TypeToggle(
                            label: 'Punguza',
                            icon: Iconsax.minus_cirlce_copy,
                            isSelected: _selectedType == StockMovementType.reduction,
                            onTap: () => setState(() => _selectedType = StockMovementType.reduction),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TypeToggle(
                            label: 'Sawazisha',
                            icon: Iconsax.refresh_copy,
                            isSelected: _selectedType == StockMovementType.adjustment,
                            onTap: () => setState(() => _selectedType = StockMovementType.adjustment),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 32),
                    _buildSectionHeader('TAARIFA ZA MAREKEBISHO'),
                    const SizedBox(height: 16),

                    if (_selectedType == StockMovementType.addition) ...[
                      AppTextField(
                        controller: _costPriceController,
                        label: 'Bei ya Kununulia (kwa unit)',
                        prefixIcon: Iconsax.wallet_check_copy,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 16),
                    ],

                    AppTextField(
                      controller: _quantityController,
                      label: _selectedType == StockMovementType.addition
                          ? 'Idadi ya Mzigo Mpya'
                          : _selectedType == StockMovementType.reduction
                              ? 'Idadi ya Kupunguza'
                              : 'Idadi Halisi Iliyopo',
                      prefixIcon: Iconsax.archive_copy,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Ingiza idadi';
                        if (double.tryParse(value) == null) return 'Ingiza namba sahihi';
                        return null;
                      },
                    ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1, end: 0),

                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _reasonController,
                      label: 'Sababu (Optional)',
                      hint: 'mfano: Restock ya wiki...',
                      prefixIcon: Iconsax.document_text_copy,
                    ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1, end: 0),

                    const SizedBox(height: 48),
                    PrimaryButton(
                      label: 'Hifadhi Marekebisho',
                      onPressed: _submit,
                      isLoading: isLoading,
                      icon: const Icon(Iconsax.tick_circle_copy, color: AppColors.navy),
                    ).animate().fadeIn(delay: 500.ms).scale(),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }


}

class _TypeToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeToggle({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.amber : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.amber : AppColors.border,
            width: 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.amber.withValues(alpha: 0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.navy : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: isSelected ? AppColors.navy : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


