# 図24 用途別の空き家率（住宅・土地統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/24_vacant.R で取得したCSVです。

library(tidyverse)

# 1. 地域ごとに、総住宅数と空き家の種類別戸数を横に並べます。
housing <- read_csv("data/24_vacant.csv",
                    col_types = cols(.default = col_character())) |>
  transmute(
    code = area_code,
    area = `全国、都道府県、21大都市`,
    item = recode(cat01_code,
                  "0" = "総住宅数", "22" = "空き家総数",
                  "221" = "その他の空き家", "222" = "賃貸用",
                  "223" = "売却用", "224" = "二次的住宅"),
    homes = as.numeric(value)
  ) |>
  pivot_wider(names_from = item, values_from = homes) |>
  arrange(code)

# 2. 空き家の種類ごとに、総住宅数に占める割合を求めます。
#    「その他の空き家」は、賃貸用・売却用・二次的住宅のどれにも当たらない空き家です。
kinds <- c("その他の空き家", "賃貸用", "売却用", "二次的住宅")
vacant <- housing |>
  pivot_longer(all_of(kinds), names_to = "kind", values_to = "homes") |>
  mutate(
    share = 100 * homes / 総住宅数,
    # 棒の左から「その他の空き家」「賃貸用」…の順に積みます。
    kind = factor(kind, levels = rev(kinds)),
    # 全国をいちばん上にし、その下に県コード順（北から）に並べます。
    area = factor(area, levels = rev(unique(area)))
  )

# 3. 積み上げた横棒を描きます。棒全体の長さが空き家率です。
p <- ggplot(vacant, aes(x = share, y = area, fill = kind)) +
  geom_col() +
  scale_fill_manual(
    values = c("その他の空き家" = "#999999", "賃貸用" = "#0072B2",
               "売却用" = "#009E73", "二次的住宅" = "#E69F00"),
    breaks = kinds
  ) +
  labs(title = "用途別の空き家率",
       subtitle = "全国と東北6県、2023年10月1日現在",
       x = "総住宅数に占める割合（%）", y = NULL, fill = NULL,
       caption = "出所：総務省「住宅・土地統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。表には空き家率（空き家総数÷総住宅数）も入れます。
housing <- housing |> mutate(空き家率 = 100 * 空き家総数 / 総住宅数)
dir.create("output", showWarnings = FALSE)
write_csv(housing, "output/24_vacant.csv")
ggsave("output/24_vacant.png", p, width = 8, height = 5, dpi = 140, bg = "white")
