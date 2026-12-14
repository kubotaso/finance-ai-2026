# 図29 大学と短期大学への進学率（学校基本調査）
# 作業フォルダは estat_advanced です。入力は fetch/29_university_rate.R で取得したExcelです。

library(tidyverse)

# 1. シート「進学率」の6～83行目が1948～2025年です。B列からY列までを読みます。
#    原表の「…」は、その年の値がないことを表します。
sheet <- readxl::read_excel("data/29_university_rate.xlsx", sheet = "進学率",
                            range = "B6:Y83", col_names = FALSE,
                            col_types = "text", na = "…")

# 2. 年と3つの系列を取り出します。どれも過年度の高校卒業者などを含む進学率です。
#    20列目（U列）が大学（学部）の男、21列目（V列）が女、24列目（Y列）が短期大学（本科）の女です。
rate <- tibble(year = as.integer(sheet[[1]]),
               `大学（学部）男` = as.numeric(sheet[[20]]),
               `大学（学部）女` = as.numeric(sheet[[21]]),
               `短期大学（本科）女` = as.numeric(sheet[[24]])) |>
  filter(year >= 1954) |>
  pivot_longer(-year, names_to = "series", values_to = "rate") |>
  mutate(series = factor(series, levels = c("大学（学部）男", "大学（学部）女", "短期大学（本科）女")))

# 3. 系列ごとに色を変えて、年ごとの進学率を線で結びます。
p <- ggplot(rate, aes(x = year, y = rate, color = series)) +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = c("大学（学部）男" = "#0072B2",
                                "大学（学部）女" = "#D55E00",
                                "短期大学（本科）女" = "#E69F00")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "大学と短期大学への進学率",
       subtitle = "過年度の高校卒業者などを含む。分母は3年前の中学校等卒業者",
       x = NULL, y = "進学率（%）", color = NULL,
       caption = "出所：文部科学省「学校基本調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(rate, "output/29_university_rate.csv")
ggsave("output/29_university_rate.png", p, width = 8, height = 5, dpi = 140, bg = "white")
