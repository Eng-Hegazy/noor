import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/khatmah_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('KhatmahRepository & KhatmahNotifier', () {
    test('KhatmahPlan calculations for target days and pages', () {
      final now = DateTime.now();
      final plan = KhatmahPlan(
        isActive: true,
        targetDays: 30,
        startDate: now,
        startPage: 1,
        currentPage: 1,
        dailyPagesReadToday: 0,
        lastReadDate: now,
      );

      expect(plan.totalPages, equals(604));
      expect(plan.pagesRemaining, equals(603));
      expect(plan.daysRemaining, equals(30));
      // 603 / 30 = 20.1 -> ceil is 21
      expect(plan.dailyTargetPages, equals(21));
      expect(plan.progressPercent, closeTo(1 / 604, 0.001));
      expect(plan.isCompleted, isFalse);
    });

    test('KhatmahNotifier starts plan, updates pages, and saves to repository', () async {
      final repo = KhatmahRepository();
      final notifier = KhatmahNotifier(repo);

      await notifier.startKhatmah(targetDays: 60, startPage: 1);
      expect(notifier.state.isActive, isTrue);
      expect(notifier.state.targetDays, equals(60));
      expect(notifier.state.currentPage, equals(1));

      await notifier.updateCurrentPage(25);
      expect(notifier.state.currentPage, equals(25));
      expect(notifier.state.pagesRemaining, equals(579));

      await notifier.incrementTodayPages(10);
      expect(notifier.state.currentPage, equals(35));

      // Reload from repository
      final loadedPlan = await repo.getPlan();
      expect(loadedPlan.isActive, isTrue);
      expect(loadedPlan.currentPage, equals(35));

      await notifier.cancelKhatmah();
      expect(notifier.state.isActive, isFalse);
    });
  });
}
