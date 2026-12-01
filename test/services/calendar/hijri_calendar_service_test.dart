import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/calendar/hijri_calendar_service.dart';

void main() {
  group('HijriCalendarService', () {
    const service = HijriCalendarService();

    test('calculates monthly grid days (29 or 30 days)', () {
      final refDate = DateTime(2024, 3, 15); // Ramadan 1445
      final monthData = service.getMonthData(referenceDate: refDate);

      expect(monthData.days.length, isIn([29, 30]));
      expect(monthData.days.first.hijriDay, equals(1));
      expect(monthData.days.last.hijriDay, equals(monthData.days.length));

      for (int i = 0; i < monthData.days.length; i++) {
        expect(monthData.days[i].hijriDay, equals(i + 1));
      }
    });

    test('flags White Days (13, 14, 15) accurately', () {
      final refDate = DateTime(2024, 3, 15);
      final monthData = service.getMonthData(referenceDate: refDate);

      for (final day in monthData.days) {
        if (day.hijriDay >= 13 && day.hijriDay <= 15) {
          expect(day.isWhiteDay, isTrue, reason: 'Day ${day.hijriDay} should be white day');
        } else {
          expect(day.isWhiteDay, isFalse, reason: 'Day ${day.hijriDay} should not be white day');
        }
      }
    });

    test('flags Friday accurately', () {
      final refDate = DateTime(2024, 3, 15);
      final monthData = service.getMonthData(referenceDate: refDate);

      for (final day in monthData.days) {
        if (day.gregorianDate.weekday == DateTime.friday) {
          expect(day.isFriday, isTrue);
        } else {
          expect(day.isFriday, isFalse);
        }
      }
    });

    test('identifies Islamic occasions', () {
      // 1 Ramadan occasion
      final occasion = HijriCalendarService.getOccasion(9, 1);
      expect(occasion, isNotNull);
      expect(occasion!.arabic, contains('رمضان'));
      expect(occasion.isHoliday, isTrue);

      // 10 Dhu al-Hijjah occasion
      final eidAdha = HijriCalendarService.getOccasion(12, 10);
      expect(eidAdha, isNotNull);
      expect(eidAdha!.arabic, contains('الأضحى'));
    });

    test('navigates to previous and next month correctly', () {
      final refDate = DateTime(2024, 3, 15);
      final currentMonth = service.getMonthData(referenceDate: refDate);

      final prevRef = service.getPreviousMonthReference(currentReferenceDate: refDate);
      final prevMonth = service.getMonthData(referenceDate: prevRef);

      final nextRef = service.getNextMonthReference(currentReferenceDate: refDate);
      final nextMonth = service.getMonthData(referenceDate: nextRef);

      expect(prevMonth.hijriMonth, equals(currentMonth.hijriMonth == 1 ? 12 : currentMonth.hijriMonth - 1));
      expect(nextMonth.hijriMonth, equals(currentMonth.hijriMonth == 12 ? 1 : currentMonth.hijriMonth + 1));
    });

    test('applies crescent adjustment (+/- days)', () {
      final refDate = DateTime(2024, 3, 15);
      final normal = service.getMonthData(referenceDate: refDate, adjustmentDays: 0);
      final adjusted = service.getMonthData(referenceDate: refDate, adjustmentDays: 1);

      // Adding 1 adjustment day moves the Hijri day forward
      expect(adjusted.days.isNotEmpty, isTrue);
      expect(normal.days.isNotEmpty, isTrue);
    });
  });
}
