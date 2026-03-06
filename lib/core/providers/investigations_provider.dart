// lib/core/providers/investigations_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/investigation.dart';
import '../services/investigation_service.dart';
import '../cache/hive_cache.dart';

final investigationServiceProvider = Provider<InvestigationService>((ref) {
  return InvestigationService();
});

final investigationsProvider =
    AsyncNotifierProvider<InvestigationsNotifier, List<Investigation>>(() {
      return InvestigationsNotifier();
    });

class InvestigationsNotifier extends AsyncNotifier<List<Investigation>> {
  @override
  Future<List<Investigation>> build() async {
    // Cache-First strategy
    final cached = HiveCache.getCachedInvestigations();
    if (cached.isNotEmpty) {
      // Load cache and trigger refresh in background
      _refreshInBackground();
      return cached;
    }
    return _fetchAndCache();
  }

  Future<List<Investigation>> _fetchAndCache() async {
    final investigations = await ref
        .read(investigationServiceProvider)
        .getInvestigations();
    await HiveCache.saveInvestigations(investigations);
    return investigations;
  }

  Future<void> _refreshInBackground() async {
    try {
      final investigations = await _fetchAndCache();
      state = AsyncValue.data(investigations);
    } catch (e) {
      // In background refresh, keep the cached data if network fails
    }
  }

  Future<void> addInvestigation(String title, String? description) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(investigationServiceProvider)
          .createInvestigation(title, description);
      return _fetchAndCache();
    });
  }

  Future<void> removeInvestigation(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(investigationServiceProvider).deleteInvestigation(id);
      return _fetchAndCache();
    });
  }
}
