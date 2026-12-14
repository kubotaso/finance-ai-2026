# 図33 学歴・年齢階級別の所定内給与額（賃金構造基本統計調査）を取得します。
# 作業フォルダは estat_advanced です。
# 図15と同じ、厚生労働省が公表した2025年調査の概況のExcelです。

dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.mhlw.go.jp/toukei/itiran/roudou/chingin/kouzou/z2025/xls/zuhyo.xlsx",
  "data/33_wage_education.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
