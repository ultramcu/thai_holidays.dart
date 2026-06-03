# NOTICE

`thai_holidays` — Thai public-holiday calendar for Dart.

## What this data is

The holiday set encoded in this package is the **Royal Thai Government
public-holiday list** — the nationally observed public holidays designated by
**cabinet resolutions (มติคณะรัฐมนตรี)** and announced in the **Royal Gazette**,
as publicized each year by the **Government Public Relations Department (PRD)**.

It is **not** the Bank of Thailand (BOT) bank-holiday list, although the two
lists are almost identical. To make the distinction explicit, every
`ThaiHoliday` carries a `bankHoliday` flag (`true` for the common case). The
holidays that are on the **government** list but **not** on the **BOT bank**
list — i.e. `bankHoliday == false` — are:

- **Khao Phansa** (วันเข้าพรรษา) — a government public holiday; banks remain open.
- **Royal Ploughing Ceremony** (วันพืชมงคล) — a holiday for civil servants;
  banks and most private businesses remain open
  (Nation Thailand, "Royal Ploughing Ceremony 2025": the day is a public
  holiday for civil servants while private businesses and banks operate as
  usual).

## Supported range and maintenance model

This package is accurate **from ~2017 onward** and is **current through 2026**
for the annually-announced entries. Earlier years are approximate: several of
the newer royal holidays did not yet exist, and the per-year data below was not
back-filled.

Two classes of data are not rule-derivable and are maintained as per-year
overlays in `lib/src/special.dart`; they require a manual update each year as
the Thai cabinet / royal household announces them:

1. **Cabinet special ("bridge") holidays** — declared ad hoc to create long
   weekends.
2. **Royal Ploughing Ceremony** — its date is set annually by royal astrologers.

When a future year's dates are not yet authoritatively published they are
**omitted** (not guessed). Add new entries to `lib/src/special.dart` and bump
the "current through" year here and in `CHANGELOG.md`.

### Effective-from years (historical gating)

Newer royal holidays are emitted only from the year they entered the official
list (see `lib/src/fixed.dart`):

- **H.M. King Vajiralongkorn's Birthday** (28 Jul) — from **2017**.
- **H.M. King Bhumibol Memorial Day** (13 Oct) — from **2017** (King Bhumibol
  passed away 13 Oct 2016; first observed as a memorial holiday in 2017).
- **Coronation Day** (4 May) — from **2019** (the coronation of King Rama X took
  place 4–6 May 2019).
- **H.M. Queen Suthida's Birthday** (3 Jun) — from **2019**.

### Seeded special (bridge) holiday dates

Cabinet-announced one-off public holidays, cross-checked against the PRD / Thai
cabinet resolutions and the `vacanza/holidays` library's Thailand provider:

| Year | Dates |
|------|-------|
| 2023 | 5 May, 31 Jul |
| 2024 | 12 Apr, 30 Dec |
| 2025 | 2 Jun, 11 Aug |
| 2026 | 2 Jan |

### Seeded Royal Ploughing Ceremony dates

| Year | Date | Source |
|------|------|--------|
| 2024 | 10 May (Fri) | PublicHolidays.asia; Thaiger |
| 2025 | 9 May (Fri)  | Nation Thailand; anydayguide.com |
| 2026 | 13 May (Wed) | PublicHolidays.asia; Thailand NOW |

## Movable Buddhist holidays

The dates of the movable Buddhist holidays (Makha Bucha, Visakha Bucha, Asalha
Bucha, and Khao Phansa) are computed from the Thai lunisolar calendar via the
sibling package [`thai_lunar`](https://github.com/ultramcu/thai_lunar.dart).

`thai_lunar` is a pure-Dart port of
[pythaidate](https://github.com/hmmbug/pythaidate) by Mark Hollow, distributed
under the MIT License. See that package's `NOTICE.md` for the upstream
attribution.

## License

This package is distributed under the MIT License. See `LICENSE`.
