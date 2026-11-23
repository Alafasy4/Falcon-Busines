import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:developer' as developer;
import '../../../../services/supabase/supabase_service.dart';
import '../../domain/models/product.dart';
import '../../domain/models/stock_movement.dart';

abstract final class InventoryService {
  static SupabaseClient get _client => SupabaseService.client;

  static Future<List<Product>> getProducts(String businessId) async {
    final response = await _client
        .from('products')
        .select()
        .eq('business_id', businessId)
        .order('name');

    return (response as List).map((json) => Product.fromJson(json)).toList();
  }

  static Future<Product> createProduct(Product product, {String? imageToUploadUrl}) async {
    String? finalImageUrl = product.imageUrl;

    // Ikiwa kuna picha ya mtandaoni iliyochaguliwa, tunaipakia kwenye storage yetu
    if (imageToUploadUrl != null) {
      try {
        final response = await http.get(Uri.parse(imageToUploadUrl));
        if (response.statusCode == 200) {
          final bytes = response.bodyBytes;
          final fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final path = 'products/$fileName';

          await _client.storage.from('inventory').uploadBinary(
                path,
                bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
              );
          finalImageUrl = _client.storage.from('inventory').getPublicUrl(path);
        }
      } catch (e) {
        developer.log('Error uploading online image', error: e);
      }
    }

    final response = await _client
        .from('products')
        .insert(product.copyWith(imageUrl: finalImageUrl).toJson(includeId: false))
        .select()
        .maybeSingle();

    if (response == null) {
      throw Exception('Imeshindwa kuhifadhi bidhaa. Hakikisha una uanachama wa biashara hii.');
    }

    return Product.fromJson(response);
  }

  static Future<Product> updateProduct(Product product, {String? imageToUploadUrl}) async {
    String? finalImageUrl = product.imageUrl;

    if (imageToUploadUrl != null) {
      try {
        final response = await http.get(Uri.parse(imageToUploadUrl));
        if (response.statusCode == 200) {
          final bytes = response.bodyBytes;
          final fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final path = 'products/$fileName';

          await _client.storage.from('inventory').uploadBinary(
                path,
                bytes,
                fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
              );
          finalImageUrl = _client.storage.from('inventory').getPublicUrl(path);
        }
      } catch (e) {
        developer.log('Error uploading online image', error: e);
      }
    }

    final response = await _client
        .from('products')
        .update(product.copyWith(imageUrl: finalImageUrl).toJson())
        .eq('id', product.id)
        .select()
        .maybeSingle();

    if (response == null) throw Exception('Imeshindwa kusasisha bidhaa');
    return Product.fromJson(response);
  }

  static Future<void> bulkCreateProducts(List<Product> products) async {
    final productsJson = products.map((p) => p.toJson(includeId: false)).toList();
    await _client.from('products').insert(productsJson);
  }

  static Future<void> deleteProduct(String productId) async {
    await _client.from('products').delete().eq('id', productId);
  }

  // Stock Movements
  static Future<List<StockMovement>> getStockMovements(String productId, String businessId) async {
    final response = await _client
        .from('inventory_movements')
        .select()
        .eq('product_id', productId)
        .eq('business_id', businessId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => StockMovement.fromJson(json)).toList();
  }

  static Future<void> adjustStock({
    required String productId,
    required String businessId,
    required double quantity,
    required StockMovementType type,
    String? reason,
    String? referenceType,
    String? referenceId,
    int? newCostPrice,
  }) async {
    String dbType;
    double finalQuantity = quantity;

    switch (type) {
      case StockMovementType.addition:
        dbType = 'stock_in';
        finalQuantity = quantity.abs(); // Hakikisha ni chanya
        break;
      case StockMovementType.reduction:
        dbType = 'adjustment';
        finalQuantity = -quantity.abs(); // Hakikisha ni hasi kwa kupunguza
        break;
      case StockMovementType.adjustment:
        dbType = 'adjustment';
        finalQuantity = quantity; // Hapa tunapokea delta (mf. -2 au +5)
        break;
    }

    // 1. Create Stock Movement record
    await _client.from('inventory_movements').insert({
      'product_id': productId,
      'business_id': businessId,
      'quantity': finalQuantity,
      'type': dbType,
      'reason': reason,
      'reference_type': referenceType ?? 'manual',
      'reference_id': referenceId,
      'created_by': _client.auth.currentUser?.id,
    });

    // 2. Update product cost price if it's a Stock In and a new price is provided
    if (type == StockMovementType.addition && newCostPrice != null) {
      await _client.from('products').update({
        'cost_price': newCostPrice,
      }).eq('id', productId);
    }
  }
}
