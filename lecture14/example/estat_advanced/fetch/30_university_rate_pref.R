# 図30 都道府県別の大学等進学率（学校基本調査）を取得します。
# 作業フォルダは estat_advanced です。
# 2025年度調査の表は、e-StatにExcelで公表されています。

dir.create("data", showWarnings = FALSE)
download.file(
  # 卒業後の状況調査（高等学校 全日制・定時制）「都道府県別 状況別卒業者数」です。
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040393374&fileKind=0",
  "data/30_university_rate_pref.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
