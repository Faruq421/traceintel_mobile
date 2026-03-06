// lib/core/services/entity_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/entity.dart';

class EntityService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Entity>> getEntities(String investigationId) async {
    final response = await _client
        .from('entities')
        .select()
        .eq('investigation_id', investigationId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Entity.fromJson(json)).toList();
  }

  Future<Entity> createEntity({
    required String investigationId,
    required String name,
    required String type,
    String? riskLevel,
    String? description,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _client
        .from('entities')
        .insert({
          'investigation_id': investigationId,
          'name': name,
          'type': type,
          'risk_level': riskLevel ?? 'low',
          'description': description,
          'metadata': metadata ?? {},
        })
        .select()
        .single();

    return Entity.fromJson(response);
  }

  Future<void> deleteEntity(String id) async {
    await _client.from('entities').delete().eq('id', id);
  }
}
