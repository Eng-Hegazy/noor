import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/worship_tracking_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WorshipTrackingRepository & Notifier', () {
    test('DailyWorshipRecord tracks prayers and adhkar accurately', () {
      const rec = DailyWorshipRecord(
        dateString: '2026-10-12',
        fajr: true,
        dhuhr: true,
        asr: false,
        maghrib: true,
        isha: false,
        morningAdhkar: true,
        eveningAdhkar: false,
        quranPagesRead: 15,
      );

      expect(rec.completedPrayersCount, equals(3));
      expect(rec.completedAdhkarCount, equals(1));
      expect(rec.quranPagesRead, equals(15));
    });

    test('WorshipTrackingNotifier updates and computes weekly stats', () async {
      final repo = WorshipTrackingRepository();
      final notifier = WorshipTrackingNotifier(repo);

      await notifier.togglePrayer('fajr');
      await notifier.togglePrayer('dhuhr');
      await notifier.toggleAdhkar('morning');
      await notifier.addPagesRead(5);

      expect(notifier.state.fajr, isTrue);
      expect(notifier.state.dhuhr, isTrue);
      expect(notifier.state.asr, isFalse);
      expect(notifier.state.morningAdhkar, isTrue);
      expect(notifier.state.quranPagesRead, equals(5));

      final stats = await notifier.getWeeklyStats();
      expect(stats.periodDays, equals(7));
      expect(stats.maxPrayersPossible, equals(35));
      expect(stats.totalPrayersCompleted, equals(2));
      expect(stats.totalPagesRead, equals(5));
      expect(stats.totalAdhkarCompleted, equals(1));
      expect(stats.prayerCompletionRate, closeTo(2 / 35, 0.001));
    });
  });
}
