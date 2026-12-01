-- Baran Emir Akarsu
-- hotel.sqlite assignment - queries.sql
-- Run each query separately, in Q1-Q7 order, before running Q8 (Q8 changes the data).

-- Q1: Rooms that cost more than $200 per night
SELECT room_id, room_number, hotel_id, room_type, price_per_night
FROM rooms
WHERE (price_per_night > 200)
ORDER BY price_per_night DESC;

-- Q2: Guests whose email address contains the word 'outlook'
SELECT guest_id, first_name, last_name, email, country
FROM guests
WHERE email LIKE '%outlook%'
ORDER BY guest_id ASC;

-- Q3: Every room, with the name and city of its hotel
SELECT r.room_id, r.room_number, r.room_type, h.hotel_name, h.city
FROM hotels AS h
JOIN rooms AS r ON h.hotel_id = r.hotel_id
ORDER BY h.hotel_name, r.room_number;

-- Q4: Number of bookings per guest, including guests who never booked (count 0)
SELECT g.guest_id, g.first_name, g.last_name, COUNT(b.guest_id) AS number_of_bookings
FROM guests AS g
LEFT JOIN bookings AS b ON g.guest_id = b.guest_id
GROUP BY g.guest_id
ORDER BY number_of_bookings DESC, g.guest_id ASC;

-- Q5: Revenue per hotel for stays in 2025, completed bookings only
SELECT h.hotel_name, SUM((julianday(b.check_out_date) - julianday(b.check_in_date)) * b.nightly_rate) AS revenue
FROM hotels AS h
JOIN rooms AS r ON h.hotel_id = r.hotel_id
JOIN bookings AS b ON r.room_id = b.room_id
WHERE b.status = 'Completed' AND (b.check_in_date LIKE '2025%')
GROUP BY h.hotel_name
ORDER BY revenue DESC;

-- Q6: Guests with more than four bookings
SELECT g.first_name, g.last_name, COUNT(b.guest_id) AS number_of_bookings
FROM guests AS g
JOIN bookings AS b ON g.guest_id = b.guest_id
GROUP BY g.guest_id
HAVING COUNT(b.guest_id) > 4
ORDER BY number_of_bookings DESC, g.guest_id ASC;

-- Q7: Rooms that have never been booked
SELECT h.hotel_name, r.room_id, r.room_number
FROM rooms AS r
JOIN hotels AS h ON r.hotel_id = h.hotel_id
WHERE r.room_id NOT IN (
SELECT room_id
FROM bookings)
ORDER BY r.room_number ASC, h.hotel_name ASC;

-- Q8: Increase the price of Standard rooms by 8%
-- Record Standard prices BEFORE running this, then run it once, then record the new prices.
UPDATE rooms
SET price_per_night = price_per_night + (price_per_night * 8) / 100
WHERE room_type = 'Standard';
