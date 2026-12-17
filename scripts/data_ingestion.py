import pandas as pd
from pathlib import Path

# Get the project folder
project_folder = Path(__file__).resolve().parent.parent

# Locate raw data folder
data_folder = project_folder / "data" / "raw"

# Read all 10 original CSV datasets
for file_path in sorted(data_folder.glob("[0-9][0-9]_*.csv")):

    df = pd.read_csv(file_path)

    print("\nDataset:", file_path.name)
    print("Shape:", df.shape)

    print("\nData Types:")
    print(df.dtypes)

    print("\nFirst 5 Rows:")
    print(df.head())

    print("-" * 60)
