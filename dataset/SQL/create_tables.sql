
BEGIN;

-- 1. Client
CREATE TABLE client (
    client_id INTEGER PRIMARY KEY,
    first_name TEXT NOT NULL,
    family_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    country_residence TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    email_address TEXT UNIQUE
);

-- 2. Airport
CREATE TABLE airport (
    airport_id INTEGER PRIMARY KEY,
    airport_name TEXT NOT NULL,
    city TEXT NOT NULL,
    country TEXT NOT NULL,
    airport_iata TEXT,
    airport_icao TEXT,
    latitude NUMERIC NOT NULL
        CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC NOT NULL
        CHECK (longitude BETWEEN -180 AND 180)
);

-- 3. Airline company
CREATE TABLE airline_company (
    company_id INTEGER PRIMARY KEY,
    company_name TEXT NOT NULL,
    country_incorporated TEXT NOT NULL,
    company_iata TEXT,
    company_icao TEXT,
    alias TEXT
);

-- 4. Aircraft code
CREATE TABLE aircraft_code (
    aircraft_iata TEXT PRIMARY KEY
);

-- 5. Aircraft
CREATE TABLE aircraft (
    aircraft_name TEXT PRIMARY KEY,
    aircraft_iata TEXT
        REFERENCES aircraft_code(aircraft_iata),
    aircraft_icao TEXT
);

-- 6. Hotel
CREATE TABLE hotel (
    hotel_id INTEGER PRIMARY KEY,
    hotel_name TEXT NOT NULL,
    hotel_address TEXT NOT NULL,
    city TEXT NOT NULL,
    country TEXT NOT NULL,
    avg_score NUMERIC(4,2) NOT NULL
        CHECK (avg_score BETWEEN 0 AND 10)
);

-- 7. Trip
CREATE TABLE trip (
    trip_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL
        REFERENCES client(client_id)
);

-- 8. Flight schedule
CREATE TABLE flight_schedule (
    flight_number TEXT PRIMARY KEY,
    company_id INTEGER NOT NULL
        REFERENCES airline_company(company_id),
    departure_time TIME NOT NULL
);

-- 9. Flight
CREATE TABLE flight (
    flight_id INTEGER PRIMARY KEY,
    flight_number TEXT NOT NULL
        REFERENCES flight_schedule(flight_number),
    flight_date DATE NOT NULL,
    flight_duration INTERVAL NOT NULL
        CHECK (flight_duration > INTERVAL '0'),
    aircraft_iata TEXT NOT NULL
        REFERENCES aircraft_code(aircraft_iata),
    depart_airport_id INTEGER NOT NULL
        REFERENCES airport(airport_id),
    arrive_airport_id INTEGER NOT NULL
        REFERENCES airport(airport_id)
);

-- 10. Flight ticket
CREATE TABLE flight_ticket (
    ticket_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL
        REFERENCES trip(trip_id),
    flight_id INTEGER NOT NULL
        REFERENCES flight(flight_id),
    seat_number TEXT NOT NULL,
    travel_class TEXT NOT NULL
        CHECK (travel_class IN ('economy', 'business')),
    ticket_price_paid NUMERIC(10,2) NOT NULL
        CHECK (ticket_price_paid >= 0)
);

-- 11. Hotel booking
CREATE TABLE hotel_booking (
    booking_id INTEGER PRIMARY KEY,
    trip_id INTEGER NOT NULL
        REFERENCES trip(trip_id),
    hotel_id INTEGER NOT NULL
        REFERENCES hotel(hotel_id),
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    hotel_price_paid NUMERIC(10,2) NOT NULL
        CHECK (hotel_price_paid >= 0),
    breakfast BOOLEAN NOT NULL,
    CHECK (check_out_date > check_in_date)
);

-- 12. Review
CREATE TABLE review (
    review_id INTEGER PRIMARY KEY,
    review_text TEXT NOT NULL,
    review_date DATE NOT NULL,
    client_id INTEGER NOT NULL
        REFERENCES client(client_id),
    hotel_id INTEGER NOT NULL
        REFERENCES hotel(hotel_id)
);

COMMIT;
