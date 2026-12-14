# 図03 総合・食料・米類の物価上昇率（消費者物価指数）
# 作業フォルダは estat_advanced です。入力は fetch/03_cpi.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年、末尾2文字が月です。
#    品目名は「0001 総合」のように番号付きなので、番号と空白を取り除きます。
cpi <- read_csv("data/03_cpi.csv", col_types = cols(.default = col_character())) |>
  transmute(
    item = str_remove(`2025年基準品目`, "^[0-9]+ "),
    month = as.Date(paste(substr(time_code, 1, 4), substr(time_code, 9, 10), "01", sep = "-")),
    change = as.numeric(value)    # 前年同月比（%）です。
  ) |>
  arrange(item, month)

# 2. 米類は動きが大きいので、総合・食料とは別の段に描きます。
cpi <- cpi |>
  mutate(panel = if_else(item == "米類", "米類", "総合と食料"),
         panel = factor(panel, levels = c("総合と食料", "米類")))

p <- ggplot(cpi, aes(x = month, y = change, color = item)) +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_line(linewidth = 0.8) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = c("総合" = "#0072B2", "食料" = "#D55E00", "米類" = "#009E73"),
                     breaks = c("総合", "食料", "米類")) +
  labs(title = "総合・食料・米類の物価上昇率",
       x = NULL, y = "前年同月比（%）", color = NULL,
       caption = "出所：総務省「消費者物価指数」（全国、2025年基準、e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(cpi, "output/03_cpi.csv")
ggsave("output/03_cpi.png", p, width = 8, height = 6, dpi = 140, bg = "white")
