import 'fixed.dart';
import 'models.dart';
import 'movable.dart';
import 'special.dart';
import 'substitution.dart';

/// Returns all Thai public holidays in the Gregorian calendar [year], sorted by
/// date.
///
/// Includes fixed-date holidays, movable Buddhist holidays (computed via
/// `thai_lunar`), and any cabinet-announced special holidays. When
/// [includeSubstitution] is `true` (the default), in-lieu (compensatory)
/// holidays are added for any of the above that fall on a Saturday or Sunday,
/// following the stack-aware Thai in-lieu rule.
List<ThaiHoliday> thaiHolidays(int year, {bool includeSubstitution = true}) {
  final base = <ThaiHoliday>[
    ...fixedHolidays(year),
    ...movableHolidays(year),
    ...specialHolidays(year),
  ]..sort((a, b) => a.date.compareTo(b.date));

  final all = <ThaiHoliday>[...base];
  if (includeSubstitution) {
    all.addAll(substitutionHolidays(base));
  }
  all.sort((a, b) => a.date.compareTo(b.date));
  return all;
}

/// Returns `true` if [date] is a Thai public holiday (including in-lieu days).
bool isThaiHoliday(DateTime date) {
  final d = dateOnly(date);
  return thaiHolidays(d.year).any((h) => h.date == d);
}

/// Returns every Thai public holiday observed on [date] (including in-lieu
/// days), or an empty list if none.
///
/// Multiple holidays can share a date — e.g. Asalha Bucha and Khao Phansa fall
/// on adjacent days that can collide with substitutions, or a fixed holiday and
/// a cabinet special day can coincide — so this returns a list.
List<ThaiHoliday> holidaysOn(DateTime date) {
  final d = dateOnly(date);
  return thaiHolidays(d.year).where((h) => h.date == d).toList();
}

/// Returns the single Thai public holiday observed on [date], or `null` if
/// none.
///
/// If more than one holiday lands on [date], the first by the canonical sort
/// order is returned; use [holidaysOn] to retrieve all of them.
ThaiHoliday? holidayOn(DateTime date) {
  final on = holidaysOn(date);
  return on.isEmpty ? null : on.first;
}

/// Returns all Thai public holidays whose observed date is within the inclusive
/// range `[start, end]`, sorted by date, across year boundaries.
///
/// When [includeSubstitution] is `true` (the default), in-lieu (compensatory)
/// days are included. Both bounds are normalized to UTC date-only; if [start]
/// is after [end] an empty list is returned.
List<ThaiHoliday> thaiHolidaysBetween(DateTime start, DateTime end,
    {bool includeSubstitution = true}) {
  final lo = dateOnly(start);
  final hi = dateOnly(end);
  if (lo.isAfter(hi)) return const <ThaiHoliday>[];

  final result = <ThaiHoliday>[];
  for (var y = lo.year; y <= hi.year; y++) {
    for (final h in thaiHolidays(y, includeSubstitution: includeSubstitution)) {
      if (!h.date.isBefore(lo) && !h.date.isAfter(hi)) result.add(h);
    }
  }
  result.sort((a, b) => a.date.compareTo(b.date));
  return result;
}
