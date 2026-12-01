-- Baran Emir Akarsu
-- hotel.sqlite assignment - warehouse.sql
-- Creates and loads the reporting tables (star schema), checks the load, and answers the two reporting questions.
-- Run the statements in order, on the same database that already holds the four operational tables.

-- dim_date: one row per check-in date that occurs in the data.
CREATE TABLE dim_date(
    date_key INTEGER PRIMARY KEY,
    full_date TEXT NOT NULL UNIQUE,
    month INTEGER NOT NULL,
    quarter TEXT NOT NULL,
    year INTEGER NOT NULL
);

-- dim_hotel: copy of the hotels table, keyed by a new surrogate key.
CREATE TABLE dim_hotel(
    hotel_key INTEGER PRIMARY KEY,
    hotel_id INTEGER NOT NULL,
    hotel_name TEXT NOT NULL,
    city TEXT NOT NULL
);

-- fact_stay: one row per completed booking (the grain of the fact table).
CREATE TABLE fact_stay(
    booking_id INTEGER PRIMARY KEY,
    date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    hotel_key INTEGER NOT NULL REFERENCES dim_hotel(hotel_key),
    nights INTEGER NOT NULL CHECK (nights > 0),
    revenue REAL NOT NULL CHECK (revenue >= 0)
);

-- Load dim_hotel from the operational hotels table.
INSERT INTO dim_hotel (hotel_id, hotel_name, city)
SELECT hotel_id, hotel_name, city
FROM hotels;

-- Load dim_date: month, quarter and year are derived from the check-in date.
INSERT INTO dim_date (full_date, month, quarter, year)
SELECT DISTINCT
    check_in_date,
    CAST(substr(check_in_date, 6, 2) AS INTEGER),
    CASE
        WHEN CAST(substr(check_in_date, 6, 2) AS INTEGER) BETWEEN 1 AND 3 THEN 'Q1'
        WHEN CAST(substr(check_in_date, 6, 2) AS INTEGER) BETWEEN 4 AND 6 THEN 'Q2'
        WHEN CAST(substr(check_in_date, 6, 2) AS INTEGER) BETWEEN 7 AND 9 THEN 'Q3'
        ELSE 'Q4'
    END,
    CAST(substr(check_in_date, 1, 4) AS INTEGER)
FROM bookings
WHERE status = 'Completed';

-- Load fact_stay: dimension keys are found with joins; revenue = nights x nightly rate charged.
INSERT INTO fact_stay (booking_id, date_key, hotel_key, nights, revenue)
SELECT
    b.booking_id,
    dd.date_key,
    dh.hotel_key,
    CAST(julianday(b.check_out_date) - julianday(b.check_in_date) AS INTEGER),
    (julianday(b.check_out_date) - julianday(b.check_in_date)) * b.nightly_rate
FROM bookings AS b
JOIN rooms AS r ON b.room_id = r.room_id
JOIN dim_hotel AS dh ON r.hotel_id = dh.hotel_id
JOIN dim_date AS dd ON b.check_in_date = dd.full_date
WHERE b.status = 'Completed';

-- Load check: the fact-table total must equal the operational total (shown side by side).
SELECT
    (SELECT ROUND(SUM(revenue), 2) FROM fact_stay) AS fact_total,
    (SELECT ROUND(SUM((julianday(check_out_date) - julianday(check_in_date)) * nightly_rate), 2)
     FROM bookings
     WHERE status = 'Completed') AS operational_total;

-- A1 (roll-up): room revenue per quarter and hotel.
SELECT
    dd.quarter,
    dh.hotel_name,
    ROUND(SUM(fs.revenue), 2) AS total_revenue
FROM fact_stay AS fs
JOIN dim_date AS dd ON fs.date_key = dd.date_key
JOIN dim_hotel AS dh ON fs.hotel_key = dh.hotel_key
GROUP BY dd.quarter, dh.hotel_name
ORDER BY dd.quarter, dh.hotel_name;

-- A2 (slice): room revenue per hotel for the third quarter only.
SELECT
    dh.hotel_name,
    ROUND(SUM(fs.revenue), 2) AS q3_revenue
FROM fact_stay AS fs
JOIN dim_date AS dd ON fs.date_key = dd.date_key
JOIN dim_hotel AS dh ON fs.hotel_key = dh.hotel_key
WHERE dd.quarter = 'Q3'
GROUP BY dh.hotel_name
ORDER BY q3_revenue DESC;
