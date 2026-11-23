import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/business.dart';
import '../../domain/models/business_member.dart';

class BusinessService {
  final SupabaseClient _supabase;

  BusinessService(this._supabase);

  Future<Business?> getBusiness(String businessId) async {
    try {
      final response = await _supabase
          .from('businesses')
          .select()
          .eq('id', businessId)
          .maybeSingle();

      if (response == null) return null;
      return Business.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateBusiness(Business business, {File? logoFile}) async {
    String? logoUrl = business.logoUrl;

    if (logoFile != null) {
      final fileExt = logoFile.path.split('.').last;
      final fileName = '${business.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final path = 'logos/$fileName';

      // Upload picha kule Supabase Storage
      await _supabase.storage.from('business-logos').upload(
            path,
            logoFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      logoUrl = _supabase.storage.from('business-logos').getPublicUrl(path);
    }

    final Map<String, dynamic> data = business.toJson();
    if (logoUrl != null) {
      data['logo_url'] = logoUrl;
    }

    await _supabase
        .from('businesses')
        .update(data)
        .eq('id', business.id);
  }

  Future<List<BusinessMember>> getMembers(String businessId) async {
    final response = await _supabase
        .from('business_members')
        .select('*, profiles(*)')
        .eq('business_id', businessId)
        .order('created_at');

    return (response as List).map((m) => BusinessMember.fromJson(m)).toList();
  }

  Future<void> addMemberByEmail(String businessId, String email, String role) async {
    // Katika Supabase, tunaweza kutumia RPC au Edge Function kwa hili
    // Kwa sasa, tutachukua profile ya user kwanza kama ipo
    final profile = await _supabase
        .from('profiles')
        .select('id')
        .eq('email', email)
        .maybeSingle();

    if (profile == null) {
      throw Exception('Mtumiaji mwenye email hii hajapatikana.');
    }

    await _supabase.from('business_members').insert({
      'business_id': businessId,
      'user_id': profile['id'],
      'role': role,
      'is_active': true,
    });
  }

  Future<void> updateMemberRole(String membershipId, String newRole) async {
    await _supabase
        .from('business_members')
        .update({'role': newRole})
        .eq('id', membershipId);
  }

  Future<void> removeMember(String membershipId) async {
    await _supabase
        .from('business_members')
        .update({'is_active': false})
        .eq('id', membershipId);
  }
}
