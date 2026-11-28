import pandas as pd
from pathlib import Path

# Locate the raw data folder
data_dir = Path(__file__).resolve().parent

# Inspect all CSV files
for file in sorted(data_dir.glob("*.csv")):

    df = pd.read_csv(file, sep="\t", encoding="utf-8", dtype=str, keep_default_na=False)

    print("\n" + "=" * 70)
    print("FILE:", file.name)
    print("=" * 70)

    # Dataset dimensions
    print("Rows:", len(df))
    print("Columns:", len(df.columns))

    # Column names
    print("\nColumn names:")
    print(df.columns.tolist())

    # Missing values and distinct values
    summary = pd.DataFrame(
        {
            "Empty": df.eq("").sum(),
            "Null": df.eq("null").sum(),
            "Distinct": df.nunique(),
        }
    )

    print("\nData quality summary:")
    print(summary)

    # Duplicate records
    print("\nDuplicate rows:", df.duplicated().sum())

    # Preview data
    print("\nFirst 3 rows:")
    print(df.head(3).to_string(index=False))
