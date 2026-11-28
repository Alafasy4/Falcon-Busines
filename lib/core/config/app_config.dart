import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  static String get supabaseUrl => _get('SUPABASE_URL');
  static String get supabaseAnonKey => _get('SUPABASE_ANON_KEY');

  // M-Pesa Tanzanian (Vodacom) / Payment Gateway Config
  static String get mpesaConsumerKey => _get('MPESA_CONSUMER_KEY');
  static String get mpesaConsumerSecret => _get('MPESA_CONSUMER_SECRET');
  static String get mpesaBaseUrl => _get('MPESA_BASE_URL', defaultValue: 'https://openapi.m-pesa.com/sandbox/');
  static String get mpesaApiKey => _get('MPESA_API_KEY');
  static String get mpesaPublicKey => _get('MPESA_PUBLIC_KEY');
  static String get mpesaOrgCode => _get('MPESA_ORG_CODE', defaultValue: '000000');

  // AzamPay Config
  static String get azamPayApiKey => _get('AZAMPAY_API_KEY');
  static String get azamPayAppName => _get('AZAMPAY_APP_NAME', defaultValue: 'FalconBusiness Business');
  static bool get azamPaySandbox => _getBool('AZAMPAY_SANDBOX', defaultValue: true);

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty;

  // Helper to read from .env with fallback to --dart-define
  static String _get(String key, {String defaultValue = ''}) {
    final fromDotEnv = dotenv.env[key];
    if (fromDotEnv != null && fromDotEnv.isNotEmpty) {
      return fromDotEnv;
    }
    return String.fromEnvironment(key, defaultValue: defaultValue);
  }

  static bool _getBool(String key, {bool defaultValue = false}) {
    final val = _get(key);
    if (val.isEmpty) return defaultValue;
    return val.toLowerCase() == 'true';
  }
}

