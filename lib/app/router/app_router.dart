import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:falcon_business/features/auth/presentation/screens/login_screen.dart';
import 'package:falcon_business/features/auth/presentation/screens/register_screen.dart';
import 'package:falcon_business/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:falcon_business/features/onboarding/presentation/pages/business_onboarding_page.dart';
import 'package:falcon_business/providers/auth/auth_provider.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/services/supabase/supabase_service.dart';

// Import nyingine zote muhimu
import 'package:falcon_business/features/sales/presentation/pages/pos_page.dart';
import 'package:falcon_business/features/reports/presentation/pages/reports_page.dart';
import 'package:falcon_business/features/reports/presentation/pages/expenses_page.dart';
import 'package:falcon_business/features/sales/presentation/pages/sales_history_page.dart';
import 'package:falcon_business/features/sales/presentation/pages/sale_detail_page.dart';
import 'package:falcon_business/features/customers/presentation/pages/customers_page.dart';
import 'package:falcon_business/features/customers/presentation/pages/customer_details_page.dart';
import 'package:falcon_business/features/inventory/presentation/pages/product_list_page.dart';
import 'package:falcon_business/features/inventory/presentation/pages/add_product_page.dart';
import 'package:falcon_business/features/inventory/presentation/pages/edit_product_page.dart';
import 'package:falcon_business/features/inventory/presentation/pages/product_detail_page.dart';
import 'package:falcon_business/features/inventory/presentation/pages/adjust_stock_page.dart';
import 'package:falcon_business/features/inventory/domain/models/product.dart';
import 'package:falcon_business/features/catalog/presentation/pages/marketplace_page.dart';
import 'package:falcon_business/features/business/presentation/pages/business_settings_page.dart';
import 'package:falcon_business/features/orders/presentation/pages/merchant_orders_page.dart';
import 'package:falcon_business/features/orders/presentation/pages/customer_orders_page.dart';
import 'package:falcon_business/shared/widgets/main_scaffold.dart';

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    // 1. Sikiliza mabadiliko ya session (Stream)
    _ref.listen(sessionProvider, (prev, curr) => notifyListeners());

    // 2. Sikiliza mabadiliko ya biashara
    _ref.listen(userBusinessesMembershipProvider, (prev, curr) => notifyListeners());

    // 3. Sikiliza mabadiliko ya auth controller yenyewe
    _ref.listen(authControllerProvider, (prev, curr) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    // Kusoma session moja kwa moja kutoka Supabase kwa ajili ya redirection ya haraka.
    // Hii inatatua tatizo la kubaki kwenye Login screen baada ya sign in kufanikiwa.
    final session = SupabaseService.client.auth.currentSession;
    final isAuthenticated = session != null;
    final isLoggingIn = state.matchedLocation == '/login';

    // A. Ikiwa hujaingia, lazima uwe kwenye login/register
    if (!isAuthenticated) {
      if (state.matchedLocation == '/login' || state.matchedLocation == '/register') {
        return null;
      }
      return '/login';
    }

    // B. Ikiwa UMEINGIA na uko kwenye login au register, NENDA DASHBOARD (Lazima)
    if (isLoggingIn || state.matchedLocation == '/register') {
      return '/';
    }

    // C. Ukaguzi wa biashara (Onboarding)
    final membershipAsync = _ref.read(userBusinessesMembershipProvider);
    if (membershipAsync.hasValue) {
      final memberships = membershipAsync.value ?? [];
      final hasNoBusiness = memberships.isEmpty;

      if (hasNoBusiness) {
        if (state.matchedLocation != '/onboarding') return '/onboarding';
      } else {
        // Ikiwa ana biashara na yuko kwenye onboarding, mtoe
        if (state.matchedLocation == '/onboarding') return '/';
      }
    }

    return null;
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const BusinessOnboardingPage()),

      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
          GoRoute(path: '/pos', builder: (context, state) => const PosPage()),
          GoRoute(path: '/merchant-orders', builder: (context, state) => const MerchantOrdersPage()),
          GoRoute(path: '/settings', builder: (context, state) => const BusinessSettingsPage()),
          GoRoute(path: '/reports', builder: (context, state) => const ReportsPage()),
          GoRoute(path: '/expenses', builder: (context, state) => const ExpensesPage()),
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const ProductListPage(),
            routes: [
              GoRoute(path: 'add', builder: (context, state) => const AddProductPage()),
              GoRoute(
                path: ':productId',
                builder: (context, state) => ProductDetailPage(productId: state.pathParameters['productId']!),
                routes: [
                  GoRoute(
                    path: 'edit', 
                    builder: (context, state) => EditProductPage(product: state.extra as Product),
                  ),
                  GoRoute(path: 'adjust-stock', builder: (context, state) => AdjustStockPage(product: state.extra as Product)),
                ],
              ),
            ],
          ),
        ],
      ),

      GoRoute(path: '/marketplace', builder: (context, state) => const MarketplacePage()),
      GoRoute(path: '/customer-orders', builder: (context, state) => const CustomerOrdersPage()),
      GoRoute(
        path: '/sales-history',
        builder: (context, state) => const SalesHistoryPage(),
        routes: [
          GoRoute(
            path: ':saleId',
            builder: (context, state) => SaleDetailPage(saleId: state.pathParameters['saleId']!),
          ),
        ],
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const CustomersPage(),
        routes: [
          GoRoute(
            path: ':customerId',
            builder: (context, state) => CustomerDetailsPage(customerId: state.pathParameters['customerId']!),
          ),
        ],
      ),
    ],
  );
});
