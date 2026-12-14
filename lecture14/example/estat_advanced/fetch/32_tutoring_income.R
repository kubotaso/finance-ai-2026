# 図32 世帯の年間収入別の補助学習費（子供の学習費調査）を取得します。
# 作業フォルダは estat_advanced です。
# 2023年度調査の表は、e-StatにExcelで公表されています。

dir.create("data", showWarnings = FALSE)
download.file(
  # 2023年度調査の表5「世帯の年間収入段階別，項目別経費の構成比」の(3)補助学習費です。
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040233685&fileKind=0",
  "data/32_tutoring_income.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
