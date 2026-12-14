# 図27 都道府県の人口と1人当たり県民所得（社会・人口統計体系）を
# e-Statから取得します。作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

# 47都道府県の地域コード（01000～47000）をカンマでつなぎます。
prefectures <- paste(sprintf("%02d000", 1:47), collapse = ",")

# 1. 人口の表から、総人口と65歳以上人口を取得します。
response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0000010101",   # 都道府県データ「A 人口・世帯」の表です。
    cdCat01 = "A1101,A1303",      # 項目：総人口、65歳以上人口です。
    cdArea = prefectures,         # 地域：47都道府県です。
    cdTime = "2021100000",        # 時点：2021年度（10月1日現在の人口）です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/27_ageing_income_population.csv")

# 2. 経済の表から、1人当たり県民所得を取得します。
response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0000010103",   # 都道府県データ「C 経済基盤」の表です。
    cdCat01 = "C122101",          # 項目：1人当たり県民所得（2015年基準）です。
    cdArea = prefectures,         # 地域：47都道府県です。
    cdTime = "2021100000",        # 時点：2021年度です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")
writeLines(csv, "data/27_ageing_income_income.csv")
