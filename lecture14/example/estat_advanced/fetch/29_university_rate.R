# 図29 大学と短期大学への進学率（学校基本調査）を取得します。
# 作業フォルダは estat_advanced です。
# e-StatのDB表（0003147040）は2016年までなので、毎年更新される年次統計のExcelを使います。

dir.create("data", showWarnings = FALSE)
download.file(
  # 学校基本調査 年次統計 総括表4「進学率（昭和23年～）」です。
  "https://www.e-stat.go.jp/stat-search/file-download?statInfId=000031852304&fileKind=0",
  "data/29_university_rate.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
