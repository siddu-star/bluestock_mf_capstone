"""Master entry point for the Bluestock Mutual Fund Analytics pipeline.

Run from the project root with:
    python run_pipeline.py

Optional live NAV downloads are intentionally disabled by default. Use
--fetch-live-nav only when a network refresh is explicitly required.
"""

from __future__ import annotations

import argparse
import logging
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[1]
SCRIPTS_DIR = PROJECT_ROOT / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

from data_ingestion import load_datasets, write_processed_datasets
from etl_pipeline import run_cleaning
from compute_metrics import run_metrics
from recommender import create_shortlist
from live_nav_fetch import fetch_default_schemes

LOGGER = logging.getLogger("bluestock.pipeline")


def configure_logging(verbose: bool = False) -> None:
    """Configure consistent console and file logging for pipeline execution."""
    log_dir = PROJECT_ROOT / "logs"
    log_dir.mkdir(parents=True, exist_ok=True)
    level = logging.DEBUG if verbose else logging.INFO
    formatter = logging.Formatter("%(asctime)s | %(levelname)s | %(name)s | %(message)s")
    root = logging.getLogger()
    root.setLevel(level)
    root.handlers.clear()

    console = logging.StreamHandler()
    console.setFormatter(formatter)
    root.addHandler(console)

    file_handler = logging.FileHandler(log_dir / "pipeline.log", encoding="utf-8")
    file_handler.setFormatter(formatter)
    root.addHandler(file_handler)


def parse_args() -> argparse.Namespace:
    """Parse command-line options for the master pipeline."""
    parser = argparse.ArgumentParser(description="Run the Bluestock analytics pipeline.")
    parser.add_argument(
        "--fetch-live-nav", action="store_true",
        help="Fetch the six configured NAV histories before processing (requires internet)."
    )
    parser.add_argument("--skip-ingestion", action="store_true", help="Use existing processed CSVs.")
    parser.add_argument("--refresh-processed", action="store_true", help="Replace existing processed CSVs with current raw inputs.")
    parser.add_argument("--skip-metrics", action="store_true", help="Skip performance calculations.")
    parser.add_argument("--top-n", type=int, default=10, help="Number of schemes in the research shortlist.")
    parser.add_argument("--verbose", action="store_true", help="Enable debug-level logging.")
    return parser.parse_args()


def run_pipeline(args: argparse.Namespace) -> None:
    """Execute ingestion, cleaning, metric generation and shortlist creation."""
    LOGGER.info("Starting Bluestock pipeline at %s", PROJECT_ROOT)

    if args.fetch_live_nav:
        fetch_default_schemes()

    if not args.skip_ingestion:
        datasets = load_datasets()
        write_processed_datasets(datasets, overwrite=args.refresh_processed)
        LOGGER.info("Ingestion stage completed: %s datasets", len(datasets))

    run_cleaning()

    if not args.skip_metrics:
        run_metrics()

    create_shortlist(top_n=args.top_n)
    LOGGER.info("Pipeline completed successfully.")


def main() -> None:
    """Configure logging, parse options, and run the master pipeline."""
    args = parse_args()
    configure_logging(args.verbose)
    try:
        run_pipeline(args)
    except Exception:
        LOGGER.exception("Pipeline failed.")
        raise


if __name__ == "__main__":
    main()
