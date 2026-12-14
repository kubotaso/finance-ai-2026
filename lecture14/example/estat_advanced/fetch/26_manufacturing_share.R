# 図26 県内総生産と製造業の総生産（県民経済計算）を内閣府のサイトから取得します。
# 作業フォルダは estat_advanced です。appIdは使いません。

dir.create("data", showWarnings = FALSE)
base_url <- paste0("https://www.esri.cao.go.jp/jp/sna/data/data_list/kenmin/",
                   "files/contents/tables/2023/")

# 総括表1：県内総生産（名目）の実数です。
download.file(paste0(base_url, "soukatu1.xlsx"),
              "data/26_manufacturing_share_total.xlsx", mode = "wb", quiet = TRUE)

# 付表：経済活動別の県内総生産（名目）です。製造業のシートを使います。
download.file(paste0(base_url, "huhyo2023.xlsx"),
              "data/26_manufacturing_share_industry.xlsx", mode = "wb", quiet = TRUE)
