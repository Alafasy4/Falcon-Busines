import 'package:falcon_business/features/dashboard/presentation/pages/dashboard_page.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/business/presentation/providers/business_provider.dart';
import '../../../../features/business/domain/models/audit_log.dart';
import '../../data/services/inventory_service.dart';
import '../../domain/models/product.dart';

final productsProvider = AsyncNotifierProvider.autoDispose<ProductsNotifier, List<Product>>(
  ProductsNotifier.new,
);

/// Provider ya kusimamia query ya kutafuta bidhaa na debouncing
class ProductSearchQuery extends Notifier<String> {
  Timer? _debounceTimer;

  @override
  String build() {
    ref.onDispose(() => _debounceTimer?.cancel());
    return '';
  }

  void updateQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = query;
    });
  }

  void clear() {
    _debounceTimer?.cancel();
    state = '';
  }
}

final productSearchQueryProvider = NotifierProvider.autoDispose<ProductSearchQuery, String>(
  ProductSearchQuery.new,
);

/// Provider inayochuja bidhaa kulingana na search query
final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final searchQuery = ref.watch(productSearchQueryProvider).toLowerCase();

  return productsAsync.whenData((products) {
    if (searchQuery.isEmpty) return products;

    return products.where((product) {
      final nameMatch = product.name.toLowerCase().contains(searchQuery);
      final skuMatch = product.sku?.toLowerCase().contains(searchQuery) ?? false;
      final barcodeMatch = product.barcode?.contains(searchQuery) ?? false;
      return nameMatch || skuMatch || barcodeMatch;
    }).toList();
  });
});

final lowStockProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.whenData((products) {
    return products.where((p) => p.stockQuantity <= p.lowStockThreshold).toList();
  });
});

/// Thamani ya Stock yote iliyopo (Kwa bei ya kununua na kuuza)
final masterInventoryValueProvider = FutureProvider.autoDispose<({int costValue, int sellingValue})>((ref) async {
  final memberships = ref.watch(userBusinessesMembershipProvider).value;
  if (memberships == null || memberships.isEmpty) return (costValue: 0, sellingValue: 0);

  int totalCost = 0;
  int totalSelling = 0;

  for (var m in memberships) {
    final businessId = m['business_id'] as String;
    final products = await InventoryService.getProducts(businessId);
    for (var product in products) {
      if (product.isActive) {
        totalCost += (product.costPrice * product.stockQuantity).round();
        totalSelling += (product.sellingPrice * product.stockQuantity).round();
      }
    }
  }

  return (costValue: totalCost, sellingValue: totalSelling);
});

final inventoryValueProvider = Provider.autoDispose<AsyncValue<({int costValue, int sellingValue})>>((ref) {
  final isAdmin = ref.watch(isAdminProvider);
  if (!isAdmin) {
    return const AsyncValue.data((costValue: 0, sellingValue: 0));
  }

  final isMaster = ref.watch(isMasterDashboardProvider);
  if (isMaster) {
    return ref.watch(masterInventoryValueProvider);
  }

  final productsAsync = ref.watch(productsProvider);
  return productsAsync.whenData((products) {
    int totalCost = 0;
    int totalSelling = 0;

    for (var product in products) {
      if (product.isActive) {
        // Tunazidisha kwa stockQuantity. stockQuantity bado ni double (kwa sababu ya kilo n.k)
        totalCost += (product.costPrice * product.stockQuantity).round();
        totalSelling += (product.sellingPrice * product.stockQuantity).round();
      }
    }

    return (costValue: totalCost, sellingValue: totalSelling);
  });
});

class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  FutureOr<List<Product>> build() async {
    final membership = ref.watch(currentBusinessMembershipProvider).value;
    final businessId = membership?['business_id'] as String?;

    if (businessId == null) {
      return [];
    }

    return InventoryService.getProducts(businessId);
  }

  Future<void> addProduct(Product product, {String? onlineImageUrl}) async {
    final isAdmin = ref.read(isAdminProvider);
    if (!isAdmin) throw Exception('Huna ruhusa ya kuongeza bidhaa.');

    state = const AsyncLoading();
    try {
      final newProduct = await InventoryService.createProduct(product, imageToUploadUrl: onlineImageUrl);
      final membership = ref.read(currentBusinessMembershipProvider).value;
      final businessId = membership?['business_id'] as String;

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: businessId,
            action: AuditAction.createProduct,
            targetType: 'product',
            targetId: newProduct.id,
            details: {'name': newProduct.name, 'sku': newProduct.sku},
          );

      final products = await InventoryService.getProducts(businessId);
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateProduct(Product product, {String? onlineImageUrl}) async {
    final isAdmin = ref.read(isAdminProvider);
    if (!isAdmin) throw Exception('Huna ruhusa ya kubadili taarifa za bidhaa.');

    state = const AsyncLoading();
    try {
      await InventoryService.updateProduct(product, imageToUploadUrl: onlineImageUrl);
      final membership = ref.read(currentBusinessMembershipProvider).value;
      final businessId = membership?['business_id'] as String;

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: businessId,
            action: AuditAction.updateProduct,
            targetType: 'product',
            targetId: product.id,
            details: {'name': product.name},
          );

      final products = await InventoryService.getProducts(businessId);
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeProduct(String productId) async {
    final isAdmin = ref.read(isAdminProvider);
    if (!isAdmin) throw Exception('Huna ruhusa ya kufuta bidhaa.');

    state = const AsyncLoading();
    try {
      await InventoryService.deleteProduct(productId);
      final membership = ref.read(currentBusinessMembershipProvider).value;
      final businessId = membership?['business_id'] as String;

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: businessId,
            action: AuditAction.deleteProduct,
            targetType: 'product',
            targetId: productId,
          );

      final products = await InventoryService.getProducts(businessId);
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> bulkImport(List<Product> products) async {
    final isAdmin = ref.read(isAdminProvider);
    if (!isAdmin) throw Exception('Huna ruhusa ya kuingiza bidhaa kwa wingi.');

    state = const AsyncLoading();
    try {
      await InventoryService.bulkCreateProducts(products);
      final membership = ref.read(currentBusinessMembershipProvider).value;
      final businessId = membership?['business_id'] as String;

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: businessId,
            action: AuditAction.bulkImportProducts,
            targetType: 'product',
            details: {'count': products.length},
          );

      final updatedProducts = await InventoryService.getProducts(businessId);
      state = AsyncValue.data(updatedProducts);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
