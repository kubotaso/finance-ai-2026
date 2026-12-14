# 図13 資本金規模別の純資産と資産合計（法人企業統計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003060791",   # 年次別調査の時系列表（金融業、保険業以外）です。図12と同じ表です。
    cdCat01 = "022,157",          # 調査項目：資産合計、純資産（どちらも年度末の残高）です。
    cdCat02 = "104",              # 業種：全産業（金融業、保険業を除く）です。
    cdCat03 = "18,24,25",         # 資本金：1千万～5千万円未満、1億～10億円未満、10億円以上です。
    cdTimeFrom = "20100",         # 開始：2010年度です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/13_equity_ratio.csv")
