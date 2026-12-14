# 図04 年間収入五分位別の食費とエンゲル係数（家計調査）
# 作業フォルダは estat_advanced です。入力は fetch/04_engel.R で取得したCSVです。

library(tidyverse)

# 1. 項目（世帯人員、消費支出、食料）を横に並べ、五分位ごとに1行の表にします。
household <- read_csv("data/04_engel.csv", col_types = cols(.default = col_character())) |>
  transmute(quintile = str_replace(年間収入五分位, "年収五分位", "第") |> paste0("五分位"),
            item = 用途分類, value = as.numeric(value)) |>
  pivot_wider(names_from = item, values_from = value) |>
  rename(members = 世帯人員, spending = 消費支出, food = 食料)

# 2. エンゲル係数は、消費支出に占める食料費の割合です。
household <- household |>
  mutate(engel = 100 * food / spending,
         food_per_person = food / members)   # 世帯人員で割った1人当たりの食費です。

# 3. 上段を食費の棒、下段をエンゲル係数の点にします。
food_bar <- household |>
  transmute(quintile, panel = "食費（万円／世帯・月）", value = food / 10000)
engel_point <- household |>
  transmute(quintile, panel = "エンゲル係数（%）", value = engel)
panels <- c("食費（万円／世帯・月）", "エンゲル係数（%）")

p <- ggplot(mapping = aes(x = quintile, y = value)) +
  geom_col(data = food_bar, fill = "#0072B2", width = 0.7) +
  geom_point(data = engel_point, color = "#D55E00", size = 3.5) +
  facet_wrap(~factor(panel, levels = panels), ncol = 1, scales = "free_y") +
  labs(title = "年間収入五分位別の食費とエンゲル係数",
       subtitle = "二人以上の世帯、2025年平均。第1五分位が年間収入の低い2割",
       x = NULL, y = NULL,
       caption = "出所：総務省「家計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(household, "output/04_engel.csv")
ggsave("output/04_engel.png", p, width = 8, height = 6, dpi = 140, bg = "white")
