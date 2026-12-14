# 図09 賃金指数の前年比（毎月勤労統計調査）の長期時系列表をe-Statから取得します。
# 作業フォルダは estat_advanced です。

library(tidyverse)

# 「長期時系列表 実数・指数累積データ 指数・伸び率」のCSVです。全産業・全月が入っていて
# 約17MBあるので、いったん一時ファイルに保存します。文字コードはCP932です。
temp_file <- tempfile(fileext = ".csv")
download.file(
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000032189777&fileKind=1",
  temp_file,
  mode = "wb"
)
all_rows <- read_csv(temp_file, col_types = cols(.default = col_character()),
                     locale = locale(encoding = "CP932"))

# 必要な行だけを残します。
wage_rows <- all_rows |>
  filter(
    月 == "CY",                        # 月：暦年平均です。
    str_trim(産業分類) == "TL",        # 産業：調査産業計です。
    規模 == "T",                       # 事業所規模：5人以上です。
    就業形態 == "0"                    # 就業形態：パートタイム労働者を含む計です。
  ) |>
  select(種別, 年, 現金給与総額, `実質賃金指数（現金給与総額）`, パートタイム労働者比率)

# 小さくなった表を保存します。
dir.create("data", showWarnings = FALSE)
write_csv(wage_rows, "data/09_real_wage.csv")
