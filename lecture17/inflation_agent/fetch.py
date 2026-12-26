"""FREDのCSVを raw/ に保存する。アカウントもAPIキーも使わない。"""
import pathlib

import requests

URL = "https://fred.stlouisfed.org/graph/fredgraph.csv"
SERIES = {
    "CPIAUCSL": {"id": "CPIAUCSL", "cosd": "2024-01-01"},
    "CPIAUCSL_pc1": {"id": "CPIAUCSL", "cosd": "2025-01-01", "transformation": "pc1"},
    "FEDFUNDS": {"id": "FEDFUNDS", "cosd": "2024-01-01"},
}

pathlib.Path("raw").mkdir(exist_ok=True)
for name, params in SERIES.items():
    r = requests.get(URL, params=params, timeout=30)
    r.raise_for_status()
    pathlib.Path(f"raw/{name}.csv").write_text(r.text)
    rows = r.text.strip().splitlines()
    print(f"{name}: {len(rows) - 1}行 {rows[1][:10]}〜{rows[-1][:10]} {r.url}")
