"""Optional NAV retrieval helpers using the public MFAPI endpoint.

This module is deliberately excluded from the default pipeline so that normal
pipeline runs are reproducible and do not depend on network availability.
"""

from __future__ import annotations

import logging
from pathlib import Path

import pandas as pd
import requests

LOGGER = logging.getLogger(__name__)
PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
MFAPI_URL = "https://api.mfapi.in/mf/{scheme_code}"
DEFAULT_SCHEMES = {
    "HDFC Top 100": "125497",
    "SBI Bluechip": "119551",
    "ICICI Bluechip": "120503",
    "Nippon Large Cap": "118632",
    "Axis Bluechip": "119092",
    "Kotak Bluechip": "120841",
}


def fetch_scheme_nav(
    scheme_code: str, timeout: int = 30, session: requests.Session | None = None
) -> pd.DataFrame:
    """Fetch one scheme's NAV history and return it as a DataFrame."""
    client = session or requests.Session()
    response = client.get(MFAPI_URL.format(scheme_code=scheme_code), timeout=timeout)
    response.raise_for_status()
    payload = response.json()
    if not isinstance(payload, dict) or "data" not in payload:
        raise ValueError(f"Unexpected MFAPI response for scheme {scheme_code}")
    frame = pd.DataFrame(payload["data"])
    if frame.empty:
        raise ValueError(f"MFAPI returned no NAV records for scheme {scheme_code}")
    return frame


def fetch_default_schemes(
    output_dir: Path = RAW_DIR, schemes: dict[str, str] | None = None
) -> dict[str, int]:
    """Fetch configured schemes, save CSV files, and return saved row counts."""
    output_dir.mkdir(parents=True, exist_ok=True)
    saved: dict[str, int] = {}
    for fund_name, scheme_code in (schemes or DEFAULT_SCHEMES).items():
        frame = fetch_scheme_nav(scheme_code)
        filename = fund_name.lower().replace(" ", "_") + "_nav.csv"
        frame.to_csv(output_dir / filename, index=False)
        saved[filename] = len(frame)
        LOGGER.info("Saved %s records to %s", len(frame), filename)
    return saved


def main() -> None:
    """Fetch the default NAV sample when this optional script is run directly."""
    fetch_default_schemes()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()
