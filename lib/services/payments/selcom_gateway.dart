import 'payment_gateway.dart';

class SelcomGateway implements PaymentGateway {
  final String apiKey;
  final String apiSecret;

  SelcomGateway({required this.apiKey, required this.apiSecret});

  @override
  String get name => 'Selcom';

  @override
  String get identifier => 'selcom';

  @override
  Future<PaymentResponse> initiatePayment({
    required double amount,
    required String phoneNumber,
    required String reference,
    String? description,
  }) async {
    // Placeholder for Selcom implementation
    // Selcom often uses a digest-based auth (HMAC-SHA256)
    return PaymentResponse(
      success: false,
      message: 'Selcom integration coming soon',
    );
  }
}
