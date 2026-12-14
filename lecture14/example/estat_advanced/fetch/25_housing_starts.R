# 図25 利用関係別の新設住宅着工戸数（建築着工統計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003119714",     # 【住宅】利用関係別 時系列（暦年）の表です。
    cdTab = "19",                   # 表章項目：戸数です。
    cdCat01 = "11,12,13,14,15",     # 利用関係：計、持家、貸家、給与住宅、分譲住宅です。
    sectionHeaderFlg = "2"          # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/25_housing_starts.csv")
