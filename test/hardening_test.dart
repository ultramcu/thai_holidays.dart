// BLIND hardening tests for the post-hardening public API of `thai_holidays`.
//
// Written against the NEW contract (Dev is concurrently implementing):
//   * ThaiHolidayId enum + ThaiHoliday.id
//   * ThaiHoliday.bankHoliday (bool)
//   * ThaiHoliday.name({bool thai = true}) selector
//   * top-level holidaysOn(DateTime) / holidayOn(DateTime)
//   * top-level thaiHolidaysBetween(start, end, {includeSubstitution})
//   * thaiHolidays(year) now includes cabinet SPECIAL (bridge) days,
//     historically gated, with a ThaiHolidayType.special.
//
// All dates UTC, date-only. Assertions are CONTAINS-style on the returned list,
// matching by date and/or id. Expectations flagged `// UNSURE:` are best-effort
// guesses about exact identifiers/values the Dev may choose.
import 'package:test/test.dart';
import 'package:thai_holidays/thai_holidays.dart';

DateTime u(int y, int m, int day) => DateTime.utc(y, m, day);

bool hasDate(List<ThaiHoliday> list, DateTime date) =>
    list.any((h) => h.date == date);

bool hasDateOfType(
        List<ThaiHoliday> list, DateTime date, ThaiHolidayType type) =>
    list.any((h) => h.date == date && h.type == type);

List<ThaiHoliday> byId(List<ThaiHoliday> list, ThaiHolidayId id) =>
    list.where((h) => h.id == id).toList();

bool isAscending(List<ThaiHoliday> list) {
  for (var i = 1; i < list.length; i++) {
    if (list[i].date.isBefore(list[i - 1].date)) return false;
  }
  return true;
}

void main() {
  group('1. special (bridge) holidays present', () {
    test('2024 contains 12 Apr and 30 Dec as special', () {
      final hs = thaiHolidays(2024);
      // UNSURE: exact special-bridge dates per cabinet resolutions.
      expect(hasDateOfType(hs, u(2024, 4, 12), ThaiHolidayType.special), isTrue,
          reason: '2024-04-12 special bridge');
      expect(
          hasDateOfType(hs, u(2024, 12, 30), ThaiHolidayType.special), isTrue,
          reason: '2024-12-30 special bridge');
    });

    test('2023 contains 5 May and 31 Jul as special', () {
      final hs = thaiHolidays(2023);
      // UNSURE: 2023-05-05 (post-Coronation bridge) and 2023-07-31.
      expect(hasDateOfType(hs, u(2023, 5, 5), ThaiHolidayType.special), isTrue,
          reason: '2023-05-05 special bridge');
      expect(hasDateOfType(hs, u(2023, 7, 31), ThaiHolidayType.special), isTrue,
          reason: '2023-07-31 special bridge');
    });

    test('2025 contains 2 Jun and 11 Aug as special', () {
      final hs = thaiHolidays(2025);
      // UNSURE: 2025-06-02 and 2025-08-11 bridge days.
      expect(hasDateOfType(hs, u(2025, 6, 2), ThaiHolidayType.special), isTrue,
          reason: '2025-06-02 special bridge');
      expect(hasDateOfType(hs, u(2025, 8, 11), ThaiHolidayType.special), isTrue,
          reason: '2025-08-11 special bridge');
    });

    test('2026 contains 2 Jan as special', () {
      final hs = thaiHolidays(2026);
      // UNSURE: 2026-01-02 bridge day.
      expect(hasDateOfType(hs, u(2026, 1, 2), ThaiHolidayType.special), isTrue,
          reason: '2026-01-02 special bridge');
    });

    test('special day is a holiday and not a business day', () {
      expect(isThaiHoliday(u(2024, 4, 12)), isTrue);
      expect(isBusinessDay(u(2024, 4, 12)), isFalse);
    });
  });

  group('2. historical gating', () {
    test('2010 omits post-2016 royal holidays', () {
      final hs = thaiHolidays(2010);
      // 28 Jul (Vajiralongkorn's Birthday), 4 May (Coronation),
      // 13 Oct (Bhumibol Memorial), 3 Jun (Queen Suthida's Birthday)
      // are all post-2016 additions; must NOT appear in 2010.
      expect(hasDate(hs, u(2010, 7, 28)), isFalse, reason: '2010 no 28 Jul');
      expect(hasDate(hs, u(2010, 5, 4)), isFalse, reason: '2010 no 4 May');
      expect(hasDate(hs, u(2010, 10, 13)), isFalse, reason: '2010 no 13 Oct');
      expect(hasDate(hs, u(2010, 6, 3)), isFalse, reason: '2010 no 3 Jun');
    });

    test('2010 still has the perennial holidays', () {
      final hs = thaiHolidays(2010);
      expect(hasDate(hs, u(2010, 1, 1)), isTrue, reason: '2010 New Year');
      expect(hasDate(hs, u(2010, 4, 6)), isTrue, reason: '2010 Chakri');
      expect(hasDate(hs, u(2010, 12, 5)), isTrue, reason: '2010 5 Dec');
      expect(hasDate(hs, u(2010, 12, 10)), isTrue, reason: '2010 Constitution');
      // Songkran 13/14/15 present.
      expect(hasDate(hs, u(2010, 4, 13)), isTrue, reason: '2010 Songkran 13');
    });

    test('2022 includes the post-2016 royal holidays', () {
      final hs = thaiHolidays(2022);
      expect(hasDate(hs, u(2022, 7, 28)), isTrue, reason: '2022 28 Jul');
      expect(hasDate(hs, u(2022, 5, 4)), isTrue, reason: '2022 4 May');
      expect(hasDate(hs, u(2022, 10, 13)), isTrue, reason: '2022 13 Oct');
      expect(hasDate(hs, u(2022, 6, 3)), isTrue, reason: '2022 3 Jun');
      // perennials too
      expect(hasDate(hs, u(2022, 1, 1)), isTrue);
      expect(hasDate(hs, u(2022, 4, 6)), isTrue);
      expect(hasDate(hs, u(2022, 12, 5)), isTrue);
      expect(hasDate(hs, u(2022, 12, 10)), isTrue);
    });
  });

  group('3. bankHoliday flag', () {
    test('Khao Phansa is not a bank holiday', () {
      final hs = thaiHolidays(2025, includeSubstitution: false);
      final khao = hs.firstWhere((h) => h.id == ThaiHolidayId.khaoPhansa);
      expect(khao.bankHoliday, isFalse);
    });

    test("New Year's Day is a bank holiday", () {
      final hs = thaiHolidays(2025);
      final ny = hs.firstWhere(
          (h) => h.id == ThaiHolidayId.newYear && h.date == u(2025, 1, 1));
      expect(ny.bankHoliday, isTrue);
    });

    test('Royal Ploughing, if present, is not a bank holiday', () {
      // UNSURE: id name for Royal Ploughing Ceremony; only assert when present.
      for (final y in [2022, 2023, 2024, 2025]) {
        final hs = thaiHolidays(y, includeSubstitution: false);
        final rp =
            hs.where((h) => h.id == ThaiHolidayId.royalPloughing).toList();
        for (final h in rp) {
          expect(h.bankHoliday, isFalse, reason: '$y Royal Ploughing');
        }
      }
      // Confirm the data is actually seeded so this test isn't vacuous:
      // 2025 Royal Ploughing = Fri 9 May 2025.
      final hs2025 = thaiHolidays(2025, includeSubstitution: false);
      final rp2025 =
          hs2025.where((h) => h.id == ThaiHolidayId.royalPloughing).toList();
      expect(rp2025, hasLength(1), reason: '2025 Royal Ploughing seeded');
      expect(rp2025.single.date, u(2025, 5, 9));
      expect(rp2025.single.bankHoliday, isFalse);
    });
  });

  group('4. stable id', () {
    test('three Songkran entries by id', () {
      final hs = thaiHolidays(2025, includeSubstitution: false);
      final songkran = byId(hs, ThaiHolidayId.songkran);
      expect(songkran.length, 3, reason: 'three Songkran days');
      final days = songkran.map((h) => h.date).toList()..sort();
      expect(days, [u(2025, 4, 13), u(2025, 4, 14), u(2025, 4, 15)]);
    });

    test('Visakha Bucha findable by id', () {
      final hs = thaiHolidays(2025, includeSubstitution: false);
      final visakha = byId(hs, ThaiHolidayId.visakhaBucha);
      expect(visakha.length, 1);
      expect(visakha.single.date, u(2025, 5, 11));
    });

    test('substitution carries the observed holiday id + observedFor', () {
      // 2025 Visakha (Sun 11 May) -> in-lieu Mon 12 May.
      final hs = thaiHolidays(2025);
      final sub = hs.firstWhere((h) =>
          h.type == ThaiHolidayType.substitution &&
          h.observedFor == u(2025, 5, 11));
      expect(sub.date, u(2025, 5, 12));
      expect(sub.id, ThaiHolidayId.visakhaBucha,
          reason: 'in-lieu id == observed holiday id');
      expect(sub.observedFor, isNotNull);
    });
  });

  group('5. holidaysOn / holidayOn', () {
    test('returns New Year on 2025-01-01', () {
      final got = holidaysOn(u(2025, 1, 1));
      expect(got, isNotEmpty);
      expect(got.any((h) => h.id == ThaiHolidayId.newYear), isTrue);
      expect(got.every((h) => h.date == u(2025, 1, 1)), isTrue);
    });

    test('empty on an ordinary weekday 2025-03-04', () {
      // 2025-03-04 is a Tuesday, not a holiday.
      expect(holidaysOn(u(2025, 3, 4)), isEmpty);
    });
  });

  group('6. thaiHolidaysBetween across year boundary', () {
    test('2024-12-28 .. 2025-01-02 contains boundary holidays, ascending', () {
      final hs = thaiHolidaysBetween(u(2024, 12, 28), u(2025, 1, 2));
      expect(
          hasDateOfType(hs, u(2024, 12, 30), ThaiHolidayType.special), isTrue,
          reason: '2024-12-30 special');
      expect(hasDate(hs, u(2024, 12, 31)), isTrue, reason: "New Year's Eve");
      expect(hasDate(hs, u(2025, 1, 1)), isTrue, reason: 'New Year');
      expect(isAscending(hs), isTrue, reason: 'range result sorted ascending');
      // every entry within [start, end]
      for (final h in hs) {
        expect(h.date.isBefore(u(2024, 12, 28)), isFalse);
        expect(h.date.isAfter(u(2025, 1, 2)), isFalse);
      }
    });
  });

  group('7. name({thai})', () {
    test('New Year selector returns Thai vs English', () {
      final hs = thaiHolidays(2025);
      final ny = hs.firstWhere(
          (h) => h.id == ThaiHolidayId.newYear && h.date == u(2025, 1, 1));
      expect(ny.name(thai: false), "New Year's Day");
      expect(ny.name(thai: true), ny.nameTh);
      // default is Thai
      expect(ny.name(), ny.nameTh);
      // English selector matches the legacy English field.
      expect(ny.name(thai: false), ny.nameEn);
    });
  });

  group('8. movable regression', () {
    test('2026 (leap/athikamat) Visakha 31 May, Asalha 29 Jul', () {
      final hs = thaiHolidays(2026, includeSubstitution: false);
      expect(byId(hs, ThaiHolidayId.visakhaBucha).single.date, u(2026, 5, 31));
      expect(byId(hs, ThaiHolidayId.asalhaBucha).single.date, u(2026, 7, 29));
    });

    test('2025 Visakha 11 May', () {
      final hs = thaiHolidays(2025, includeSubstitution: false);
      expect(byId(hs, ThaiHolidayId.visakhaBucha).single.date, u(2025, 5, 11));
    });
  });

  group('9. sorted', () {
    test('thaiHolidays(2025) is date-ascending', () {
      expect(isAscending(thaiHolidays(2025)), isTrue);
    });
  });
}
