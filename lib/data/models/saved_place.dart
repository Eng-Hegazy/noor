/// User-saved place for prayer times, Qibla, and travel.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.latitude,
    required this.longitude,
    required this.timezoneId,
    this.isDefault = false,
    this.placeType = SavedPlaceType.custom,
  });

  final String id;
  final String name;
  final String nameArabic;
  final double latitude;
  final double longitude;
  final String timezoneId;
  final bool isDefault;
  final SavedPlaceType placeType;

  String displayName(bool isArabic) => isArabic ? nameArabic : name;

  SavedPlace copyWith({
    String? id,
    String? name,
    String? nameArabic,
    double? latitude,
    double? longitude,
    String? timezoneId,
    bool? isDefault,
    SavedPlaceType? placeType,
  }) {
    return SavedPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      nameArabic: nameArabic ?? this.nameArabic,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezoneId: timezoneId ?? this.timezoneId,
      isDefault: isDefault ?? this.isDefault,
      placeType: placeType ?? this.placeType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameArabic': nameArabic,
        'latitude': latitude,
        'longitude': longitude,
        'timezoneId': timezoneId,
        'isDefault': isDefault,
        'placeType': placeType.name,
      };

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id'] as String,
      name: json['name'] as String,
      nameArabic: json['nameArabic'] as String? ?? json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezoneId: json['timezoneId'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
      placeType: SavedPlaceType.values.firstWhere(
        (e) => e.name == json['placeType'],
        orElse: () => SavedPlaceType.custom,
      ),
    );
  }
}

enum SavedPlaceType {
  home,
  work,
  travel,
  custom,
}
