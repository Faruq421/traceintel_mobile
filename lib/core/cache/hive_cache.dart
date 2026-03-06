// lib/core/cache/hive_cache.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/investigation.dart';

class HiveCache {
  static const String _investigationsBox = 'investigations_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_investigationsBox);
  }

  static Future<void> saveInvestigations(
    List<Investigation> investigations,
  ) async {
    final box = Hive.box(_investigationsBox);
    final data = investigations.map((e) => e.toJson()).toList();
    await box.put('list', data);
    await box.put('cached_at', DateTime.now().toIso8601String());
  }

  static List<Investigation> getCachedInvestigations() {
    final box = Hive.box(_investigationsBox);
    final data = box.get('list') as List?;
    if (data == null) return [];
    return data
        .map((e) => Investigation.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
