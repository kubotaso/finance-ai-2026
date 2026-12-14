# 図19 世帯主の年齢階級別の金融資産の種類（全国家計構造調査）をe-Statから取得します。
# 作業フォルダは estat_advanced です。図18と同じ統計表を使います。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,
    statsDataId = "0004056078",   # 2024年調査の1世帯当たり資産・負債現在高（全国）の表です。
    cdTab = "04-2024",            # 表章項目：1世帯当たり資産現在高・負債現在高（千円）です。
    cdCat01 = "0",                # 世帯の種類：総世帯（単身世帯を含む）です。
    cdCat02 = "0",                # 世帯区分：全世帯です。
    cdCat03 = "0",                # 世帯主の性別：平均（男女計）です。
    # 金融資産残高の合計と、預貯金、生命保険など、有価証券、その他の内訳です。
    cdCat04 = "21,211,212,213,214",
    cdCat05 = "301,302,303,304,305,306,307",   # 世帯主の年齢：30歳未満～80歳以上の7階級です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv <- httr::content(response, "text", encoding = "UTF-8")

# 受け取ったCSVをそのまま保存します。
dir.create("data", showWarnings = FALSE)
writeLines(csv, "data/19_asset_mix.csv")
