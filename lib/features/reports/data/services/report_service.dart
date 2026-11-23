import 'package:falcon_business/features/reports/domain/models/expense.dart';
import 'package:falcon_business/features/sales/domain/models/sale.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../../domain/models/report_summary.dart';

class ReportService {
  final SupabaseClient _supabase;

  ReportService(this._supabase);

  Future<ReportSummary> getSummary(String businessId, DateTimeRange period) async {
    final start = DateTime(period.start.year, period.start.month, period.start.day, 0, 0, 0);
    final end = DateTime(period.end.year, period.end.month, period.end.day, 23, 59, 59);

    final results = await Future.wait([
      getSalesForPeriod(businessId, start, end),
      getExpensesForPeriod(businessId, start, end),
      getDebtPaymentsForPeriod(businessId, start, end),
    ]);

    final sales = results[0] as List<Sale>;
    final expenses = results[1] as List<Expense>;
    final debtPayments = results[2] as List<Map<String, dynamic>>;

    int totalSales = 0;
    int totalCost = 0;
    int totalOrders = sales.length;
    int totalCreditSales = 0;

    Map<DateTime, int> dailySales = {};
    Map<DateTime, int> dailyProfit = {};
    Map<DateTime, int> dailyOrders = {};
    Map<String, int> salesByCategory = {};

    for (var sale in sales) {
      totalSales += sale.payableAmount;

      final creditAmount = sale.payableAmount - sale.receivedAmount;
      if (creditAmount > 0) {
        totalCreditSales += creditAmount;
      }

      int saleCost = 0;
      for (var item in sale.items) {
        final cost = (item.buyingPrice ?? 0) * item.quantity;
        saleCost += cost.toInt();
        salesByCategory[item.productName] = (salesByCategory[item.productName] ?? 0) + item.subtotal.toInt();
      }
      totalCost += saleCost;

      final date = DateTime(sale.createdAt.year, sale.createdAt.month, sale.createdAt.day);
      dailySales[date] = (dailySales[date] ?? 0) + sale.payableAmount;
      dailyOrders[date] = (dailyOrders[date] ?? 0) + 1;
      dailyProfit[date] = (dailyProfit[date] ?? 0) + (sale.payableAmount - saleCost);
    }

    int totalExpenses = 0;
    Map<String, int> expensesByCategory = {};

    for (var expense in expenses) {
      totalExpenses += expense.amount;
      expensesByCategory[expense.category] = (expensesByCategory[expense.category] ?? 0) + expense.amount;
    }

    int totalDebtCollected = 0;
    for (var payment in debtPayments) {
      totalDebtCollected += ((payment['amount'] as num) * 100).round();
    }

    final dailyData = dailySales.keys.map((date) {
      return DailyReportData(
        date: date,
        sales: dailySales[date] ?? 0,
        profit: dailyProfit[date] ?? 0,
        orders: dailyOrders[date] ?? 0,
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    // Calculate growth (Today vs Yesterday)
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final yesterdayDate = todayDate.subtract(const Duration(days: 1));

    final todaySales = dailyData.where((d) => d.date.isAtSameMomentAs(todayDate)).firstOrNull?.sales ?? 0;
    final yesterdaySales = dailyData.where((d) => d.date.isAtSameMomentAs(yesterdayDate)).firstOrNull?.sales ?? 0;

    double growth = 0;
    if (yesterdaySales > 0) {
      growth = ((todaySales - yesterdaySales) / yesterdaySales) * 100;
    } else if (todaySales > 0) {
      growth = 100;
    }

    return ReportSummary(
      totalSales: totalSales,
      totalCost: totalCost,
      totalProfit: totalSales - totalCost,
      totalExpenses: totalExpenses,
      netProfit: (totalSales - totalCost) - totalExpenses,
      totalOrders: totalOrders,
      averageOrderValue: totalOrders > 0 ? (totalSales ~/ totalOrders) : 0,
      totalCreditSales: totalCreditSales,
      totalDebtCollected: totalDebtCollected,
      growth: growth,
      salesByCategory: salesByCategory,
      expensesByCategory: expensesByCategory,
      dailyData: dailyData,
    );
  }

  Future<List<Sale>> getSalesForPeriod(String businessId, DateTime start, DateTime end) async {
    final response = await _supabase
        .from('sales')
        .select('*, sale_items(*, products(name, cost_price))')
        .eq('business_id', businessId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String())
        .order('created_at', ascending: false);

    return (response as List).map((json) => Sale.fromJson(json)).toList();
  }

  Future<List<Expense>> getExpensesForPeriod(String businessId, DateTime start, DateTime end) async {
    final response = await _supabase
        .from('expenses')
        .select()
        .eq('business_id', businessId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String())
        .order('created_at', ascending: false);

    return (response as List).map((json) => Expense.fromJson(json)).toList();
  }

  Future<List<Map<String, dynamic>>> getDebtPaymentsForPeriod(String businessId, DateTime start, DateTime end) async {
    final response = await _supabase
        .from('debt_payments')
        .select()
        .eq('business_id', businessId)
        .gte('created_at', start.toIso8601String())
        .lte('created_at', end.toIso8601String());

    return List<Map<String, dynamic>>.from(response);
  }
}
