# 第16回　個票統計とは何か

[講義ノート（PDF）](lecture16.pdf)・[講義ノート（Markdown）](lecture16.md)

| フォルダ | 内容 |
|---|---|
| [ipums](ipums/) | [変数一覧](ipums/ipums_variables.csv)と変数選択画面 |
| [census](census/) | 欧州3か国の国勢調査で見た夫婦の年齢差と就業。図1・2、集計表、Rコード |
| [retirement_housework](retirement_housework/) | 米国のATUSとPSIDで見た引退前後の家事時間。図3・4、集計表、Rコード |

## 配布した集計表から図を描く

図1・2は `census` で [gap_figures.R](census/gap_figures.R) を、図3・4は `retirement_housework` で [R/figures.R](retirement_housework/R/figures.R) を実行すると、各フォルダの `figures/` に保存されます。

## 個票から再集計する

国勢調査とATUSには、自分のIPUMS APIキーを使います。講義ノートの「IPUMSのAPIキーの保存」に沿って、`金融論/ipums_api_key.txt` に保存します。

国勢調査は [IPUMS International](https://international.ipums.org/international/) の利用承認を受けたうえで、`census` で [get_gap.R](census/get_gap.R)、[age_gap.R](census/age_gap.R)、[gap_figures.R](census/gap_figures.R) の順に実行します。

PSIDは[ミシガン大学のPackaged Data](https://simba.isr.umich.edu/zips/zipmain.aspx)から、1997〜2019年の奇数年のFamily Filesと1968〜2019年のCross-year Individual Fileを取得します。ZIPの保存先は `retirement_housework/data/raw/psid/` です。別のフォルダに保存した場合は環境変数 `PSID_DIR` で指定できます。

`retirement_housework` で [run.R](retirement_housework/run.R) を実行すると、[ATUS](https://www.atusdata.org/atus/) の個票を取得し、ATUSとPSIDの集計表と図を作成します。曜日別の家事時間は [weekdays.csv](retirement_housework/tables/weekdays.csv)、引退した夫婦と就業を続けた夫婦の比較は [compare_psid.csv](retirement_housework/tables/compare_psid.csv) に保存されます。
