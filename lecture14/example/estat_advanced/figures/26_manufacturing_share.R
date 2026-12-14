# 図26 県内総生産に占める製造業の割合（県民経済計算）
# 作業フォルダは estat_advanced です。
# 入力は fetch/26_manufacturing_share.R で取得した内閣府のExcel 2つです。

library(tidyverse)

# 1. 付表「（３）製造業」から、県コード・県名・製造業の県内総生産（2023年度）を読みます。
#    47都道府県は9～55行目、県内総生産はF列です。単位は100万円です。
industry <- readxl::read_excel(
  "data/26_manufacturing_share_industry.xlsx", sheet = "（３）製造業", range = "A9:F55",
  col_names = c("code", "prefecture", "blank", "output", "input", "manufacturing")
)

# 2. 総括表1「実数」から、県内総生産（名目）を読みます。
#    47都道府県は7～53行目で、D列からP列が2011～2023年度です。
total <- readxl::read_excel(
  "data/26_manufacturing_share_total.xlsx", sheet = "実数", range = "A7:P53",
  col_names = c("code", "prefecture", "blank", paste0("y", 2011:2023))
)

# 3. 県コードで2つの表を結び、製造業の割合を求めます。東北6県のコードは02～07です。
share <- industry |>
  select(code, prefecture, manufacturing) |>
  inner_join(select(total, code, gdp = y2023), by = "code") |>
  mutate(
    share = 100 * manufacturing / gdp,
    region = if_else(code %in% sprintf("%02d", 2:7), "東北6県", "その他の都道府県")
  )

# 4. 割合の順に並べて点で描きます。
p <- ggplot(share, aes(x = share, y = fct_reorder(prefecture, share), color = region)) +
  geom_point(size = 2.5) +
  scale_color_manual(values = c("東北6県" = "#D55E00", "その他の都道府県" = "#999999")) +
  scale_x_continuous(limits = c(0, NA)) +
  labs(title = "県内総生産に占める製造業の割合",
       subtitle = "2023年度、名目",
       x = "製造業の割合（%）", y = NULL, color = NULL,
       caption = "出所：内閣府「県民経済計算」") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 5. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(arrange(share, desc(share)), "output/26_manufacturing_share.csv")
ggsave("output/26_manufacturing_share.png", p,
       width = 8, height = 9.5, dpi = 140, bg = "white")
