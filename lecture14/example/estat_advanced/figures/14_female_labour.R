# 図14 女性の年齢階級別労働力率（労働力調査）
# 作業フォルダは estat_advanced です。入力は fetch/14_female_labour.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年です。
labour <- read_csv("data/14_female_labour.csv",
                   col_types = cols(.default = col_character())) |>
  transmute(
    year = substr(time_code, 1, 4),
    age_code = cat04_code,
    age_group = str_remove(年齢階級, "歳"),
    rate = as.numeric(value)
  ) |>
  arrange(year, age_code) |>
  # 年齢階級を若い順に並べます。分類コードの順が年齢の順です。
  mutate(age_group = factor(age_group, levels = unique(age_group)))

# 2. 年ごとに色を変えて、年齢階級別の労働力率を線で結びます。
p <- ggplot(labour, aes(x = age_group, y = rate, color = year, group = year)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2) +
  scale_color_manual(values = c("1985" = "#999999", "2005" = "#56B4E9", "2025" = "#D55E00")) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(title = "女性の年齢階級別労働力率",
       subtitle = "全国、年平均",
       x = "年齢（歳）", y = "労働力人口比率（%）", color = NULL,
       caption = "出所：総務省「労働力調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(labour, "output/14_female_labour.csv")
ggsave("output/14_female_labour.png", p, width = 8, height = 5, dpi = 140, bg = "white")
