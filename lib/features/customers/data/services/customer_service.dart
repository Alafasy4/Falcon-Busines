import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../services/supabase/supabase_service.dart';
import '../../domain/models/customer.dart';

import '../../domain/models/debt_payment.dart';

abstract final class CustomerService {
  static SupabaseClient get _client => SupabaseService.client;

  static Future<List<Customer>> getCustomers(String businessId) async {
    final response = await _client
        .from('customers')
        .select()
        .eq('business_id', businessId)
        .order('name');

    return (response as List).map((json) => Customer.fromJson(json)).toList();
  }

  static Future<Customer> createCustomer(Customer customer) async {
    try {
      // 1. Uhakiki wa Kitaalamu: Kagua kama namba ya simu tayari ipo kwa biashara hii
      if (customer.phone != null && customer.phone!.isNotEmpty) {
        final existing = await _client
            .from('customers')
            .select()
            .eq('business_id', customer.businessId)
            .eq('phone', customer.phone!)
            .maybeSingle();

        if (existing != null) {
          throw Exception('Mteja mwenye namba hii (${customer.phone}) tayari amesajiliwa katika biashara hii.');
        }
      }

      // 2. Hifadhi Mteja
      final response = await _client
          .from('customers')
          .insert(customer.toJson())
          .select()
          .maybeSingle();

      if (response == null) {
        // Hapa ndipo "Bad state" ilikuwa inatokea. Sasa tunatoa maelezo sahihi.
        throw Exception('Mteja amehifadhiwa lakini imeshindwa kusoma taarifa zake. Hakikisha RLS SELECT policy imeruhusiwa.');
      }

      return Customer.fromJson(response);
    } catch (e) {
      // Kurudisha kosa ili UI iweze kulionyesha
      rethrow;
    }
  }

  static Future<List<DebtPayment>> getDebtPayments(String customerId, String businessId) async {
    final response = await _client
        .from('debt_payments')
        .select()
        .eq('customer_id', customerId)
        .eq('business_id', businessId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => DebtPayment.fromJson(json)).toList();
  }

  static Future<void> updateDebt(String customerId, double amount) async {
    await _client.rpc('increment_customer_debt', params: {
      'target_customer_id': customerId,
      'amount': amount,
    });
  }

  static Future<void> recordPayment({
    required String businessId,
    required String customerId,
    required double amount,
    required String paymentMethod,
    String? note,
  }) async {
    // 1. Record the payment in history
    await _client.from('debt_payments').insert({
      'business_id': businessId,
      'customer_id': customerId,
      'amount': amount,
      'payment_method': paymentMethod,
      'note': note,
    });

    // 2. Reduce the customer's debt
    await _client.rpc('increment_customer_debt', params: {
      'target_customer_id': customerId,
      'amount': -amount,
    });
  }
}
