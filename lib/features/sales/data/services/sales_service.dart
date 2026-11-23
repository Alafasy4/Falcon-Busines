import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/sale.dart';

class SalesService {
  final SupabaseClient _supabase;

  SalesService(this._supabase);

  Future<String> createSale(Sale sale) async {
    try {
      // 1. Insert Sale
      final saleResponse = await _supabase
          .from('sales')
          .insert(sale.toJson())
          .select()
          .maybeSingle();

      if (saleResponse == null) {
        throw Exception('Imeshindwa kuhifadhi mauzo. Hakikisha una uanachama wa biashara hii.');
      }

      final saleId = saleResponse['id'] as String;

      // 2. Insert Sale Items
      final itemsJson = sale.items.map((item) => {
        ...item.toJson(),
        'sale_id': saleId,
      }).toList();

      await _supabase.from('sale_items').insert(itemsJson);

      // 3. Record Stock Movements for each item sold
      final stockMovements = sale.items.map((item) => {
            'product_id': item.productId,
            'business_id': sale.businessId,
            'quantity': item.quantity,
            'type': 'sale', // Imetumika 'sale' kulingana na Enum ya DB
            'reference_type': 'sale',
            'reference_id': saleId,
            'created_by': _supabase.auth.currentUser?.id,
          }).toList();

      await _supabase.from('inventory_movements').insert(stockMovements);

      // 4. Update Customer Debt if applicable
      if (sale.customerId != null) {
        final debtToAddCents = sale.payableAmount - sale.receivedAmount;
        if (debtToAddCents > 0) {
          // Convert cents back to decimal for database storage
          await _supabase.rpc('increment_customer_debt', params: {
            'target_customer_id': sale.customerId,
            'amount': debtToAddCents / 100.0,
          });
        }
      }

      return saleId;
    } on PostgrestException catch (e) {
      throw 'Imeshindwa kuhifadhi: ${e.message}';
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Sale>> getSalesHistory(
    String businessId, {
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
    String? paymentMethod,
  }) async {
    var query = _supabase
        .from('sales')
        .select('*, sale_items(*, products(name, cost_price))')
        .eq('business_id', businessId);

    if (startDate != null) {
      query = query.gte('created_at', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('created_at', endDate.toIso8601String());
    }
    if (paymentMethod != null) {
      query = query.eq('payment_method', paymentMethod);
    }

    var transformQuery = query.order('created_at', ascending: false);

    if (limit != null) {
      transformQuery = transformQuery.limit(limit);
    }
    if (offset != null) {
      transformQuery = transformQuery.range(offset, offset + (limit ?? 20) - 1);
    }

    final response = await transformQuery;
    return (response as List).map((json) => Sale.fromJson(json)).toList();
  }
}
