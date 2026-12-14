# 図28 都道府県別の睡眠時間（社会生活基本調査）をe-Statから取得します。
# 標準誤差率の表は統計局のサイトからExcelで取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

# 全国（00000）と47都道府県の地域コードをカンマでつなぎます。
areas <- paste(c("00000", sprintf("%02d000", 1:47)), collapse = ",")

# 1. 睡眠の総平均時間（分）を取得します。
response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0003457337",   # 2021年調査票A：行動の種類別総平均時間（10歳以上）の表です。
    cdCat01 = "1",                # 曜日：週全体です。
    cdCat02 = "99000",            # 人口集中地区とそれ以外：総数です。
    cdCat03 = "0",                # 男女：総数です。
    cdCat04 = "01",               # 行動の種類：睡眠です。
    cdArea = areas,               # 地域：全国と47都道府県です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/28_sleep.csv")

# 2. 標準誤差率の第13表（都道府県、男女、行動の種類別）を取得します。
download.file("https://www.stat.go.jp/data/shakai/2021/zuhyou/2021gosaA013.xlsx",
              "data/28_sleep_se.xlsx", mode = "wb", quiet = TRUE)
