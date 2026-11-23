import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase/supabase_service.dart';

/// Hii inasikiliza mabadiliko yote ya Auth kutoka Supabase (Login, Logout, Session Expired)
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.client.auth.onAuthStateChange;
});

/// Hii inatoa Session ya sasa.
final sessionProvider = Provider<Session?>((ref) {
  // Tunaitazama authStateProvider ili Riverpod ijue mabadiliko yanapotokea kwenye stream
  final authState = ref.watch(authStateProvider);

  // Kwanza, jaribu kupata session kutoka kwenye authState (stream)
  final sessionFromStream = authState.value?.session;
  if (sessionFromStream != null) return sessionFromStream;

  // Ikiwa stream bado haina data, tunarudisha session ya sasa moja kwa moja kutoka Supabase Client.
  // Hii ndio njia ya uhakika zaidi (synchronous) baada ya login kufanikiwa.
  try {
    return SupabaseService.client.auth.currentSession;
  } catch (_) {
    return null;
  }
});

final currentUserProvider = Provider<User?>((ref) {
  final session = ref.watch(sessionProvider);
  return session?.user;
});

final userIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.id;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider) != null;
});
