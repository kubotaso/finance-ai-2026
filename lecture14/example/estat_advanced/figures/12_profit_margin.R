# 図12 資本金規模別の売上高経常利益率（法人企業統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/12_profit_margin.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年度です。
corporations <- read_csv("data/12_profit_margin.csv",
                         col_types = cols(.default = col_character())) |>
  transmute(
    year = as.integer(substr(time_code, 1, 4)),
    size = recode(cat03_code,
                  "25" = "10億円以上",
                  "24" = "1億～10億円未満",
                  "18" = "1千万～5千万円未満"),
    item = recode(cat01_code, "045" = "sales", "051" = "profit"),
    million_yen = as.numeric(value)
  )

# 2. 売上高と経常利益を横に並べ、規模ごとの合計額どうしを割ります。
margin <- corporations |>
  pivot_wider(names_from = item, values_from = million_yen) |>
  mutate(margin = 100 * profit / sales,
         size = factor(size, levels = c("10億円以上", "1億～10億円未満", "1千万～5千万円未満"))) |>
  arrange(size, year)

# 3. 資本金の規模ごとに色を変えて、年度の推移を線で結びます。
p <- ggplot(margin, aes(x = year, y = margin, color = size)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  scale_color_manual(values = c("10億円以上" = "#0072B2",
                                "1億～10億円未満" = "#009E73",
                                "1千万～5千万円未満" = "#D55E00")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "資本金規模別の売上高経常利益率",
       subtitle = "全産業（金融業、保険業を除く）",
       x = "年度", y = "売上高経常利益率（%）", color = "資本金",
       caption = "出所：財務省「法人企業統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(margin, "output/12_profit_margin.csv")
ggsave("output/12_profit_margin.png", p, width = 8, height = 5, dpi = 140, bg = "white")
