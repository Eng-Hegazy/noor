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

    test('isExcused serializes to and from JSON properly', () {
      const rec = DailyWorshipRecord(
        dateString: '2026-10-15',
        isExcused: true,
      );
      final json = rec.toJson();
      expect(json['isExcused'], isTrue);

      final restored = DailyWorshipRecord.fromJson(json);
      expect(restored.isExcused, isTrue);
      expect(restored.dateString, equals('2026-10-15'));
    });

    test('Excused days freeze streaks and do not penalize prayer completion rate', () async {
      final repo = WorshipTrackingRepository();

      // Seed 2 excused days and 5 active days in the past 7 days
      final now = DateTime.now();
      for (int i = 0; i < 7; i++) {
        final date = DateTime(now.year, now.month, now.day - i);
        final dateKey = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        if (i < 2) {
          // 2 excused days
          await repo.saveRecord(
            DailyWorshipRecord(
              dateString: dateKey,
              isExcused: true,
              quranPagesRead: 2,
              morningAdhkar: true,
            ),
          );
        } else {
          // 5 active days with all 5 prayers completed
          await repo.saveRecord(
            DailyWorshipRecord(
              dateString: dateKey,
              fajr: true,
              dhuhr: true,
              asr: true,
              maghrib: true,
              isha: true,
            ),
          );
        }
      }

      final stats = await repo.getStats(days: 7);
      expect(stats.periodDays, equals(7));
      expect(stats.excusedDaysCount, equals(2));
      // Max prayers possible is (7 - 2) * 5 = 25 instead of 35
      expect(stats.maxPrayersPossible, equals(25));
      expect(stats.totalPrayersCompleted, equals(25));
      // 100% completion rate because excused days are not penalized!
      expect(stats.prayerCompletionRate, equals(1.0));
      // Adhkar and Quran reading done during excused days are still preserved
      expect(stats.totalPagesRead, equals(4));
      expect(stats.totalAdhkarCompleted, equals(2));
    });
  });
}
