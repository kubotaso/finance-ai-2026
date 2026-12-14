# 図23 宮城県と東京都の年齢5歳階級別の転入超過数（住民基本台帳人口移動報告）を
# e-Statから取得します。全国の移動者数も一緒に受け取ります。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003420482",   # 年齢（5歳階級）別の転入・転出・転入超過数の表です。
    cdTab = "02,03,04",           # 表章項目：転入者数、転出者数、転入超過数です。
    cdCat02 = "0",                # 性別：総数です。
    cdCat03 = "60000",            # 国籍：移動者（外国人を含みます）。
    cdArea = "00000,04000,13000", # 地域：全国、宮城県、東京都です。
    cdTime = "2025000000",        # 時点：2025年です。年齢は全階級を受け取ります。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/23_migration_age.csv")
