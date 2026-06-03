import 'package:test/test.dart';
import 'package:thai_holidays/thai_holidays.dart';

String d(DateTime x) => x.toUtc().toIso8601String().substring(0, 10);

ThaiHoliday? findEn(List<ThaiHoliday> list, String en, {DateTime? on}) {
  for (final h in list) {
    if (h.nameEn == en && (on == null || h.date == on)) return h;
  }
  return null;
}

void main() {
  group('fixed holidays', () {
    test('present every year with correct dates', () {
      final hs = thaiHolidays(2027); // pick a year, check fixed dates
      expect(findEn(hs, "New Year's Day")!.date, DateTime.utc(2027, 1, 1));
      expect(findEn(hs, 'Chakri Memorial Day')!.date, DateTime.utc(2027, 4, 6));
      expect(hs.where((h) => h.nameEn == 'Songkran Festival').length, 3);
      expect(findEn(hs, 'Chulalongkorn Day')!.date, DateTime.utc(2027, 10, 23));
      expect(findEn(hs, 'Constitution Day')!.date, DateTime.utc(2027, 12, 10));
      expect(findEn(hs, "New Year's Eve")!.date, DateTime.utc(2027, 12, 31));
    });
  });

  group('movable Buddhist holidays', () {
    void checkYear(
        int year, String makha, String visakha, String asalha, String khao) {
      final hs = thaiHolidays(year, includeSubstitution: false);
      expect(d(findEn(hs, 'Makha Bucha')!.date), makha, reason: '$year Makha');
      expect(d(findEn(hs, 'Visakha Bucha')!.date), visakha,
          reason: '$year Visakha');
      expect(d(findEn(hs, 'Asalha Bucha')!.date), asalha,
          reason: '$year Asalha');
      expect(d(findEn(hs, 'Khao Phansa')!.date), khao,
          reason: '$year Khao Phansa');
    }

    test(
        '2024',
        () => checkYear(
            2024, '2024-02-24', '2024-05-22', '2024-07-20', '2024-07-21'));
    test(
        '2025',
        () => checkYear(
            2025, '2025-02-12', '2025-05-11', '2025-07-10', '2025-07-11'));
    test(
        '2026 (athikamat)',
        () => checkYear(
            2026, '2026-03-03', '2026-05-31', '2026-07-29', '2026-07-30'));
    test('2023 (athikamat) Visakha/Asalha', () {
      final hs = thaiHolidays(2023, includeSubstitution: false);
      expect(d(findEn(hs, 'Visakha Bucha')!.date), '2023-06-03');
      expect(d(findEn(hs, 'Asalha Bucha')!.date), '2023-08-01');
    });
  });

  group('substitution (in-lieu)', () {
    test('2024 Makha Sat 24 Feb -> Mon 26 Feb', () {
      final hs = thaiHolidays(2024);
      final sub = hs.firstWhere((h) =>
          h.type == ThaiHolidayType.substitution &&
          h.observedFor == DateTime.utc(2024, 2, 24));
      expect(sub.date, DateTime.utc(2024, 2, 26));
    });
    test('2024 Asalha Sat 20 Jul -> Mon 22 Jul', () {
      final hs = thaiHolidays(2024);
      final sub = hs.firstWhere((h) =>
          h.type == ThaiHolidayType.substitution &&
          h.observedFor == DateTime.utc(2024, 7, 20));
      expect(sub.date, DateTime.utc(2024, 7, 22));
    });
    test('2025 Chakri Sun 6 Apr -> Mon 7 Apr', () {
      final hs = thaiHolidays(2025);
      final sub = hs.firstWhere((h) =>
          h.type == ThaiHolidayType.substitution &&
          h.observedFor == DateTime.utc(2025, 4, 6));
      expect(sub.date, DateTime.utc(2025, 4, 7));
    });
    test('2025 Visakha Sun 11 May -> Mon 12 May', () {
      final hs = thaiHolidays(2025);
      final sub = hs.firstWhere((h) =>
          h.type == ThaiHolidayType.substitution &&
          h.observedFor == DateTime.utc(2025, 5, 11));
      expect(sub.date, DateTime.utc(2025, 5, 12));
    });
    test('includeSubstitution:false omits in-lieu days', () {
      final hs = thaiHolidays(2024, includeSubstitution: false);
      expect(hs.any((h) => h.type == ThaiHolidayType.substitution), isFalse);
    });
    test('stack-aware: substitution days never collide with anything', () {
      // NOTE: two *distinct* holidays may legitimately fall on the same
      // Gregorian date (e.g. 2023: Visakha Bucha and Queen Suthida's Birthday
      // both on 3 Jun). The stacking guarantee is narrower: every in-lieu day
      // must land on a date that is NOT already a weekend, an existing holiday,
      // or another in-lieu day.
      for (final y in [2023, 2024, 2025, 2026, 2027, 2028]) {
        final all = thaiHolidays(y);
        final base = all
            .where((h) => h.type != ThaiHolidayType.substitution)
            .map((h) => h.date)
            .toSet();
        final subDates = <DateTime>{};
        for (final h in all) {
          if (h.type != ThaiHolidayType.substitution) continue;
          // not a weekend
          expect(h.date.weekday, lessThan(DateTime.saturday),
              reason: 'year $y in-lieu ${h.date} on a weekend');
          // not on a real holiday
          expect(base.contains(h.date), isFalse,
              reason: 'year $y in-lieu ${h.date} collides with a holiday');
          // not on another in-lieu day
          expect(subDates.add(h.date), isTrue,
              reason: 'year $y two in-lieu days on ${h.date}');
        }
      }
    });

    test('stack-aware: consecutive weekend holidays push in-lieu days apart',
        () {
      // Songkran 13/14/15 Apr 2017 fell Thu/Fri/Sat/Sun region; construct a
      // deterministic check on a year where Songkran spans a weekend.
      // 2024-04-13 is a Saturday, 14 Sun, 15 Mon. So 13 & 14 need in-lieu days
      // and they must not collide: 15 is already a holiday (Mon), so the two
      // in-lieu days stack onto 16 and 17 Apr.
      final hs = thaiHolidays(2024);
      final songkranSubs = hs
          .where((h) =>
              h.type == ThaiHolidayType.substitution &&
              h.observedFor != null &&
              h.observedFor!.month == 4 &&
              (h.observedFor!.day == 13 || h.observedFor!.day == 14))
          .map((h) => h.date)
          .toList()
        ..sort();
      expect(
          songkranSubs, [DateTime.utc(2024, 4, 16), DateTime.utc(2024, 4, 17)],
          reason: 'stacked Songkran in-lieu days must be 16 & 17 Apr 2024');
    });
  });

  group('business days', () {
    test('isBusinessDay', () {
      expect(isBusinessDay(DateTime.utc(2026, 1, 1)), isFalse); // holiday
      expect(isBusinessDay(DateTime.utc(2026, 1, 3)), isFalse); // Saturday
      // 2026-01-02 (Fri) is now a cabinet special "bridge" holiday.
      expect(isBusinessDay(DateTime.utc(2026, 1, 2)), isFalse); // special
      expect(isBusinessDay(DateTime.utc(2026, 1, 5)), isTrue); // Monday
    });
    test('nextBusinessDay is strictly after', () {
      // Fri 2026-01-02 is the special bridge holiday; next business day is Mon.
      expect(nextBusinessDay(DateTime.utc(2026, 1, 2)),
          DateTime.utc(2026, 1, 5)); // bridge -> Mon
    });
    test('addBusinessDays forward and backward', () {
      expect(addBusinessDays(DateTime.utc(2026, 1, 5), 1),
          DateTime.utc(2026, 1, 6));
      expect(addBusinessDays(DateTime.utc(2026, 1, 6), -1),
          DateTime.utc(2026, 1, 5));
      expect(addBusinessDays(DateTime.utc(2026, 1, 5), 0),
          DateTime.utc(2026, 1, 5));
    });
    test('businessDaysBetween half-open (a,b], signed', () {
      // Mon 2026-01-05 .. Fri 2026-01-09: count Tue,Wed,Thu,Fri = 4.
      expect(
          businessDaysBetween(
              DateTime.utc(2026, 1, 5), DateTime.utc(2026, 1, 9)),
          4);
      expect(
          businessDaysBetween(
              DateTime.utc(2026, 1, 9), DateTime.utc(2026, 1, 5)),
          -4);
      expect(
          businessDaysBetween(
              DateTime.utc(2026, 1, 5), DateTime.utc(2026, 1, 5)),
          0);
    });
  });

  group('models', () {
    test('equality and hashCode', () {
      final a = ThaiHoliday(
          date: DateTime.utc(2026, 1, 1),
          id: ThaiHolidayId.newYear,
          nameTh: 'x',
          nameEn: 'y',
          type: ThaiHolidayType.fixed);
      final b = ThaiHoliday(
          date: DateTime.utc(2026, 1, 1),
          id: ThaiHolidayId.newYear,
          nameTh: 'x',
          nameEn: 'y',
          type: ThaiHolidayType.fixed);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      // name() selector + bankHoliday default.
      expect(a.name(), 'x');
      expect(a.name(thai: false), 'y');
      expect(a.bankHoliday, isTrue);
    });
  });
}
