/// Identifiers and configuration for customizable home screen cards.
enum HomeCardType {
  greeting,
  prayerTimeline,
  continueReading,
  khatmah,
  dailySunnah,
  dailyWorship,
  personalHabits,
  quickRemembrance,
  jummahTools,
  ramadanTracker,
}

class HomeCardConfig {
  const HomeCardConfig({
    required this.type,
    required this.order,
    this.isVisible = true,
  });

  final HomeCardType type;
  final int order;
  final bool isVisible;

  HomeCardConfig copyWith({
    HomeCardType? type,
    int? order,
    bool? isVisible,
  }) {
    return HomeCardConfig(
      type: type ?? this.type,
      order: order ?? this.order,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'order': order,
        'isVisible': isVisible,
      };

  factory HomeCardConfig.fromJson(Map<String, dynamic> json) {
    return HomeCardConfig(
      type: HomeCardType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => HomeCardType.prayerTimeline,
      ),
      order: json['order'] as int? ?? 0,
      isVisible: json['isVisible'] as bool? ?? true,
    );
  }

  static List<HomeCardConfig> get defaultConfigs => const [
        HomeCardConfig(type: HomeCardType.greeting, order: 0, isVisible: true),
        HomeCardConfig(type: HomeCardType.prayerTimeline, order: 1, isVisible: true),
        HomeCardConfig(type: HomeCardType.continueReading, order: 2, isVisible: true),
        HomeCardConfig(type: HomeCardType.khatmah, order: 3, isVisible: true),
        HomeCardConfig(type: HomeCardType.dailySunnah, order: 4, isVisible: true),
        HomeCardConfig(type: HomeCardType.dailyWorship, order: 5, isVisible: true),
        HomeCardConfig(type: HomeCardType.personalHabits, order: 6, isVisible: true),
        HomeCardConfig(type: HomeCardType.quickRemembrance, order: 7, isVisible: true),
        HomeCardConfig(type: HomeCardType.jummahTools, order: 8, isVisible: true),
        HomeCardConfig(type: HomeCardType.ramadanTracker, order: 9, isVisible: false),
      ];
}
