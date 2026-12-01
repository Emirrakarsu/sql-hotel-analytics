# Hotel SQL Data Analysis

Operational database + star-schema reporting layer for a small fictional hotel chain, built as a final project for a database course. SQLite, pure SQL, no frameworks.

## About

The project models the booking data of a fictional three-hotel group ("Harborview Hotels", in Seattle, Portland and San Francisco): 3 hotels, 16 rooms, 35 guests and 105 bookings, all check-ins in calendar year 2025. It answers eight operational business questions with SQL, then builds a small reporting layer (a star schema) on top of the same database and answers two reporting questions on it.

## What's in this repository

| File / folder | What it is |
|---|---|
| `schema.sql` | Creates the four operational tables with primary keys, foreign keys and CHECK constraints |
| `data/*.csv` | The sample data, one CSV per table |
| `queries.sql` | The eight operational queries (Q1-Q8), each with a comment explaining the question |
| `warehouse.sql` | Creates and loads the reporting tables (star schema), checks the load, and answers the two reporting queries |
| `project.sqlite` | The finished database: 4 operational tables + 3 reporting tables, ready to open in DB Browser |
| `er_diagram.png` | ER diagram of the operational schema |

## How to run

1. Open (or create) a database in [DB Browser for SQLite](https://sqlitebrowser.org/).
2. Execute `schema.sql` (creates the tables, enables `PRAGMA foreign_keys`).
3. Import the CSV files from `data/` in this order: `hotels`, `rooms`, `guests`, `bookings` (parents first, so foreign keys never break).
4. Run any query from `queries.sql`, or open the finished `project.sqlite` directly and explore.
5. For the reporting layer, execute `warehouse.sql` (it creates `dim_date`, `dim_hotel`, `fact_stay`, loads them from the operational tables and runs the two reporting queries).

Everything also runs from the SQLite command line:

```bash
sqlite3 project.sqlite < schema.sql
```

## The operational schema

Four tables, one many-to-many resolved through a junction table:

- `hotels` (hotel_id, hotel_name, city, star_rating 1-5)
- `rooms` (belongs to a hotel; room number unique per hotel; type and positive price constrained)
- `guests` (email unique)
- `bookings` (guest + room + stay details; check-out after check-in enforced; channel, status and rate constrained)

Referential integrity is enforced with foreign keys; `PRAGMA foreign_key_check` returns no rows.

## The reporting layer (star schema)

- `fact_stay`: one row per completed booking (the grain), holding nights and revenue
- `dim_date`: one row per check-in date, with month, quarter and year derived from the date
- `dim_hotel`: hotel names and cities, keyed by a surrogate key

Load check: the fact table total matches the operational total exactly (53,154.45), which proves the load is correct.

## Questions answered

Operational (Q1-Q8): expensive rooms, guest email search, room-hotel listing, bookings per guest (including guests with zero bookings), 2025 revenue per hotel, frequent guests, never-booked rooms, and an 8% price update for Standard rooms.

Reporting:

- **A1 (roll-up):** revenue per quarter and hotel (12 groups)
- **A2 (slice):** revenue per hotel for Q3 only

Example result: Harborview Waterfront leads the full year (20,173.65), but in Q3 Harborview Bayside is the top earner (5,373.80) - one of the reasons a quarter-level view is more useful than a single yearly total.

## Tools

- SQLite + DB Browser for SQLite
- dbdiagram.io for the ER diagram
- AI assistance was used for error explanations and SQL review; every statement was run and verified against the data
