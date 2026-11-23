import 'dart:convert';
import 'package:http/http.dart' as http;
import 'payment_gateway.dart';

/// AzamPay Integration for Tanzania
/// Documentation: https://azampay.co.tz/
class AzamPayGateway implements PaymentGateway {
  final String apiKey;
  final String appName;
  final bool sandbox;

  AzamPayGateway({
    required this.apiKey,
    required this.appName,
    this.sandbox = true,
  });

  @override
  String get name => 'AzamPay';

  @override
  String get identifier => 'azampay';

  // AzamPay usually requires a token before making checkout requests
  String get _authUrl => sandbox
      ? 'https://sandbox.azampay.co.tz/api/v1/Partner/Authenticate'
      : 'https://checkout.azampay.co.tz/api/v1/Partner/Authenticate';

  String get _checkoutUrl => sandbox
      ? 'https://sandbox.azampay.co.tz/api/v1/Checkout/MobilePayment'
      : 'https://checkout.azampay.co.tz/api/v1/Checkout/MobilePayment';

  Future<String?> _getAuthToken() async {
    try {
      final response = await http.post(
        Uri.parse(_authUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'apiKey': apiKey,
          'appName': appName,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['token'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<PaymentResponse> initiatePayment({
    required double amount,
    required String phoneNumber,
    required String reference,
    String? description,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return PaymentResponse(
          success: false,
          message: 'Authentication with AzamPay failed',
        );
      }

      // Normalize phone for AzamPay (usually 255...)
      String phone = phoneNumber.replaceAll('+', '').trim();
      if (phone.startsWith('0')) {
        phone = '255${phone.substring(1)}';
      } else if (!phone.startsWith('255')) {
        phone = '255$phone';
      }

      final response = await http.post(
        Uri.parse(_checkoutUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'accountNumber': phone,
          'amount': amount.toString(),
          'currency': 'TZS',
          'externalId': reference,
          'provider': _getProvider(phone),
          'additionalProperties': {
            'description': description ?? 'Payment for $reference',
          }
        }),
      );

      final data = json.decode(response.body);

      // AzamPay success response varies, but usually 200 with success: true
      if (response.statusCode == 200 && (data['success'] == true || data['status'] == 'Success')) {
        return PaymentResponse(
          success: true,
          message: 'Payment initiated. Please check your phone for the PIN prompt.',
          transactionId: data['transactionId'] ?? data['reference'],
          rawData: data,
        );
      } else {
        return PaymentResponse(
          success: false,
          message: data['message'] ?? 'Payment initiation failed',
          rawData: data,
        );
      }
    } catch (e) {
      return PaymentResponse(
        success: false,
        message: 'AzamPay Error: ${e.toString()}',
      );
    }
  }

  String _getProvider(String phone) {
    // Basic prefix detection for TZ providers
    if (phone.startsWith('25574') || phone.startsWith('25575') || phone.startsWith('25576')) {
      return 'Mpesa';
    } else if (phone.startsWith('25565') || phone.startsWith('25567') || phone.startsWith('25571')) {
      return 'Tigo';
    } else if (phone.startsWith('25568') || phone.startsWith('25569') || phone.startsWith('25578')) {
      return 'Airtel';
    } else if (phone.startsWith('25562') || phone.startsWith('25561')) {
      return 'Halopesa';
    }
    return 'Mpesa'; // Default
  }
}
