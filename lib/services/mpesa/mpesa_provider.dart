import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import 'mpesa_service.dart';

final mpesaServiceProvider = Provider.autoDispose<MpesaService>((ref) {
  return MpesaService(
    consumerKey: AppConfig.mpesaConsumerKey,
    consumerSecret: AppConfig.mpesaConsumerSecret,
    baseUrl: AppConfig.mpesaBaseUrl,
    apiKey: AppConfig.mpesaApiKey,
    publicKey: AppConfig.mpesaPublicKey,
    orgCode: AppConfig.mpesaOrgCode,
  );
});
