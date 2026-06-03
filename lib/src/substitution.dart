import 'models.dart';

bool _isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

/// Computes in-lieu (substitution) holidays for [base] holidays that fall on a
/// weekend.
///
/// Thai in-lieu rule: when a public holiday falls on a Saturday or Sunday, a
/// compensatory holiday is granted on the next working weekday that is not
/// itself a public holiday (and not an in-lieu day already allocated).
///
/// The computation is STACK-AWARE: when several holidays fall on the same
/// weekend (e.g. the three Songkran days landing on Sat/Sun), each in-lieu day
/// is pushed past the ones already allocated, so they do not collide. In-lieu
/// days are allocated in chronological order of the original holiday.
///
/// Returns the list of [ThaiHolidayType.substitution] entries, each with
/// `observedFor` set to the original holiday's date.
List<ThaiHoliday> substitutionHolidays(List<ThaiHoliday> base) {
  // Set of all dates already "occupied" by a real holiday — an in-lieu day may
  // not land on any of these.
  final occupied = <DateTime>{for (final h in base) h.date};

  // Process the weekend-falling holidays in chronological order so stacking is
  // deterministic.
  final weekenders = base.where((h) => _isWeekend(h.date)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  final result = <ThaiHoliday>[];
  for (final h in weekenders) {
    // Find the next weekday that is neither a weekend, a real holiday, nor an
    // already-allocated in-lieu day.
    var cand = h.date.add(const Duration(days: 1));
    while (_isWeekend(cand) || occupied.contains(cand)) {
      cand = cand.add(const Duration(days: 1));
    }
    occupied.add(cand);
    result.add(ThaiHoliday(
      date: cand,
      // An in-lieu day carries the id and bank-holiday flag of the holiday it
      // observes, plus the original date in observedFor.
      id: h.id,
      nameTh: '${h.nameTh} (ชดเชย)',
      nameEn: '${h.nameEn} (in lieu)',
      type: ThaiHolidayType.substitution,
      bankHoliday: h.bankHoliday,
      observedFor: h.date,
    ));
  }

  result.sort((a, b) => a.date.compareTo(b.date));
  return result;
}
