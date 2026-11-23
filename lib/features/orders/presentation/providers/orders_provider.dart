import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/order_service.dart';
import '../../domain/models/order.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../../../providers/auth/auth_provider.dart';

/// Provider ya oda za mfanyabiashara (duka lililochaguliwa sasa)
final businessOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final business = ref.watch(tenantBusinessProvider).value;
  if (business == null) return [];
  return OrderService.getBusinessOrders(business.id);
});

/// Provider ya oda za mteja (aliyeingia sasa)
final customerOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return OrderService.getCustomerOrders(user.id);
});

/// Controller ya kusimamia vitendo kwenye oda
class OrderController extends Notifier<void> {
  @override
  void build() {}

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await OrderService.updateOrderStatus(orderId, status);
    // Refresh providers baada ya update
    ref.invalidate(businessOrdersProvider);
    ref.invalidate(customerOrdersProvider);
  }

  Future<void> acceptOrder(String orderId) async {
    await updateStatus(orderId, OrderStatus.accepted);
  }

  Future<void> rejectOrder(String orderId) async {
    await updateStatus(orderId, OrderStatus.cancelled);
  }

  Future<void> completeOrder(String orderId) async {
    await updateStatus(orderId, OrderStatus.completed);
  }
}

final orderControllerProvider = NotifierProvider<OrderController, void>(OrderController.new);
