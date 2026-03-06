// lib/core/providers/entities_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/entity.dart';
import '../services/entity_service.dart';

final entityServiceProvider = Provider<EntityService>((ref) {
  return EntityService();
});

final entitiesProvider =
    AsyncNotifierProvider.family<EntitiesNotifier, List<Entity>, String>(
      (arg) => EntitiesNotifier(arg),
    );

class EntitiesNotifier extends AsyncNotifier<List<Entity>> {
  final String arg;
  EntitiesNotifier(this.arg);

  @override
  Future<List<Entity>> build() async {
    return ref.watch(entityServiceProvider).getEntities(arg);
  }

  Future<void> addEntity({
    required String name,
    required String type,
    String? riskLevel,
    String? description,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(entityServiceProvider)
          .createEntity(
            investigationId: arg,
            name: name,
            type: type,
            riskLevel: riskLevel,
            description: description,
          );
      return ref.read(entityServiceProvider).getEntities(arg);
    });
  }

  Future<void> removeEntity(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(entityServiceProvider).deleteEntity(id);
      return ref.read(entityServiceProvider).getEntities(arg);
    });
  }
}
