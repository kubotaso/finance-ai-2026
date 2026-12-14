# 図20 出生数・死亡数と自然増減（人口動態調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003411561",       # 年次別にみた人口動態総覧（確定数）の表です。
    cdCat01 = "00110,00150,00200",    # 出生数、死亡数、自然増減数です。
    cdTimeFrom = "1947000000",        # 開始年：1947年です。
    sectionHeaderFlg = "2"            # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/20_births_deaths.csv")
