"""Normalize the supplied travel dataset into UTF-8 PostgreSQL import CSVs."""

from pathlib import Path
import argparse
import pandas as pd


def prepare(source, target):
    def read(name):
        paths = [source / f"{name}.csv", source / f"{name}(2).csv"]
        path = next((p for p in paths if p.exists()), None)
        if path is None:
            raise FileNotFoundError(f"Missing source file: {name}.csv")
        # Only the dataset's actual missing markers are interpreted as null.
        # For example, NA is a valid airline code and must not disappear.
        return pd.read_csv(
            path, sep="\t", dtype=str, keep_default_na=False, na_values=["null", ""]
        )

    def date_format(series):
        return pd.to_datetime(series, format="%d/%m/%Y", errors="raise").dt.strftime(
            "%Y-%m-%d"
        )

    def key(table, column):
        if table[column].isna().any() or table[column].duplicated().any():
            raise ValueError(f"Invalid primary key: {column}")

    def foreign(child, column, parent, parent_column):
        missing = set(child[column].dropna()) - set(parent[parent_column].dropna())
        if missing:
            raise ValueError(f"Unmatched {column}: {sorted(missing)}")

    clients = read("customers").rename(
        columns={
            "customer_id": "client_id",
            "customer_first_name": "first_name",
            "customer_family_name": "family_name",
            "customer_gender": "gender",
            "customer_birth_date": "date_of_birth",
            "customer_country": "country_residence",
            "customer_phone_number": "phone_number",
        }
    )
    clients["date_of_birth"] = date_format(clients["date_of_birth"])
    clients["email_address"] = (
        pd.NA
    )  # Required by the application, absent from the source.
    airports = read("airports")
    airlines = read("airlines").rename(
        columns={
            "airline_id": "company_id",
            "airline_name": "company_name",
            "country": "country_incorporated",
            "airline_iata": "company_iata",
            "airline_icao": "company_icao",
        }
    )
    aircraft = read("aircrafts")
    hotels = read("hotels").rename(columns={"hotel_score": "avg_score"})
    raw_flights = read("flight_bookings").rename(
        columns={
            "customer_id": "client_id",
            "airline_id": "company_id",
            "aircraft": "aircraft_iata",
            "airport_src": "depart_airport_id",
            "airport_dst": "arrive_airport_id",
            "departure_date": "flight_date",
        }
    )
    raw_hotels = read("hotel_bookings").rename(columns={"customer_id": "client_id"})
    raw_flights["flight_date"] = date_format(raw_flights["flight_date"])
    for col in ["check_in_date", "check_out_date"]:
        raw_hotels[col] = date_format(raw_hotels[col])
    trips = pd.concat(
        [raw_flights[["trip_id", "client_id"]], raw_hotels[["trip_id", "client_id"]]],
        ignore_index=True,
    ).drop_duplicates()
    # The source code identifies a group of possible aircraft models, not always one model.
    aircraft_codes = (
        aircraft[["aircraft_iata"]]
        .dropna()
        .drop_duplicates()
        .sort_values("aircraft_iata")
    )
    # Preserve distinct observed flight descriptions, including source inconsistencies.
    flight_cols = [
        "flight_number",
        "flight_date",
        "departure_time",
        "flight_duration",
        "company_id",
        "aircraft_iata",
        "depart_airport_id",
        "arrive_airport_id",
    ]
    flights = raw_flights[flight_cols].drop_duplicates().reset_index(drop=True)
    flights.insert(0, "flight_id", range(1, len(flights) + 1))
    tickets = raw_flights.merge(
        flights, on=flight_cols, how="left", validate="many_to_one", sort=False
    )
    tickets = tickets[
        ["trip_id", "flight_id", "seat_number", "travel_class", "price"]
    ].rename(columns={"price": "ticket_price_paid"})
    tickets.insert(0, "ticket_id", range(1, len(tickets) + 1))
    bookings = raw_hotels[
        [
            "trip_id",
            "hotel_id",
            "check_in_date",
            "check_out_date",
            "price",
            "breakfast_included",
        ]
    ].rename(columns={"price": "hotel_price_paid", "breakfast_included": "breakfast"})
    bookings.insert(0, "booking_id", range(1, len(bookings) + 1))
    schedules = flights[
        ["flight_number", "company_id", "departure_time"]
    ].drop_duplicates()
    flights = flights.drop(columns=["company_id", "departure_time"])
    reviews = pd.DataFrame(
        columns=["review_id", "review_text", "review_date", "client_id", "hotel_id"]
    )
    tables = {
        "client": (clients, "client_id"),
        "airport": (airports, "airport_id"),
        "airline_company": (airlines, "company_id"),
        "aircraft_code": (aircraft_codes, "aircraft_iata"),
        "aircraft": (aircraft, "aircraft_name"),
        "hotel": (hotels, "hotel_id"),
        "trip": (trips, "trip_id"),
        "flight_schedule": (schedules, "flight_number"),
        "flight": (flights, "flight_id"),
        "flight_ticket": (tickets, "ticket_id"),
        "hotel_booking": (bookings, "booking_id"),
        "review": (reviews, "review_id"),
    }
    for table, pk in tables.values():
        key(table, pk)
    for child, col, parent, pk in [
        (trips, "client_id", clients, "client_id"),
        (aircraft, "aircraft_iata", aircraft_codes, "aircraft_iata"),
        (flights, "aircraft_iata", aircraft_codes, "aircraft_iata"),
        (schedules, "company_id", airlines, "company_id"),
        (flights, "flight_number", schedules, "flight_number"),
        (flights, "depart_airport_id", airports, "airport_id"),
        (flights, "arrive_airport_id", airports, "airport_id"),
        (tickets, "flight_id", flights, "flight_id"),
        (tickets, "trip_id", trips, "trip_id"),
        (bookings, "trip_id", trips, "trip_id"),
        (bookings, "hotel_id", hotels, "hotel_id"),
        (reviews, "client_id", clients, "client_id"),
        (reviews, "hotel_id", hotels, "hotel_id"),
    ]:
        foreign(child, col, parent, pk)
    if len(tickets) != len(raw_flights) or len(bookings) != len(raw_hotels):
        raise ValueError("Booking rows were lost or duplicated")
    if tickets["flight_id"].isna().any():
        raise ValueError("Ticket without matching flight")
    if (bookings["check_out_date"] <= bookings["check_in_date"]).any():
        raise ValueError("Invalid hotel booking dates")
    target.mkdir(parents=True, exist_ok=True)
    for name, (table, _) in tables.items():
        table.to_csv(target / f"{name}.csv", index=False, encoding="utf-8", na_rep="")
        print(f"{name:20s} {len(table):6d} rows")
    print("Primary keys, foreign keys, booking row counts and booking dates validated.")
    print(
        "Flight number/date collisions with differing details:",
        flights.groupby(["flight_number", "flight_date"]).size().gt(1).sum(),
    )
    print(
        "Flight records with an ambiguous aircraft IATA code:",
        flights["aircraft_iata"]
        .isin(
            aircraft.loc[
                aircraft["aircraft_iata"].notna()
                & aircraft["aircraft_iata"].duplicated(keep=False),
                "aircraft_iata",
            ]
        )
        .sum(),
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "source", type=Path, help="Folder containing the seven original CSV files"
    )
    parser.add_argument(
        "target", type=Path, help="Output folder for normalized CSV files"
    )
    args = parser.parse_args()
    prepare(args.source, args.target)
