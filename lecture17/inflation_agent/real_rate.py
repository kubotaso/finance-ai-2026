from pathlib import Path

import pandas as pd

from inflation import monthly_inflation


if __name__ == "__main__":
    fedfunds = pd.read_csv(
        "raw/FEDFUNDS.csv", index_col="observation_date", parse_dates=True
    )["FEDFUNDS"].asfreq("MS")
    real_rate = fedfunds.loc["2025-01":] - monthly_inflation()
    Path("data").mkdir(exist_ok=True)
    real_rate.rename("real_rate").rename_axis("date").to_csv("data/real_rate.csv")
