// lib/core/providers/relations_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/relation.dart';
import '../services/relation_service.dart';

final relationServiceProvider = Provider<RelationService>((ref) {
  return RelationService();
});

final relationsProvider =
    AsyncNotifierProvider.family<RelationsNotifier, List<Relation>, String>(
      (arg) => RelationsNotifier(arg),
    );

class RelationsNotifier extends AsyncNotifier<List<Relation>> {
  final String arg;
  RelationsNotifier(this.arg);

  @override
  Future<List<Relation>> build() async {
    return ref.watch(relationServiceProvider).getRelations(arg);
  }

  Future<void> addRelation({
    required String fromEntityId,
    required String toEntityId,
    required String type,
    int? strength,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(relationServiceProvider)
          .createRelation(
            investigationId: arg,
            fromEntityId: fromEntityId,
            toEntityId: toEntityId,
            type: type,
            strength: strength,
          );
      return ref.read(relationServiceProvider).getRelations(arg);
    });
  }
}
