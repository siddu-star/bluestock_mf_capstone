"""Create a ranked research shortlist from the project's fund scorecard.

The output is an analytical ranking only; it is not personalized investment advice.
"""

from __future__ import annotations

import logging
from pathlib import Path

import pandas as pd

LOGGER = logging.getLogger(__name__)
PROJECT_ROOT = Path(__file__).resolve().parents[1]
SCORECARD_PATH = PROJECT_ROOT / "reports" / "fund_scorecard.csv"
OUTPUT_PATH = PROJECT_ROOT / "reports" / "fund_research_shortlist.csv"


def create_shortlist(
    scorecard_path: Path = SCORECARD_PATH,
    output_path: Path = OUTPUT_PATH,
    top_n: int = 10,
) -> pd.DataFrame:
    """Export the top-N schemes by the scorecard's composite score."""
    if top_n < 1:
        raise ValueError("top_n must be at least 1")
    frame = pd.read_csv(scorecard_path)
    if "fund_score" not in frame.columns:
        raise ValueError("Scorecard must contain a fund_score column")
    ranked = frame.sort_values("fund_score", ascending=False).head(top_n).copy()
    ranked.insert(0, "research_rank", range(1, len(ranked) + 1))
    output_path.parent.mkdir(parents=True, exist_ok=True)
    ranked.to_csv(output_path, index=False)
    LOGGER.info("Saved %s ranked schemes to %s", len(ranked), output_path)
    return ranked


def main() -> None:
    """Run the shortlist generation stage."""
    create_shortlist()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()
