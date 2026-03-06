// lib/core/models/evidence.dart

class Evidence {
  final String id;
  final String entityId;
  final String
  type; // 'screenshot','chat_log','transaction','ip_log','voice_recording','document','note','image','url'
  final String? value;
  final String? source;
  final String? note;
  final String? filePath;
  final DateTime createdAt;

  const Evidence({
    required this.id,
    required this.entityId,
    required this.type,
    this.value,
    this.source,
    this.note,
    this.filePath,
    required this.createdAt,
  });

  factory Evidence.fromJson(Map<String, dynamic> json) => Evidence(
    id: json['id'],
    entityId: json['entity_id'],
    type: json['type'],
    value: json['value'],
    source: json['source'],
    note: json['note'],
    filePath: json['file_path'],
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'entity_id': entityId,
    'type': type,
    'value': value,
    'source': source,
    'note': note,
    'file_path': filePath,
    'created_at': createdAt.toIso8601String(),
  };
}
