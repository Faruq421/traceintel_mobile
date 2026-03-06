// lib/core/services/investigation_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/investigation.dart';

class InvestigationService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Investigation>> getInvestigations() async {
    try {
      final user = _client.auth.currentUser;
      debugPrint('[InvestigationService] Current user: ${user?.id}');

      final response = await _client
          .from('investigations')
          .select()
          .order('created_at', ascending: false);

      debugPrint(
        '[InvestigationService] Fetched ${response.length} investigations',
      );
      return (response as List)
          .map((json) => Investigation.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('[InvestigationService] ERROR: $e');
      rethrow;
    }
  }

  Future<Investigation> createInvestigation(
    String title,
    String? description,
  ) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User tidak terautentikasi');

    final response = await _client
        .from('investigations')
        .insert({'user_id': userId, 'title': title, 'description': description})
        .select()
        .single();

    return Investigation.fromJson(response);
  }

  Future<void> updateInvestigation(
    String id,
    String title,
    String? description,
    String status,
  ) async {
    await _client
        .from('investigations')
        .update({
          'title': title,
          'description': description,
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> deleteInvestigation(String id) async {
    await _client.from('investigations').delete().eq('id', id);
  }
}
