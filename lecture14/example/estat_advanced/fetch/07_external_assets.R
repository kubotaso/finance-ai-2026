# 図07 本邦対外資産負債残高の推移を財務省のサイトから取得します。
# 作業フォルダは estat_advanced です。appIdは使いません。

# 「本邦対外資産負債残高の推移（時系列データ）」のExcel（1996年末～、単位は10億円）を保存します。
dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.mof.go.jp/policy/international_policy/reference/iip/6IIP.xls",
  "data/07_external_assets.xls",
  mode = "wb"   # Excelは文字ではなくバイナリとして保存します。
)
