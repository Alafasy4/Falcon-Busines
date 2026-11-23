abstract class PaymentGateway {
  String get name;
  String get identifier;

  Future<PaymentResponse> initiatePayment({
    required double amount,
    required String phoneNumber,
    required String reference,
    String? description,
  });
}

class PaymentResponse {
  final bool success;
  final String message;
  final String? transactionId;
  final Map<String, dynamic>? rawData;

  PaymentResponse({
    required this.success,
    required this.message,
    this.transactionId,
    this.rawData,
  });
}
