import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLanguage { swahili, english }

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    return AppLanguage.swahili;
  }

  void toggleLanguage() {
    state = state == AppLanguage.swahili ? AppLanguage.english : AppLanguage.swahili;
  }

  void setLanguage(AppLanguage language) {
    state = language;
  }

  bool get isSwahili => state == AppLanguage.swahili;
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);

class L10n {
  final AppLanguage language;
  L10n(this.language);

  String translate(String sw, String en) => language == AppLanguage.swahili ? sw : en;

  // Common Labels
  String get sales => translate('Mauzo', 'Sales');
  String get expenses => translate('Matumizi', 'Expenses');
  String get profit => translate('Faida', 'Profit');
  String get reports => translate('Ripoti', 'Reports');
  String get settings => translate('Mipangilio', 'Settings');
  String get inventory => translate('Stoku', 'Inventory');
  String get customers => translate('Wateja', 'Customers');
  String get debt => translate('Deni', 'Debt');

  // Financial terms
  String get netProfit => translate('Faida Halisi', 'Net Profit');
  String get grossProfit => translate('Faida Ghafi', 'Gross Profit');
  String get totalSales => translate('Jumla ya Mauzo', 'Total Sales');
  String get creditSales => translate('Mauzo ya Mkopo', 'Credit Sales');
  String get debtCollected => translate('Deni Lililolipwa', 'Debt Collected');
  String get costOfGoods => translate('Gharama ya Bidhaa', 'Cost of Goods');
  String get orderCount => translate('Idadi ya Oda', 'Order Count');
  String get avgOrderValue => translate('Wastani wa Oda', 'Avg Order Value');

  // PDF & Receipts
  String get financialReport => translate('RIPOTI YA KIFEDHA', 'FINANCIAL REPORT');
  String get receipt => translate('RISITI', 'RECEIPT');
  String get creditReceipt => translate('RISITI YA MKOPO', 'CREDIT RECEIPT');
  String get date => translate('Tarehe', 'Date');
  String get item => translate('Bidhaa', 'Item');
  String get quantityShort => translate('Idadi', 'Qty');
  String get total => translate('Jumla', 'Total');
  String get paymentMethod => translate('Njia ya Malipo', 'Payment');
  String get thankYou => translate('Asante kwa kufanya biashara nasi!', 'Thank you for your business!');
  String get period => translate('Kipindi', 'Period');
  String get generatedAt => translate('Imetolewa', 'Generated at');
  String get page => translate('Ukurasa', 'Page');
  String get of => translate('wa', 'of');
  String get dailyBreakdown => translate('Mchanganuo wa Kila Siku', 'Daily Breakdown');
  String get orders => translate('Oda', 'Orders');
  String get keyIndicators => translate('Viashiria Muhimu', 'Key Indicators');
  String get salesTrend => translate('Mwenendo wa Mauzo', 'Sales Trend');
  String get salesAnalytics => translate('Uchambuzi wa Mauzo', 'Sales Analytics');
  String get noSalesYet => translate('Hakuna mauzo bado', 'No sales yet');
  String get noExpensesYet => translate('Hakuna matumizi bado', 'No expenses yet');
  String get deleteExpense => translate('Futa Matumizi?', 'Delete Expense?');
  String get deleteExpenseConfirm => translate(
        'Je, una uhakika unataka kufuta rekodi hii ya matumizi? Hatua hii hairudi nyuma.',
        'Are you sure you want to delete this expense record? This action cannot be undone.',
      );
  String get cancel => translate('Ghairi', 'Cancel');
  String get delete => translate('Futa', 'Delete');
  String get recordExpense => translate('Rekodi Matumizi', 'Record Expense');
  String get expenseCategory => translate('Kundi la Matumizi', 'Expense Category');
  String get amount => translate('Kiasi', 'Amount');
  String get descriptionOptional => translate('Maelezo (Hiari)', 'Description (Optional)');
  String get saveExpense => translate('Hifadhi Matumizi', 'Save Expense');
  String get categoryRequired => translate('Kundi linahitajika', 'Category is required');
  String get amountRequired => translate('Kiasi kinahitajika', 'Amount is required');
  String get enterValidAmount => translate('Ingiza kiasi sahihi', 'Enter a valid amount');
  String get recordExpenseHint => translate('Mf. Kodi, Chakula, Usafiri', 'e.g. Rent, Food, Transport');
  String get recordExpenseDescHint =>
      translate('Maelezo ya ziada ya matumizi haya...', 'Additional details for this expense...');
  String get recordExpenseEmptyState => translate(
        'Rekodi matumizi yako ya kila siku hapa ili kupata uchambuzi wa faida ya biashara yako.',
        'Record your daily expenses here to get an analysis of your business profit.',
      );
  String get netLoss => translate('HASARA HALISI', 'NET LOSS');
  String get permissionRequired => translate('Ruhusa Inahitajika', 'Permission Required');
  String get noPermissionReport => translate(
        'Huna ruhusa ya kuona ripoti za biashara hii. Wasiliana na mmiliki wa biashara.',
        'You do not have permission to view reports for this business. Contact the owner.',
      );

  // Receipt Page Specific
  String get pendingPayment => translate('Inasubiri Malipo...', 'Pending Payment...');
  String get completeTransactionOnPhone =>
      translate('Tafadhali kamilisha muamala kwenye simu yako', 'Please complete the transaction on your phone');
  String get paymentFailed => translate('Malipo Yamefeli', 'Payment Failed');
  String get salesCompleted => translate('Mauzo Yamekamilika!', 'Sales Completed!');
  String get price => translate('Bei', 'Price');
  String get subtotal => translate('Jumla Ndogo', 'Subtotal');
  String get tax => translate('Kodi (VAT)', 'Tax (VAT)');
  String get discount => translate('Punguzo', 'Discount');
  String get grandTotal => translate('JUMLA KUU', 'GRAND TOTAL');
  String get shareReceipt => translate('Share Risiti', 'Share Receipt');
  String get newSale => translate('Mauzo Mapya', 'New Sale');
  String get goBack => translate('Rudi Nyuma', 'Go Back');
}

final l10nProvider = Provider((ref) {
  final lang = ref.watch(languageProvider);
  return L10n(lang);
});
