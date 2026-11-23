import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import '../../domain/models/customer.dart';
import '../../domain/models/debt_payment.dart';
import '../../data/services/customer_service.dart';

final customersProvider = FutureProvider.autoDispose<List<Customer>>((ref) async {
  final membership = await ref.watch(currentBusinessMembershipProvider.future);
  final businessId = membership?['business_id'] as String?;

  if (businessId == null) return [];

  return CustomerService.getCustomers(businessId);
});

// Kutumia Notifier badala ya StateProvider kwa usalama zaidi
class CustomerSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String query) => state = query;
}

final customerSearchQueryProvider = NotifierProvider.autoDispose<CustomerSearchQueryNotifier, String>(
  CustomerSearchQueryNotifier.new,
);

final filteredCustomersProvider = Provider<AsyncValue<List<Customer>>>((ref) {
  final customersAsync = ref.watch(customersProvider);
  final query = ref.watch(customerSearchQueryProvider).toLowerCase();

  return customersAsync.whenData((customers) {
    if (query.isEmpty) return customers;
    return customers.where((c) {
      return c.name.toLowerCase().contains(query) ||
          (c.phone?.contains(query) ?? false);
    }).toList();
  });
});

final totalDebtProvider = Provider.autoDispose<int>((ref) {
  final customers = ref.watch(customersProvider).value ?? [];
  // Tuna-round kwa sababu debtAmount kwenye DB ni double, tunataka int cents
  return customers.fold(0, (sum, c) => sum + (c.debtAmount * 100).round());
});

class SelectedCustomerNotifier extends Notifier<Customer?> {
  @override
  Customer? build() => null;
  void selectAt(Customer? customer) => state = customer;
}

final selectedCustomerProvider = NotifierProvider.autoDispose<SelectedCustomerNotifier, Customer?>(
  SelectedCustomerNotifier.new,
);

final debtPaymentsProvider = FutureProvider.autoDispose.family<List<DebtPayment>, String>((ref, customerId) async {
  final membership = await ref.watch(currentBusinessMembershipProvider.future);
  final businessId = membership?['business_id'] as String?;

  if (businessId == null) return [];

  return await CustomerService.getDebtPayments(customerId, businessId);
});
