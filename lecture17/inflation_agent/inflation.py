from pathlib import Path

import pandas as pd


def monthly_inflation():
    cpi = pd.read_csv(
        "raw/CPIAUCSL.csv", index_col="observation_date", parse_dates=True
    )["CPIAUCSL"].asfreq("MS")
    inflation = (cpi / cpi.shift(12) - 1) * 100
    return inflation.loc["2025-01":].rename("inflation").rename_axis("date")


if __name__ == "__main__":
    Path("data").mkdir(exist_ok=True)
    monthly_inflation().to_csv("data/inflation.csv")
