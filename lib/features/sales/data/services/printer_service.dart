import '../../domain/models/sale.dart';

class PrinterService {
  // Tumeondoa Bluetooth kwa sasa ili app iweze kufanya kazi
  static Future<bool> printReceipt(Sale sale, String businessName, String currency) async {
    // Kwa sasa hairudishi kitu (Disabled)
    return false;
  }
}
