/// Provides dignified, authentic, spiritually uplifting notification text
/// for obligatory prayer times and alarms in NOOR.
///
/// Designed to eliminate robotic, artificial, or uninspiring phrases and provide
/// pure, eloquent Islamic wording adhering strictly to the user's selected language.
class PrayerNotificationContent {
  final String title;
  final String body;

  const PrayerNotificationContent({
    required this.title,
    required this.body,
  });
}

class PrayerNotificationContentBuilder {
  /// Builds a localized, reverent prayer notification.
  static PrayerNotificationContent buildPrayerNotification({
    required String prayerKey,
    required String languageCode,
    required String cityName,
    required bool hasAdhanAudio,
  }) {
    final isArabic = languageCode.startsWith('ar');

    if (isArabic) {
      return _buildArabicPrayerContent(
        prayerKey: prayerKey,
        cityName: cityName,
        hasAdhanAudio: hasAdhanAudio,
      );
    } else {
      return _buildEnglishPrayerContent(
        prayerKey: prayerKey,
        cityName: cityName,
        hasAdhanAudio: hasAdhanAudio,
      );
    }
  }

  /// Builds a localized, respectful Fajr alarm notification.
  static PrayerNotificationContent buildFajrAlarmNotification({
    required String languageCode,
    required int leadTimeMinutes,
    required bool isCalculated,
  }) {
    final isArabic = languageCode.startsWith('ar');

    if (isArabic) {
      if (isCalculated && leadTimeMinutes > 0) {
        return PrayerNotificationContent(
          title: 'تنبيه صلاة الفجر المباركة',
          body:
              'متبقي $leadTimeMinutes دقيقة على رفع أذان الفجر. قُم وتطهّر لتصيب بركة البكور وأجر الفريضة.',
        );
      }
      return const PrayerNotificationContent(
        title: 'صلاة الفجر المباركة ⏰',
        body: '«الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ» • استيقظ لرضا الرحمن ونوّر يومك بالصلاة في وقتها.',
      );
    } else {
      if (isCalculated && leadTimeMinutes > 0) {
        return PrayerNotificationContent(
          title: 'Blessed Fajr Alarm',
          body:
              '$leadTimeMinutes minutes remaining before Fajr Adhan. Rise and prepare to receive the morning’s blessings.',
        );
      }
      return const PrayerNotificationContent(
        title: 'Blessed Fajr Alarm ⏰',
        body:
            '“Prayer is better than sleep.” Rise and begin your morning in devotion to Allah.',
      );
    }
  }

  static PrayerNotificationContent _buildArabicPrayerContent({
    required String prayerKey,
    required String cityName,
    required bool hasAdhanAudio,
  }) {
    final citySuffix = cityName.trim().isNotEmpty ? ' في $cityName' : '';

    switch (prayerKey.toLowerCase()) {
      case 'fajr':
        return PrayerNotificationContent(
          title: 'أذان الفجر • حيّ على الصلاة',
          body: hasAdhanAudio
              ? '«الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ» • يرتفع الآن أذان الفجر$citySuffix. قُم لتنعم ببركة البكور ونور الفريضة.'
              : '«الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ» • حان موعد صلاة الفجر$citySuffix. استفتح يومك بطاعة الله وطمأنينة الذكر.',
        );

      case 'dhuhr':
        return PrayerNotificationContent(
          title: 'أذان الظهر • حيّ على الفلاح',
          body:
              '«أَرِحْنَا بِهَا يَا بِلَالُ» • حان الآن موعد صلاة الظهر$citySuffix. أقبل على ربك وجدد عهد السكينة والطمأنينة.',
        );

      case 'asr':
        return PrayerNotificationContent(
          title: 'أذان العصر • الصلاة الوسطى',
          body:
              '«حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَىٰ» • حان الآن موعد صلاة العصر$citySuffix. أقبل على صلاتك وناجِ ربك.',
        );

      case 'maghrib':
        return PrayerNotificationContent(
          title: 'أذان المغرب • حيّ على الصلاة',
          body:
              '«اللَّهُمَّ هَذَا إِقْبَالُ لَيْلِكَ وَإِدْبَارُ نَهَارِكَ وَأَصْوَاتُ دُعَاتِكَ فَاغْفِرْ لِي» • حان موعد صلاة المغرب$citySuffix.',
        );

      case 'isha':
        return PrayerNotificationContent(
          title: 'أذان العشاء • حيّ على الفلاح',
          body:
              'حان الآن موعد صلاة العشاء$citySuffix. اختم سعي يومك بالوقوف بين يدي الله سكينةً ورضواناً.',
        );

      default:
        return PrayerNotificationContent(
          title: 'حان وقت الصلاة • حيّ على الصلاة',
          body: 'حان الآن وقت أداء الفريضة$citySuffix. أقبل على صلاتك تنل رضوان ربك.',
        );
    }
  }

  static PrayerNotificationContent _buildEnglishPrayerContent({
    required String prayerKey,
    required String cityName,
    required bool hasAdhanAudio,
  }) {
    final citySuffix = cityName.trim().isNotEmpty ? ' in $cityName' : '';

    switch (prayerKey.toLowerCase()) {
      case 'fajr':
        return PrayerNotificationContent(
          title: 'Fajr Prayer • Call to Prayer',
          body:
              '“Prayer is better than sleep.” It is now time for Fajr$citySuffix. Begin your day in the presence of Allah.',
        );

      case 'dhuhr':
        return PrayerNotificationContent(
          title: 'Dhuhr Prayer • Hayya \'alas-Salah',
          body:
              'It is now time for Dhuhr prayer$citySuffix. Pause your routine and find tranquility in prayer.',
        );

      case 'asr':
        return PrayerNotificationContent(
          title: 'Asr Prayer • The Middle Prayer',
          body:
              '“Guard strictly your prayers, especially the middle prayer.” It is time for Asr$citySuffix.',
        );

      case 'maghrib':
        return PrayerNotificationContent(
          title: 'Maghrib Prayer • Hayya \'alal-Falah',
          body:
              'It is now time for Maghrib prayer$citySuffix. As the daylight departs, turn your heart to Allah in gratitude.',
        );

      case 'isha':
        return PrayerNotificationContent(
          title: 'Isha Prayer • Hayya \'alas-Salah',
          body:
              'It is now time for Isha prayer$citySuffix. Conclude your day in peaceful remembrance of Allah.',
        );

      default:
        return PrayerNotificationContent(
          title: 'Time for Prayer',
          body: 'It is now time for obligatory prayer$citySuffix.',
        );
    }
  }
}
