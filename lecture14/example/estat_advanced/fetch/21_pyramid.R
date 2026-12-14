# 図21 宮城県と秋田県の男女・年齢別人口（2025年国勢調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0004065916",   # 2025年国勢調査：男女、年齢（5歳階級）別人口の表です。
    cdCat01 = "0",                # 国籍：総数（外国人を含みます）。
    cdCat02 = "1,2",              # 男女：男、女です。
    cdArea = "04000,05000",       # 地域：宮城県、秋田県です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/21_pyramid.csv")
