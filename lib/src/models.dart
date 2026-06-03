/// The category of a Thai public holiday.
enum ThaiHolidayType {
  /// A fixed-date holiday that falls on the same Gregorian date every year
  /// (e.g. New Year's Day on 1 Jan).
  fixed,

  /// A movable Buddhist holiday whose date is derived from the Thai lunar
  /// calendar (e.g. Makha Bucha, Visakha Bucha).
  lunar,

  /// An in-lieu (compensatory) holiday granted because the original holiday
  /// fell on a weekend.
  substitution,

  /// A one-off, cabinet-announced special holiday for a specific year.
  special,
}

/// Stable, locale-independent identifier for a Thai public holiday.
///
/// Use this to identify a holiday in code without matching on the localized
/// [ThaiHoliday.nameTh] / [ThaiHoliday.nameEn] strings (which may change).
///
/// A [ThaiHolidayType.substitution] entry carries the [ThaiHolidayId] of the
/// holiday it observes (see [ThaiHoliday.id] and [ThaiHoliday.observedFor]); a
/// cabinet-announced bridge day uses [ThaiHolidayId.special].
enum ThaiHolidayId {
  /// New Year's Day (1 Jan).
  newYear,

  /// Chakri Memorial Day (6 Apr).
  chakri,

  /// Songkran Festival (13–15 Apr).
  songkran,

  /// National Labour Day (1 May).
  labourDay,

  /// Coronation Day (4 May; from 2019).
  coronationDay,

  /// H.M. Queen Suthida's Birthday (3 Jun; from 2019).
  queenSuthidaBirthday,

  /// H.M. King Vajiralongkorn's Birthday (28 Jul; from 2017).
  kingVajiralongkornBirthday,

  /// H.M. Queen Sirikit the Queen Mother's Birthday / Mother's Day (12 Aug).
  queenMotherBirthday,

  /// H.M. King Bhumibol Memorial Day (13 Oct; from 2017).
  bhumibolMemorial,

  /// Chulalongkorn Day (23 Oct).
  chulalongkornDay,

  /// H.M. King Bhumibol's Birthday / National Day / Father's Day (5 Dec).
  fathersDay,

  /// Constitution Day (10 Dec).
  constitutionDay,

  /// New Year's Eve (31 Dec).
  newYearsEve,

  /// Makha Bucha (full moon, lunar month 3).
  makhaBucha,

  /// Visakha Bucha (full moon, lunar month 6).
  visakhaBucha,

  /// Asalha Bucha (full moon, lunar month 8).
  asalhaBucha,

  /// Khao Phansa, start of Buddhist Lent (day after Asalha Bucha).
  khaoPhansa,

  /// Royal Ploughing Ceremony (วันพืชมงคล), announced annually.
  royalPloughing,

  /// A cabinet-announced one-off special ("bridge") holiday.
  special,
}

/// A single Thai public holiday observed on a specific Gregorian calendar date.
///
/// All [date] values are UTC, date-only (time components are zero).
class ThaiHoliday {
  /// The observed calendar date (UTC, midnight).
  final DateTime date;

  /// Stable, locale-independent identifier for this holiday.
  ///
  /// For a [ThaiHolidayType.substitution] entry this is the id of the holiday
  /// the in-lieu day observes (see [observedFor]).
  final ThaiHolidayId id;

  /// Thai name.
  final String nameTh;

  /// English name.
  final String nameEn;

  /// The category of this holiday.
  final ThaiHolidayType type;

  /// Whether this is also a Bank of Thailand (BOT) bank holiday.
  ///
  /// Almost all government public holidays are also bank holidays. The
  /// exceptions encoded here are **Khao Phansa** and the **Royal Ploughing
  /// Ceremony**, which are government public holidays but are NOT on the Bank
  /// of Thailand holiday list. An in-lieu (substitution) day inherits the
  /// [bankHoliday] flag of the holiday it observes.
  final bool bankHoliday;

  /// For a [ThaiHolidayType.substitution] entry, the date of the original
  /// holiday this in-lieu day compensates for. Otherwise `null`.
  final DateTime? observedFor;

  const ThaiHoliday({
    required this.date,
    required this.id,
    required this.nameTh,
    required this.nameEn,
    required this.type,
    this.bankHoliday = true,
    this.observedFor,
  });

  /// Returns the holiday name in the requested locale: Thai when [thai] is
  /// `true` (the default), English otherwise.
  String name({bool thai = true}) => thai ? nameTh : nameEn;

  @override
  bool operator ==(Object other) =>
      other is ThaiHoliday &&
      other.date == date &&
      other.id == id &&
      other.nameTh == nameTh &&
      other.nameEn == nameEn &&
      other.type == type &&
      other.bankHoliday == bankHoliday &&
      other.observedFor == observedFor;

  @override
  int get hashCode =>
      Object.hash(date, id, nameTh, nameEn, type, bankHoliday, observedFor);

  @override
  String toString() {
    final d = _ymd(date);
    final extra =
        observedFor != null ? ', observedFor: ${_ymd(observedFor!)}' : '';
    return 'ThaiHoliday($d, $nameEn, ${type.name}$extra)';
  }

  static String _ymd(DateTime d) {
    final u = d.toUtc();
    final mm = u.month.toString().padLeft(2, '0');
    final dd = u.day.toString().padLeft(2, '0');
    return '${u.year}-$mm-$dd';
  }
}

/// Returns a UTC, date-only [DateTime] for the given Gregorian Y/M/D.
DateTime utcDate(int year, int month, int day) =>
    DateTime.utc(year, month, day);

/// Normalizes any [DateTime] to a UTC, date-only value (time stripped).
DateTime dateOnly(DateTime d) {
  final u = d.toUtc();
  return DateTime.utc(u.year, u.month, u.day);
}
