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
),
ranked_cities AS (
    SELECT *,
        DENSE_RANK() OVER (
            ORDER BY number_of_airports DESC
        ) AS city_rank
    FROM city_counts
)
SELECT
    city,
    country,
    number_of_airports
FROM ranked_cities
WHERE city_rank = 1
ORDER BY country, city;

-- Q5. Airline companies using Airbus A300 family aircraft
SELECT DISTINCT
    ac.company_name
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
    SELECT
        depart_airport_id AS airport_id,
        'outbound' AS direction
    FROM flight

    UNION ALL

    SELECT
        arrive_airport_id AS airport_id,
        'inbound' AS direction
    FROM flight
),
traffic_counts AS (
    SELECT
        airport_id,
        COUNT(*) FILTER (
            WHERE direction = 'inbound'
        ) AS inbound_flights,
        COUNT(*) FILTER (
            WHERE direction = 'outbound'
        ) AS outbound_flights,
        COUNT(*) AS total_flights
    FROM airport_traffic
    GROUP BY airport_id
),
ranked_airports AS (
    SELECT *,
        DENSE_RANK() OVER (
            ORDER BY total_flights DESC
        ) AS airport_rank
    FROM traffic_counts
)
SELECT
    a.airport_id,
    a.airport_name,
    a.city,
    a.country,
    r.inbound_flights,
    r.outbound_flights,
    r.total_flights
FROM ranked_airports AS r
JOIN airport AS a
    ON r.airport_id = a.airport_id
WHERE r.airport_rank = 1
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
-- French customers are defined as customers
-- whose country of residence is France.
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
-- Preference is measured primarily by unique customers,
-- followed by unique trips and ticket counts.
-- Cities with identical metrics share the same rank.
WITH city_preferences AS (
    SELECT
        a.city,
        a.country,
        COUNT(DISTINCT c.client_id)
            AS number_of_customers,
        COUNT(DISTINCT t.trip_id)
            AS number_of_trips,
        COUNT(ft.ticket_id)
            AS number_of_tickets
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
),
ranked_cities AS (
    SELECT *,
        DENSE_RANK() OVER (
            ORDER BY
                number_of_customers DESC,
                number_of_trips DESC,
                number_of_tickets DESC
        ) AS preference_rank
    FROM city_preferences
)
SELECT
    preference_rank,
    city,
    country,
    number_of_customers,
    number_of_trips,
    number_of_tickets
FROM ranked_cities
WHERE preference_rank <= 10
ORDER BY preference_rank, country, city;

-- Q12. Destination cities preferred by men
-- Preference is measured primarily by unique customers,
-- followed by unique trips and ticket counts.
-- Cities with identical metrics share the same rank.
WITH city_preferences AS (
    SELECT
        a.city,
        a.country,
        COUNT(DISTINCT c.client_id)
            AS number_of_customers,
        COUNT(DISTINCT t.trip_id)
            AS number_of_trips,
        COUNT(ft.ticket_id)
            AS number_of_tickets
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
),
ranked_cities AS (
    SELECT *,
        DENSE_RANK() OVER (
            ORDER BY
                number_of_customers DESC,
                number_of_trips DESC,
                number_of_tickets DESC
        ) AS preference_rank
    FROM city_preferences
)
SELECT
    preference_rank,
    city,
    country,
    number_of_customers,
    number_of_trips,
    number_of_tickets
FROM ranked_cities
WHERE preference_rank <= 10
ORDER BY preference_rank, country, city;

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
SELECT
    c.client_id,
    c.first_name,
    c.family_name,
    COALESCE(SUM(ft.ticket_price_paid), 0)
        AS total_flight_spending
FROM client AS c
LEFT JOIN trip AS t
    ON c.client_id = t.client_id
LEFT JOIN flight_ticket AS ft
    ON t.trip_id = ft.trip_id
WHERE c.first_name = 'Tatiana'
    AND c.family_name = 'REZE'
GROUP BY
    c.client_id,
    c.first_name,
    c.family_name
ORDER BY c.client_id;
