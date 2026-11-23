import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/inventory_provider.dart';
import '../../domain/models/product.dart';
import '../widgets/scan/barcode_scanner_dialog.dart';
import '../widgets/image_search_dialog.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class EditProductPage extends ConsumerStatefulWidget {
  final Product product;
  const EditProductPage({super.key, required this.product});

  @override
  ConsumerState<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends ConsumerState<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _skuController;
  late TextEditingController _barcodeController;
  late TextEditingController _costPriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _stockQuantityController;
  late TextEditingController _lowStockThresholdController;

  bool _isLoading = false;
  late bool _isPublic;
  late bool _isActive;
  String? _onlineImageUrl;
  File? _localImageFile;

  Future<void> _pickLocalImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _localImageFile = File(image.path);
        _onlineImageUrl = null;
      });
    }
  }

  Future<void> _searchOnlineImage() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tafadhali andika jina la bidhaa kwanza')),
      );
      return;
    }

    final result = await showDialog<String>(
      context: context,
      builder: (context) => ImageSearchDialog(query: _nameController.text.trim()),
    );

    if (result != null) {
      setState(() {
        _onlineImageUrl = result;
        _localImageFile = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _descriptionController = TextEditingController(text: widget.product.description ?? '');
    _skuController = TextEditingController(text: widget.product.sku ?? '');
    _barcodeController = TextEditingController(text: widget.product.barcode ?? '');
    _costPriceController = TextEditingController(text: widget.product.costPrice.toString());
    _sellingPriceController = TextEditingController(text: widget.product.sellingPrice.toString());
    _stockQuantityController = TextEditingController(text: widget.product.stockQuantity.toString());
    _lowStockThresholdController = TextEditingController(text: widget.product.lowStockThreshold.toString());
    _isPublic = widget.product.isPublic;
    _isActive = widget.product.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _stockQuantityController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const BarcodeScannerDialog(),
    );

    if (result != null && mounted) {
      setState(() {
        _barcodeController.text = result;
      });
    }
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedProduct = widget.product.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
        costPrice: (double.tryParse(_costPriceController.text) ?? 0.0).round(),
        sellingPrice: (double.tryParse(_sellingPriceController.text) ?? 0.0).round(),
        stockQuantity: double.tryParse(_stockQuantityController.text) ?? 0.0,
        lowStockThreshold: double.tryParse(_lowStockThresholdController.text) ?? 5.0,
        isActive: _isActive,
        isPublic: _isPublic,
        updatedAt: DateTime.now(),
      );

      await ref.read(productsProvider.notifier).updateProduct(
        updatedProduct,
        onlineImageUrl: _onlineImageUrl,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bidhaa imesasishwa!'), backgroundColor: Colors.green),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hitilafu: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Hariri Bidhaa', style: AppTextStyles.h2.copyWith(color: AppColors.navy)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: AppColors.navy),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildImageSection(),
                const SizedBox(height: 32),
                _buildSectionHeader('Taarifa za Msingi'),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  label: 'Jina la Bidhaa',
                  prefixIcon: Iconsax.box_copy,
                  validator: (v) => v == null || v.isEmpty ? 'Inahitajika' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Maelezo',
                  prefixIcon: Iconsax.document_text_copy,
                ),
                const SizedBox(height: 32),

                _buildSectionHeader('Bei na Stoki'),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _costPriceController,
                        label: 'Bei ya Kununua',
                        keyboardType: TextInputType.number,
                        prefixIcon: Iconsax.wallet_check_copy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _sellingPriceController,
                        label: 'Bei ya Kuuza',
                        keyboardType: TextInputType.number,
                        prefixIcon: Iconsax.money_send_copy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _stockQuantityController,
                        label: 'Idadi iliyopo',
                        keyboardType: TextInputType.number,
                        prefixIcon: Iconsax.archive_copy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _lowStockThresholdController,
                        label: 'Kiwango cha chini',
                        keyboardType: TextInputType.number,
                        prefixIcon: Iconsax.danger_copy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _buildSectionHeader('Utambulisho'),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _skuController,
                  label: 'SKU',
                  prefixIcon: Iconsax.barcode_copy,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _barcodeController,
                  label: 'Barcode',
                  prefixIcon: Iconsax.scan_barcode_copy,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Iconsax.refresh_copy, size: 18),
                        onPressed: () {
                          final gen = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
                          setState(() => _barcodeController.text = gen);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Iconsax.camera_copy, color: AppColors.amber),
                        onPressed: _scanBarcode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                _buildSectionHeader('Hali ya Bidhaa'),
                const SizedBox(height: 16),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        title: const Text('Inapatikana', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Ruhusu uuzaji wa bidhaa hii'),
                        activeThumbColor: AppColors.amber,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        value: _isPublic,
                        onChanged: (v) => setState(() => _isPublic = v),
                        title: const Text('Weka Sokoni', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Ionekane kwa wateja wote'),
                        activeThumbColor: AppColors.amber,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  PrimaryButton(
                    label: 'Sasisha Bidhaa',
                    onPressed: _updateProduct,
                    icon: const Icon(Iconsax.tick_circle_copy, color: AppColors.navy),
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: _showImageOptions,
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppSpacing.radiusL),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: _onlineImageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                    child: Image.network(_onlineImageUrl!, fit: BoxFit.cover),
                  )
                : _localImageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                        child: Image.file(_localImageFile!, fit: BoxFit.cover),
                      )
                    : widget.product.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                            child: Image.network(widget.product.imageUrl!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Iconsax.image_copy, size: 48, color: AppColors.textMuted),
                              const SizedBox(height: 8),
                              Text('Gusa kuongeza picha', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted)),
                            ],
                          ),
          ),
        ),
        if (_onlineImageUrl != null || _localImageFile != null || widget.product.imageUrl != null)
          TextButton.icon(
            onPressed: () => setState(() {
              _onlineImageUrl = null;
              _localImageFile = null;
              // Kumbuka: Hapa tunaweza kuhitaji logic ya kufuta picha kabisa kwenye DB kama tutataka.
            }),
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
            label: const Text('Ondoa picha', style: TextStyle(color: Colors.red)),
          ),
      ],
    );
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Chagua Picha ya Bidhaa', style: AppTextStyles.h3),
            const SizedBox(height: 24),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.amber,
                child: Icon(Iconsax.global_search_copy, color: AppColors.navy),
              ),
              title: const Text('Tafuta Mtandaoni (AI)'),
              subtitle: const Text('Tafuta picha kulingana na jina la bidhaa'),
              onTap: () {
                Navigator.pop(context);
                _searchOnlineImage();
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.navy,
                child: Icon(Iconsax.image_copy, color: Colors.white),
              ),
              title: const Text('Pakia kutoka kwenye Simu'),
              subtitle: const Text('Chagua picha kutoka Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickLocalImage();
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
