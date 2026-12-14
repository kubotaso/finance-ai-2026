# 図02 コシヒカリ5kgの小売価格（小売物価統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/02_rice_price.R で取得したCSVです。

library(tidyverse)

# 比べる都市と、線の色です。色は都市の順に前から使います。
# fetch/02_rice_price.R の cdArea に都市を足すと、ここにも足せます（4都市まで）。
cities <- c("仙台市", "特別区部")
city_colors <- c("#D55E00", "#0072B2", "#009E73", "#E69F00")

# 1. 必要な列を取り出します。time_code の先頭4文字が年、末尾2文字が月です。
rice <- read_csv("data/02_rice_price.csv", col_types = cols(.default = col_character())) |>
  transmute(
    city = 地域,
    month = as.Date(paste(substr(time_code, 1, 4), substr(time_code, 9, 10), "01", sep = "-")),
    yen = as.numeric(value)
  ) |>
  filter(city %in% cities) |>
  mutate(city = factor(city, levels = cities)) |>
  arrange(city, month)

# 2. 都市ごとに色を変えて、月ごとの価格を線で結びます。
p <- ggplot(rice, aes(x = month, y = yen, color = city)) +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = city_colors) +
  scale_y_continuous(limits = c(0, NA), labels = scales::label_comma()) +
  labs(title = "コシヒカリ5kgの小売価格",
       x = NULL, y = "円／袋（5kg）", color = NULL,
       caption = "出所：総務省「小売物価統計調査（動向編）」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(rice, "output/02_rice_price.csv")
ggsave("output/02_rice_price.png", p, width = 8, height = 5, dpi = 140, bg = "white")
