import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../services/supabase/supabase_service.dart';
import '../../domain/models/expense.dart';

abstract final class ExpenseService {
  static SupabaseClient get _client => SupabaseService.client;

  static Future<List<Expense>> getExpenses(String businessId, {int? limit, int? offset}) async {
    var query = _client
        .from('expenses')
        .select()
        .eq('business_id', businessId)
        .order('created_at', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }
    if (offset != null) {
      query = query.range(offset, offset + (limit ?? 20) - 1);
    }

    final response = await query;
    return (response as List).map((json) => Expense.fromJson(json)).toList();
  }

  static Future<Expense> createExpense(Expense expense) async {
    final response = await _client
        .from('expenses')
        .insert(expense.toJson())
        .select()
        .maybeSingle();

    if (response == null) {
      throw Exception('Matumizi yamehifadhiwa lakini imeshindwa kusoma taarifa zake. Hakikisha RLS SELECT policy imeruhusiwa.');
    }

    return Expense.fromJson(response);
  }

  static Future<void> deleteExpense(String id) async {
    await _client.from('expenses').delete().eq('id', id);
  }
}
