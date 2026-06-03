// BLIND validation test suite for thai_holidays.
//
// Author: BLIND Test author (Bug-Driven "Turtle" team).
// These tests are written ONLY from the public API contract and the cited
// ground-truth dates in the task brief. The author did NOT read lib/src.
//
// All dates are constructed in UTC and compared by (year, month, day).
import 'package:test/test.dart';
import 'package:thai_holidays/thai_holidays.dart';

/// True if [list] contains a holiday whose date matches (y, m, d).
bool _hasDate(List<ThaiHoliday> list, int y, int m, int d) {
  return list
      .any((h) => h.date.year == y && h.date.month == m && h.date.day == d);
}

/// True if [list] contains a holiday of [type] on (y, m, d).
bool _hasDateOfType(
    List<ThaiHoliday> list, int y, int m, int d, ThaiHolidayType type) {
  return list.any((h) =>
      h.date.year == y &&
      h.date.month == m &&
      h.date.day == d &&
      h.type == type);
}

/// Match a DateTime by (y, m, d) regardless of time-of-day / UTC flag.
Matcher _ymd(int y, int m, int d) => predicate<DateTime>(
    (dt) => dt.year == y && dt.month == m && dt.day == d,
    'date is $y-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}');

DateTime _utc(int y, int m, int d) => DateTime.utc(y, m, d);

void main() {
  // ---------------------------------------------------------------------------
  // 1. Fixed holidays present every year (sampled on 2025).
  // ---------------------------------------------------------------------------
  group('fixed holidays present (2025)', () {
    final list = thaiHolidays(2025);

    // (month, day) of each fixed Thai public holiday.
    const fixed = <List<int>>[
      [1, 1], // New Year's Day
      [4, 6], // Chakri Memorial Day
      [4, 13], // Songkran
      [4, 14], // Songkran
      [4, 15], // Songkran
      [5, 1], // National Labour Day
      [5, 4], // Coronation Day
      [6, 3], // Queen Suthida's Birthday
      [7, 28], // King Vajiralongkorn's Birthday
      [8, 12], // Mother's Day / Queen Sirikit
      [10, 13], // King Bhumibol Memorial Day
      [10, 23], // Chulalongkorn Day
      [12, 5], // Father's Day / King Bhumibol's Birthday
      [12, 10], // Constitution Day
      [12, 31], // New Year's Eve
    ];

    for (final md in fixed) {
      final m = md[0], d = md[1];
      test('2025-$m-$d present', () {
        expect(_hasDate(list, 2025, m, d), isTrue,
            reason: 'expected a fixed holiday on 2025-$m-$d');
      });
    }
  });

  // ---------------------------------------------------------------------------
  // 2. Movable Buddhist (lunar) holidays.
  // ---------------------------------------------------------------------------
  group('movable Buddhist holidays (type lunar)', () {
    // year -> [Makha, Visakha, Asalha, Khao Phansa] as (y,m,d).
    void expectLunar(int year, int m, int d, String label) {
      final list = thaiHolidays(year);
      expect(_hasDateOfType(list, year, m, d, ThaiHolidayType.lunar), isTrue,
          reason: '$label $year expected on $year-$m-$d (type lunar)');
    }

    test('2024 lunar dates', () {
      expectLunar(2024, 2, 24, 'Makha Bucha');
      expectLunar(2024, 5, 22, 'Visakha Bucha');
      expectLunar(2024, 7, 20, 'Asalha Bucha');
      expectLunar(2024, 7, 21, 'Khao Phansa');
    });

    test('2025 lunar dates', () {
      expectLunar(2025, 2, 12, 'Makha Bucha');
      expectLunar(2025, 5, 11, 'Visakha Bucha');
      expectLunar(2025, 7, 10, 'Asalha Bucha');
      expectLunar(2025, 7, 11, 'Khao Phansa');
    });

    // CRITICAL: 2026 is a Thai leap year (extra month) — engine must shift.
    test('2026 lunar dates (leap, critical)', () {
      expectLunar(2026, 3, 3, 'Makha Bucha');
      expectLunar(2026, 5, 31, 'Visakha Bucha');
      expectLunar(2026, 7, 29, 'Asalha Bucha');
      expectLunar(2026, 7, 30, 'Khao Phansa');
    });

    // CRITICAL: 2023 leap year — only Visakha + Asalha are pinned in the brief.
    test('2023 lunar dates (leap, critical)', () {
      expectLunar(2023, 6, 3, 'Visakha Bucha');
      expectLunar(2023, 8, 1, 'Asalha Bucha');
    });
  });

  // ---------------------------------------------------------------------------
  // 3. Substitution (in-lieu) holidays.
  // ---------------------------------------------------------------------------
  group('substitution holidays', () {
    test('2024 in-lieu Mondays present (includeSubstitution: true)', () {
      final list = thaiHolidays(2024); // default includeSubstitution: true
      // Makha Bucha Sat 24 Feb -> in-lieu Mon 26 Feb 2024.
      expect(_hasDateOfType(list, 2024, 2, 26, ThaiHolidayType.substitution),
          isTrue,
          reason: 'in-lieu for Makha Bucha expected Mon 2024-02-26');
      // Asalha Bucha Sat 20 Jul -> in-lieu Mon 22 Jul 2024.
      expect(_hasDateOfType(list, 2024, 7, 22, ThaiHolidayType.substitution),
          isTrue,
          reason: 'in-lieu for Asalha Bucha expected Mon 2024-07-22');
    });

    test('2025 in-lieu Mondays present (includeSubstitution: true)', () {
      final list = thaiHolidays(2025);
      // Chakri 6 Apr Sun -> in-lieu Mon 7 Apr 2025.
      expect(_hasDateOfType(list, 2025, 4, 7, ThaiHolidayType.substitution),
          isTrue,
          reason: 'in-lieu for Chakri expected Mon 2025-04-07');
      // Visakha 11 May Sun -> in-lieu Mon 12 May 2025.
      expect(_hasDateOfType(list, 2025, 5, 12, ThaiHolidayType.substitution),
          isTrue,
          reason: 'in-lieu for Visakha expected Mon 2025-05-12');
    });

    test('observedFor is set on substitution entries', () {
      final list = thaiHolidays(2025);
      final subs =
          list.where((h) => h.type == ThaiHolidayType.substitution).toList();
      expect(subs, isNotEmpty,
          reason: '2025 should contain substitution entries');
      for (final h in subs) {
        expect(h.observedFor, isNotNull,
            reason: 'substitution entry on ${h.date} must set observedFor');
      }
    });

    test('includeSubstitution: false yields NO substitution entries', () {
      for (final year in [2024, 2025]) {
        final list = thaiHolidays(year, includeSubstitution: false);
        final subs =
            list.where((h) => h.type == ThaiHolidayType.substitution).toList();
        expect(subs, isEmpty,
            reason: '$year with includeSubstitution:false must have no '
                'substitution entries, found ${subs.map((h) => h.date)}');
      }
    });
  });

  // ---------------------------------------------------------------------------
  // 4. isThaiHoliday.
  // ---------------------------------------------------------------------------
  group('isThaiHoliday', () {
    test('true on known holidays', () {
      expect(isThaiHoliday(_utc(2025, 1, 1)), isTrue, reason: 'New Year');
      expect(isThaiHoliday(_utc(2025, 12, 10)), isTrue,
          reason: 'Constitution Day');
      expect(isThaiHoliday(_utc(2026, 5, 31)), isTrue,
          reason: 'Visakha Bucha (leap)');
    });

    test('false on an ordinary weekday', () {
      // 2025-03-04 is a Tuesday with no holiday.
      expect(isThaiHoliday(_utc(2025, 3, 4)), isFalse,
          reason: '2025-03-04 (Tue) is not a holiday');
    });
  });

  // ---------------------------------------------------------------------------
  // 5. Business-day helpers.
  // ---------------------------------------------------------------------------
  group('business days', () {
    test('isBusinessDay basics', () {
      // 2025-01-01 = New Year holiday.
      expect(isBusinessDay(_utc(2025, 1, 1)), isFalse,
          reason: 'New Year holiday');
      // 2025-01-02 = Thursday, no holiday.
      expect(isBusinessDay(_utc(2025, 1, 2)), isTrue, reason: 'Thursday');
      // 2025-01-04 = Saturday.
      expect(isBusinessDay(_utc(2025, 1, 4)), isFalse, reason: 'Saturday');
    });

    test('nextBusinessDay skips holiday across year boundary', () {
      // 2025-12-31 is itself a holiday (New Year's Eve).
      // 2026-01-01 Thu = New Year; 2026-01-02 Fri = cabinet special bridge;
      // 2026-01-03/04 = weekend; 2026-01-05 Mon = first business day.
      expect(nextBusinessDay(_utc(2025, 12, 31)), _ymd(2026, 1, 5));
    });

    test('addBusinessDays over a clean week', () {
      // Mon 2025-03-03 + 4 business days = Fri 2025-03-07
      // (Mon..Fri all weekdays, no holidays that week).
      expect(addBusinessDays(_utc(2025, 3, 3), 4), _ymd(2025, 3, 7));
    });

    test('addBusinessDays single step into weekend skips to Monday', () {
      // Fri 2025-03-07 + 1 business day -> Mon 2025-03-10.
      expect(addBusinessDays(_utc(2025, 3, 7), 1), _ymd(2025, 3, 10));
    });

    test('businessDaysBetween over a clean week (loose)', () {
      // Mon 2025-03-03 .. Fri 2025-03-07: 5 weekdays, no holidays.
      // UNSURE: inclusivity convention (exclusive end -> 4, inclusive -> 5).
      // Assert loosely: must be 4 or 5.
      final n = businessDaysBetween(_utc(2025, 3, 3), _utc(2025, 3, 7));
      expect(n, anyOf(equals(4), equals(5)),
          reason:
              'UNSURE inclusivity: expected 4 (exclusive) or 5 (inclusive)');
    });

    test('businessDaysBetween of an empty/zero range is 0 (loose)', () {
      // UNSURE: same-day convention. Allow 0 or 1.
      final n = businessDaysBetween(_utc(2025, 3, 3), _utc(2025, 3, 3));
      expect(n, anyOf(equals(0), equals(1)),
          reason: 'UNSURE same-day convention: expected 0 or 1');
    });
  });

  // ---------------------------------------------------------------------------
  // 6. Sorted output.
  // ---------------------------------------------------------------------------
  group('sorting', () {
    test('thaiHolidays(2025) is in non-decreasing date order', () {
      final list = thaiHolidays(2025);
      for (var i = 1; i < list.length; i++) {
        final prev = list[i - 1].date;
        final cur = list[i].date;
        expect(!cur.isBefore(prev), isTrue,
            reason: 'list not sorted at index $i: $prev then $cur');
      }
    });
  });
}
