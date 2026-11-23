import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/expense.dart';
import '../../data/services/expense_service.dart';
import '../../../business/presentation/providers/business_provider.dart';

final expensesProvider = AsyncNotifierProvider.autoDispose<ExpensesNotifier, List<Expense>>(ExpensesNotifier.new);

class ExpensesNotifier extends AsyncNotifier<List<Expense>> {
  bool _hasMore = true;
  bool _isLoadingMore = false;
  static const int _pageSize = 20;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  @override
  FutureOr<List<Expense>> build() async {
    final isAdmin = ref.watch(isAdminProvider);
    if (!isAdmin) return []; // Staff hawezi kuona list ya matumizi

    final business = ref.watch(tenantBusinessProvider).value;
    if (business == null) return [];

    final expenses = await ExpenseService.getExpenses(business.id, limit: _pageSize);
    _hasMore = expenses.length == _pageSize;
    return expenses;
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    final business = ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    _isLoadingMore = true;
    try {
      final currentExpenses = state.value ?? [];
      final moreExpenses = await ExpenseService.getExpenses(
        business.id,
        limit: _pageSize,
        offset: currentExpenses.length,
      );

      _hasMore = moreExpenses.length == _pageSize;
      state = AsyncValue.data([...currentExpenses, ...moreExpenses]);
    } catch (e) {
      // Handle error
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> addExpense({
    required String category,
    required int amount, // In cents
    String? description,
  }) async {
    final isAdmin = ref.read(isAdminProvider);
    if (!isAdmin) throw Exception('Huna ruhusa ya kuongeza matumizi.');

    final business = ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    final expense = Expense(
      id: '',
      businessId: business.id,
      category: category,
      amount: amount,
      description: description,
      createdAt: DateTime.now(),
    );

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ExpenseService.createExpense(expense);
      final updated = await ExpenseService.getExpenses(business.id, limit: _pageSize);
      _hasMore = updated.length == _pageSize;
      return updated;
    });
  }

  Future<void> deleteExpense(String id) async {
    final business = ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ExpenseService.deleteExpense(id);
      final updated = await ExpenseService.getExpenses(business.id, limit: _pageSize);
      _hasMore = updated.length == _pageSize;
      return updated;
    });
  }
}
