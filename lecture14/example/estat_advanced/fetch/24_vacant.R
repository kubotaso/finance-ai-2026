# 図24 用途別の空き家数と総住宅数（住宅・土地統計調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0004021440",   # 2023年：居住世帯の有無別住宅数の表です。
    # 居住世帯の有無：総数、空き家、賃貸・売却用及び二次的住宅を除く空き家、
    # 賃貸用の空き家、売却用の空き家、二次的住宅です。
    cdCat01 = "0,22,221,222,223,224",
    # 地域：全国と、青森・岩手・宮城・秋田・山形・福島の6県です。
    cdArea = "00000,02000,03000,04000,05000,06000,07000",
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/24_vacant.csv")
