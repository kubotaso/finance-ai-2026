# 金融論 2026 講義資料

東北大学経済学部、2026年秋学期「金融論」の講義資料を置いてあります。

## 内容

| フォルダ | 回 | 内容 |
|---|---|---|
| [`lecture01`](lecture01/) | 第1回 | 金融論：AIを「部下」として使う（スライド、AIが作成した論文例） |
| [`HW01`](HW01/) | 第2回・課題1 | Codex & VS code入門。動画：[Mac版](https://youtu.be/WBNtSK9K48w)、[Windows版](https://youtu.be/NrwnH4Avhnc) |
| [`HW02`](HW02/) | 課題2 | 決算発表・業績予想修正前後の株価比較 |
| [`HW03`](HW03/) | 課題3 | 架空データで、企業支援策の政策効果検証と不正受給調査 |
| [`lecture03`](lecture03/) | 第3回 | PCの作業場所を理解し、Codexで編集する |
| [`lecture04`](lecture04/) | 第4回 | Markdownで原稿を組み立て、Word・PDF・slideへ変換する |
| [`lecture05`](lecture05/) | 第5回 | Python I：Jupyter、基本文法と現在価値 |
| [`lecture06`](lecture06/) | 第6回 | Python II：CSV、pandas、plot |
| [`lecture07`](lecture07/) | 第7回 | 株式市場・株価の決まり方とJ-Quants |
| [`lecture08`](lecture08/) | 第8回 | J-Quantsで決算を取得し、財務三表を読む |
| [`lecture09`](lecture09/) | 第9回 | 決算と株価から企業を比較する：ROE・PER・PBR |
| [`lecture10`](lecture10/) | 第10回 | マクロ時系列・FRED・新聞記事検索・日銀API |
| [`lecture11`](lecture11/) | 第11回 | R入門：株価CSVの集計・作図・API接続 |
| [`lecture12`](lecture12/) | 第12回 | 企業金融とゾンビ企業・企業支援の政策評価 |
| [`lecture13`](lecture13/) | 第13回 | データ入門・売上の集計と政策評価（DID・RDD） |
| [`lecture14`](lecture14/) | 第14回 | Rで読むe-Statの政府統計（入門編・発展編） |
| [`Lecture15`](Lecture15/) | 第15回 | Rで地図データを扱う |
| [`lecture16`](lecture16/) | 第16回 | 個票統計とは何か。国勢調査・ATUS・PSIDで夫婦の就業と家事時間を調べる |

講義内容は、今後随時更新されます。第2回はon-demand videoの回になります。

## 使い方

第14回までの講義本文は `lectureNN.pdf` です。第3回から第14回までは、同じ内容のMarkdown（`lectureNN.md`）も置いてあり、GitHub上でそのまま読めます。`workbook` フォルダには、授業で動かすnotebook（`.ipynb`）とPython script（`.py`）、そのデータが入っています。第11回にはR Markdown（`.Rmd`）、R script（`.R`）、仮想の株価CSVがあります。

第13回の実習では、[sales.csv](lecture13/example/sales.csv) と [data_intro.R](lecture13/example/data_intro.R) を同じフォルダに置いて使います。

第14回の[入門編](lecture14/lecture14.md)では、e-StatのAPIで完全失業率を取得し、日本と海外のGISデータの入手先も紹介します。[発展編](lecture14/lecture14_advanced.md)の全33図は、[付属のRコードとデータ](lecture14/example/estat_advanced/README.md)を使ってオフラインでも再現できます。

まとめてダウンロードしたい場合は、このページの「Code」から「Download ZIP」を選びます。

## この講義について

本講義は、AIをフル活用する実験的な授業です。学生はCodexなどのAIエージェントを「部下」として使い、データの取得、分析、作図から、スライド作成、論文執筆までを行う技術を学びます。金融については、あくまでAIの活用事例として扱います。AIが大学での学習内容について学生をはるかに超えた現在、これまで通りの知識を与えて期末試験でチェックするような講義をしても、AIに代替される人材を育てるだけなのではないかという問題意識があります。AIを受け入れて、人間として補完性を発揮できることがテーマです。同じような授業を考えている方の参考になればと思い、公開しています。

## 作成者

久保田荘（東北大学大学院経済学研究科）

- Webページ：https://sites.google.com/site/gkubotaso/
- メール：so.kubota.c1@tohoku.ac.jp
