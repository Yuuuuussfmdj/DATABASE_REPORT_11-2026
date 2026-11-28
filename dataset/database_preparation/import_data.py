
from pathlib import Path
from getpass import getpass
import csv
import psycopg
from psycopg import sql

# Locate the processed CSV files
DATA_DIR = (
    Path(__file__).resolve().parent.parent
    / "processed_data_v2"
)

# Import order and expected row counts
TABLES = {
    "client": 1000,
    "airport": 7643,
    "airline_company": 1251,
    "aircraft_code": 220,
    "aircraft": 246,
    "hotel": 1470,
    "trip": 4095,
    "flight_schedule": 4151,
    "flight": 8186,
    "flight_ticket": 8190,
    "hotel_booking": 217,
    "review": 0
}

# Connect to PostgreSQL
password = getpass("PostgreSQL password: ")

with psycopg.connect(
    host="localhost",
    port=5432,
    dbname="travel_project",
    user="postgres",
    password=password
) as conn:

    with conn.cursor() as cur:

        # Ensure all target tables are empty
        for table in TABLES:
            cur.execute(
                sql.SQL("SELECT COUNT(*) FROM {}").format(
                    sql.Identifier("public", table)
                )
            )

            if cur.fetchone()[0] != 0:
                raise ValueError(f"{table} is not empty.")

        # Import each CSV file
        for table, expected in TABLES.items():

            file_path = DATA_DIR / f"{table}.csv"

            with file_path.open(
                "r", encoding="utf-8", newline=""
            ) as file:
                columns = next(csv.reader(file))
                file.seek(0)

                statement = sql.SQL(
                    "COPY {} ({}) FROM STDIN "
                    "WITH (FORMAT CSV, HEADER TRUE)"
                ).format(
                    sql.Identifier("public", table),
                    sql.SQL(", ").join(
                        map(sql.Identifier, columns)
                    )
                )

                with cur.copy(statement) as copy:
                    while chunk := file.read(65536):
                        copy.write(chunk)

            # Validate imported row count
            cur.execute(
                sql.SQL("SELECT COUNT(*) FROM {}").format(
                    sql.Identifier("public", table)
                )
            )

            actual = cur.fetchone()[0]

            if actual != expected:
                raise ValueError(
                    f"{table}: expected {expected}, "
                    f"got {actual}"
                )

            print(f"{table:20} {actual:6} rows imported")

    conn.commit()

print("\nAll tables imported successfully.")
