# 図13 資本金規模別の自己資本比率（法人企業統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/13_equity_ratio.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年度です。
balance <- read_csv("data/13_equity_ratio.csv",
                    col_types = cols(.default = col_character())) |>
  transmute(
    year = as.integer(substr(time_code, 1, 4)),
    size = recode(cat03_code,
                  "25" = "10億円以上",
                  "24" = "1億～10億円未満",
                  "18" = "1千万～5千万円未満"),
    item = recode(cat01_code, "022" = "assets", "157" = "net_assets"),
    million_yen = as.numeric(value)
  )

# 2. 年度末の純資産を資産合計で割り、自己資本比率を求めます。
equity <- balance |>
  pivot_wider(names_from = item, values_from = million_yen) |>
  mutate(equity_ratio = 100 * net_assets / assets,
         size = factor(size, levels = c("10億円以上", "1億～10億円未満", "1千万～5千万円未満"))) |>
  arrange(size, year)

# 3. 資本金の規模ごとに色を変えて、年度末の比率を線で結びます。
p <- ggplot(equity, aes(x = year, y = equity_ratio, color = size)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  scale_color_manual(values = c("10億円以上" = "#0072B2",
                                "1億～10億円未満" = "#009E73",
                                "1千万～5千万円未満" = "#D55E00")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "資本金規模別の自己資本比率",
       subtitle = "全産業（金融業、保険業を除く）、年度末",
       x = "年度", y = "純資産／資産合計（%）", color = "資本金",
       caption = "出所：財務省「法人企業統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(equity, "output/13_equity_ratio.csv")
ggsave("output/13_equity_ratio.png", p, width = 8, height = 5, dpi = 140, bg = "white")
