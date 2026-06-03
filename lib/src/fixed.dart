import 'models.dart';

/// A fixed-date holiday template (same Gregorian month/day every year).
class _Fixed {
  final int month;
  final int day;
  final ThaiHolidayId id;
  final String nameTh;
  final String nameEn;

  /// The first Gregorian year this holiday was observed. Years before this are
  /// not emitted. `null` means it is a long-standing holiday with no gating.
  final int? effectiveFrom;

  const _Fixed(this.month, this.day, this.id, this.nameTh, this.nameEn,
      {this.effectiveFrom});
}

/// The recurring fixed-date Thai public holidays.
///
/// Source: Royal Thai Government public-holiday list (cabinet resolutions /
/// Royal Gazette announcements). See NOTICE.md.
///
/// Effective-year gating reflects when each newer royal holiday entered the
/// official list:
///  * Coronation Day (4 May) — from **2019** (reign of King Rama X; the modern
///    Chakri-Dynasty coronation took place 4–6 May 2019).
///  * H.M. King Vajiralongkorn's Birthday (28 Jul) — from **2017** (first
///    declared a public holiday after his accession, observed from 2017).
///  * H.M. King Bhumibol Memorial Day (13 Oct) — from **2017** (King Bhumibol
///    passed away 13 Oct 2016; first observed as a memorial holiday in 2017).
///  * H.M. Queen Suthida's Birthday (3 Jun) — from **2019** (declared after the
///    May 2019 royal wedding/coronation; first observed 2019).
const List<_Fixed> _fixedTable = [
  _Fixed(1, 1, ThaiHolidayId.newYear, 'วันขึ้นปีใหม่', "New Year's Day"),
  _Fixed(4, 6, ThaiHolidayId.chakri, 'วันจักรี', 'Chakri Memorial Day'),
  _Fixed(4, 13, ThaiHolidayId.songkran, 'วันสงกรานต์', 'Songkran Festival'),
  _Fixed(4, 14, ThaiHolidayId.songkran, 'วันสงกรานต์', 'Songkran Festival'),
  _Fixed(4, 15, ThaiHolidayId.songkran, 'วันสงกรานต์', 'Songkran Festival'),
  _Fixed(5, 1, ThaiHolidayId.labourDay, 'วันแรงงานแห่งชาติ',
      'National Labour Day'),
  _Fixed(5, 4, ThaiHolidayId.coronationDay, 'วันฉัตรมงคล', 'Coronation Day',
      effectiveFrom: 2019),
  _Fixed(
      6,
      3,
      ThaiHolidayId.queenSuthidaBirthday,
      'วันเฉลิมพระชนมพรรษาสมเด็จพระนางเจ้าฯ พระบรมราชินี',
      "H.M. Queen Suthida's Birthday",
      effectiveFrom: 2019),
  _Fixed(
      7,
      28,
      ThaiHolidayId.kingVajiralongkornBirthday,
      'วันเฉลิมพระชนมพรรษาพระบาทสมเด็จพระเจ้าอยู่หัว',
      "H.M. King Vajiralongkorn's Birthday",
      effectiveFrom: 2017),
  _Fixed(8, 12, ThaiHolidayId.queenMotherBirthday, 'วันแม่แห่งชาติ',
      "H.M. Queen Sirikit the Queen Mother's Birthday / Mother's Day"),
  _Fixed(
      10,
      13,
      ThaiHolidayId.bhumibolMemorial,
      'วันคล้ายวันสวรรคต พระบาทสมเด็จพระบรมชนกาธิเบศรฯ',
      'H.M. King Bhumibol Memorial Day',
      effectiveFrom: 2017),
  _Fixed(10, 23, ThaiHolidayId.chulalongkornDay, 'วันปิยมหาราช',
      'Chulalongkorn Day'),
  _Fixed(12, 5, ThaiHolidayId.fathersDay, 'วันพ่อแห่งชาติ',
      "H.M. King Bhumibol's Birthday / National Day / Father's Day"),
  _Fixed(12, 10, ThaiHolidayId.constitutionDay, 'วันรัฐธรรมนูญ',
      'Constitution Day'),
  _Fixed(12, 31, ThaiHolidayId.newYearsEve, 'วันสิ้นปี', "New Year's Eve"),
];

/// Returns the fixed-date holidays for the Gregorian [year], honoring each
/// holiday's effective-from year (newer royal holidays are not emitted for
/// years before they entered the official list).
List<ThaiHoliday> fixedHolidays(int year) => [
      for (final f in _fixedTable)
        if (f.effectiveFrom == null || year >= f.effectiveFrom!)
          ThaiHoliday(
            date: utcDate(year, f.month, f.day),
            id: f.id,
            nameTh: f.nameTh,
            nameEn: f.nameEn,
            type: ThaiHolidayType.fixed,
          ),
    ];
