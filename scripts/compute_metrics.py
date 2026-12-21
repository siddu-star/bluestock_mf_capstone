"""Calculate scheme scorecards and benchmark-relative metrics from processed data."""

from __future__ import annotations

import logging
from pathlib import Path

import numpy as np
import pandas as pd

LOGGER = logging.getLogger(__name__)
PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "data" / "processed"
REPORT_DIR = PROJECT_ROOT / "reports"


def _percentile_rank(values: pd.Series, higher_is_better: bool = True) -> pd.Series:
    """Return percentile ranks on a 0–1 scale with direction made explicit."""
    return values.rank(pct=True, ascending=higher_is_better, method="average")


def build_scorecard(
    performance_path: Path = DATA_DIR / "07_scheme_performance.csv",
) -> pd.DataFrame:
    """Build a transparent weighted scorecard from the supplied scheme metrics."""
    frame = pd.read_csv(performance_path)
    required = {
        "amfi_code", "scheme_name", "return_3yr_pct", "sharpe_ratio",
        "alpha", "max_drawdown_pct", "expense_ratio_pct"
    }
    missing = required.difference(frame.columns)
    if missing:
        raise ValueError(f"Performance dataset is missing columns: {sorted(missing)}")

    result = frame.copy()
    result["return_rank"] = _percentile_rank(result["return_3yr_pct"])
    result["sharpe_rank"] = _percentile_rank(result["sharpe_ratio"])
    result["alpha_rank"] = _percentile_rank(result["alpha"])
    result["expense_rank"] = _percentile_rank(result["expense_ratio_pct"], False)
    result["drawdown_rank"] = _percentile_rank(result["max_drawdown_pct"])
    result["fund_score"] = (
        result["return_rank"] * 30
        + result["sharpe_rank"] * 25
        + result["alpha_rank"] * 15
        + result["expense_rank"] * 15
        + result["drawdown_rank"] * 15
    )
    columns = [
        "amfi_code", "return_3yr_pct", "sharpe_ratio", "alpha",
        "beta", "max_drawdown_pct", "scheme_name", "expense_ratio_pct",
        "return_rank", "sharpe_rank", "alpha_rank", "expense_rank",
        "drawdown_rank", "fund_score"
    ]
    return result[[column for column in columns if column in result.columns]].rename(
        columns={"return_3yr_pct": "3_year", "max_drawdown_pct": "max_drawdown"}
    ).sort_values("fund_score", ascending=False)


def build_benchmark_metrics(
    nav_path: Path = DATA_DIR / "02_nav_history.csv",
    benchmark_path: Path = DATA_DIR / "10_benchmark_indices.csv",
) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Calculate NIFTY100 beta/alpha and tracking error using aligned daily returns."""
    nav = pd.read_csv(nav_path)
    benchmark = pd.read_csv(benchmark_path)

    required_nav = {"amfi_code", "date", "nav"}
    required_benchmark = {"index_name", "date", "close_value"}
    if not required_nav.issubset(nav.columns):
        raise ValueError(f"NAV dataset must contain {sorted(required_nav)}")
    if not required_benchmark.issubset(benchmark.columns):
        raise ValueError(f"Benchmark dataset must contain {sorted(required_benchmark)}")

    nav["date"] = pd.to_datetime(nav["date"], errors="coerce")
    nav["nav"] = pd.to_numeric(nav["nav"], errors="coerce")
    nav = nav.dropna(subset=["amfi_code", "date", "nav"])
    nav = nav[nav["nav"] > 0].sort_values(["amfi_code", "date"])
    nav["fund_return"] = nav.groupby("amfi_code")["nav"].pct_change()

    benchmark = benchmark[benchmark["index_name"].astype(str).str.upper() == "NIFTY100"].copy()
    benchmark["date"] = pd.to_datetime(benchmark["date"], errors="coerce")
    benchmark["close_value"] = pd.to_numeric(benchmark["close_value"], errors="coerce")
    benchmark = benchmark.dropna(subset=["date", "close_value"]).sort_values("date")
    benchmark["benchmark_return"] = benchmark["close_value"].pct_change()

    merged = nav[["amfi_code", "date", "fund_return"]].merge(
        benchmark[["date", "benchmark_return"]], on="date", how="inner"
    ).dropna(subset=["fund_return", "benchmark_return"])

    alpha_beta_rows = []
    tracking_rows = []
    for code, group in merged.groupby("amfi_code"):
        x = group["benchmark_return"].to_numpy(dtype=float)
        y = group["fund_return"].to_numpy(dtype=float)
        beta = float(np.cov(y, x, ddof=1)[0, 1] / np.var(x, ddof=1)) if len(group) > 1 and np.var(x, ddof=1) > 0 else np.nan
        intercept = float(np.mean(y) - beta * np.mean(x)) if np.isfinite(beta) else np.nan
        corr = float(np.corrcoef(y, x)[0, 1]) if len(group) > 1 and np.std(x) > 0 and np.std(y) > 0 else np.nan
        alpha_beta_rows.append({
            "amfi_code": code,
            "alpha": intercept * 252 * 100 if np.isfinite(intercept) else np.nan,
            "beta": beta,
            "r_squared": corr ** 2 if np.isfinite(corr) else np.nan,
        })
        active = y - x
        tracking_rows.append({
            "amfi_code": code,
            "benchmark": "NIFTY100",
            "tracking_error_pct": float(np.std(active, ddof=1) * np.sqrt(252) * 100) if len(active) > 1 else np.nan,
        })

    return pd.DataFrame(alpha_beta_rows), pd.DataFrame(tracking_rows)


def run_metrics(report_dir: Path = REPORT_DIR) -> None:
    """Generate the scorecard, alpha-beta estimates, and tracking-error estimates."""
    report_dir.mkdir(parents=True, exist_ok=True)
    scorecard = build_scorecard()
    alpha_beta, tracking_error = build_benchmark_metrics()
    scorecard.to_csv(report_dir / "fund_scorecard.csv", index=False)
    alpha_beta.to_csv(report_dir / "alpha_beta.csv", index=False)
    tracking_error.to_csv(report_dir / "tracking_error.csv", index=False)
    LOGGER.info("Exported performance outputs for %s schemes", len(scorecard))


def main() -> None:
    """Run the standalone metrics stage."""
    run_metrics()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    main()
