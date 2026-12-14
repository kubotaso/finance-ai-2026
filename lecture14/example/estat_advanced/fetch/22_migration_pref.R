# 図22 都道府県別の20～29歳の転入超過数（住民基本台帳人口移動報告）を
# e-Statから取得します。作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

# 47都道府県の地域コード（01000～47000）をカンマでつなぎます。
prefectures <- paste(sprintf("%02d000", 1:47), collapse = ",")

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003420482",   # 年齢（5歳階級）別の転入・転出・転入超過数の表です。
    cdTab = "04",                 # 表章項目：転入超過数です。
    cdCat01 = "205,206",          # 年齢：20～24歳、25～29歳です。
    cdCat02 = "0",                # 性別：総数です。
    cdCat03 = "60000",            # 国籍：移動者（外国人を含みます）。
    cdArea = prefectures,         # 地域：47都道府県です。
    cdTime = "2025000000",        # 時点：2025年です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/22_migration_pref.csv")
