import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  // --dart-define values (lazima ziandikwe moja kwa moja kama const)
  static const _dSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _dSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _dMpesaConsumerKey = String.fromEnvironment('MPESA_CONSUMER_KEY');
  static const _dMpesaConsumerSecret = String.fromEnvironment('MPESA_CONSUMER_SECRET');
  static const _dMpesaBaseUrl = String.fromEnvironment('MPESA_BASE_URL');
  static const _dMpesaApiKey = String.fromEnvironment('MPESA_API_KEY');
  static const _dMpesaPublicKey = String.fromEnvironment('MPESA_PUBLIC_KEY');
  static const _dMpesaOrgCode = String.fromEnvironment('MPESA_ORG_CODE');
  static const _dAzamPayApiKey = String.fromEnvironment('AZAMPAY_API_KEY');
  static const _dAzamPayAppName = String.fromEnvironment('AZAMPAY_APP_NAME');
  static const _dAzamPaySandbox = String.fromEnvironment('AZAMPAY_SANDBOX');

  static String get supabaseUrl => _get('SUPABASE_URL', _dSupabaseUrl);
  static String get supabaseAnonKey => _get('SUPABASE_ANON_KEY', _dSupabaseAnonKey);

  // M-Pesa Tanzanian (Vodacom) / Payment Gateway Config
  static String get mpesaConsumerKey =>
      _get('MPESA_CONSUMER_KEY', _dMpesaConsumerKey);
  static String get mpesaConsumerSecret =>
      _get('MPESA_CONSUMER_SECRET', _dMpesaConsumerSecret);
  static String get mpesaBaseUrl => _get(
    'MPESA_BASE_URL',
    _dMpesaBaseUrl,
    defaultValue: 'https://openapi.m-pesa.com/sandbox/',
  );
  static String get mpesaApiKey => _get('MPESA_API_KEY', _dMpesaApiKey);
  static String get mpesaPublicKey =>
      _get('MPESA_PUBLIC_KEY', _dMpesaPublicKey);
  static String get mpesaOrgCode =>
      _get('MPESA_ORG_CODE', _dMpesaOrgCode, defaultValue: '000000');

  // AzamPay Config
  static String get azamPayApiKey => _get('AZAMPAY_API_KEY', _dAzamPayApiKey);
  static String get azamPayAppName => _get(
    'AZAMPAY_APP_NAME',
    _dAzamPayAppName,
    defaultValue: 'FalconBusiness Business',
  );
  static bool get azamPaySandbox =>
      _getBool('AZAMPAY_SANDBOX', _dAzamPaySandbox, defaultValue: true);

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // Inasoma dotenv (kama imeload), kisha --dart-define, kisha default
  static String _get(
      String key,
      String dartDefineValue, {
        String defaultValue = '',
      }) {
    if (dotenv.isInitialized) {
      final fromDotEnv = dotenv.maybeGet(key);
      if (fromDotEnv != null && fromDotEnv.isNotEmpty) {
        return fromDotEnv;
      }
    }
    if (dartDefineValue.isNotEmpty) return dartDefineValue;
    return defaultValue;
  }

  static bool _getBool(
      String key,
      String dartDefineValue, {
        bool defaultValue = false,
      }) {
    final val = _get(key, dartDefineValue);
    if (val.isEmpty) return defaultValue;
    return val.toLowerCase() == 'true';
  }
}