import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/audit_log.dart';

class AuditService {
  final SupabaseClient _supabase;

  AuditService(this._supabase);

  Future<void> log({
    required String businessId,
    required AuditAction action,
    required String targetType,
    String? targetId,
    Map<String, dynamic>? details,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final auditLog = AuditLog(
        businessId: businessId,
        userId: userId,
        action: action,
        targetType: targetType,
        targetId: targetId,
        details: details,
        createdAt: DateTime.now(),
      );

      await _supabase.from('audit_logs').insert(auditLog.toJson());
    } catch (e) {
      // In a production app, we might want to log this error to a crash reporting tool
      // but we don't want to break the main app flow if audit logging fails
      debugPrint('Audit logging failed: $e');
    }
  }

  Future<List<AuditLog>> getLogs(String businessId, {int limit = 50}) async {
    final response = await _supabase
        .from('audit_logs')
        .select('*, profiles(full_name)')
        .eq('business_id', businessId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }
}
