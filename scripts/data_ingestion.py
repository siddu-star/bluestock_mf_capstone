"""Load the project's raw mutual-fund CSV datasets into the processed layer."""

from __future__ import annotations

import logging
from pathlib import Path
from typing import Dict

import pandas as pd

LOGGER = logging.getLogger(__name__)
PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"


def discover_source_files(raw_dir: Path = RAW_DIR) -> list[Path]:
    """Return the numbered source datasets in deterministic filename order."""
    return sorted(raw_dir.glob("[0-9][0-9]_*.csv"))


def load_datasets(raw_dir: Path = RAW_DIR) -> Dict[str, pd.DataFrame]:
    """Read all numbered raw CSV files and return them keyed by filename."""
    paths = discover_source_files(raw_dir)
    if not paths:
        raise FileNotFoundError(f"No numbered source CSV files found in {raw_dir}")

    datasets: Dict[str, pd.DataFrame] = {}
    for path in paths:
        LOGGER.info("Reading %s", path.name)
        datasets[path.name] = pd.read_csv(path, low_memory=False)
    return datasets


def write_processed_datasets(
    datasets: Dict[str, pd.DataFrame], output_dir: Path = PROCESSED_DIR, *, overwrite: bool = False
) -> None:
    """Write ingested datasets to the processed directory without changing values."""
    output_dir.mkdir(parents=True, exist_ok=True)
    for filename, frame in datasets.items():
        destination = output_dir / filename
        if destination.exists() and not overwrite:
            LOGGER.info("Preserving existing curated dataset %s", destination.name)
            continue
        frame.to_csv(destination, index=False)
        LOGGER.info("Wrote %s (%s rows)", destination.name, len(frame))


def main() -> None:
    """Run the standalone ingestion stage."""
    datasets = load_datasets()
    write_processed_datasets(datasets)
    LOGGER.info("Ingestion complete: %s datasets", len(datasets))


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()
