import 'models.dart';

/// One per-year, date-specific holiday entry (month/day within its year).
class _Annual {
  final int month;
  final int day;
  final ThaiHolidayId id;
  final String nameTh;
  final String nameEn;

  /// Whether this entry is also a Bank of Thailand (BOT) bank holiday.
  final bool bankHoliday;

  const _Annual(this.month, this.day, this.id, this.nameTh, this.nameEn,
      {this.bankHoliday = true});
}

// ---------------------------------------------------------------------------
// Cabinet-announced SPECIAL ("bridge") holidays.
// ---------------------------------------------------------------------------

/// Per-year, cabinet-announced special public holidays ("bridge" days declared
/// by the Thai cabinet to create long weekends).
///
/// These are NOT predictable by rule — each is announced ad hoc via a Thai
/// cabinet resolution (มติ ครม.) / Royal Gazette and publicized by the PRD
/// (Government Public Relations Department). They are **government-only** public
/// holidays. Add entries here as they are officially announced; the package
/// data is current through 2026. See NOTICE.md / CHANGELOG.md for sources.
///
/// The map is keyed by Gregorian year.
const Map<int, List<_Annual>> _specialTable = {
  2023: [
    _Annual(5, 5, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
    _Annual(7, 31, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
  ],
  2024: [
    _Annual(4, 12, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
    _Annual(12, 30, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
  ],
  2025: [
    _Annual(6, 2, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
    _Annual(8, 11, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
  ],
  2026: [
    _Annual(1, 2, ThaiHolidayId.special, 'วันหยุดพิเศษ (เพิ่มเติม)',
        'Special (bridge) public holiday'),
  ],
};

// ---------------------------------------------------------------------------
// Royal Ploughing Ceremony (วันพืชมงคล).
// ---------------------------------------------------------------------------

/// The Royal Ploughing Ceremony (วันพืชมงคล) per Gregorian year.
///
/// It is on the official public-holiday list but is **government-only** — a
/// holiday for civil servants, NOT a Bank of Thailand bank holiday (banks and
/// most private businesses stay open). Its date is announced **annually** by
/// royal astrologers (it is not rule-derivable), so it is only seeded for years
/// with a confirmed, cited date. Years without an authoritative date are
/// omitted rather than guessed. Data is current through 2026. See NOTICE.md.
const Map<int, _Annual> _royalPloughingTable = {
  // 2024: Friday 10 May 2024.
  2024: _Annual(5, 10, ThaiHolidayId.royalPloughing, 'วันพืชมงคล',
      'Royal Ploughing Ceremony',
      bankHoliday: false),
  // 2025: Friday 9 May 2025.
  2025: _Annual(5, 9, ThaiHolidayId.royalPloughing, 'วันพืชมงคล',
      'Royal Ploughing Ceremony',
      bankHoliday: false),
  // 2026: Wednesday 13 May 2026.
  2026: _Annual(5, 13, ThaiHolidayId.royalPloughing, 'วันพืชมงคล',
      'Royal Ploughing Ceremony',
      bankHoliday: false),
};

ThaiHoliday _toHoliday(int year, _Annual a, ThaiHolidayType type) =>
    ThaiHoliday(
      date: utcDate(year, a.month, a.day),
      id: a.id,
      nameTh: a.nameTh,
      nameEn: a.nameEn,
      type: type,
      bankHoliday: a.bankHoliday,
    );

/// Returns the cabinet-announced special holidays and the Royal Ploughing
/// Ceremony for the Gregorian [year].
///
/// Returns an empty list for years with no seeded entries.
List<ThaiHoliday> specialHolidays(int year) => [
      for (final s in (_specialTable[year] ?? const <_Annual>[]))
        _toHoliday(year, s, ThaiHolidayType.special),
      if (_royalPloughingTable[year] case final rp?)
        _toHoliday(year, rp, ThaiHolidayType.fixed),
    ];
