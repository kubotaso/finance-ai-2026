# 図14 女性の年齢階級別労働力率（労働力調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。入門編と同じ統計表を使います。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0002060049",   # 労働力調査の年齢階級別の率（年平均）の表です。
    cdArea = "00000",             # 地域：全国です。
    cdCat02 = "2",                # 性別：女です。入門編は「0」（男女計）でした。
    cdCat03 = "01",               # 就業状態：労働力人口を選ぶと、労働力人口比率になります。
    # 年齢：15～19歳から60～64歳までの5歳階級と、65歳以上です。
    cdCat04 = "02,05,07,08,10,11,13,14,16,17,18",
    cdTime = "1985000000,2005000000,2025000000",   # 1985年、2005年、2025年です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/14_female_labour.csv")
