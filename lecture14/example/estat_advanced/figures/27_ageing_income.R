# 図27 高齢化率と1人当たり県民所得（社会・人口統計体系）
# 作業フォルダは estat_advanced です。
# 入力は fetch/27_ageing_income.R で取得した2つのCSV（人口の表、経済の表）です。

library(tidyverse)

# 1. 人口の表から、都道府県ごとの総人口と65歳以上人口を横に並べます。
population <- read_csv("data/27_ageing_income_population.csv",
                       col_types = cols(.default = col_character())) |>
  transmute(
    code = area_code,
    prefecture = 地域,
    item = recode(cat01_code, "A1101" = "population", "A1303" = "older"),
    people = as.numeric(value)
  ) |>
  pivot_wider(names_from = item, values_from = people)

# 2. 経済の表から、1人当たり県民所得を取り出します。単位を千円から万円に直します。
income <- read_csv("data/27_ageing_income_income.csv",
                   col_types = cols(.default = col_character())) |>
  transmute(code = area_code, income_man = as.numeric(value) / 10)

# 3. 2つの表を地域コードで結び、高齢化率（65歳以上人口÷総人口）を求めます。
regional <- inner_join(population, income, by = "code") |>
  mutate(
    older_share = 100 * older / population,
    region = if_else(code %in% sprintf("%02d000", 2:7), "東北6県", "その他の都道府県")
  )

# 高齢化率と所得の相関係数です。2つ目は東京都を除いた46道府県で計算します。
cor(regional$older_share, regional$income_man)
no_tokyo <- filter(regional, prefecture != "東京都")
cor(no_tokyo$older_share, no_tokyo$income_man)

# 4. 県名を添える県と、文字を置く位置を決めます。
#    dx・dy は点から文字までのずれ（横は%、縦は万円）、hjust は文字のそろえ方です。
#    hjust が0なら文字の左端、1なら右端、0.5なら中央が、ずらした位置に来ます。
label_position <- tribble(
  ~prefecture, ~dx,  ~dy, ~hjust,
  "青森県",     0.2,   -3,  0,
  "岩手県",     0,    -15,  0.5,
  "宮城県",     0.2,    0,  0,
  "秋田県",    -0.2,    0,  1,
  "山形県",     0,     16,  0.5,
  "福島県",     0,     14,  0.5,
  "東京都",     0.2,    0,  0,
  "沖縄県",     0.2,    0,  0
)
labels <- inner_join(regional, label_position, by = "prefecture")

# 5. 47都道府県を点で描きます。東北6県は色を変え、後から重ねて描きます。
p <- ggplot(regional, aes(x = older_share, y = income_man, color = region)) +
  geom_point(size = 2.5) +
  geom_point(data = filter(regional, region == "東北6県"), size = 2.5) +
  geom_text(data = labels,
            aes(x = older_share + dx, y = income_man + dy,
                label = prefecture, hjust = hjust),
            size = 3.5, show.legend = FALSE) +
  scale_color_manual(values = c("東北6県" = "#D55E00", "その他の都道府県" = "#999999")) +
  labs(title = "高齢化率と1人当たり県民所得",
       subtitle = "47都道府県、2021年度",
       x = "65歳以上人口の割合（%）", y = "1人当たり県民所得（万円）", color = NULL,
       caption = "出所：総務省「社会・人口統計体系」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 6. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(regional, "output/27_ageing_income.csv")
ggsave("output/27_ageing_income.png", p, width = 8, height = 6, dpi = 140, bg = "white")
