import 'holidays.dart';
import 'models.dart';

bool _isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

/// Returns `true` if [date] is a business day: not a Saturday or Sunday, and
/// not a Thai public holiday (including in-lieu days).
bool isBusinessDay(DateTime date) {
  final d = dateOnly(date);
  return !_isWeekend(d) && !isThaiHoliday(d);
}

/// Returns the next business day strictly after [date].
///
/// The result is always a business day later than [date] (it never returns
/// [date] itself, even when [date] is already a business day).
DateTime nextBusinessDay(DateTime date) {
  var d = dateOnly(date).add(const Duration(days: 1));
  while (!isBusinessDay(d)) {
    d = d.add(const Duration(days: 1));
  }
  return d;
}

/// Returns the business day [n] business days from [date].
///
/// For `n > 0` the result is [n] business days forward; for `n < 0` it is
/// `|n|` business days backward. For `n == 0` the original date (normalized to
/// UTC date-only) is returned unchanged, even if it is not itself a business
/// day.
DateTime addBusinessDays(DateTime date, int n) {
  var d = dateOnly(date);
  if (n == 0) return d;
  final step = n > 0 ? 1 : -1;
  var remaining = n.abs();
  while (remaining > 0) {
    d = d.add(Duration(days: step));
    if (isBusinessDay(d)) remaining--;
  }
  return d;
}

/// Returns the number of business days between [a] and [b].
///
/// The range is half-open: the start date is EXCLUDED and the end date is
/// INCLUDED — i.e. it counts business days in `(a, b]`. The result is positive
/// when [b] is after [a], negative when [b] is before [a], and zero when they
/// fall on the same day.
int businessDaysBetween(DateTime a, DateTime b) {
  final start = dateOnly(a);
  final end = dateOnly(b);
  if (start == end) return 0;

  final forward = end.isAfter(start);
  final lo = forward ? start : end;
  final hi = forward ? end : start;

  // Count business days in (lo, hi].
  var count = 0;
  var d = lo.add(const Duration(days: 1));
  while (!d.isAfter(hi)) {
    if (isBusinessDay(d)) count++;
    d = d.add(const Duration(days: 1));
  }
  return forward ? count : -count;
}
