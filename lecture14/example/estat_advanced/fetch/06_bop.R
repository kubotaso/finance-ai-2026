# 図06 国際収支総括表（国際収支統計）を財務省のサイトから取得します。
# 作業フォルダは estat_advanced です。appIdは使いません。

# 「6s-1-1 国際収支総括表 暦年（半期を含む）」のCSV（1996年～、単位は億円）を保存します。
dir.create("data", showWarnings = FALSE)
download.file(
  paste0("https://www.mof.go.jp/policy/international_policy/reference/",
         "balance_of_payments/bp_trend/bpnet/sbp/s-1/6s-1-1.csv"),
  "data/06_bop.csv",
  mode = "wb"   # 文字コード（CP932）を変えずにそのまま保存します。
)
