// lib/core/models/relation.dart

import 'package:flutter/material.dart';

class Relation {
  final String id;
  final String investigationId;
  final String fromEntityId;
  final String toEntityId;
  final String relationType;
  final String? description;
  final int strength; // 0-100
  final DateTime createdAt;

  const Relation({
    required this.id,
    required this.investigationId,
    required this.fromEntityId,
    required this.toEntityId,
    required this.relationType,
    this.description,
    required this.strength,
    required this.createdAt,
  });

  // Warna edge berdasarkan strength
  Color get edgeColor {
    if (strength < 30) return Colors.grey;
    if (strength < 70) return const Color(0xFFFFB800);
    return const Color(0xFFFF4444);
  }

  double get edgeWidth => strength < 30
      ? 1.0
      : strength < 70
      ? 2.0
      : 3.5;

  factory Relation.fromJson(Map<String, dynamic> json) => Relation(
    id: json['id'],
    investigationId: json['investigation_id'],
    fromEntityId: json['from_entity_id'],
    toEntityId: json['to_entity_id'],
    relationType: json['relation_type'],
    description: json['description'],
    strength: json['strength'] ?? 50,
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'investigation_id': investigationId,
    'from_entity_id': fromEntityId,
    'to_entity_id': toEntityId,
    'relation_type': relationType,
    'description': description,
    'strength': strength,
    'created_at': createdAt.toIso8601String(),
  };
}
