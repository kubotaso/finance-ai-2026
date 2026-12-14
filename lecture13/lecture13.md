---
title: "第13回　データ入門"
subtitle: "データの構造と研究に使うデータの選び方"
date: "金融論"
lang: ja
---

# この回で扱うこと

実際の統計には、個人や企業の記録を収めた個票と、地域や業種ごとにまとめた集計表があります。前半は飲食店の売上を例に、Rで企業間の比較、月ごとの変化、集計表の作成を扱います。

後半では、国内外の統計や調査から、1月の発表テーマに合うデータを探し、入手方法を確認します。

# 1. 飲食店の売上データ

企業や家計ごとの記録を個票（ミクロデータ）と呼びます。今回使う `sales.csv` は、HW03から抽出した飲食店9,125社の月次データです。2019年1月から2020年8月までの記録がそろい、2019年は全社で毎月の売上がプラスです。

帳簿の売上（`sales_ledger`）を企業ID（`firm_id`）と年月（`ym`）で確認できます。売上の単位は千円です。

| `firm_id` | `ym` | `sales_ledger` | `received_ym` |
|---|---|---:|---|
| 100013 | 2020-04 | 2,203 | 2020-05 |
| 100013 | 2020-08 | 4,236 | 2020-05 |
| 100022 | 2020-04 | 2,534 | `NA` |
| 100022 | 2020-08 | 5,282 | `NA` |

着金月（`received_ym`）は、持続化給付金が入った年月です。受給記録がない企業では、Rで `NA` と表示されます。

この表では、企業 `100013` と `100022` の4月と8月の売上を比べられます。

# 2. 個票から飲食店6社の売上を取り出す

Lecture13というフォルダを作って、その中に `sales.csv` と `data_intro.R` を置きます。

- [sales.csv](example/sales.csv)　飲食店の月次売上と給付金の着金月
- [data_intro.R](example/data_intro.R)　図と表をまとめて作り、`sales.csv` と同じフォルダに保存するRコード

### CSVを読み込む

`tidyverse` はデータ分析用のパッケージ集です。Rを起動したら `library(tidyverse)` で読み込みます。

`read_csv()` はCSVを表として読み込みます。`<-` は右側の結果に左側の名前を付けます。ここでは表の名前が `sales` です。

```r
library(tidyverse)

sales <- read_csv("sales.csv", show_col_types = FALSE)
print(head(sales, 4))
```

関数の括弧内に渡す値を引数と呼びます。`show_col_types = FALSE` は列の種類の表示を省く設定です。

`head(sales, 4)` で先頭4行を取り出し、`print()` で表示します。企業 `100013` の2019年1〜4月の記録です。空欄は欠損値 `NA` として読み込まれます。

### 企業と期間を絞る

2020年4月の売上が前年同月比で50%以上60%未満減った企業から、5月着金と受給記録なしの企業をID順に3社ずつ選びました。

`|>`（パイプ）は左の結果を右の関数の第1引数に渡します。`sales |> head(4) |> print()` と `print(head(sales, 4))` は同じ4行を表示します。

`filter()` は条件に合う行を残します。コンマで区切った複数の条件は「かつ」で結ばれます。

- `c()` で6社のIDをまとめ、`%in%` で各行のIDがその中にあるかを調べます。
- `ym >= "2020-01"` は2020年1月以降を選びます。年4桁・月2桁なら文字順と年月順が一致します。

```r
six <- sales |>
  filter(
    firm_id %in% c(100013, 100021, 100032, 100002, 100022, 100029),
    ym >= "2020-01"
  )
print(nrow(six))
```

`nrow(six)` で行数を数えると、6社×8か月で48行です。元の `sales` には9,125社が残ります。

`write_csv()` で表を [sales_six.csv](example/sales_six.csv) に書き出します。`na = ""` で欠損値を空欄にします。

```r
write_csv(six, "sales_six.csv", na = "")
```

# 3. 売上の水準と変化を比べる

## 3.1 クロスセクション　8月の6社を比べる

クロスセクション（横断面）では、同じ時点の複数の企業を比べます。ここでは6社の2020年8月の売上を取り出します。`==` は左右の値が等しいかを調べます。

```r
august <- six |> filter(ym == "2020-08")
print(august)
```

![2020年8月の売上。青は5月に持続化給付金が入った3社、橙は受給記録のない3社です。](example/cross_section.png)

8月の売上は、企業 `100013` が `100022` より1,046千円少なくなっています。

## 3.2 時系列　1社の売上を追う

時系列では、1つの対象の値が時間とともにどう変わるかを見ます。企業 `100013` の1〜8月の売上を取り出します。`firm_id` は数値なので引用符は不要です。

```r
one_firm <- six |> filter(firm_id == 100013)
print(one_firm)
```

![企業100013の月次売上。点線は持続化給付金が入った5月です。](example/time_series.png)

4月から8月の増加額は4,236 − 2,203 ＝ 2,033千円です。客足が戻れば、給付を受けなかった店でも売上は増えそうです。

## 3.3 パネルデータ　同じ6社の売上を追う

パネルデータでは、複数の企業を継続して追います。ここでは6社それぞれの1〜8月の売上を使います。元の `sales.csv` では、異なる月の売上が縦に並んでいます。月別の売上を横に並べると、同じ企業の4月と8月を見比べやすくなります。

### 月ごとの売上を横に並べる

`pivot_wider()` で、各月の売上を別々の列に分けた横長（wide）の表にします。

- `id_cols` には企業IDと着金月を指定します。この組が同じ記録を横に並べます。
- `names_from = ym` で年月を列名にし、`names_sort = TRUE` で年月順に並べます。
- `values_from = sales_ledger` で各月の欄に売上を入れます。

```r
sales_wide <- six |>
  pivot_wider(
    id_cols = c(firm_id, received_ym),
    names_from = ym,
    values_from = sales_ledger,
    names_sort = TRUE
  ) |>
  relocate(received_ym, .after = last_col())
print(head(sales_wide, 3))
write_csv(sales_wide, "sales_wide.csv", na = "")
```

`relocate()` は列を移動します。`.after = last_col()` で着金月を右端に戻します。

[横長のCSV・全6行](example/sales_wide.csv)の先頭3行です（2020年、千円）。

| `firm_id` | `2020-01` | `2020-02` | `2020-03` | `2020-04` | `2020-05` | `2020-06` | `2020-07` | `2020-08` | `received_ym` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 100013 | 5,931 | 5,489 | 5,113 | 2,203 | 2,325 | 3,352 | 3,970 | 4,236 | 2020-05 |
| 100021 | 4,166 | 3,615 | 3,419 | 2,365 | 2,224 | 3,362 | 3,976 | 3,899 | 2020-05 |
| 100032 | 2,011 | 1,903 | 1,863 | 943 | 1,147 | 1,691 | 1,733 | 1,760 | 2020-05 |

企業 `100013` では、8月の列から4月の列を引くと売上の増加額が求まります。調査のたびに対象を抽出する反復横断面でも、月ごとの平均は比べられます。パネルでは、同じ企業を追って各社の増減まで調べられます。

### 月ごとの売上を縦に並べる

`pivot_longer()` で、年月と売上がそれぞれ1列にまとまった縦長（long）の表に戻します。`starts_with("2020-")` で月の8列を選び、元の列名を `ym`（`names_to`）、各月の売上を `sales_ledger`（`values_to`）に入れます。企業IDと着金月も引き継ぎます。

```r
sales_long <- sales_wide |>
  pivot_longer(
    cols = starts_with("2020-"),
    names_to = "ym",
    values_to = "sales_ledger"
  ) |>
  relocate(received_ym, .after = last_col())
print(head(sales_long, 8))
write_csv(sales_long, "sales_long.csv", na = "")
```

企業 `100013` の1〜8月の売上です。単位は千円です。[縦長のCSV・全48行](example/sales_long.csv)

| `firm_id` | `ym` | `sales_ledger` | `received_ym` |
|---|---|---:|---|
| 100013 | 2020-01 | 5,931 | 2020-05 |
| 100013 | 2020-02 | 5,489 | 2020-05 |
| 100013 | 2020-03 | 5,113 | 2020-05 |
| 100013 | 2020-04 | 2,203 | 2020-05 |
| 100013 | 2020-05 | 2,325 | 2020-05 |
| 100013 | 2020-06 | 3,352 | 2020-05 |
| 100013 | 2020-07 | 3,970 | 2020-05 |
| 100013 | 2020-08 | 4,236 | 2020-05 |

![飲食店6社の売上。上段は5月着金、下段は受給記録なしです。縦軸の目盛りは6社共通です。](example/panel.png)

## 3.4 集計

### 月ごとに6社をまとめる

`group_by()` はどの項目で分けて集計するかを指定します。`group_by(ym)` では、同じ月の6社の売上を1組にします。

`summarise()` で各月の企業数、売上合計、平均売上を求めます。`firms = n()` のように「列名 = 計算式」で書きます。

```r
monthly_summary <- sales_long |>
  group_by(ym) |>
  summarise(
    firms = n(),
    total_sales = sum(sales_ledger),
    mean_sales = mean(sales_ledger),
    .groups = "drop"
  )
print(monthly_summary)
```

`n()` は行数（ここでは企業数）、`sum()` は合計、`mean()` は平均です。`.groups = "drop"` で集計後にグループ分けを解除します。

`total_sales` と `mean_sales` の単位は千円です。

| `ym` | `firms` | `total_sales` | `mean_sales` |
|---|---:|---:|---:|
| 2020-01 | 6 | 24,292 | 4,048.67 |
| 2020-02 | 6 | 22,270 | 3,711.67 |
| 2020-03 | 6 | 20,638 | 3,439.67 |
| 2020-04 | 6 | 11,423 | 1,903.83 |
| 2020-05 | 6 | 12,598 | 2,099.67 |
| 2020-06 | 6 | 17,469 | 2,911.50 |
| 2020-07 | 6 | 20,248 | 3,374.67 |
| 2020-08 | 6 | 20,175 | 3,362.50 |

8月の平均は20,175千円÷6社＝3,362.50千円です。[月別集計のCSV](example/monthly_summary.csv)には企業IDが残らないので、各社の変化は個票で調べます。

公表統計にも、グループごとの平均をまとめた表があります。全国家計構造調査では、世帯主の年齢層別に貯蓄や負債を比べられます。平均の推計には、回答した1世帯が何世帯を代表するかを示すウェイトを使います。[全国家計構造調査の例（2024年）](figures/assets_debt_by_age.png)

### 企業ごとに12か月をまとめる

6社は着金の有無で半数ずつ選びました。受給割合を調べるときは9,125社全体を使います。

`ym < "2020-01"` で給付前の2019年を選び、企業ごとに12か月分を足します。`group_by(firm_id, received_ym)` で着金月も残し、`/ 10` で千円を万円に換算します。

`mutate()` は行数を変えずに列を追加・更新します。年間売上を集計した表に、5月着金を示す `may` 列を加えます。

```r
annual <- sales |>
  filter(ym < "2020-01") |>
  group_by(firm_id, received_ym) |>
  summarise(sales_man = sum(sales_ledger) / 10, .groups = "drop") |>
  mutate(may = received_ym %in% "2020-05")
```

`may` は5月着金なら `TRUE`（1）、それ以外は受給記録なしも含めて `FALSE`（0）です。`sum(may)` は受給企業数、`mean(may)` は受給割合になります。

```r
annual |>
  summarise(firms = n(), may_firms = sum(may), may_pct = 100 * mean(may)) |>
  print()
```

5月に受け取ったのは9,125社中4,070社（44.6%）です。

### 経済センサスと同じ金額帯で集計する

#### 経済センサス　全国の飲食店

経済センサスは、業種ごとに年間売上を8つの金額帯に分け、企業等数と売上合計を公表しています。下の表は、2024年の基礎調査から取り出した全国の飲食店の2023年の売上です。雇用者のいない個人経営の企業は集計対象外です。[e-Stat 表15-1](https://www.e-stat.go.jp/dbview?sid=0004040036) · [Excel版](https://www.e-stat.go.jp/stat-search/file-download?statInfId=000040389363&fileKind=0) · [総務省統計局「調査結果の概要」](https://www.stat.go.jp/data/e-census/2024/pdf/kekka_k.pdf)

| 2023年の年間売上 | 企業等数 | 売上合計（億円） | 1企業等あたり平均（万円） |
|---|---:|---:|---:|
| 300万円未満 | 8,699 | 139.0 | 160 |
| 300万円以上1,000万円未満 | 44,008 | 2,999.9 | 682 |
| 1,000万円以上3,000万円未満 | 59,995 | 10,697.3 | 1,783 |
| 3,000万円以上1億円未満 | 35,791 | 18,412.9 | 5,145 |
| 1億円以上3億円未満 | 9,809 | 15,956.9 | 16,268 |
| 3億円以上10億円未満 | 3,473 | 18,034.4 | 51,927 |
| 10億円以上100億円未満 | 1,521 | 40,312.6 | 265,040 |
| 100億円以上 | 155 | 61,749.8 | 3,983,857 |
| 全体 | 163,451 | 168,302.8 | 10,297 |

年間売上3,000万円以上1億円未満の企業は35,791社（21.9%）です。右端の平均は、各区分の売上合計を企業等数で割った値です。

#### HW03　教材の飲食店9,125社

HW03の2019年の年間売上を同じ8区分に分けます。`total_sales_oku` は売上合計（億円）、`mean_sales_man` は1社あたり平均売上（万円）、`may_firms` は2020年5月の受給企業数です。

| `band` | `firms` | `total_sales_oku` | `mean_sales_man` | `may_firms` |
|---|---:|---:|---:|---:|
| 300万円未満 | 76 | 1.9 | 253 | 39 |
| 300万円以上1,000万円未満 | 1,471 | 96.6 | 657 | 641 |
| 1,000万円以上3,000万円未満 | 3,140 | 595.1 | 1,895 | 1,471 |
| 3,000万円以上1億円未満 | 3,245 | 1,788.9 | 5,513 | 1,399 |
| 1億円以上3億円未満 | 1,055 | 1,668.5 | 15,815 | 459 |
| 3億円以上10億円未満 | 133 | 604.0 | 45,413 | 58 |
| 10億円以上100億円未満 | 5 | 90.7 | 181,343 | 3 |
| 100億円以上 | 0 | 0.0 | `NA` | 0 |

9,125社全体の売上合計は4,845.6億円で、1社あたり平均は5,310万円です。

年間売上3,000万円以上1億円未満の企業は3,245社（35.6%）です。このうち5月に受け取った割合は1,399社÷3,245社＝43.1%です。[HW03の金額帯別集計・8区分のCSV](example/sales_bands.csv)

`cut()` は数値を区間に分けます。`breaks_man` は境目（万円）、`labels` は区間名、`Inf` は上限なしを表します。`right = FALSE` では下限を含み、上限を含みません。ちょうど3,000万円なら「3,000万円以上1億円未満」です。

```r
breaks_man <- c(0, 300, 1000, 3000, 10000, 30000, 100000, 1000000, Inf)
band_labels <- c(
  "300万円未満", "300万円以上1,000万円未満",
  "1,000万円以上3,000万円未満", "3,000万円以上1億円未満",
  "1億円以上3億円未満", "3億円以上10億円未満",
  "10億円以上100億円未満", "100億円以上"
)

bands <- annual |>
  mutate(band = cut(sales_man, breaks_man, labels = band_labels, right = FALSE)) |>
  group_by(band, .drop = FALSE) |>
  summarise(
    firms = n(),
    total_sales_oku = sum(sales_man) / 10000,
    mean_sales_man = if (n() > 0) mean(sales_man) else NA_real_,
    may_firms = sum(may),
    .groups = "drop"
  )
print(bands)
write_excel_csv(bands, "sales_bands.csv", na = "")
```

`.drop = FALSE` で0社の区分も残します。`if (条件) A else B` は条件を満たせばA、それ以外はBを返します。ここでは1社以上なら平均、0社なら数値の欠損値 `NA_real_` です。`write_excel_csv()` はExcelで日本語を読み込みやすいCSVを保存します。

## 3.5 持続化給付金と売上の回復

飲食店9,125社の2020年1〜8月の売上を使います。企業ごとに、各月の売上を1月の売上で割り、100を掛けて売上指数（`sales_index`）を作ります。企業 `100013` の4月の指数は 100 × 2,203 ÷ 5,931 ≈ 37.1 です。

`sales_ledger[ym == "2020-01"]` で各社の1月の売上を取り出します。給付要件に使う売上減少率（`decline`）は前年同月比です。`arrange()` で企業ごとに年月順に並べると、`lag(sales_ledger, 12)` で前年同月の売上を参照できます。

```r
sales_2020 <- sales |>
  arrange(firm_id, ym) |>
  group_by(firm_id) |>
  mutate(
    sales_index = 100 * sales_ledger / sales_ledger[ym == "2020-01"],
    decline = 100 - 100 * sales_ledger / lag(sales_ledger, 12),
    april_decline = decline[ym == "2020-04"]
  ) |>
  ungroup() |>
  filter(ym >= "2020-01")
```

`april_decline` に各社の4月の売上減少率を入れ、`ungroup()` で企業ごとのグループ分けを解除します。

### （1）8月の売上指数を比べる

まず、5月に持続化給付金を受け取った4,070社と、受給記録がない4,917社を比べます。ここでは6月以降に受け取った138社を除きます。

`is.na()` は欠損値かどうかを調べ、`|` は「または」を表します。`if_else()` で各社を2組に分け、月ごとに売上指数を平均します。`print()` の `n = Inf` で2組×8か月の全16行を表示します。

```r
by_receipt <- sales_2020 |>
  filter(received_ym == "2020-05" | is.na(received_ym)) |>
  mutate(receipt = if_else(is.na(received_ym), "受給記録なし", "5月着金")) |>
  group_by(receipt, ym) |>
  summarise(firms = n(), mean_index = mean(sales_index), .groups = "drop")
print(by_receipt, n = Inf)
```

![各社の2020年1月の売上を100とした平均売上指数。縦の点線は給付前の4月と着金月の5月の間を示します。](example/recovery_monthly.png)

グラフの右端にある8月の平均売上指数は、5月着金の企業で80.97、受給記録のない企業で85.02です。給付金を受け取った企業のほうが低く、給付金は売上を1月の水準まで戻すには力不足だったように見えます。

### （2）4月から8月の回復幅を比べる（DID）

同じグラフで給付直前の4月までさかのぼると、5月着金の企業の売上指数はすでに7.46ポイント低くなっています。差の差法（Difference-in-Differences、DID）では、まず各グループで給付前後の変化を求め、次にその変化をグループ間で比べます。

- 5月着金　80.97 − 43.30 ＝ 37.67ポイント
- 受給記録なし　85.02 − 50.76 ＝ 34.26ポイント

回復幅の差は 37.67 − 34.26 ＝ 3.41ポイントです。今度は給付金が回復を後押ししたように見えます。

給付金がなければ、受給企業も受給記録のない企業と同じだけ回復したと仮定します。これが「[平行トレンドの仮定](https://blogs.worldbank.org/en/impactevaluations/often-unspoken-assumptions-behind-difference-difference-estimator-practice)」です。給付金がなかった場合の8月の指数は、4月の指数に34.26を足して 43.30 ＋ 34.26 ＝ 77.56 と見積もれます。実際の80.97との差が、先ほどの3.41ポイントです。

ところが、給付前の1月から4月にかけて2本の線は離れていきます。落ち込みが深いほど、客足が戻ったときの回復幅も大きいとすれば、給付がなくても2組の回復幅に差が生じます。

### （3）売上減少率50%の境目で比べる（RDD）

持続化給付金の[受給要件](https://www.meti.go.jp/covid-19/jizokuka-qa.html)の一つは、売上が前年同月比で50%以上減った月があることでした。4月の売上が49.9%減った企業と50.1%減った企業では、落ち込みはほぼ同じですが、4月の売上でこの条件を満たすのは後者です。

回帰不連続デザイン（Regression Discontinuity Design、RDD）では、制度の境目（カットオフ）の左右で、結果に段差があるかを調べます。ここでは、制度の影響がなければ、4月の売上減少率とその後の回復幅の関係は50%で滑らかにつながると仮定します。

このデータでは、1〜3月に売上が前年同月比で50%以上減った企業はありません。そこで、9,125社のうち4月の減少率が45%以上55%未満の3,022社を、受給の有無や時期を問わず使います。各社の回復幅（`recovery`）は（2）と同じく、8月の売上指数から4月の指数を引いた値です。

```r
rd_firms <- sales_2020 |>
  filter(april_decline >= 45, april_decline < 55) |>
  group_by(firm_id, received_ym, april_decline) |>
  summarise(
    recovery = sales_index[ym == "2020-08"] - sales_index[ym == "2020-04"],
    .groups = "drop"
  ) |>
  mutate(
    x = april_decline - 50,
    side = if_else(x < 0, "50%未満", "50%以上"),
    may = received_ym %in% "2020-05"
  )

by_cutoff <- rd_firms |>
  group_by(side) |>
  summarise(
    firms = n(),
    may_pct = 100 * coef(lm(may ~ x))[1],
    recovery_at_50 = coef(lm(recovery ~ x))[1],
    .groups = "drop"
  )
print(by_cutoff)
```

`x` は売上減少率から50を引いた値です。減少率49.9%なら −0.1、50.1%なら ＋0.1 です。`group_by(side)` で50%未満と50%以上に分け、`lm(recovery ~ x)` で左右に別々の直線を当てはめます。`coef(...)[1]` は直線の切片で、境目（`x = 0`）での予測値です。5月の受給率も同じ方法で求めます。

![横軸は4月の売上減少率、縦軸は4月から8月の売上指数の回復幅です。色の帯はそれぞれの回帰直線の95%信頼区間です。](example/recovery_cutoff.png)

50%の境目で、5月の受給率の推定値は左側の0.3%から右側の62.5%に上がります。このように、境目を越えると受給する確率が跳ね上がる場合の分析を[ファジーRDD](https://rdpackages.github.io/references/Cattaneo-Idrobo-Titiunik_2024_CUP.pdf#page=42)と呼びます。

同じ境目で、売上の回復幅の推定値は左側で33.62ポイント、右側で33.88ポイントです。受給率が大きく変わる一方で、売上の回復幅にははっきりした段差が見られません。

（2）の3.41ポイントは実際の受給の有無で比べた回復幅の差です。（3）の0.26ポイント（33.88 − 33.62）は、売上減少率が50%の境目を越えたときの回復幅の差です。

# 4. 分析に使えるデータの一覧

HW04のように期間が短い課題では、すぐに入手できる公表統計や公開ファイルが便利です。卒業論文では、申請や審査が必要な個票も候補になります。

## 4.1 集計データ

公表されている集計データから、各国の経済成長や物価、雇用、家計の動きを調べられます。

| データ | 調べられる内容 | 入手先・方法 |
|---|---|---|
| e-Stat（日本） | 人口、物価、雇用、家計、法人企業 | [e-Stat](https://www.e-stat.go.jp/)・API（appIdが必要、第14回） |
| SSDSE（日本） | 地域別の人口、産業、教育、医療 | [統計センター（SSDSE）](https://www.nstac.go.jp/use/literacy/ssdse/)（CSVなど） |
| 日本銀行 | 金利、為替、マネーストック、短観、資金循環 | [時系列統計データ検索サイト](https://www.stat-search.boj.or.jp/)・API（第10回） |
| FRED（セントルイス連銀） | 米国などのGDP、物価、失業率、金利 | [FRED](https://fred.stlouisfed.org/)（CSV、第10回） |
| Eurostat（EU統計局） | 欧州のGDP、物価、雇用、人口 | [Eurostat Database](https://ec.europa.eu/eurostat/data/database)・[HICP](https://ec.europa.eu/eurostat/web/hicp/database) |
| AMECO（欧州委員会） | EU諸国などのGDP、雇用、財政と見通し | [AMECO Database](https://economy-finance.ec.europa.eu/economic-research-and-databases/economic-databases/ameco-database_en) |
| World Development Indicators（世界銀行、WDI） | GDP、人口、貧困、教育、エネルギー | [World Bank DataBank](https://databank.worldbank.org/source/world-development-indicators) |
| OECD Data Explorer | GDP、消費、投資、家計貯蓄、労働生産性 | [国民経済計算](https://www.oecd.org/en/data/datasets/gdp-and-non-financial-accounts.html)・[労働生産性](https://www.oecd.org/en/data/indicators/gdp-per-hour-worked.html) |
| Penn World Table（PWT） | 購買力平価ベースのGDP、資本、労働、生産性 | [フローニンゲン大学 GGDC](https://www.rug.nl/ggdc/productivity/pwt/?lang=en)（Excel・Stata） |
| World Economic Outlook（IMF、WEO） | 成長率、物価、経常収支、財政の実績と見通し | [IMF Data](https://data.imf.org/en/datasets/IMF.RES:WEO) |
| BISの信用統計 | 家計、非金融企業、政府向けの信用残高 | [BIS Data Portal](https://data.bis.org/topics/TOTAL_CREDIT) |
| Global Findex集計表（世界銀行） | 口座保有、モバイル決済、貯蓄、借入 | [Global Findex](https://www.worldbank.org/en/publication/globalfindex/download-data) |

## 4.2 個票・個別の記録

### IPUMS

[IPUMS](https://www.ipums.org/projects)は各国の国勢調査や標本調査の変数を比較しやすい形にそろえています。無料登録後、年と変数を選んで個票を抽出します（第15回）。

| コレクション | 収録データと主な用途 | 調査の特徴 |
|---|---|---|
| [IPUMS CPS](https://cps.ipums.org/cps/) | 月次の就業・失業、年次補足調査（ASEC）の所得 | 月次調査。一部の回答者を短期間追跡できる |
| [IPUMS USA](https://usa.ipums.org/usa/) | 米国の国勢調査・ACSの人口、学歴、住宅、通勤 | 個人や世帯の反復横断面 |
| [IPUMS Time Use](https://www.atusdata.org/atus/) | 米国の生活時間調査（ATUS）。仕事、家事、育児、睡眠 | 調査日に何をして過ごしたかを記録 |
| [IPUMS Health Surveys](https://healthsurveys.ipums.org/) | 米国の健康・保険加入（NHIS）、受診・医療費（MEPS） | NHISは反復横断面。MEPSでは同じ人を追跡できる |
| [IPUMS International](https://international.ipums.org/international/) | 各国の国勢調査標本。人口、家族、教育、就業（[現行の収録国一覧](https://international.ipums.org/international-action/sample_details)） | 国や調査年をまたいで比較できる。要申請 |

IPUMSの個票は再配布せず、共同研究者が各自で取得します。共有するのは抽出条件やコードです。[NHIS規約](https://nhis.ipums.org/nhis/terms.shtml)・[MEPS規約](https://meps.ipums.org/meps/terms.shtml)では用途を統計分析・報告に限り、回答者の特定を禁じています。

### 公式システムで変数を選んでダウンロードする

| データ | 調べられる内容 | データの形 | 入手先 |
|---|---|---|---|
| [PSID](https://simba.isr.umich.edu/data/data.aspx) | 1968年から米国の家族とその子どもを追跡。所得、就業、資産 | パネル | [PSID Data Center](https://simba.isr.umich.edu/default.aspx)（無料登録） |
| [NLSY79・NLSY97](https://nlsinfo.org/content/getting-started/accessing-data) | 米国の若者の教育、就業、賃金、家族、資産 | 個人パネル | [NLS Investigator](https://www.nlsinfo.org/investigator/) |
| [GSS（米国総合社会調査）](https://gss.norc.org/get-the-data.html) | 米国成人の社会意識、家族、就業、宗教 | 反復横断面（別に追跡版あり） | [GSS Data Explorer](https://gssdataexplorer.norc.org/) |

### 公開ファイルを利用できるデータ

| データ | 調べられる内容 | データの形 | 入手方法 |
|---|---|---|---|
| EDINET | 日本の上場企業の決算や事業の内容 | 有価証券報告書で同じ企業を追える | 画面閲覧は登録不要。APIはキーを発行 |
| [CPS（米国労働力調査）](https://www.census.gov/data/datasets/time-series/demo/cps/cps-basic.html) | 就業、失業、[年次補足調査（ASEC）](https://www.census.gov/data/datasets/time-series/demo/cps/cps-asec.html)の所得 | 月次調査。一部の回答者を短期間追跡できる | 米国国勢調査局から月別・年別に取得 |
| [SIPP（米国の所得・公的給付調査）](https://www.census.gov/programs-surveys/sipp/data/datasets.html) | 所得、雇用、公的給付の利用 | パネル | 米国国勢調査局から調査年別に取得（[2024年版](https://www.census.gov/data/datasets/2024/demo/sipp/2024-data.html)） |
| [SCF](https://www.federalreserve.gov/econres/scfindex.htm) | 米国家計の資産・負債・所得 | 3年ごとの反復横断面 | FRB、登録不要（第15回） |
| [CEX（米国消費支出調査、BLS略称CE）](https://www.bls.gov/cex/pumd_data.htm) | 食費・家賃・交通費などの家計支出 | 面接は同一住所を最大4四半期追跡。日記は別標本で2週間 | BLSの年別ZIP・[データ辞書とR作例](https://www.bls.gov/cex/pumd_doc.htm)、[NBERの加工済みデータ](https://www.nber.org/research/data/consumer-expenditure-survey-extracts) |
| [WVS（世界価値観調査）](https://www.worldvaluessurvey.org/WVSDocumentationWVL.jsp) | 日本を含む各国の価値観、社会への信頼、幸福感 | 国・調査波ごとの反復横断面 | 利用条件に同意して無料取得（[第7波](https://www.worldvaluessurvey.org/WVSDocumentationWV7.jsp)など） |
| [ANES（米国選挙研究）](https://electionstudies.org/data-center/anes-time-series-cumulative-data-file/) | 米国の投票行動、政党支持、争点への態度 | 反復横断面（別に追跡版あり） | CSV・Stata・SPSSで無料取得 |
| [CSES（選挙制度の国際比較）](https://cses.org/data-download/cses-integrated-module-dataset-imd/) | 日本を含む各国の投票行動、政党評価、民主主義への満足度 | 反復横断面 | 統合ファイルを無料取得 |
| [BES（英国選挙研究）](https://www.britishelectionstudy.com/data-object/british-election-study-combined-wave-1-21-internet-panel-legacy-variables/) | 英国の投票先、政党支持、景気認識 | パネル | 無料アカウント登録で取得 |
| [ESS（欧州社会調査）](https://ess.sikt.no/en/) | 欧州各国の政治・制度への信頼、生活満足度、社会意識 | 反復横断面 | ESS Data Portalに無料登録して取得 |
| [ISSP（国際社会調査プログラム）](https://www.gesis.org/en/issp) | 家族、仕事、政府の役割などの国際共通質問調査 | テーマ別の反復横断面 | GESISに無料登録して取得 |
| [Afrobarometer](https://www.afrobarometer.org/data/merged-data/) | アフリカ各国の民主主義評価、制度への信頼、公共サービス利用 | 反復横断面 | 調査回ごとの統合ファイルを直接取得 |
| [PISA（OECD学習到達度調査）](https://www.oecd.org/en/data/datasets/pisa-2022-database.html) | 日本を含む各国の15歳の読解・数学・科学の得点と家庭・学校環境 | 反復横断面 | OECDから公開ファイルとコードブックを取得 |
| [TIMSS（国際数学・理科教育動向調査）](https://www.iea.nl/data-tools/repository/timss) | 小4・中2相当の数学・理科の得点と家庭・授業環境 | 反復横断面 | IEAから調査回ごとの公開ファイルを取得 |
| [PIAAC（OECD国際成人力調査）](https://www.oecd.org/en/about/programmes/piaac/piaac-data.html) | 16〜65歳の読解力、数的思考力、学歴、仕事 | 横断面 | [OECD公開ファイル](https://webfs.oecd.org/piaac/index.html)からCSV等を取得 |
| [NHANES（米国国民健康・栄養調査）](https://wwwn.cdc.gov/nchs/nhanes/ContinuousNhanes/default.aspx?Cycle=2021-2023) | 健康状態、食事、身体測定、血液等の検査。回答者IDで質問票と検査を結合可能 | 反復横断面 | CDCから調査期別の公開XPTとコードブックを取得 |
| [Global Findex個票（世界銀行）](https://www.worldbank.org/en/publication/globalfindex/download-data) | 世界各国の成人の口座保有、決済、貯蓄 | 反復横断面 | World Bank Microdata Libraryに無料登録して取得 |
| [一般用ミクロデータ（日本）](https://www.nstac.go.jp/use/archives/ippan-microdata/) | 国勢調査や就業構造基本調査の集計表から作った練習用の擬似個票 | 横断面 | 利用区分と目的を入力 |

CPSの個票をまとめてダウンロードするには、NBERの[月次本体](https://www.nber.org/research/data/current-population-survey-cps-basic-monthly-data)・[ASEC（所得）](https://www.nber.org/research/data/current-population-survey-cps-supplements-annual-social-and-economic-supplement)・[MORG（賃金）](https://www.nber.org/research/data/current-population-survey-cps-merged-outgoing-rotation-group-earnings-data)が便利です。

AIでの処理が認められている場合の依頼例です。[2024年CPS月次本体](https://www.census.gov/data/datasets/2024/demo/cps/cps-basic-2024.html)を使います。

```text
CPSの月次本体とデータ辞書を使って、2024年の米国の完全失業率を月別に出すRコードを書いて。
就業状態のコード、対象年齢、使ったウェイトを記録して。
季節調整前の失業率と、分子の失業者数・分母の労働力人口の加重集計をCSVにまとめて。
```

### 利用登録や大学を通じて取得するデータ

| データ | 調べられる内容 | データの形 | 利用手続き |
|---|---|---|---|
| [HRS（米国健康・退職調査）](https://hrsdata.isr.umich.edu/data-products/public-survey-data) | 米国中高年の退職、資産、健康、介護（通常2年おき、複数年統合の[RAND HRS](https://hrsdata.isr.umich.edu/data-products/rand-hrs-longitudinal-file-2022)あり） | パネル | 利用登録後に公開ファイルを取得 |
| [LIS・LWS](https://www.lisdatacenter.org/) | 日本を含む各国の所得・資産を共通の変数で比較 | 反復横断面 | 学生は無料登録。コードを送信して集計結果を取得 |
| [ICPSR](https://www.library.tohoku.ac.jp/search/detail/3305010901_ICPSR.html) | 米国を中心とする社会科学調査のアーカイブ | 調査による | 東北大の学部生も学内ネットワーク・VPNで利用可（窓口は文学研究科） |
| [Add Health](https://www.icpsr.umich.edu/sites/icpsr/view/collections/1006) | 米国の10代を成人期まで追う健康・家族・学校生活の調査 | パネル | ICPSRから公開版を取得 |
| [NCVS（米国犯罪被害調査）](https://bjs.ojp.gov/ncvs-data-user-page) | 犯罪被害の有無、種類、警察への届出（世帯・個人・事件単位） | 標本住所を反復調査 | ICPSRのアーカイブから公開ファイルを取得 |
| [LSMS（世界銀行の生活水準測定調査）](https://microdata.worldbank.org/catalog/6410) | 途上国の家計消費、所得、農業（例：ナイジェリアGHSパネルは世帯×調査回） | 調査による（パネルあり） | World Bank Microdata Libraryで調査ごとの条件に同意または申請 |
| J-Quants | 日本の上場企業の株価と決算サマリー | パネル | アカウント登録してAPIキーを取得（第7〜9回） |

### 申請・審査が必要な個票

| データ | 中身とデータの形 | 利用手続き・学部生の扱い |
|---|---|---|
| [慶應パネル（JHPS/KHPS・JPSC・CNEF等）](https://www.pdrc.keio.ac.jp/paneldata/datasets/) | 日本の家計パネル。就業、所得、消費、資産、住宅 | 学部生は指導教員等の推薦で申請。原則無料 |
| [SSJDA（東大社研データアーカイブ）](https://csrda.iss.u-tokyo.ac.jp/) | 日本の社会調査（[家計の金融行動に関する世論調査](https://ssjda.iss.u-tokyo.ac.jp/)など） | 教育利用可の調査は担当教員が申請。授業・卒論で利用可 |
| [全国就業実態パネル調査（JPSED）](https://ssjda.iss.u-tokyo.ac.jp/Direct/gaiyo.php?eid=1858&lang=jpn) | 日本の15歳以上の就業状態、所得、働き方を追う個人×年のパネル | 担当教員がSSJDAへ教育目的で申請し、寄託者承認後に利用 |
| [全国家族調査（NFRJ18）](https://ssjda.iss.u-tokyo.ac.jp/Direct/gaiyo.php?eid=1733&lang=jpn) | 日本の結婚、育児、就業、介護の横断面調査 | 担当教員がSSJDAへ教育目的で申請（オンライン簡易集計もあり） |
| [JGSS（日本版総合的社会調査）](https://jgss.daishodai.ac.jp/data/dat_top.html) | 日本の家族、仕事、社会意識の反復横断面調査（追跡調査JGSS-LCSあり） | 担当教員が教育目的で申請 |
| [JES III（日本の選挙研究）](https://ssjda.iss.u-tokyo.ac.jp/Direct/gaiyo.php?eid=0530&lang=jpn) | 日本の有権者を選挙前後や複数選挙にわたり追跡したパネル | 担当教員がSSJDAへ教育目的で申請（寄託者承認制） |
| ベネッセの[子どもの生活と学びに関する親子調査](https://ssjda.iss.u-tokyo.ac.jp/Direct/gaiyo.php?eid=1363&lang=jpn)・[学習基本調査](https://ssjda.iss.u-tokyo.ac.jp/Direct/gaiyo.php?eid=1606&lang=jpn) | 学習時間、学校生活、家庭環境。親子調査はパネル、学習基本調査は横断面 | 担当教員がSSJDAへ教育目的で申請 |
| [JSTAR（くらしと健康の調査）](https://www.rieti.go.jp/jp/projects/jstar/) | 仙台を含む自治体で50歳以上の健康、退職、家計、介護を追ったパネル | 大学等の高等教育利用としてRIETIに申請（無料） |
| [公的統計の匿名データ](https://www.e-stat.go.jp/microdata/anonymity)（全国家計構造調査、社会生活基本調査、労働力調査など） | 個人や企業を特定できないよう加工された政府統計の個票 | 学術研究または高等教育の目的で申請（手数料あり） |
| 政府統計の調査票情報 | 家計調査などの個票 | 大学教員等の研究利用。川内キャンパスのオンサイト施設などで分析し、審査後に集計結果を持ち出す（有料） |
| [Eurostat HBS](https://ec.europa.eu/eurostat/web/microdata/collections-research/household-budget-survey)・[EU-SILC](https://ec.europa.eu/eurostat/en/web/microdata/collections-research/european-union-statistics-on-income-and-living-conditions) | 欧州の家計支出調査（HBS）と所得・生活条件調査（EU-SILC。練習用合成データは直接取得可） | 認定研究機関を通じて研究計画を申請 |
| [Asian Barometer](https://asianbarometer.org/datar)・[MICS（ユニセフ）](https://microdata.worldbank.org/catalog/MICS) | アジアの政治意識調査（反復横断面）、途上国の子どもの就学・母子保健調査（横断面） | 各提供元のフォームから利用申請 |

## 4.3 個票とAIツール

個票をCodexの作業フォルダに置けるかは、提供元のAI利用条件によります。

[PSIDの利用条件](https://simba.isr.umich.edu/u/conduse.aspx)、[HRSのAI利用方針](https://hrsdata.isr.umich.edu/data-products/ai-llm-use-policy)、慶應パネルの利用規約では、個票をAIに入力したり、処理させたりすることを禁じています。
公開の変数一覧と架空データでAIにRコードを作ってもらい、実際の個票は別の環境で自分で集計する方法もあります。

## 4.4 テーマ別のデータ候補

| 調べたいテーマ | 主なデータ候補 |
|---|---|
| 日本の家計の貯蓄・負債 | 全国家計構造調査（e-Stat）、家計の金融行動に関する世論調査（SSJDA）、慶應パネル |
| 家計の食費、家賃、品目別消費 | 米国はCEX、日本は家計調査・全国家計構造調査、欧州はHBS、途上国はLSMS |
| 米国家計の資産・負債分布 | SCF |
| 貧困や社会保障給付の利用 | 米国はSIPP、欧州はEU-SILC |
| 経済成長率・生活水準の国際比較 | 世界銀行WDI（実績）、IMF WEO（見通し）、PWT（長期比較） |
| 欧州の月次物価・年次財政 | 物価はEurostat（HICP）、政府債務や財政見通しはAMECO |
| 先進国の労働生産性・民間信用残高 | 1時間あたりGDPはOECD、家計・企業向け信用残高はBIS |
| 就業、失業、賃金、学歴 | 日本は労働力調査・賃金構造基本統計調査（e-Stat）やJPSED。米国はCPS、IPUMS CPS、NBER MORG |
| 仕事・家事・育児・睡眠などの生活時間 | 日本は社会生活基本調査（e-Stat・匿名データ）、米国はIPUMS Time Use（ATUS） |
| 同じ家計や個人の長期的な変化 | 若年からの追跡はNLSY・Add Health、世帯追跡はPSID・慶應パネル、中高年の退職と健康はHRS・JSTAR |
| 家族形成、育児、母子保健 | 日本は全国家族調査（NFRJ）、途上国比較はMICS |
| 価値観・社会への信頼・幸福感 | WVS、米国GSS、日本JGSS、欧州ESS、ISSP、Afrobarometer、Asian Barometer |
| 投票行動や政党支持 | 米国ANES、英国BES、日本JES、国際比較CSES |
| 学力、家庭環境、成人のスキル | 日本はベネッセ親子調査・学習基本調査、国際学力比較はPISA・TIMSS、成人スキルはPIAAC |
| 健康・栄養と検査値、犯罪被害 | 健康・栄養は米国NHANES、犯罪被害と届出は米国NCVS |
| 口座保有・キャッシュレス決済の国際比較 | Global Findex（国別集計表または個票） |
| 企業の財務・株価 | 上場企業はEDINET・J-Quants、中小企業を含む規模別集計は法人企業統計 |
| 所得や資産格差の国際比較 | LIS・LWS、IPUMS International |

# 5. 日本の公的統計を研究に使う

家計の貯蓄を「世帯主の年齢層×持ち家の有無」で比べるときは、まず公表された表にその区分があるかを調べます。詳しい集計の手続きは[e-Statのミクロデータ利用ポータル](https://www.e-stat.go.jp/microdata/)で確認できます。

| 利用形態 | できること |
|---|---|
| e-Statの公表集計表 | 公表済みの表をダウンロードします。 |
| オーダーメード集計 | 必要な区分を指定し、集計を依頼します。 |
| 匿名データ | 個人や企業を特定できないよう加工した個票を、承認された範囲で集計します。 |
| 調査票情報 | 指定環境で個票を分析し、審査後に集計結果を持ち出します。 |

次回はe-StatのAPIから労働力調査の集計表をRで取得し、完全失業率の算出方法を調べます。
