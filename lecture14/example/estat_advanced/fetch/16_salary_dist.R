# 図16 給与階級別の給与所得者数（民間給与実態統計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0004009606",   # 全国計表・第3表（給与階級別の総括表、2014年～）です。
    cdTab = "0120,0180",          # 表章項目：給与所得者数（人）、給与の平均（千円）です。
    cdCat02 = "1,2,3",            # 性別：男、女、計です。
    cdCat03 = "1",                # 勤続状況：1年を通じて勤務した給与所得者です。
    cdTime = "2025000000",        # 2025年分です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/16_salary_dist.csv")
