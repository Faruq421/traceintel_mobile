// lib/core/models/entity.dart

import 'package:flutter/material.dart';

class Entity {
  final String id;
  final String investigationId;
  final String name;
  final String type;
  final String riskLevel;
  final String? description;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Entity({
    required this.id,
    required this.investigationId,
    required this.name,
    required this.type,
    required this.riskLevel,
    this.description,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  // Warna node graph berdasarkan type
  static Color colorForType(String type) {
    return switch (type) {
      'person' => const Color(0xFF4B9EFF),
      'phone_number' => const Color(0xFFFF8C42),
      'email' => const Color(0xFF9B59B6),
      'username' => const Color(0xFFFFD700),
      'ip_address' => const Color(0xFFFF4444),
      'website' => const Color(0xFF00C853),
      'location' => const Color(0xFF90A4AE),
      'organization' => const Color(0xFF00D4FF),
      _ => const Color(0xFF607D8B),
    };
  }

  factory Entity.fromJson(Map<String, dynamic> json) => Entity(
    id: json['id'],
    investigationId: json['investigation_id'],
    name: json['name'],
    type: json['type'],
    riskLevel: json['risk_level'] ?? 'low',
    description: json['description'],
    metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'investigation_id': investigationId,
    'name': name,
    'type': type,
    'risk_level': riskLevel,
    'description': description,
    'metadata': metadata,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
