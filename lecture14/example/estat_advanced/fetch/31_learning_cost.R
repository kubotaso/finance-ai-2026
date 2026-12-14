# 図31 学校種別の学習費（子供の学習費調査）を取得します。
# 作業フォルダは estat_advanced です。
# 2023年度調査の表は、e-StatにExcelで公表されています。

dir.create("data", showWarnings = FALSE)
download.file(
  # 2023年度調査の表1「学校種別の学習費」です。
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040233659&fileKind=0",
  "data/31_learning_cost.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
