# 図11 鉱工業の生産指数と在庫指数（鉱工業指数）をe-Statから取得します。
# 作業フォルダは estat_advanced です。
# 2020年基準の表（2018年1月～）と、2010年基準の表（2008年1月～2018年9月）を使います。

# appIdは環境変数 ESTAT_APP_ID か、金融論フォルダの estat_app_id.txt から読みます。
app_id <- Sys.getenv("ESTAT_APP_ID")
if (app_id == "") app_id <- trimws(readLines("../../estat_app_id.txt", n = 1, warn = FALSE))

dir.create("data", showWarnings = FALSE)

# 1. 2020年基準の季節調整済指数（月次）です。表は生産（seisan）と在庫（zaiko）で分かれています。
tables_2020 <- c(seisan = "0004052177", zaiko = "0004052179")
for (series in names(tables_2020)) {
  response <- httr::GET(
    "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
    query = list(
      appId = app_id,
      statsDataId = tables_2020[[series]],
      cdCat01 = "0001000",        # 業種：鉱工業（総合）です。
      sectionHeaderFlg = "2"      # 列名とデータだけを受け取ります。
    )
  )
  csv <- httr::content(response, "text", encoding = "UTF-8")
  writeLines(csv, paste0("data/11_production_", series, "_2020.csv"))
}

# 2. 2010年基準の季節調整済指数（月次）です。この表では業種の分類が cat02 に入っています。
tables_2010 <- c(seisan = "0003272944", zaiko = "0003272946")
for (series in names(tables_2010)) {
  response <- httr::GET(
    "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
    query = list(
      appId = app_id,
      statsDataId = tables_2010[[series]],
      cdCat02 = "0001000",        # 業種：鉱工業（総合）です。
      sectionHeaderFlg = "2"      # 列名とデータだけを受け取ります。
    )
  )
  csv <- httr::content(response, "text", encoding = "UTF-8")
  writeLines(csv, paste0("data/11_production_", series, "_2010.csv"))
}
