
import pandas as pd
from pathlib import Path

data_dir = Path(__file__).resolve().parent

def load(name):
    return pd.read_csv(
        data_dir / f"{name}.csv",
        sep="\t",
        dtype=str,
        keep_default_na=False,
        encoding="utf-8"
    )

aircraft = load("aircrafts")
airlines = load("airlines")
airports = load("airports")
customers = load("customers")
flights = load("flight_bookings")
bookings = load("hotel_bookings")
hotels = load("hotels")

# 1. Check duplicate aircraft IATA codes

valid_aircraft = aircraft[
    aircraft["aircraft_iata"] != "null"
]

duplicates = valid_aircraft[
    valid_aircraft["aircraft_iata"].duplicated(keep=False)
]

print("\n1. Duplicate aircraft IATA codes:")
print(
    duplicates.sort_values("aircraft_iata")
    .to_string(index=False)
)

print("\nFlights using ambiguous aircraft codes:")
print(
    flights[
        flights["aircraft"].isin(duplicates["aircraft_iata"])
    ].to_string(index=False)
)

# 2. Check whether each trip belongs to one customer

trips = pd.concat([
    flights[["trip_id", "customer_id"]],
    bookings[["trip_id", "customer_id"]]
]).drop_duplicates()

conflicts = trips[
    trips["trip_id"].duplicated(keep=False)
]

print("\n2. Trip-client conflicts:")
print(conflicts.to_string(index=False))

# 3. Check foreign key relationships

checks = [
    ("Flight - Customer", flights["customer_id"], customers["customer_id"]),
    ("Flight - Airline", flights["airline_id"], airlines["airline_id"]),
    ("Flight - Departure", flights["airport_src"], airports["airport_id"]),
    ("Flight - Arrival", flights["airport_dst"], airports["airport_id"]),
    ("Flight - Aircraft", flights["aircraft"], valid_aircraft["aircraft_iata"]),
    ("Booking - Hotel", bookings["hotel_id"], hotels["hotel_id"]),
    ("Booking - Customer", bookings["customer_id"], customers["customer_id"])
]

print("\n3. Unmatched foreign keys:")

for name, source, target in checks:
    unmatched = source[~source.isin(target)]
    print(name, ":", len(unmatched))

# 4. Check flight identity

flight_columns = [
    "flight_number",
    "departure_date",
    "departure_time",
    "flight_duration",
    "airline_id",
    "aircraft",
    "airport_src",
    "airport_dst"
]

unique_flights = flights[flight_columns].drop_duplicates()

print("\n4. Unique flight records:")
print(len(unique_flights))

flight_conflicts = unique_flights[
    unique_flights.duplicated(
        subset=["flight_number", "departure_date"],
        keep=False
    )
]

print("\nFlight number and date conflicts:")
print(flight_conflicts.to_string(index=False))
