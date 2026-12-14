# 第14回　発展編のR作例

[講義ノート](../../lecture14_advanced.md)の33枚の図を作るRと、その入力データです。

## 実行する

このフォルダ（`estat_advanced`）を `金融論/Lecture14/` の中にコピーし、Rの作業フォルダにします。図ごとに1本のRファイルがあり、どれも単独で実行できます。

```r
source("figures/02_rice_price.R")
```

`data/` の保存済みデータを読み、`output/` に図（PNG）と数表（CSV）を書きます。appIdもネット接続も要りません。33枚をまとめて作るときは `source("run_all.R")` を実行します。

データを取り直すときは `fetch/` の同じ番号のRを使います。e-StatのAPIを使うものは、入門編と同じappIdを `金融論/estat_app_id.txt` から読みます。このフォルダを `金融論/Lecture14/` の中にコピーして使うと、2つ上が `金融論/` です。

```r
source("fetch/02_rice_price.R")
```

作図に使うパッケージは tidyverse、readxl、scales です。取得には httr を使います。ragg が入っていれば、`ggsave()` が図の保存に自動で使います。動作を確認した環境は R 4.6.1 です。

## 図とファイル

| 図 | 内容 | 作図用R | 取得用R | 入力 | 出力 |
|---|---|---|---|---|---|
| 図01 | 水稲の作付面積と収穫量 | [figures/01_rice_crop.R](figures/01_rice_crop.R) | [fetch/01_rice_crop.R](fetch/01_rice_crop.R) | [01_rice_crop.xls](data/01_rice_crop.xls) | [01_rice_crop.csv](output/01_rice_crop.csv)・[01_rice_crop.png](output/01_rice_crop.png) |
| 図02 | コシヒカリ5kgの小売価格 | [figures/02_rice_price.R](figures/02_rice_price.R) | [fetch/02_rice_price.R](fetch/02_rice_price.R) | [02_rice_price.csv](data/02_rice_price.csv) | [02_rice_price.csv](output/02_rice_price.csv)・[02_rice_price.png](output/02_rice_price.png) |
| 図03 | 総合・食料・米類の物価上昇率 | [figures/03_cpi.R](figures/03_cpi.R) | [fetch/03_cpi.R](fetch/03_cpi.R) | [03_cpi.csv](data/03_cpi.csv) | [03_cpi.csv](output/03_cpi.csv)・[03_cpi.png](output/03_cpi.png) |
| 図04 | 年間収入五分位別の食費とエンゲル係数 | [figures/04_engel.R](figures/04_engel.R) | [fetch/04_engel.R](fetch/04_engel.R) | [04_engel.csv](data/04_engel.csv) | [04_engel.csv](output/04_engel.csv)・[04_engel.png](output/04_engel.png) |
| 図05 | 日本の輸出入額と貿易収支 | [figures/05_trade.R](figures/05_trade.R) | [fetch/05_trade.R](fetch/05_trade.R) | [05_trade.csv](data/05_trade.csv) | [05_trade.csv](output/05_trade.csv)・[05_trade.png](output/05_trade.png) |
| 図06 | 経常収支の四つの内訳 | [figures/06_bop.R](figures/06_bop.R) | [fetch/06_bop.R](fetch/06_bop.R) | [06_bop.csv](data/06_bop.csv) | [06_bop.csv](output/06_bop.csv)・[06_bop.png](output/06_bop.png) |
| 図07 | 年末の対外資産・負債と対外純資産 | [figures/07_external_assets.R](figures/07_external_assets.R) | [fetch/07_external_assets.R](fetch/07_external_assets.R) | [07_external_assets.xls](data/07_external_assets.xls) | [07_external_assets.csv](output/07_external_assets.csv)・[07_external_assets.png](output/07_external_assets.png) |
| 図08 | 1年後の物価は上がると答えた世帯の割合 | [figures/08_price_outlook.R](figures/08_price_outlook.R) | [fetch/08_price_outlook.R](fetch/08_price_outlook.R) | [08_price_outlook.xlsx](data/08_price_outlook.xlsx) | [08_price_outlook.csv](output/08_price_outlook.csv)・[08_price_outlook.png](output/08_price_outlook.png) |
| 図09 | 名目賃金と実質賃金の水準 | [figures/09_real_wage.R](figures/09_real_wage.R) | [fetch/09_real_wage.R](fetch/09_real_wage.R) | [09_real_wage.csv](data/09_real_wage.csv) | [09_real_wage.csv](output/09_real_wage.csv)・[09_real_wage.png](output/09_real_wage.png) |
| 図10 | 実質GDP成長率と需要項目別の寄与度 | [figures/10_gdp.R](figures/10_gdp.R) | [fetch/10_gdp.R](fetch/10_gdp.R) | [10_gdp.csv](data/10_gdp.csv) | [10_gdp.csv](output/10_gdp.csv)・[10_gdp.png](output/10_gdp.png) |
| 図11 | 鉱工業の生産と在庫 | [figures/11_production.R](figures/11_production.R) | [fetch/11_production.R](fetch/11_production.R) | [11_production_seisan_2010.csv](data/11_production_seisan_2010.csv)・[11_production_seisan_2020.csv](data/11_production_seisan_2020.csv)・[11_production_zaiko_2010.csv](data/11_production_zaiko_2010.csv)・[11_production_zaiko_2020.csv](data/11_production_zaiko_2020.csv) | [11_production.csv](output/11_production.csv)・[11_production.png](output/11_production.png) |
| 図12 | 資本金規模別の売上高経常利益率 | [figures/12_profit_margin.R](figures/12_profit_margin.R) | [fetch/12_profit_margin.R](fetch/12_profit_margin.R) | [12_profit_margin.csv](data/12_profit_margin.csv) | [12_profit_margin.csv](output/12_profit_margin.csv)・[12_profit_margin.png](output/12_profit_margin.png) |
| 図13 | 資本金規模別の自己資本比率 | [figures/13_equity_ratio.R](figures/13_equity_ratio.R) | [fetch/13_equity_ratio.R](fetch/13_equity_ratio.R) | [13_equity_ratio.csv](data/13_equity_ratio.csv) | [13_equity_ratio.csv](output/13_equity_ratio.csv)・[13_equity_ratio.png](output/13_equity_ratio.png) |
| 図14 | 女性の年齢階級別労働力率 | [figures/14_female_labour.R](figures/14_female_labour.R) | [fetch/14_female_labour.R](fetch/14_female_labour.R) | [14_female_labour.csv](data/14_female_labour.csv) | [14_female_labour.csv](output/14_female_labour.csv)・[14_female_labour.png](output/14_female_labour.png) |
| 図15 | 男女・年齢階級別の所定内給与額 | [figures/15_wage_age.R](figures/15_wage_age.R) | [fetch/15_wage_age.R](fetch/15_wage_age.R) | [15_wage_age.xlsx](data/15_wage_age.xlsx) | [15_wage_age.csv](output/15_wage_age.csv)・[15_wage_age.png](output/15_wage_age.png) |
| 図16 | 給与階級別の給与所得者の分布 | [figures/16_salary_dist.R](figures/16_salary_dist.R) | [fetch/16_salary_dist.R](fetch/16_salary_dist.R) | [16_salary_dist.csv](data/16_salary_dist.csv) | [16_salary_dist.csv](output/16_salary_dist.csv)・[16_salary_dist.png](output/16_salary_dist.png) |
| 図17 | 世帯所得の分布 | [figures/17_income_dist.R](figures/17_income_dist.R) | [fetch/17_income_dist.R](fetch/17_income_dist.R) | [17_income_dist.csv](data/17_income_dist.csv) | [17_income_dist.csv](output/17_income_dist.csv)・[17_income_dist.png](output/17_income_dist.png)・[17_income_dist_summary.csv](output/17_income_dist_summary.csv) |
| 図18 | 世帯主の年齢階級別の貯蓄と負債 | [figures/18_assets_debt.R](figures/18_assets_debt.R) | [fetch/18_assets_debt.R](fetch/18_assets_debt.R) | [18_assets_debt.csv](data/18_assets_debt.csv) | [18_assets_debt.csv](output/18_assets_debt.csv)・[18_assets_debt.png](output/18_assets_debt.png) |
| 図19 | 世帯主の年齢階級別の金融資産の構成 | [figures/19_asset_mix.R](figures/19_asset_mix.R) | [fetch/19_asset_mix.R](fetch/19_asset_mix.R) | [19_asset_mix.csv](data/19_asset_mix.csv) | [19_asset_mix.csv](output/19_asset_mix.csv)・[19_asset_mix.png](output/19_asset_mix.png) |
| 図20 | 出生数・死亡数と自然増減 | [figures/20_births_deaths.R](figures/20_births_deaths.R) | [fetch/20_births_deaths.R](fetch/20_births_deaths.R) | [20_births_deaths.csv](data/20_births_deaths.csv) | [20_births_deaths.csv](output/20_births_deaths.csv)・[20_births_deaths.png](output/20_births_deaths.png) |
| 図21 | 宮城県と秋田県の人口ピラミッド | [figures/21_pyramid.R](figures/21_pyramid.R) | [fetch/21_pyramid.R](fetch/21_pyramid.R) | [21_pyramid.csv](data/21_pyramid.csv) | [21_pyramid.csv](output/21_pyramid.csv)・[21_pyramid.png](output/21_pyramid.png) |
| 図22 | 20〜29歳の転入超過数 | [figures/22_migration_pref.R](figures/22_migration_pref.R) | [fetch/22_migration_pref.R](fetch/22_migration_pref.R) | [22_migration_pref.csv](data/22_migration_pref.csv) | [22_migration_pref.csv](output/22_migration_pref.csv)・[22_migration_pref.png](output/22_migration_pref.png) |
| 図23 | 年齢階級別の転入超過数 | [figures/23_migration_age.R](figures/23_migration_age.R) | [fetch/23_migration_age.R](fetch/23_migration_age.R) | [23_migration_age.csv](data/23_migration_age.csv) | [23_migration_age.csv](output/23_migration_age.csv)・[23_migration_age.png](output/23_migration_age.png) |
| 図24 | 用途別の空き家率 | [figures/24_vacant.R](figures/24_vacant.R) | [fetch/24_vacant.R](fetch/24_vacant.R) | [24_vacant.csv](data/24_vacant.csv) | [24_vacant.csv](output/24_vacant.csv)・[24_vacant.png](output/24_vacant.png) |
| 図25 | 利用関係別の新設住宅着工戸数 | [figures/25_housing_starts.R](figures/25_housing_starts.R) | [fetch/25_housing_starts.R](fetch/25_housing_starts.R) | [25_housing_starts.csv](data/25_housing_starts.csv) | [25_housing_starts.csv](output/25_housing_starts.csv)・[25_housing_starts.png](output/25_housing_starts.png) |
| 図26 | 県内総生産に占める製造業の割合 | [figures/26_manufacturing_share.R](figures/26_manufacturing_share.R) | [fetch/26_manufacturing_share.R](fetch/26_manufacturing_share.R) | [26_manufacturing_share_industry.xlsx](data/26_manufacturing_share_industry.xlsx)・[26_manufacturing_share_total.xlsx](data/26_manufacturing_share_total.xlsx) | [26_manufacturing_share.csv](output/26_manufacturing_share.csv)・[26_manufacturing_share.png](output/26_manufacturing_share.png) |
| 図27 | 高齢化率と1人当たり県民所得 | [figures/27_ageing_income.R](figures/27_ageing_income.R) | [fetch/27_ageing_income.R](fetch/27_ageing_income.R) | [27_ageing_income_income.csv](data/27_ageing_income_income.csv)・[27_ageing_income_population.csv](data/27_ageing_income_population.csv) | [27_ageing_income.csv](output/27_ageing_income.csv)・[27_ageing_income.png](output/27_ageing_income.png) |
| 図28 | 都道府県別の睡眠時間と95%信頼区間 | [figures/28_sleep.R](figures/28_sleep.R) | [fetch/28_sleep.R](fetch/28_sleep.R) | [28_sleep.csv](data/28_sleep.csv)・[28_sleep_se.xlsx](data/28_sleep_se.xlsx) | [28_sleep.csv](output/28_sleep.csv)・[28_sleep.png](output/28_sleep.png) |
| 図29 | 大学と短期大学への進学率 | [figures/29_university_rate.R](figures/29_university_rate.R) | [fetch/29_university_rate.R](fetch/29_university_rate.R) | [29_university_rate.xlsx](data/29_university_rate.xlsx) | [29_university_rate.csv](output/29_university_rate.csv)・[29_university_rate.png](output/29_university_rate.png) |
| 図30 | 高等学校卒業者の大学等進学率 | [figures/30_university_rate_pref.R](figures/30_university_rate_pref.R) | [fetch/30_university_rate_pref.R](fetch/30_university_rate_pref.R) | [30_university_rate_pref.xlsx](data/30_university_rate_pref.xlsx) | [30_university_rate_pref.csv](output/30_university_rate_pref.csv)・[30_university_rate_pref.png](output/30_university_rate_pref.png) |
| 図31 | 子供1人当たりの年間の学習費 | [figures/31_learning_cost.R](figures/31_learning_cost.R) | [fetch/31_learning_cost.R](fetch/31_learning_cost.R) | [31_learning_cost.xlsx](data/31_learning_cost.xlsx) | [31_learning_cost.csv](output/31_learning_cost.csv)・[31_learning_cost.png](output/31_learning_cost.png) |
| 図32 | 世帯の年間収入別の補助学習費 | [figures/32_tutoring_income.R](figures/32_tutoring_income.R) | [fetch/32_tutoring_income.R](fetch/32_tutoring_income.R) | [32_tutoring_income.xlsx](data/32_tutoring_income.xlsx) | [32_tutoring_income.csv](output/32_tutoring_income.csv)・[32_tutoring_income.png](output/32_tutoring_income.png) |
| 図33 | 学歴・年齢階級別の所定内給与額 | [figures/33_wage_education.R](figures/33_wage_education.R) | [fetch/33_wage_education.R](fetch/33_wage_education.R) | [33_wage_education.xlsx](data/33_wage_education.xlsx) | [33_wage_education.csv](output/33_wage_education.csv)・[33_wage_education.png](output/33_wage_education.png) |

公表資料の版、表ID、分類コードは[出所と取得条件](sources.md)にまとめています。
