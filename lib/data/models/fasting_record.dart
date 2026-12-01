/// Types of Islamic fasting.
enum FastingType {
  ramadan,
  voluntaryMonday,
  voluntaryThursday,
  whiteDays,
  ashura,
  arafah,
  shawwalSix,
  qada,
  custom,
}

/// A record representing a day's fast.
class FastingRecord {
  const FastingRecord({
    required this.dateString, // YYYY-MM-DD
    required this.type,
    this.isCompleted = true,
    this.note,
  });

  final String dateString;
  final FastingType type;
  final bool isCompleted;
  final String? note;

  FastingRecord copyWith({
    String? dateString,
    FastingType? type,
    bool? isCompleted,
    String? note,
  }) {
    return FastingRecord(
      dateString: dateString ?? this.dateString,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': dateString,
        'type': type.name,
        'isCompleted': isCompleted,
        'note': note,
      };

  factory FastingRecord.fromJson(Map<String, dynamic> json) {
    return FastingRecord(
      dateString: json['date'] as String,
      type: FastingType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => FastingType.custom,
      ),
      isCompleted: json['isCompleted'] as bool? ?? true,
      note: json['note'] as String?,
    );
  }
}
