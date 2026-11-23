class ReportSummary {
  final int totalSales; // In cents (Gross Revenue)
  final int totalCost; // In cents (COGS)
  final int totalProfit; // In cents (Gross Profit)
  final int totalExpenses; // In cents
  final int netProfit; // In cents
  final int totalOrders;
  final int averageOrderValue; // In cents
  final int totalCreditSales; // In cents
  final int totalDebtCollected; // In cents
  final double growth;
  final Map<String, int> salesByCategory;
  final Map<String, int> expensesByCategory;
  final List<DailyReportData> dailyData;

  ReportSummary({
    required this.totalSales,
    required this.totalCost,
    required this.totalProfit,
    required this.totalExpenses,
    required this.netProfit,
    required this.totalOrders,
    required this.averageOrderValue,
    this.totalCreditSales = 0,
    this.totalDebtCollected = 0,
    this.growth = 0,
    required this.salesByCategory,
    required this.expensesByCategory,
    required this.dailyData,
  });

  factory ReportSummary.empty() => ReportSummary(
        totalSales: 0,
        totalCost: 0,
        totalProfit: 0,
        totalExpenses: 0,
        netProfit: 0,
        totalOrders: 0,
        averageOrderValue: 0,
        totalCreditSales: 0,
        totalDebtCollected: 0,
        growth: 0,
        salesByCategory: {},
        expensesByCategory: {},
        dailyData: [],
      );

  ReportSummary copyWith({
    int? totalSales,
    int? totalCost,
    int? totalProfit,
    int? totalExpenses,
    int? netProfit,
    int? totalOrders,
    int? averageOrderValue,
    int? totalCreditSales,
    int? totalDebtCollected,
    double? growth,
    Map<String, int>? salesByCategory,
    Map<String, int>? expensesByCategory,
    List<DailyReportData>? dailyData,
  }) {
    return ReportSummary(
      totalSales: totalSales ?? this.totalSales,
      totalCost: totalCost ?? this.totalCost,
      totalProfit: totalProfit ?? this.totalProfit,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      netProfit: netProfit ?? this.netProfit,
      totalOrders: totalOrders ?? this.totalOrders,
      averageOrderValue: averageOrderValue ?? this.averageOrderValue,
      totalCreditSales: totalCreditSales ?? this.totalCreditSales,
      totalDebtCollected: totalDebtCollected ?? this.totalDebtCollected,
      growth: growth ?? this.growth,
      salesByCategory: salesByCategory ?? this.salesByCategory,
      expensesByCategory: expensesByCategory ?? this.expensesByCategory,
      dailyData: dailyData ?? this.dailyData,
    );
  }

  ReportSummary operator +(ReportSummary other) {
    final newSalesByCategory = Map<String, int>.from(salesByCategory);
    other.salesByCategory.forEach((key, value) {
      newSalesByCategory[key] = (newSalesByCategory[key] ?? 0) + value;
    });

    final newExpensesByCategory = Map<String, int>.from(expensesByCategory);
    other.expensesByCategory.forEach((key, value) {
      newExpensesByCategory[key] = (newExpensesByCategory[key] ?? 0) + value;
    });

    final dailyMap = <DateTime, DailyReportData>{};
    for (var data in dailyData) {
      dailyMap[data.date] = data;
    }
    for (var otherData in other.dailyData) {
      final existing = dailyMap[otherData.date];
      if (existing != null) {
        dailyMap[otherData.date] = DailyReportData(
          date: otherData.date,
          sales: existing.sales + otherData.sales,
          profit: existing.profit + otherData.profit,
          orders: existing.orders + otherData.orders,
        );
      } else {
        dailyMap[otherData.date] = otherData;
      }
    }

    final newDailyData = dailyMap.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    final newTotalOrders = totalOrders + other.totalOrders;
    final newTotalSales = totalSales + other.totalSales;

    return ReportSummary(
      totalSales: newTotalSales,
      totalCost: totalCost + other.totalCost,
      totalProfit: totalProfit + other.totalProfit,
      totalExpenses: totalExpenses + other.totalExpenses,
      netProfit: netProfit + other.netProfit,
      totalOrders: newTotalOrders,
      averageOrderValue: newTotalOrders > 0 ? (newTotalSales ~/ newTotalOrders) : 0,
      totalCreditSales: totalCreditSales + other.totalCreditSales,
      totalDebtCollected: totalDebtCollected + other.totalDebtCollected,
      growth: (growth + other.growth) / 2, // Simple average of growth
      salesByCategory: newSalesByCategory,
      expensesByCategory: newExpensesByCategory,
      dailyData: newDailyData,
    );
  }
}

class DailyReportData {
  final DateTime date;
  final int sales;
  final int profit;
  final int orders;

  DailyReportData({
    required this.date,
    required this.sales,
    required this.profit,
    required this.orders,
  });
}
