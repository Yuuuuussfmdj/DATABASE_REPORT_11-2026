-- Q1. Average ticket price on Air France flights
SELECT ROUND(AVG(ft.ticket_price_paid), 2) AS average_ticket_price
FROM flight_ticket AS ft
JOIN flight AS f
    ON ft.flight_id = f.flight_id
JOIN flight_schedule AS fs
    ON f.flight_number = fs.flight_number
JOIN airline_company AS ac
    ON fs.company_id = ac.company_id
WHERE ac.company_name = 'Air France';

-- Q2. Number of clients by country
SELECT
    country_residence,
    COUNT(*) AS number_of_clients
FROM client
GROUP BY country_residence
ORDER BY number_of_clients DESC, country_residence;

-- Q3. Names of airports in Paris, France
SELECT airport_name
FROM airport
WHERE city = 'Paris'
    AND country = 'France'
ORDER BY airport_name;

-- Q4. Cities with the most airports
WITH city_counts AS (
    SELECT
        city,
        country,
        COUNT(*) AS number_of_airports
    FROM airport
    GROUP BY city, country
)
SELECT
    city,
    country
FROM city_counts
WHERE number_of_airports = (
    SELECT MAX(number_of_airports)
    FROM city_counts
)
ORDER BY city, country;

-- Q5. Airline companies using aircraft in the Airbus A300 family
SELECT DISTINCT ac.company_name
FROM airline_company AS ac
JOIN flight_schedule AS fs
    ON ac.company_id = fs.company_id
JOIN flight AS f
    ON fs.flight_number = f.flight_number
JOIN aircraft AS a
    ON f.aircraft_iata = a.aircraft_iata
WHERE a.aircraft_name LIKE 'Airbus A300%'
ORDER BY ac.company_name;

-- Q6. Customers who flew to Sydney, Australia
SELECT DISTINCT
    c.client_id,
    c.first_name,
    c.family_name
FROM client AS c
JOIN trip AS t
    ON c.client_id = t.client_id
JOIN flight_ticket AS ft
    ON t.trip_id = ft.trip_id
JOIN flight AS f
    ON ft.flight_id = f.flight_id
JOIN airport AS a
    ON f.arrive_airport_id = a.airport_id
WHERE a.city = 'Sydney'
    AND a.country = 'Australia'
ORDER BY c.client_id;

-- Q7. Busiest airport by inbound and outbound flights
WITH airport_traffic AS (
    SELECT depart_airport_id AS airport_id
    FROM flight
    UNION ALL
    SELECT arrive_airport_id AS airport_id
    FROM flight
),
traffic_counts AS (
    SELECT
        airport_id,
        COUNT(*) AS total_flights
    FROM airport_traffic
    GROUP BY airport_id
)
SELECT
    a.airport_id,
    a.airport_name,
    a.city,
    a.country
FROM airport AS a
JOIN traffic_counts AS tc
    ON a.airport_id = tc.airport_id
WHERE tc.total_flights = (
    SELECT MAX(total_flights)
    FROM traffic_counts
)
ORDER BY a.airport_id;

-- Q8. Average ticket price in economy class
SELECT ROUND(AVG(ticket_price_paid), 2)
    AS average_economy_price
FROM flight_ticket
WHERE travel_class = 'economy';

-- Q9. Average ticket price in business class
SELECT ROUND(AVG(ticket_price_paid), 2)
    AS average_business_price
FROM flight_ticket
WHERE travel_class = 'business';

-- Q10. Destination airports of French customers
SELECT DISTINCT
    a.airport_name,
    a.city,
    a.country
FROM client AS c
JOIN trip AS t
    ON c.client_id = t.client_id
JOIN flight_ticket AS ft
    ON t.trip_id = ft.trip_id
JOIN flight AS f
    ON ft.flight_id = f.flight_id
JOIN airport AS a
    ON f.arrive_airport_id = a.airport_id
WHERE c.country_residence = 'France'
ORDER BY a.country, a.city, a.airport_name;

-- Q11. Destination cities preferred by women
WITH destination_counts AS (
    SELECT
        a.city,
        a.country,
        COUNT(*) AS number_of_visits
    FROM client AS c
    JOIN trip AS t
        ON c.client_id = t.client_id
    JOIN flight_ticket AS ft
        ON t.trip_id = ft.trip_id
    JOIN flight AS f
        ON ft.flight_id = f.flight_id
    JOIN airport AS a
        ON f.arrive_airport_id = a.airport_id
    WHERE c.gender = 'F'
    GROUP BY a.city, a.country
)
SELECT city, country
FROM destination_counts
WHERE number_of_visits = (
    SELECT MAX(number_of_visits)
    FROM destination_counts
)
ORDER BY city, country;

-- Q12. Destination cities preferred by men
WITH destination_counts AS (
    SELECT
        a.city,
        a.country,
        COUNT(*) AS number_of_visits
    FROM client AS c
    JOIN trip AS t
        ON c.client_id = t.client_id
    JOIN flight_ticket AS ft
        ON t.trip_id = ft.trip_id
    JOIN flight AS f
        ON ft.flight_id = f.flight_id
    JOIN airport AS a
        ON f.arrive_airport_id = a.airport_id
    WHERE c.gender = 'M'
    GROUP BY a.city, a.country
)
SELECT city, country
FROM destination_counts
WHERE number_of_visits = (
    SELECT MAX(number_of_visits)
    FROM destination_counts
)
ORDER BY city, country;

-- Q13. Number of customers by country flying to Paris
SELECT
    c.country_residence,
    COUNT(DISTINCT c.client_id) AS number_of_clients
FROM client AS c
JOIN trip AS t
    ON c.client_id = t.client_id
JOIN flight_ticket AS ft
    ON t.trip_id = ft.trip_id
JOIN flight AS f
    ON ft.flight_id = f.flight_id
JOIN airport AS a
    ON f.arrive_airport_id = a.airport_id
WHERE a.city = 'Paris'
    AND a.country = 'France'
GROUP BY c.country_residence
ORDER BY number_of_clients DESC, c.country_residence;

-- Q14. Number of hotels by city
SELECT
    city,
    country,
    COUNT(*) AS number_of_hotels
FROM hotel
GROUP BY city, country
ORDER BY number_of_hotels DESC, city, country;

-- Q15. Total amount spent by Tatiana REZE on flights
SELECT SUM(ft.ticket_price_paid) AS total_flight_spending
FROM client AS c
JOIN trip AS t
    ON c.client_id = t.client_id
JOIN flight_ticket AS ft
    ON t.trip_id = ft.trip_id
WHERE c.first_name = 'Tatiana'
    AND c.family_name = 'REZE';
