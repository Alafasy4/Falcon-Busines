import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_service.dart';

abstract final class OnboardingService {
  static SupabaseClient get _client => SupabaseService.client;

  static Future<String> createBusiness({
    required String name,
    String businessType = 'general_shop',
    String? phone,
    String? email,
    String? address,
    String currency = 'TZS',
    String salesChannel = 'offline',
  }) async {
    final response = await _client.rpc(
      'create_business_for_current_user',
      params: {
        'p_name': name,
        'p_business_type': businessType,
        'p_phone': phone,
        'p_email': email,
        'p_address': address,
        'p_currency': currency,
        'p_sales_channel': salesChannel,
      },
    );

    return response as String;
  }
}
