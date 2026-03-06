// lib/core/models/investigation.dart

class Investigation {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String status; // 'active', 'closed', 'archived'
  final DateTime createdAt;
  final DateTime updatedAt;

  const Investigation({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Investigation.fromJson(Map<String, dynamic> json) => Investigation(
    id: json['id'],
    userId: json['user_id'],
    title: json['title'],
    description: json['description'],
    status: json['status'] ?? 'active',
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'description': description,
    'status': status,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Investigation copyWith({
    String? title,
    String? description,
    String? status,
    DateTime? updatedAt,
  }) {
    return Investigation(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
