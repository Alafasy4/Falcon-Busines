import 'package:falcon_business/core/utils/csv_helper.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/inventory/data/services/inventory_service.dart';
import 'package:falcon_business/features/inventory/domain/models/product.dart';
import 'package:falcon_business/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/widgets/app_buttons.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';

class BulkImportDialog extends ConsumerStatefulWidget {
  const BulkImportDialog({super.key});

  @override
  ConsumerState<BulkImportDialog> createState() => _BulkImportDialogState();
}

class _BulkImportDialogState extends ConsumerState<BulkImportDialog> {
  bool _isImporting = false;
  List<List<dynamic>>? _csvData;

  Future<void> _pickFile() async {
    final data = await CsvHelper.pickAndParseCsv();
    if (data != null && data.isNotEmpty) {
      setState(() {
        _csvData = data;
      });
    }
  }

  Future<void> _import() async {
    if (_csvData == null || _csvData!.length < 2) return;

    final business = ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    setState(() => _isImporting = true);

    try {
      final List<Product> products = [];
      // Skip header
      for (var i = 1; i < _csvData!.length; i++) {
        final row = _csvData![i];
        if (row.length < 3) continue;

        products.add(Product(
          id: '',
          businessId: business.id,
          name: row[0].toString(),
          sellingPrice: ((double.tryParse(row[1].toString()) ?? 0.0) * 100).round(),
          costPrice: ((double.tryParse(row[2].toString()) ?? 0.0) * 100).round(),
          stockQuantity: row.length > 3 ? (double.tryParse(row[3].toString()) ?? 0.0) : 0.0,
          sku: row.length > 4 ? row[4].toString() : null,
          barcode: row.length > 5 ? row[5].toString() : null,
          lowStockThreshold: 5.0,
          isActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ));
      }

      if (products.isNotEmpty) {
        await InventoryService.bulkCreateProducts(products);
        ref.invalidate(productsProvider);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Bidhaa ${products.length} zimeingizwa kikamilifu')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e'), backgroundColor: AppColors.dangerText),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusL)),
      backgroundColor: AppColors.surface,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        constraints: const BoxConstraints(maxWidth: 450),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ingiza Bidhaa (Bulk)',
                    style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                ),
              ],
            ),
            const Divider(color: AppColors.border, height: 32),
            Text(
              'Pakia faili ya CSV yenye mpangilio ufuatao:\nJina, Bei ya Kuuzia, Bei ya Kununulia, Idadi (Stoki), SKU, Barcode',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            if (_csvData == null)
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Chagua Faili ya CSV'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  foregroundColor: AppColors.amber,
                  side: const BorderSide(color: AppColors.amber),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusM)),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description, color: AppColors.amber),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mistari ${_csvData!.length - 1} imepatikana',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _csvData = null),
                      icon: const Icon(Icons.delete_outline, color: AppColors.dangerText),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Ingiza Sasa',
              onPressed: _csvData == null || _isImporting ? null : _import,
              isLoading: _isImporting,
            ),
          ],
        ),
      ),
    );
  }
}


