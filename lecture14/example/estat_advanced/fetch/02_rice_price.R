# 図02 コシヒカリ5kgの小売価格（小売物価統計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003421913",   # 主要品目の都市別小売価格（月次）の表です。
    cdCat02 = "01001",            # 銘柄：うるち米（単一原料米、コシヒカリ）です。
    cdArea = "04100,13100",       # 地域：仙台市と東京都区部です。
    cdTimeFrom = "2019000101",    # 開始月：2019年1月です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/02_rice_price.csv")
