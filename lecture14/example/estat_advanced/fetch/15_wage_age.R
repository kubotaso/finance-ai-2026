# 図15 男女・年齢階級別の所定内給与額（賃金構造基本統計調査）を取得します。
# 作業フォルダは estat_advanced です。
# e-StatのDB表は2023年調査までなので、厚生労働省が公表した2025年調査の概況のExcelを使います。

dir.create("data", showWarnings = FALSE)
download.file(
  "https://www.mhlw.go.jp/toukei/itiran/roudou/chingin/kouzou/z2025/xls/zuhyo.xlsx",
  "data/15_wage_age.xlsx",
  mode = "wb"    # Excelはバイナリ形式で保存します。
)
