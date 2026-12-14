# 図10 実質GDP成長率への需要項目別の寄与度（国民経済計算）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    # 2024年度年次推計（2020年基準）の、実質GDP（支出側）の対前年度増加寄与度の表です。
    statsDataId = "0004049753",
    # 項目：民間最終消費支出、民間住宅、民間企業設備、民間在庫変動、公的需要、
    # 財貨・サービスの純輸出、国内総生産（支出側）です。
    cdCat01 = "13,14,15,27,17,23,26",
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/10_gdp.csv")
