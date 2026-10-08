import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/calendar/hijri_date.dart';

void main() {
  group('HijriDate', () {
    test('converts Gregorian to Hijri accurately', () {
      // 2024-03-11 was 1 Ramadan 1445
      final date = DateTime(2024, 3, 11);
      final hijri = HijriDate.fromGregorian(date);

      expect(hijri.year, equals(1445));
      expect(hijri.month, equals(9)); // Ramadan
      expect(hijri.day, inInclusiveRange(1, 2));
    });

    test('formats localized Arabic and English strings', () {
      final date = DateTime(2024, 3, 11);
      final hijri = HijriDate.fromGregorian(date);

      final ar = hijri.format('ar');
      final en = hijri.format('en');

      expect(ar, contains('رمضان'));
      expect(ar, contains('1445'));
      expect(ar, contains('هـ'));

      expect(en, contains('Ramadan'));
      expect(en, contains('1445'));
      expect(en, contains('AH'));
    });

    test('supports manual day adjustments', () {
      final date = DateTime(2024, 3, 11);
      final normal = HijriDate.fromGregorian(date, adjustmentDays: 0);
      final adjusted = HijriDate.fromGregorian(date, adjustmentDays: 1);

      expect(adjusted.day, equals(normal.day + 1));
    });
  });
}
