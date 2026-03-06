// lib/core/models/activity_log.dart

class ActivityLog {
  final String id;
  final String investigationId;
  final String? entityId;
  final String action;
  final String? description;
  final DateTime createdAt;

  const ActivityLog({
    required this.id,
    required this.investigationId,
    this.entityId,
    required this.action,
    this.description,
    required this.createdAt,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
    id: json['id'],
    investigationId: json['investigation_id'],
    entityId: json['entity_id'],
    action: json['action'],
    description: json['description'],
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'investigation_id': investigationId,
    'entity_id': entityId,
    'action': action,
    'description': description,
    'created_at': createdAt.toIso8601String(),
  };
}
