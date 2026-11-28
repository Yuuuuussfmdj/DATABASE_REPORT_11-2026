# Database Project - Data Preparation and SQL

## 1. Files to Review First

All project files are located in the `dataset/` folder.

Please review the following files in order of priority:

1. [dataset/SQL/create_tables.sql](dataset/SQL/create_tables.sql)

   Database structure, primary keys, foreign keys and constraints.

2. [dataset/SQL/queries_reviewed.sql](dataset/SQL/queries_reviewed.sql)

   All 15 SQL queries adapted to the current database structure.

3. [dataset/database_preparation/prepare_data_v2.py](dataset/database_preparation/prepare_data_v2.py)

   Data cleaning and transformation logic.

4. [dataset/SQL/travel_project_db_final.sql](dataset/SQL/travel_project_db_final.sql)

   Complete PostgreSQL database, including structure and data. This file is mainly for database restoration and testing.

## 2. Folder Structure

- `dataset/raw_data/`: Original datasets and data inspection scripts.
- `dataset/database_preparation/`: Python scripts for data cleaning and import. V2 is the latest version.
- `dataset/processed_data_v2/`: 12 cleaned CSV files ready for database import.
- `dataset/SQL/`: Database structure, SQL queries and complete database export.

## 3. My Approach

1. Inspected the original datasets, missing values, duplicates and relationships.
2. Cleaned and reorganized the data into 12 tables.
3. Created the database structure with primary keys, foreign keys and constraints.
4. Imported the cleaned data into PostgreSQL and verified the row counts.
5. Adapted and tested the 15 SQL queries.
6. Exported the complete database for sharing.

## 4. Key Design Decisions

- Used airport ID instead of IATA as the airport primary key because some IATA codes are missing.
- Used separate IDs for flights, tickets and hotel bookings.
- Separated flight schedules, flights and flight tickets to reduce redundancy.
- Created a separate aircraft code table because multiple aircraft models can share the same IATA code.
- Preserved all original booking records.
- Left the review table empty because no review data was provided.

## 5. Points for Group Discussion

- Compare our database structures and design decisions.
- Compare SQL queries and their results.
- Agree on the final database version.
- Ensure the report and ER diagram match the final database.

This is my current working version and is open to adjustments based on our group discussion.
