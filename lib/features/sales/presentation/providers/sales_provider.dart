import 'package:falcon_business/features/dashboard/presentation/pages/dashboard_page.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/business/presentation/providers/business_provider.dart';
import '../../../../features/business/domain/models/audit_log.dart';
import '../../../../services/supabase/supabase_service.dart';
import '../../data/services/sales_service.dart';
import '../../domain/models/sale.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final salesServiceProvider = Provider((ref) => SalesService(SupabaseService.client));

final salesHistoryProvider = AsyncNotifierProvider.autoDispose<SalesHistoryNotifier, List<Sale>>(
  SalesHistoryNotifier.new,
);

class SalesFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final PaymentMethod? paymentMethod;

  const SalesFilter({
    this.startDate,
    this.endDate,
    this.paymentMethod,
  });

  SalesFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    PaymentMethod? paymentMethod,
    bool clearDate = false,
    bool clearMethod = false,
  }) {
    return SalesFilter(
      startDate: clearDate ? null : (startDate ?? this.startDate),
      endDate: clearDate ? null : (endDate ?? this.endDate),
      paymentMethod: clearMethod ? null : (paymentMethod ?? this.paymentMethod),
    );
  }

  bool get isEmpty => startDate == null && endDate == null && paymentMethod == null;
}

class SalesHistoryNotifier extends AsyncNotifier<List<Sale>> {
  RealtimeChannel? _channel;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  static const int _pageSize = 20;
  SalesFilter _filter = const SalesFilter();

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  SalesFilter get filter => _filter;

  @override
  FutureOr<List<Sale>> build() async {
    final membership = ref.watch(currentBusinessMembershipProvider).value;
    final businessId = membership?['business_id']?.toString();

    if (businessId == null) return [];

    // Kuanzisha Realtime listener
    _subscribeToSalesChanges(businessId);

    // Safisha channel wakati provider inapofungwa
    ref.onDispose(() {
      _channel?.unsubscribe();
    });

    return _fetchSales(businessId);
  }

  Future<List<Sale>> _fetchSales(String businessId, {int offset = 0}) async {
    return ref.read(salesServiceProvider).getSalesHistory(
          businessId,
          limit: _pageSize,
          offset: offset,
          startDate: _filter.startDate,
          endDate: _filter.endDate,
          paymentMethod: _filter.paymentMethod?.name,
        );
  }

  Future<void> setFilter(SalesFilter filter) async {
    _filter = filter;
    state = const AsyncValue.loading();
    final membership = ref.read(currentBusinessMembershipProvider).value;
    final businessId = membership?['business_id']?.toString();
    if (businessId == null) return;

    try {
      final sales = await _fetchSales(businessId);
      _hasMore = sales.length == _pageSize;
      state = AsyncValue.data(sales);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    final membership = ref.read(currentBusinessMembershipProvider).value;
    final businessId = membership?['business_id']?.toString();
    if (businessId == null) return;

    _isLoadingMore = true;

    try {
      final currentSales = state.value ?? [];
      final moreSales = await _fetchSales(businessId, offset: currentSales.length);

      _hasMore = moreSales.length == _pageSize;
      state = AsyncValue.data([...currentSales, ...moreSales]);
    } catch (e) {
      // In pagination, we might not want to replace the whole state with error
    } finally {
      _isLoadingMore = false;
    }
  }

  void _subscribeToSalesChanges(String businessId) {
    _channel?.unsubscribe();

    _channel = SupabaseService.client
        .channel('public:sales:business=$businessId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'sales',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'business_id',
            value: businessId,
          ),
          callback: (payload) async {
            // Badala ya ku-refresh kila kitu, tunaweza ku-fetch upya list
            // au ku-update item moja tu kwa ufanisi zaidi.
            await refresh();
          },
        )
        .subscribe();
  }

  Future<void> refresh() async {
    final membership = ref.read(currentBusinessMembershipProvider).value;
    final businessId = membership?['business_id']?.toString();
    if (businessId == null) return;

    final updatedSales = await _fetchSales(businessId);
    _hasMore = updatedSales.length == _pageSize;
    state = AsyncValue.data(updatedSales);
  }

  Future<Sale> addSale(Sale sale) async {
    final saleId = await ref.read(salesServiceProvider).createSale(sale);

    // Audit Log
    await ref.read(auditServiceProvider).log(
          businessId: sale.businessId,
          action: AuditAction.processSale,
          targetType: 'sale',
          targetId: saleId,
          details: {
            'total_amount': sale.totalAmount,
            'payable_amount': sale.payableAmount,
            'payment_method': sale.paymentMethod,
            'items_count': sale.items.length,
          },
        );

    final newSale = Sale(
      id: saleId,
      businessId: sale.businessId,
      customerId: sale.customerId,
      userId: sale.userId,
      totalAmount: sale.totalAmount,
      discountAmount: sale.discountAmount,
      taxAmount: sale.taxAmount,
      payableAmount: sale.payableAmount,
      receivedAmount: sale.receivedAmount,
      changeAmount: sale.changeAmount,
      paymentMethod: sale.paymentMethod,
      status: sale.status,
      items: sale.items,
      createdAt: sale.createdAt,
    );
    await refresh();
    return newSale;
  }
}

final dailySalesTotalProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final now = DateTime.now();
    final todaySales = sales.where((s) =>
        s.createdAt.year == now.year &&
        s.createdAt.month == now.month &&
        s.createdAt.day == now.day);
    return todaySales.fold(0, (sum, s) => sum + s.payableAmount);
  });
});

final yesterdaySalesTotalProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdaySales = sales.where((s) =>
        s.createdAt.year == yesterday.year &&
        s.createdAt.month == yesterday.month &&
        s.createdAt.day == yesterday.day);
    return yesterdaySales.fold(0, (sum, s) => sum + s.payableAmount);
  });
});

final salesGrowthPercentageProvider = Provider.autoDispose<AsyncValue<double>>((ref) {
  final todayAsync = ref.watch(dailySalesTotalProvider);
  final yesterdayAsync = ref.watch(yesterdaySalesTotalProvider);

  return todayAsync.when(
    data: (today) => yesterdayAsync.when(
      data: (yesterday) {
        if (yesterday == 0) return AsyncValue.data(today > 0 ? 100.0 : 0.0);
        return AsyncValue.data(((today - yesterday) / yesterday) * 100);
      },
      loading: () => const AsyncLoading(),
      error: (e, st) => AsyncValue.error(e, st),
    ),
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

final weeklySalesChartDataProvider = Provider.autoDispose<AsyncValue<List<MapEntry<DateTime, int>>>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final now = DateTime.now();
    // Tengeneza siku 7 zilizopita kwa usalama
    final last7Days = List.generate(7, (i) => now.subtract(Duration(days: i))).reversed.toList();

    return last7Days.map((date) {
      final dailyTotal = sales
          .where((s) =>
            s.createdAt.year == date.year &&
            s.createdAt.month == date.month &&
            s.createdAt.day == date.day)
          .fold(0, (sum, s) => sum + s.payableAmount);
      return MapEntry(date, dailyTotal);
    }).toList();
  });
});

final dailyOrdersCountProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final now = DateTime.now();
    return sales.where((s) =>
        s.createdAt.year == now.year &&
        s.createdAt.month == now.month &&
        s.createdAt.day == now.day).length;
  });
});

final yesterdayOrdersCountProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return sales.where((s) =>
        s.createdAt.year == yesterday.year &&
        s.createdAt.month == yesterday.month &&
        s.createdAt.day == yesterday.day).length;
  });
});

final ordersGrowthPercentageProvider = Provider.autoDispose<AsyncValue<double>>((ref) {
  final todayAsync = ref.watch(dailyOrdersCountProvider);
  final yesterdayAsync = ref.watch(yesterdayOrdersCountProvider);

  return todayAsync.when(
    data: (today) => yesterdayAsync.when(
      data: (yesterday) {
        if (yesterday == 0) return AsyncValue.data(today > 0 ? 100.0 : 0.0);
        return AsyncValue.data(((today - yesterday) / yesterday) * 100);
      },
      loading: () => const AsyncLoading(),
      error: (e, st) => AsyncValue.error(e, st),
    ),
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

final totalCustomersProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    final customers = sales
        .map((s) => s.customerId)
        .where((id) => id != null && id.isNotEmpty)
        .cast<String>()
        .toSet();
    return customers.length;
  });
});

final masterTotalCreditProvider = FutureProvider.autoDispose<int>((ref) async {
  final memberships = ref.watch(userBusinessesMembershipProvider).value;
  if (memberships == null || memberships.isEmpty) return 0;

  int totalCredit = 0;
  final salesService = ref.read(salesServiceProvider);

  for (var m in memberships) {
    final businessId = m['business_id'] as String;
    // For simplicity, fetch recent sales and calculate credit.
    // In a real app, you might have a dedicated credit service or a specialized query.
    final sales = await salesService.getSalesHistory(businessId, limit: 1000);
    totalCredit += sales.fold(0, (sum, s) => sum + (s.payableAmount - s.receivedAmount));
  }

  return totalCredit;
});

final totalCreditProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final isMaster = ref.watch(isMasterDashboardProvider);
  if (isMaster) {
    return ref.watch(masterTotalCreditProvider);
  }

  final salesAsync = ref.watch(salesHistoryProvider);
  return salesAsync.whenData((sales) {
    return sales.fold(0, (sum, s) => sum + (s.payableAmount - s.receivedAmount));
  });
});

final creditCollectedProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  // This would typically involve looking at a 'credit_payments' table
  // For now, let's assume it's part of the sales logic where paid > 0 but < total
  // Or just return 0 if we don't have a payments table yet.
  return const AsyncValue.data(0);
});

