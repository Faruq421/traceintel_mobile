// lib/core/services/relation_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/relation.dart';

class RelationService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Relation>> getRelations(String investigationId) async {
    final response = await _client
        .from('relations')
        .select()
        .eq('investigation_id', investigationId);

    return (response as List).map((json) => Relation.fromJson(json)).toList();
  }

  Future<Relation> createRelation({
    required String investigationId,
    required String fromEntityId,
    required String toEntityId,
    required String type,
    int? strength,
  }) async {
    final response = await _client
        .from('relations')
        .insert({
          'investigation_id': investigationId,
          'from_entity_id': fromEntityId,
          'to_entity_id': toEntityId,
          'relation_type': type,
          'strength': strength ?? 50,
          'created_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();

    return Relation.fromJson(response);
  }
}
