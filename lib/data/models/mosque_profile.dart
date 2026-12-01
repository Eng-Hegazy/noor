/// User-entered local mosque profile for tracking Iqama times.
class MosqueProfile {
  const MosqueProfile({
    required this.id,
    required this.name,
    this.fajrIqama = '',
    this.dhuhrIqama = '',
    this.asrIqama = '',
    this.maghribIqama = '',
    this.ishaIqama = '',
    this.jummahTime = '',
    this.reminderMinutes = 15,
    this.notes = '',
    this.isDefault = false,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String fajrIqama;
  final String dhuhrIqama;
  final String asrIqama;
  final String maghribIqama;
  final String ishaIqama;
  final String jummahTime;
  final int reminderMinutes;
  final String notes;
  final bool isDefault;
  final DateTime updatedAt;

  MosqueProfile copyWith({
    String? id,
    String? name,
    String? fajrIqama,
    String? dhuhrIqama,
    String? asrIqama,
    String? maghribIqama,
    String? ishaIqama,
    String? jummahTime,
    int? reminderMinutes,
    String? notes,
    bool? isDefault,
    DateTime? updatedAt,
  }) {
    return MosqueProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      fajrIqama: fajrIqama ?? this.fajrIqama,
      dhuhrIqama: dhuhrIqama ?? this.dhuhrIqama,
      asrIqama: asrIqama ?? this.asrIqama,
      maghribIqama: maghribIqama ?? this.maghribIqama,
      ishaIqama: ishaIqama ?? this.ishaIqama,
      jummahTime: jummahTime ?? this.jummahTime,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fajrIqama': fajrIqama,
        'dhuhrIqama': dhuhrIqama,
        'asrIqama': asrIqama,
        'maghribIqama': maghribIqama,
        'ishaIqama': ishaIqama,
        'jummahTime': jummahTime,
        'reminderMinutes': reminderMinutes,
        'notes': notes,
        'isDefault': isDefault,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MosqueProfile.fromJson(Map<String, dynamic> json) {
    return MosqueProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      fajrIqama: json['fajrIqama'] as String? ?? '',
      dhuhrIqama: json['dhuhrIqama'] as String? ?? '',
      asrIqama: json['asrIqama'] as String? ?? '',
      maghribIqama: json['maghribIqama'] as String? ?? '',
      ishaIqama: json['ishaIqama'] as String? ?? '',
      jummahTime: json['jummahTime'] as String? ?? '',
      reminderMinutes: json['reminderMinutes'] as int? ?? 15,
      notes: json['notes'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
