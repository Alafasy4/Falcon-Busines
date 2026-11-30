import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth/auth_service.dart';
import '../../services/onboarding/onboarding_service.dart';
import 'auth_state.dart';

// Export auth_state ili mafaili yanayotegemea auth_provider yasivunjike
export 'auth_state.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      await AuthService.signIn(
        email: email,
        password: password,
      );
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<String> createBusiness({
    required String name,
    required String email,
    required String password,
    String businessType = 'general_shop',
    String? phone,
    String? address,
    String currency = 'TZS',
    String salesChannel = 'offline',
  }) async {
    state = const AsyncLoading();

    try {
      // 1. Msajili mtumiaji kwanza kwenye Supabase Auth
      await AuthService.signUp(
        email: email,
        password: password,
      );

      // 2. Baada ya login kufanikiwa, tengeneza biashara kupitia RPC
      final businessId = await OnboardingService.createBusiness(
        name: name,
        businessType: businessType,
        phone: phone,
        email: email,
        address: address,
        currency: currency,
        salesChannel: salesChannel,
      );

      state = const AsyncData(null);
      return businessId;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await AuthService.signOut();
      // Invalidate providers to clear sensitive data
      ref.invalidate(authStateProvider);
    });
  }
}
