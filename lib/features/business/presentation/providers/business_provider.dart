import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:falcon_business/providers/auth/auth_state.dart';
import 'package:falcon_business/services/supabase/supabase_service.dart';
import '../../domain/models/business.dart';
import '../../domain/models/business_member.dart';
import '../../domain/models/audit_log.dart';
import '../../data/services/business_service.dart';
import '../../data/services/audit_service.dart';

final businessServiceProvider = Provider((ref) => BusinessService(SupabaseService.client));
final auditServiceProvider = Provider((ref) => AuditService(SupabaseService.client));

/// Inatoa biashara zote ambazo mtumiaji huyu ni mwanachama
final userBusinessesMembershipProvider = FutureProvider.autoDispose((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return <Map<String, dynamic>>[];

  final response = await SupabaseService.client
      .from('business_members')
      .select('id, business_id, role, businesses(name, logo_url)')
      .eq('user_id', user.id)
      .eq('is_active', true);

  return List<Map<String, dynamic>>.from(response);
});

/// Hifadhi ID ya biashara iliyochaguliwa sasa
class SelectedBusinessIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    final memberships = ref.watch(userBusinessesMembershipProvider).value;
    if (memberships != null && memberships.isNotEmpty) {
      return memberships.first['business_id'] as String?;
    }
    return null;
  }

  void set(String? id) => state = id;
}

final selectedBusinessIdProvider = NotifierProvider<SelectedBusinessIdNotifier, String?>(
  SelectedBusinessIdNotifier.new,
);

final currentBusinessMembershipProvider = FutureProvider.autoDispose((ref) async {
  final user = ref.watch(currentUserProvider);
  final selectedBusinessId = ref.watch(selectedBusinessIdProvider);

  if (user == null || selectedBusinessId == null) return null;

  return await SupabaseService.client
      .from('business_members')
      .select('id, business_id, role')
      .eq('user_id', user.id)
      .eq('business_id', selectedBusinessId)
      .eq('is_active', true)
      .maybeSingle();
});

/// Provider inayotoa Role ya mtumiaji aliyepo sasa (Real Role kutoka DB)
final userRoleProvider = Provider<String?>((ref) {
  final membership = ref.watch(currentBusinessMembershipProvider).value;
  return membership?['role']?.toString();
});

/// Hii inaruhusu Admin "Kuswitch" muonekano wake kuwa Staff kwa ajili ya majaribio
class ViewRoleNotifier extends Notifier<String?> {
  @override
  String? build() {
    return ref.watch(userRoleProvider);
  }

  void setOverrideRole(String? role) {
    state = role;
  }

  void reset() {
    state = ref.read(userRoleProvider);
  }
}

final viewRoleProvider = NotifierProvider.autoDispose<ViewRoleNotifier, String?>(ViewRoleNotifier.new);

/// Je, muonekano wa sasa ni wa Admin? (Inazingatia kama Admin ameswitch kwenda Staff)
final isAdminProvider = Provider<bool>((ref) {
  final role = ref.watch(viewRoleProvider);
  return role == 'owner' || role == 'manager';
});

/// Je, mtumiaji huyu ni Admin wa KWELI kwenye database? (Haitumiki kwenye UI, inatumika kwenye ruhusa)
final isRealAdminProvider = Provider<bool>((ref) {
  final role = ref.watch(userRoleProvider);
  return role == 'owner' || role == 'manager';
});

final tenantBusinessProvider = AsyncNotifierProvider.autoDispose<TenantBusinessNotifier, Business?>(
  TenantBusinessNotifier.new,
);

class TenantBusinessNotifier extends AsyncNotifier<Business?> {
  @override
  FutureOr<Business?> build() async {
    final businessId = ref.watch(selectedBusinessIdProvider);
    if (businessId == null) return null;

    return ref.read(businessServiceProvider).getBusiness(businessId);
  }

  Future<void> updateBusiness(Business business, {File? logoFile}) async {
    state = const AsyncLoading();
    try {
      await ref.read(businessServiceProvider).updateBusiness(business, logoFile: logoFile);

      // Audit Log
      await ref.read(auditServiceProvider).log(
            businessId: business.id,
            action: AuditAction.updateBusinessSettings,
            targetType: 'business',
            targetId: business.id,
            details: {'name': business.name},
          );

      // Refresh to get the new logo URL from database
      await refresh();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => build());
  }
}

final businessMembersProvider = FutureProvider.autoDispose<List<BusinessMember>>((ref) async {
  final business = ref.watch(tenantBusinessProvider).value;
  if (business == null) return [];

  return ref.read(businessServiceProvider).getMembers(business.id);
});

final businessMembersControllerProvider = Provider((ref) => BusinessMembersController(ref));

class BusinessMembersController {
  final Ref _ref;
  BusinessMembersController(this._ref);

  Future<void> addMember(String email, String role) async {
    final business = _ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    await _ref.read(businessServiceProvider).addMemberByEmail(business.id, email, role);

    // Audit Log
    await _ref.read(auditServiceProvider).log(
          businessId: business.id,
          action: AuditAction.updateMemberRole,
          targetType: 'member',
          details: {'email': email, 'role': role, 'action': 'add'},
        );

    _ref.invalidate(businessMembersProvider);
  }

  Future<void> updateRole(String membershipId, String newRole) async {
    final business = _ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    await _ref.read(businessServiceProvider).updateMemberRole(membershipId, newRole);

    // Audit Log
    await _ref.read(auditServiceProvider).log(
          businessId: business.id,
          action: AuditAction.updateMemberRole,
          targetType: 'member',
          targetId: membershipId,
          details: {'role': newRole, 'action': 'update'},
        );

    _ref.invalidate(businessMembersProvider);
  }

  Future<void> removeMember(String membershipId) async {
    final business = _ref.read(tenantBusinessProvider).value;
    if (business == null) return;

    await _ref.read(businessServiceProvider).removeMember(membershipId);

    // Audit Log
    await _ref.read(auditServiceProvider).log(
          businessId: business.id,
          action: AuditAction.removeMember,
          targetType: 'member',
          targetId: membershipId,
        );

    _ref.invalidate(businessMembersProvider);
  }
}

final auditLogsProvider = FutureProvider.autoDispose.family<List<AuditLog>, int>((ref, limit) async {
  final business = ref.watch(tenantBusinessProvider).value;
  if (business == null) return [];

  return ref.read(auditServiceProvider).getLogs(business.id, limit: limit);
});
