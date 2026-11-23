import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../services/supabase/supabase_service.dart';
import '../../../inventory/domain/models/product.dart';
import '../../../business/domain/models/business.dart';

abstract final class CatalogService {
  static SupabaseClient get _client => SupabaseService.client;

  /// Pata bidhaa zote zilizowekwa hadharani (Public)
  static Future<List<Product>> getPublicProducts({String? query, String? categoryId}) async {
    var request = _client
        .from('products')
        .select()
        .eq('is_public', true)
        .eq('is_active', true);

    if (query != null && query.isNotEmpty) {
      request = request.ilike('name', '%$query%');
    }

    if (categoryId != null) {
      request = request.eq('category_id', categoryId);
    }

    final response = await request.order('created_at', ascending: false);
    return (response as List).map((json) => Product.fromJson(json)).toList();
  }

  /// Pata biashara (maduka) yote yaliyopo
  static Future<List<Business>> getPublicBusinesses() async {
    final response = await _client
        .from('businesses')
        .select()
        .eq('is_active', true)
        .order('name');

    return (response as List).map((json) => Business.fromJson(json)).toList();
  }

  /// Pata bidhaa za duka maalum (Public ones)
  static Future<List<Product>> getBusinessPublicProducts(String businessId) async {
    final response = await _client
        .from('products')
        .select()
        .eq('business_id', businessId)
        .eq('is_public', true)
        .eq('is_active', true)
        .order('name');

    return (response as List).map((json) => Product.fromJson(json)).toList();
  }

  /// Kufuata (Subscribe) duka
  static Future<void> subscribeToBusiness(String businessId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('business_subscriptions').insert({
      'user_id': userId,
      'business_id': businessId,
    });
  }

  /// Acha kufuata duka
  static Future<void> unsubscribeFromBusiness(String businessId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client
        .from('business_subscriptions')
        .delete()
        .eq('user_id', userId)
        .eq('business_id', businessId);
  }

  /// Angalia kama mteja amefuata duka hili
  static Future<bool> isSubscribed(String businessId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await _client
        .from('business_subscriptions')
        .select()
        .eq('user_id', userId)
        .eq('business_id', businessId)
        .maybeSingle();

    return response != null;
  }
}
