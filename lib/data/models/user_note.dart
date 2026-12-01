/// Personal user reflection note / journal entry.
///
/// Kept visually and logically separated from sacred texts.
class UserNote {
  const UserNote({
    required this.id,
    required this.title,
    required this.content,
    this.surahNumber,
    this.ayahNumber,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final int? surahNumber;
  final int? ayahNumber;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isVerseAttached => surahNumber != null && ayahNumber != null;

  UserNote copyWith({
    String? id,
    String? title,
    String? content,
    int? surahNumber,
    int? ayahNumber,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserNote.fromJson(Map<String, dynamic> json) {
    return UserNote(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      surahNumber: json['surahNumber'] as int?,
      ayahNumber: json['ayahNumber'] as int?,
      tags: (json['tags'] as List? ?? []).map((e) => e.toString()).toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
