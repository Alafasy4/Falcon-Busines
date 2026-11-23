import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../mpesa/mpesa_service.dart';
import '../mpesa/mpesa_provider.dart';
import 'azampay_gateway.dart';
import 'payment_gateway.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) {
  final mpesaService = ref.watch(mpesaServiceProvider);
  return PaymentService(mpesaService);
});

class PaymentService {
  final MpesaService _mpesaService;

  PaymentService(this._mpesaService);

  Future<PaymentResponse> payWithMpesa({
    required String phone,
    required double amount,
    required String reference,
  }) async {
    try {
      final result = await _mpesaService.stkPush(
        phoneNumber: phone,
        amount: amount,
        accountReference: reference,
        transactionDesc: 'Payment for $reference',
      );

      // Map M-Pesa response to generic PaymentResponse
      // Note: Vodacom TZ Open API status codes vary
      return PaymentResponse(
        success: true,
        message: 'Request sent to phone',
        transactionId: result['output_TransactionID'] ?? '',
        rawData: result,
      );
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<PaymentResponse> payWithAzamPay({
    required String phone,
    required double amount,
    required String reference,
  }) async {
    final gateway = AzamPayGateway(
      apiKey: AppConfig.azamPayApiKey,
      appName: AppConfig.azamPayAppName,
      sandbox: AppConfig.azamPaySandbox,
    );

    return gateway.initiatePayment(
      amount: amount,
      phoneNumber: phone,
      reference: reference,
    );
  }
}
