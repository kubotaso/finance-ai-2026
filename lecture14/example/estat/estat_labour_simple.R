# Lecture14を作業フォルダにして実行します。
library(tidyverse)
app_id <- trimws(readLines("../estat_app_id.txt", n = 1, warn = FALSE))

# 1. 全国の年齢階級別完全失業率をCSV形式で取得します。
response <- httr::GET(
  "https://api.e-stat.go.jp/rest/3.0/app/getSimpleStatsData",
  query = list(
    appId = app_id,               # 自分のアプリケーションIDです。
    statsDataId = "0002060049",   # 労働力調査の年齢階級別の率（年平均）の表です。
    cdArea = "00000",            # 地域：全国です。
    cdCat02 = "0",               # 性別：男女計です。
    cdCat03 = "08",              # 就業状態：完全失業者を選ぶと、完全失業率になります。
    cdCat04 = "01,06,09,12,15,18", # 15～24、25～34、35～44、45～54、55～64、65歳以上です。
    cdTimeFrom = "1968000000",    # 開始年：1968年です。
    cdTimeTo = "2025000000",      # 終了年：2025年です。
    sectionHeaderFlg = "2"        # 列名とデータだけを受け取ります。
  )
)
csv_text <- httr::content(response, "text", encoding = "UTF-8")

# 2. 「…」は欠測を表すので、NAとして読み込みます。
labour <- read_csv(I(csv_text), na = "…", col_types = cols(.default = col_character())) |>
  transmute(year = as.integer(substr(time_code, 1, 4)),
            age_group = 年齢階級, unemployment_rate = as.numeric(value))

# 3. 年齢階級ごとに色を変えて、年平均の推移を描きます。
p <- ggplot(labour, aes(x = year, y = unemployment_rate, color = age_group)) +
  geom_line() +
  labs(title = "全国の年齢階級別完全失業率（男女計・年平均）",
       x = "年", y = "完全失業率（%）", color = "年齢階級",
       caption = "出所：総務省「労働力調査」（e-Stat）")
print(p)

# 4. 整理した表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(labour, "output/unemployment_by_age.csv")
ggsave("output/unemployment_by_age.png", p, width = 9, height = 5, dpi = 150)
