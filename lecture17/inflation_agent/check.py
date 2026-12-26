"""data/inflation.csv を、FREDが計算した前年同月比（raw/CPIAUCSL_pc1.csv）と1か月ずつ比べる。"""
import sys

import pandas as pd

mine = pd.read_csv("data/inflation.csv", index_col="date")["inflation"]
fred = pd.read_csv("raw/CPIAUCSL_pc1.csv", index_col="observation_date")["CPIAUCSL_PC1"]
both = pd.DataFrame({"inflation.py": mine, "FRED": fred})

same = (both["inflation.py"] - both["FRED"]).abs() < 0.001
blank = both["inflation.py"].isna() & both["FRED"].isna()
ng = both[~(same | blank)]
if len(ng):
    print(f"NG {len(ng)}か月")
    print(ng.round(2).to_string())
    sys.exit(1)
print(f"OK {len(both)}か月")
