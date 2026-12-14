# 図15 男女・年齢階級別の所定内給与額（賃金構造基本統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/15_wage_age.R で取得したExcelです。

library(tidyverse)

# 1. 概況の第2表から、20～24歳から65～69歳までの10行を読みます。
#    B列が年齢階級、F列が男性、I列が女性の所定内給与額（千円）です。
sheet <- readxl::read_excel("data/15_wage_age.xlsx", sheet = "第２表",
                            range = "B8:I17", col_names = FALSE)

# 2. 年齢階級に半角のラベルを付け、男女を縦に並べます。
age_labels <- c("20～24", "25～29", "30～34", "35～39", "40～44",
                "45～49", "50～54", "55～59", "60～64", "65～69")
wage <- tibble(age_group = factor(age_labels, levels = age_labels),
               男性 = as.numeric(sheet[[5]]),
               女性 = as.numeric(sheet[[8]])) |>
  mutate(ratio = 100 * 女性 / 男性)
wage_long <- wage |>
  pivot_longer(c(男性, 女性), names_to = "sex", values_to = "thousand_yen")

# 3. 男女で色を変えて、年齢階級別の給与額を線で結びます。
p <- ggplot(wage_long, aes(x = age_group, y = thousand_yen, color = sex, group = sex)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2) +
  scale_color_manual(values = c("男性" = "#0072B2", "女性" = "#D55E00"),
                     breaks = c("男性", "女性")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "男女・年齢階級別の所定内給与額",
       subtitle = "一般労働者、常用労働者10人以上の民営事業所、2025年6月分",
       x = "年齢（歳）", y = "千円／月", color = NULL,
       caption = "出所：厚生労働省「2025年賃金構造基本統計調査」") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。ratio は女性の給与額を男性の給与額で割った比率（%）です。
dir.create("output", showWarnings = FALSE)
write_csv(wage, "output/15_wage_age.csv")
ggsave("output/15_wage_age.png", p, width = 8, height = 5, dpi = 140, bg = "white")
