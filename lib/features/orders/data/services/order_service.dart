import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../services/supabase/supabase_service.dart';
import '../../domain/models/order.dart';

abstract final class OrderService {
  static SupabaseClient get _client => SupabaseService.client;

  /// Mteja anaweka oda mpya
  static Future<String> createOrder(Order order) async {
    final response = await _client
        .from('orders')
        .insert(order.toJson(includeId: false))
        .select()
        .single();

    final orderId = response['id'] as String;

    final itemsJson = order.items.map((item) => {
      ...item.toJson(),
      'order_id': orderId,
    }).toList();

    await _client.from('order_items').insert(itemsJson);

    return orderId;
  }

  /// Mfanyabiashara anapata oda zote za duka lake
  static Future<List<Order>> getBusinessOrders(String businessId) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*, products(name)), profiles(full_name, phone)')
        .eq('business_id', businessId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Order.fromJson(json)).toList();
  }

  /// Mteja anapata oda zake alizoweka
  static Future<List<Order>> getCustomerOrders(String customerId) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*, products(name)), businesses(name)')
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Order.fromJson(json)).toList();
  }

  /// Kubadilisha hali ya oda (mf. Pending -> Accepted)
  static Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _client
        .from('orders')
        .update({'status': status.name})
        .eq('id', orderId);
  }
}
