import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/business/domain/models/audit_log.dart';
import '../../data/services/inventory_service.dart';
import '../../domain/models/stock_movement.dart';
import 'inventory_provider.dart';

final stockMovementsProvider = FutureProvider.family<List<StockMovement>, String>((ref, productId) async {
  final membership = await ref.watch(currentBusinessMembershipProvider.future);
  final businessId = membership?['business_id'] as String?;

  if (businessId == null) return [];

  return InventoryService.getStockMovements(productId, businessId);
});

final stockNotifierProvider = AsyncNotifierProvider<StockNotifier, void>(
  StockNotifier.new,
);

class StockNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Nothing to initialize
  }

  Future<void> adjustStock({
    required String productId,
    required String businessId,
    required double quantity,
    required StockMovementType type,
    String? reason,
    String? referenceType,
    String? referenceId,
    int? newCostPrice,
  }) async {
    state = const AsyncLoading();
    try {
      await InventoryService.adjustStock(
        productId: productId,
        businessId: businessId,
        quantity: quantity,
        type: type,
        reason: reason,
        referenceType: referenceType,
        referenceId: referenceId,
        newCostPrice: newCostPrice,
      );

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: businessId,
            action: AuditAction.adjustStock,
            targetType: 'product',
            targetId: productId,
            details: {
              'quantity': quantity,
              'type': type.name,
              'reason': reason,
            },
          );

      // Invalidate both the specific movements and the global product list
      ref.invalidate(stockMovementsProvider(productId));
      ref.invalidate(productsProvider);

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
