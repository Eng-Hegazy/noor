/// Local-only family profile for isolating reading progress and bookmarks.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.isCurrent = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final bool isCurrent;
  final DateTime createdAt;

  UserProfile copyWith({
    String? id,
    String? name,
    bool? isCurrent,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      isCurrent: isCurrent ?? this.isCurrent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isCurrent': isCurrent,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      isCurrent: json['isCurrent'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static UserProfile get defaultProfile => UserProfile(
        id: 'default_profile',
        name: 'Main Profile',
        isCurrent: true,
        createdAt: DateTime(2026, 1, 1),
      );
}
