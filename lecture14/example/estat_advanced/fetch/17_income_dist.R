# 図17 世帯の所得金額階級別の相対度数分布（国民生活基礎調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0002137132",   # 2024年調査・所得票の、所得金額階級別の相対度数分布の表です。
    cdTab = "2735,2760,2950",     # 表章項目：相対度数分布（%）、1世帯当たり平均所得金額、中央値です。
    cdCat01 = "100,110,150",      # 世帯類型：総数（全世帯）、高齢者世帯、児童のいる世帯です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/17_income_dist.csv")
