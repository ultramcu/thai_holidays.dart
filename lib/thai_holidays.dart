/// Thai public holidays for any Gregorian year: fixed-date holidays, movable
/// Buddhist holidays (Makha / Visakha / Asalha Bucha, Khao Phansa) computed via
/// the `thai_lunar` lunisolar engine, in-lieu (substitution) days, and
/// business-day helpers.
///
/// All dates are UTC, date-only.
///
/// The encoded set is the **Royal Thai Government public-holiday list** (cabinet
/// resolutions / Royal Gazette). Most entries are also Bank of Thailand (BOT)
/// bank holidays; the exceptions ([ThaiHoliday.bankHoliday] `== false`) are
/// Khao Phansa and the Royal Ploughing Ceremony. Data is accurate from ~2017
/// onward and current through 2026 for annually-announced entries (special
/// "bridge" days and Royal Ploughing). See README.md / NOTICE.md for usage and
/// sources; lunar dates are computed via `thai_lunar`.
library;

export 'src/business_days.dart'
    show isBusinessDay, nextBusinessDay, addBusinessDays, businessDaysBetween;
export 'src/holidays.dart'
    show
        thaiHolidays,
        thaiHolidaysBetween,
        isThaiHoliday,
        holidayOn,
        holidaysOn;
export 'src/models.dart' show ThaiHoliday, ThaiHolidayType, ThaiHolidayId;
