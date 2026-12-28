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
    create_shortlist()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()






def create_risk_recommendations(
    scorecard_path: Path = SCORECARD_PATH,
    risk_appetite: str = "Moderate",
    top_n: int = 3,
) -> pd.DataFrame:

    risk_mapping = {
        "Low": ["Low"],
        "Moderate": ["Moderate"],
        "High": ["High", "Moderately High", "Very High"],
    }

    if risk_appetite not in risk_mapping:
        raise ValueError("Choose Low, Moderate, or High")

    if top_n < 1:
        raise ValueError("top_n must be at least 1")

    frame = pd.read_csv(scorecard_path)

    performance = pd.read_csv(
        PROJECT_ROOT / "data" / "raw" / "07_scheme_performance.csv"
    )

    frame = frame.merge(
        performance[["amfi_code", "risk_grade"]],
        on="amfi_code",
        how="left"
    )

    required = {"risk_grade", "sharpe_ratio"}

    if not required.issubset(frame.columns):
        raise ValueError(
            f"Scorecard must contain {required} columns"
        )

    recommendations = (
        frame[
            frame["risk_grade"].isin(risk_mapping[risk_appetite])
        ]
        .dropna(subset=["sharpe_ratio"])
        .sort_values("sharpe_ratio", ascending=False)
        .head(top_n)
        .copy()
    )

    recommendations.insert(
        0,
        "recommendation_rank",
        range(1, len(recommendations) + 1)
    )

    return recommendations
