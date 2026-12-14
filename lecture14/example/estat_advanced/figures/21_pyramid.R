# 図21 宮城県と秋田県の人口ピラミッド（2025年国勢調査）
# 作業フォルダは estat_advanced です。入力は fetch/21_pyramid.R で取得したCSVです。

library(tidyverse)

# 1. 年齢5歳階級の行を取り出します。コード01～23が0～4歳から110歳以上です。
#    総数（00）、年齢不詳（24）、再掲（R1など）は使いません。
#    該当者のいない欄は「-」なので、欠測として読んでから0人にします。
census <- read_csv("data/21_pyramid.csv", na = "-",
                   col_types = cols(.default = col_character())) |>
  filter(cat03_code %in% sprintf("%02d", 1:23)) |>
  arrange(cat03_code) |>
  transmute(
    prefecture = factor(`全国～人口50万以上の市`, levels = c("宮城県", "秋田県")),
    sex = 男女,
    # 85歳以上（コード18以降）を1つの階級にまとめます。
    age = fct_inorder(if_else(cat03_code >= "18", "85歳以上", 年齢)),
    people = replace_na(as.numeric(value), 0)
  )

# 2. 県・男女・年齢階級ごとに人数を合計し、県の人口（年齢の分かる人）に占める割合を求めます。
pyramid <- census |>
  group_by(prefecture, sex, age) |>
  summarise(people = sum(people), .groups = "drop") |>
  group_by(prefecture) |>
  mutate(share = 100 * people / sum(people)) |>
  ungroup()

# 3. 男性の割合にマイナスを付けて左側に描きます。目盛りには絶対値を表示します。
p <- ggplot(pyramid, aes(x = if_else(sex == "男", -share, share), y = age, fill = sex)) +
  geom_col() +
  facet_wrap(~prefecture) +
  scale_x_continuous(labels = abs) +
  scale_fill_manual(values = c("男" = "#0072B2", "女" = "#D55E00"), breaks = c("男", "女")) +
  labs(title = "宮城県と秋田県の人口ピラミッド",
       subtitle = "2025年10月1日現在",
       x = "県の人口に占める割合（%）", y = NULL, fill = NULL,
       caption = "出所：総務省「国勢調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(pyramid, "output/21_pyramid.csv")
ggsave("output/21_pyramid.png", p, width = 8, height = 5.5, dpi = 140, bg = "white")
