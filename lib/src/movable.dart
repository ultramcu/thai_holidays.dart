import 'package:thai_lunar/thai_lunar.dart';

import 'models.dart';

/// Computes the movable Buddhist holidays for the Gregorian [year].
///
/// Dates are derived from the Thai lunisolar calendar via `thai_lunar`:
///
///  * Makha Bucha   — full moon of lunar month 3 (month 4 in an athikamat
///    "double-8th-month" leap year).
///  * Visakha Bucha — full moon of lunar month 6 (month 7 in an athikamat
///    year).
///  * Asalha Bucha  — full moon of lunar month 8; in an athikamat year the
///    eighth month is doubled and the holiday is the *second* month 8.
///  * Khao Phansa (start of Buddhist Lent) — the day after Asalha Bucha.
///
/// `fullMoonOf` calling convention (verified empirically against the known
/// Gregorian dates in test/validation_test.dart): **the engine auto-shifts for
/// athikamat years.** The caller always passes the canonical base month
/// (3 / 6 / 8); `thai_lunar` itself detects the athikamat reading and returns
/// the shifted/second-eighth full moon. So we do not compute the shift here
/// and do not need to pass `secondEighth` — passing the base month yields the
/// correct date in both ordinary and athikamat years (e.g. 2026 Makha = 3 Mar,
/// Asalha = 29 Jul; 2023 Visakha = 3 Jun, Asalha = 1 Aug).
List<ThaiHoliday> movableHolidays(int year) {
  final makha = fullMoonOf(year, 3, era: ThaiEra.ce);
  final visakha = fullMoonOf(year, 6, era: ThaiEra.ce);
  final asalha = fullMoonOf(year, 8, era: ThaiEra.ce);
  final khaoPhansa = asalha.add(const Duration(days: 1));

  return [
    ThaiHoliday(
      date: dateOnly(makha),
      id: ThaiHolidayId.makhaBucha,
      nameTh: 'วันมาฆบูชา',
      nameEn: 'Makha Bucha',
      type: ThaiHolidayType.lunar,
    ),
    ThaiHoliday(
      date: dateOnly(visakha),
      id: ThaiHolidayId.visakhaBucha,
      nameTh: 'วันวิสาขบูชา',
      nameEn: 'Visakha Bucha',
      type: ThaiHolidayType.lunar,
    ),
    ThaiHoliday(
      date: dateOnly(asalha),
      id: ThaiHolidayId.asalhaBucha,
      nameTh: 'วันอาสาฬหบูชา',
      nameEn: 'Asalha Bucha',
      type: ThaiHolidayType.lunar,
    ),
    ThaiHoliday(
      date: dateOnly(khaoPhansa),
      id: ThaiHolidayId.khaoPhansa,
      nameTh: 'วันเข้าพรรษา (วันเริ่มเทศกาลเข้าพรรษา)',
      nameEn: 'Khao Phansa',
      type: ThaiHolidayType.lunar,
      // Khao Phansa is a government public holiday but NOT a Bank of Thailand
      // (BOT) bank holiday. See NOTICE.md.
      bankHoliday: false,
    ),
  ];
}
