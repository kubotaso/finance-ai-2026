# 図04 年間収入五分位別の食費と消費支出（家計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0002070005",        # 家計調査、用途分類（年間収入五分位階級別）の表です。
    cdCat01 = "003,059,060",           # 項目：世帯人員、消費支出、食料です。
    cdCat02 = "03",                    # 世帯区分：二人以上の世帯です。
    cdCat03 = "01,02,03,04,05",        # 年間収入五分位：第1（低い）から第5（高い）です。
    cdTime = "2025000000",             # 時点：2025年平均です。
    sectionHeaderFlg = "2"             # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/04_engel.csv")
