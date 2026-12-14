# 図03 総合・食料・米類の物価上昇率（消費者物価指数）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0004052037",   # 消費者物価指数（2025年基準）の表です。
    cdTab = "3",                  # 表章項目：前年同月比（%）です。
    cdCat01 = "0001,0002,0004",   # 品目：総合、食料、米類です。
    cdArea = "00000",             # 地域：全国です。
    cdTimeFrom = "2020000101",    # 開始月：2020年1月です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/03_cpi.csv")
