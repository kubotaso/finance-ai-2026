# 図01 水稲の作付面積と収穫量（作物統計調査）の長期累年表をe-Statから取得します。
# 作業フォルダは estat_advanced です。

# この表はDB形式ではなくExcelで公表されているので、ファイルをそのまま保存します。
# 「作物統計調査 作況調査 長期累年」の「収穫量累年統計 水稲 全国（明治16年～令和7年）」です。
dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040433903&fileKind=0",
  "data/01_rice_crop.xls",
  mode = "wb"   # Excelは文字ではなくバイナリとして保存します。
)
