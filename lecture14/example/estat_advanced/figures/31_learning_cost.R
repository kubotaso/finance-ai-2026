# 図31 学校種別の学習費（子供の学習費調査）
# 作業フォルダは estat_advanced です。入力は fetch/31_learning_cost.R で取得したExcelです。

library(tidyverse)

# 1. 12～34行目が費目別の金額（円）です。A列が費目、B～I列が学校種と公立・私立の8区分です。
#    原表の「…」「－」は、金額がないことを表します。
schools <- c("幼稚園_公立", "幼稚園_私立", "小学校_公立", "小学校_私立",
             "中学校_公立", "中学校_私立", "高等学校_公立", "高等学校_私立")
sheet <- readxl::read_excel("data/31_learning_cost.xlsx", range = "A12:I34",
                            col_names = c("item", schools), col_types = "text",
                            na = c("…", "－"))

# 2. 3つの費目の行を取り出し、学校種と公立・私立を別の列に分けます。円を万円に直します。
cost <- sheet |>
  filter(item %in% c("学校教育費", "学校給食費", "学校外活動費")) |>
  pivot_longer(-item, names_to = "school", values_to = "yen") |>
  separate(school, into = c("stage", "sector"), sep = "_") |>
  mutate(man_yen = replace_na(as.numeric(yen), 0) / 10000,
         stage = factor(stage, levels = c("幼稚園", "小学校", "中学校", "高等学校")),
         item = factor(item, levels = c("学校外活動費", "学校給食費", "学校教育費")))

# 3. 学校種ごとに公立と私立の棒を並べ、費目で色を分けて積み上げます。
p <- ggplot(cost, aes(x = sector, y = man_yen, fill = item)) +
  geom_col() +
  facet_wrap(~stage, nrow = 1) +
  scale_fill_manual(values = c("学校教育費" = "#0072B2", "学校給食費" = "#E69F00",
                               "学校外活動費" = "#D55E00")) +
  labs(title = "子供1人当たりの年間の学習費",
       subtitle = "2023年度。高等学校は全日制",
       x = NULL, y = "万円／年", fill = NULL,
       caption = "出所：文部科学省「子供の学習費調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(cost, "output/31_learning_cost.csv")
ggsave("output/31_learning_cost.png", p, width = 8, height = 5, dpi = 140, bg = "white")
