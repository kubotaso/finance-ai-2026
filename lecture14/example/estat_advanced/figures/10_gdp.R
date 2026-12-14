# 図10 実質GDP成長率と需要項目別の寄与度（国民経済計算）
# 作業フォルダは estat_advanced です。入力は fetch/10_gdp.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年度です。
#    民間住宅、民間企業設備、民間在庫変動は「民間投資」にまとめます。
gdp <- read_csv("data/10_gdp.csv", col_types = cols(.default = col_character())) |>
  transmute(
    year = as.integer(substr(time_code, 1, 4)),
    item = recode(cat01_code,
                  "13" = "民間消費", "14" = "民間投資", "15" = "民間投資", "27" = "民間投資",
                  "17" = "公的需要", "23" = "純輸出", "26" = "実質GDP成長率"),
    points = as.numeric(value)
  ) |>
  group_by(year, item) |>
  summarise(points = sum(points), .groups = "drop")

# 2. 寄与度は積み上げ棒、成長率は点にします。寄与度を足すと成長率になります。
contributions <- gdp |>
  filter(item != "実質GDP成長率") |>
  mutate(item = factor(item, levels = c("民間消費", "民間投資", "公的需要", "純輸出")))
growth <- gdp |> filter(item == "実質GDP成長率")

p <- ggplot(contributions, aes(x = year, y = points)) +
  geom_col(aes(fill = item)) +
  geom_hline(yintercept = 0) +
  geom_point(data = growth, aes(shape = "実質GDP成長率"), size = 2) +
  scale_fill_manual(values = c("民間消費" = "#0072B2", "民間投資" = "#009E73",
                               "公的需要" = "#E69F00", "純輸出" = "#D55E00")) +
  scale_x_continuous(breaks = seq(1995, 2024, by = 5)) +
  labs(title = "実質GDP成長率と需要項目別の寄与度",
       subtitle = "年度、2020年基準",
       x = "年度", y = "前年度比（%）と寄与度（ポイント）", fill = NULL, shape = NULL,
       caption = "出所：内閣府「国民経済計算（2024年度年次推計）」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(pivot_wider(gdp, names_from = item, values_from = points), "output/10_gdp.csv")
ggsave("output/10_gdp.png", p, width = 8, height = 5, dpi = 140, bg = "white")
