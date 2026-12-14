# 図08 1年後の物価の見通し（消費動向調査）の長期時系列表をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# この表はDB形式ではなくExcelで公表されているので、ファイルをそのまま保存します。
# 2026年10月調査の「長期時系列表 二人以上の世帯 全国の物価の見通しの推移（原数値）」です。
# 長期時系列表は毎月、最新月の統計表と一緒に更新されます。
dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040522419&fileKind=0",
  "data/08_price_outlook.xlsx",
  mode = "wb"   # Excelは文字ではなくバイナリとして保存します。
)
