import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';

abstract final class SupabaseService {
  static Future<void> initialize() async {
    if (!AppConfig.isConfigured) {
      throw StateError(
        'Supabase configuration is missing.',
      );
    }

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  static SupabaseClient get client =>
      Supabase.instance.client;
}
