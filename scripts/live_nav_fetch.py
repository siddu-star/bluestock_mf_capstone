from pathlib import Path

import pandas as pd


DATA_DIR = Path(__file__).resolve().parent.parent / "data" / "raw"


def inspect_csv(path: Path) -> None:
    """Load one CSV and print its structure, sample rows, and basic anomalies."""
    df = pd.read_csv(path)

    print(f"\n=== {path.name} ===")
    print(f"shape: {df.shape}")
    print("dtypes:")
    print(df.dtypes.to_string())
    print("head:")
    print(df.head().to_string(index=False))

    anomalies = []
    nulls = df.isna().sum()
    nulls = nulls[nulls > 0]
    if not nulls.empty:
        anomalies.append(f"nulls={nulls.to_dict()}")

    duplicate_count = int(df.duplicated().sum())
    if duplicate_count:
        anomalies.append(f"duplicate_rows={duplicate_count}")

    unnamed_columns = [str(column) for column in df.columns if str(column).startswith("Unnamed:")]
    if unnamed_columns:
        anomalies.append(f"unexpected_columns={unnamed_columns}")

    print("anomalies:")
    print("; ".join(anomalies) if anomalies else "none detected")


def main() -> None:
    csv_files = sorted(DATA_DIR.glob("*.csv"))
    if not csv_files:
        raise FileNotFoundError(f"No CSV datasets found in {DATA_DIR}")

    print(f"CSV files found: {len(csv_files)}")
    for path in csv_files:
        inspect_csv(path)


if __name__ == "__main__":
    main()
