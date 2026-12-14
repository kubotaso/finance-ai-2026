# 図05 輸出入総額（普通貿易統計）を財務省貿易統計のサイトから取得します。
# 作業フォルダは estat_advanced です。appIdは使いません。

# 「輸出入総額の推移」の月別CSV（世界計、1979年1月～、単位は千円）を保存します。
dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.customs.go.jp/toukei/suii/html/data/d41ma.csv",
  "data/05_trade.csv",
  mode = "wb"   # 文字コード（CP932）を変えずにそのまま保存します。
)
