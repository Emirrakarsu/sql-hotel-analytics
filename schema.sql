-- Baran Emir Akarsu
-- hotel.sqlite assignment - schema.sql
-- Creates the four tables of the Harborview Hotels case with primary keys, foreign keys and CHECK constraints.

-- Referential integrity must be switched on per connection in SQLite.
PRAGMA foreign_keys = ON;

-- Parent table: one row per hotel in the group (Seattle, Portland, San Francisco).
CREATE TABLE "hotels"(
			hotel_id INTEGER PRIMARY KEY,		
			hotel_name TEXT NOT NULL,	
			city TEXT NOT NULL,
			star_rating INTEGER  NOT NULL CHECK(star_rating BETWEEN 1 AND 5)
);

-- Child table of hotels (1:N). One row per room; each room belongs to exactly one hotel.
CREATE TABLE "rooms"(
			room_id INTEGER PRIMARY KEY,	
			room_number INTEGER NOT NULL,	
			hotel_id INTEGER NOT NULL,	
			room_type TEXT NOT NULL  CHECK(room_type IN ('Standard', 'Deluxe', 'Suite')),
			price_per_night REAL  NOT NULL CHECK (price_per_night > 0) ,	
			UNIQUE (hotel_id, room_number),
			FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)		
);

-- Independent table: one row per guest (customer). Bookings reference it, not the other way around.
CREATE TABLE "guests"(
			guest_id INTEGER PRIMARY KEY, 
			first_name TEXT NOT NULL, 
			last_name TEXT NOT NULL,
			email TEXT NOT NULL UNIQUE, 
			country TEXT NOT NULL
);

-- Associative table resolving the many-to-many between guests and rooms:
-- one row per booking, pointing to one guest and one room, plus the stay details.
CREATE TABLE "bookings"(
			booking_id INTEGER PRIMARY KEY, 
			guest_id INTEGER NOT NULL,
			room_id INTEGER NOT NULL,
			check_in_date TEXT NOT NULL,
			check_out_date TEXT NOT NULL,
			channel TEXT NOT NULL CHECK(channel IN ('Phone', 'StayHub', 'Direct Website', 'TravelNest')),
			status TEXT NOT NULL CHECK(status IN ('Completed', 'Cancelled')),
			nightly_rate REAL NOT NULL CHECK(nightly_rate > 0),
			CHECK (check_out_date > check_in_date),
			FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
			FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);
