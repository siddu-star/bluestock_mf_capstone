"""Clean processed CSV datasets and generate a compact data-quality report."""

from __future__ import annotations

import logging
from pathlib import Path
from typing import Any

import pandas as pd

LOGGER = logging.getLogger(__name__)
PROJECT_ROOT = Path(__file__).resolve().parents[1]
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"
REPORT_DIR = PROJECT_ROOT / "reports"

DATE_COLUMNS = {
    "date", "month", "launch_date", "transaction_date", "portfolio_date"
}


def clean_frame(frame: pd.DataFrame) -> tuple[pd.DataFrame, dict[str, Any]]:
    """Standardize column labels and text fields, parse known dates, and remove exact duplicates."""
    cleaned = frame.copy()
    cleaned.columns = [str(column).strip() for column in cleaned.columns]

    for column in cleaned.select_dtypes(include=["object"]).columns:
        cleaned[column] = cleaned[column].map(
            lambda value: value.strip() if isinstance(value, str) else value
        )
        if column.lower() in DATE_COLUMNS:
            cleaned[column] = pd.to_datetime(cleaned[column], errors="coerce")

    before = len(cleaned)
    cleaned = cleaned.drop_duplicates().reset_index(drop=True)
    null_counts = cleaned.isna().sum()
    quality = {
        "rows_before": int(before),
        "rows_after": int(len(cleaned)),
        "exact_duplicates_removed": int(before - len(cleaned)),
        "missing_values": {
            str(column): int(count)
            for column, count in null_counts.items()
            if int(count) > 0
        },
        "columns": [str(column) for column in cleaned.columns],
    }
    return cleaned, quality


def run_cleaning(
    processed_dir: Path = PROCESSED_DIR, report_dir: Path = REPORT_DIR
) -> dict[str, dict[str, Any]]:
    """Clean each numbered processed CSV in place and save a quality summary."""
    csv_files = sorted(processed_dir.glob("[0-9][0-9]_*.csv"))
    if not csv_files:
        raise FileNotFoundError(f"No numbered processed CSV files found in {processed_dir}")

    report_dir.mkdir(parents=True, exist_ok=True)
    summary: dict[str, dict[str, Any]] = {}
    for path in csv_files:
        # Some legacy files contain concatenated table headers and rows with a
        # different column count. Skip malformed records explicitly and record
        # the discrepancy rather than allowing a parser crash or silent loss.
        with path.open("r", encoding="utf-8-sig", errors="replace") as source_file:
            physical_data_lines = max(sum(1 for _ in source_file) - 1, 0)
        frame = pd.read_csv(path, engine="python", on_bad_lines="skip")
        malformed_rows = max(physical_data_lines - len(frame), 0)
        cleaned, quality = clean_frame(frame)
        quality["malformed_csv_rows_skipped"] = int(malformed_rows)
        cleaned.to_csv(path, index=False)
        summary[path.name] = quality
        LOGGER.info(
            "Cleaned %s: %s rows retained; %s duplicates removed",
            path.name, quality["rows_after"], quality["exact_duplicates_removed"]
        )

    summary_path = report_dir / "pipeline_data_quality.json"
    pd.Series(summary, dtype="object").to_json(summary_path, indent=2, force_ascii=False)
    LOGGER.info("Saved data-quality summary to %s", summary_path)
    return summary


def main() -> None:
    """Run the standalone cleaning stage."""
    run_cleaning()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()
