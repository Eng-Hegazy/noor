/// User-defined personal habit item.
///
/// NOTE: Personal habits are self-organization aids and carry
/// NO theological claims, religious rulings, or divine obligations.
class PersonalHabit {
  const PersonalHabit({
    required this.id,
    required this.title,
    required this.titleArabic,
    this.category = HabitCategory.worship,
    this.targetDaysPerWeek = 7,
    this.isArchived = false,
    required this.createdAt,
    this.iconName = 'star_outline',
  });

  final String id;
  final String title;
  final String titleArabic;
  final HabitCategory category;
  final int targetDaysPerWeek;
  final bool isArchived;
  final DateTime createdAt;
  final String iconName;

  PersonalHabit copyWith({
    String? id,
    String? title,
    String? titleArabic,
    HabitCategory? category,
    int? targetDaysPerWeek,
    bool? isArchived,
    DateTime? createdAt,
    String? iconName,
  }) {
    return PersonalHabit(
      id: id ?? this.id,
      title: title ?? this.title,
      titleArabic: titleArabic ?? this.titleArabic,
      category: category ?? this.category,
      targetDaysPerWeek: targetDaysPerWeek ?? this.targetDaysPerWeek,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      iconName: iconName ?? this.iconName,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleArabic': titleArabic,
        'category': category.name,
        'targetDaysPerWeek': targetDaysPerWeek,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'iconName': iconName,
      };

  factory PersonalHabit.fromJson(Map<String, dynamic> json) {
    return PersonalHabit(
      id: json['id'] as String,
      title: json['title'] as String,
      titleArabic: json['titleArabic'] as String? ?? json['title'] as String,
      category: HabitCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => HabitCategory.worship,
      ),
      targetDaysPerWeek: json['targetDaysPerWeek'] as int? ?? 7,
      isArchived: json['isArchived'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      iconName: json['iconName'] as String? ?? 'star_outline',
    );
  }

  static List<PersonalHabit> get defaultHabits => [
        PersonalHabit(
          id: 'habit_salawat',
          title: 'Send Salawat on the Prophet (ﷺ)',
          titleArabic: 'الصلاة على النبي ﷺ',
          category: HabitCategory.worship,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'spa_outlined',
        ),
        PersonalHabit(
          id: 'habit_duha',
          title: 'Perform Duha voluntary prayer',
          titleArabic: 'صلاة الضحى',
          category: HabitCategory.worship,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'wb_sunny_outlined',
        ),
        PersonalHabit(
          id: 'habit_charity',
          title: 'Give Sadaqah / Act of generosity',
          titleArabic: 'صدقة أو معروف',
          category: HabitCategory.charity,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'volunteer_activism_outlined',
        ),
        PersonalHabit(
          id: 'habit_parents',
          title: 'Honor or call parents / family ties',
          titleArabic: 'بر الوالدين وصلة الرحم',
          category: HabitCategory.family,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'favorite_border_rounded',
        ),
        PersonalHabit(
          id: 'habit_quran_tadabbur',
          title: 'Reflect upon one Ayah (Tadabbur)',
          titleArabic: 'تدبر آية قرآنية',
          category: HabitCategory.reflection,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'menu_book_rounded',
        ),
        PersonalHabit(
          id: 'habit_good_word',
          title: 'Say a good word / Smile at a brother',
          titleArabic: 'الكلمة الطيبة والابتسامة',
          category: HabitCategory.character,
          createdAt: DateTime(2026, 1, 1),
          iconName: 'sentiment_satisfied_alt_rounded',
        ),
      ];
}

enum HabitCategory {
  worship,
  charity,
  character,
  family,
  reflection,
}
