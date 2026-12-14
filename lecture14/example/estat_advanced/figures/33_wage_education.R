# 図33 学歴・年齢階級別の所定内給与額（賃金構造基本統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/33_wage_education.R で取得したExcelです。

library(tidyverse)

# 1. シート「第３表」から、20～24歳から65～69歳までの10階級を読みます。
#    男性は22～31行目、女性は36～45行目です。「-」は該当する値がないことを表します。
men <- readxl::read_excel("data/33_wage_education.xlsx", sheet = "第３表",
                          range = "C22:Q31", col_names = FALSE, col_types = "text", na = "-")
women <- readxl::read_excel("data/33_wage_education.xlsx", sheet = "第３表",
                            range = "C36:Q45", col_names = FALSE, col_types = "text", na = "-")

# 2. 年齢階級に半角のラベルを付け、3つの学歴の賃金（千円）を取り出します。
#    3列目（E列）が高校、12列目（N列）が大学、15列目（Q列）が大学院です。
age_labels <- c("20～24", "25～29", "30～34", "35～39", "40～44",
                "45～49", "50～54", "55～59", "60～64", "65～69")
wage <- bind_rows(mutate(men, sex = "男性", age = age_labels),
                  mutate(women, sex = "女性", age = age_labels)) |>
  transmute(sex, age,
            高校 = as.numeric(`...3`),
            大学 = as.numeric(`...12`),
            大学院 = as.numeric(`...15`)) |>
  pivot_longer(c(高校, 大学, 大学院), names_to = "education", values_to = "thousand_yen") |>
  mutate(age = factor(age, levels = age_labels),
         sex = factor(sex, levels = c("男性", "女性")),
         education = factor(education, levels = c("高校", "大学", "大学院")))

# 3. 学歴ごとに色を変え、男女を左右に並べます。
p <- ggplot(wage, aes(x = age, y = thousand_yen, color = education, group = education)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  facet_wrap(~sex) +
  scale_color_manual(values = c("高校" = "#999999", "大学" = "#0072B2", "大学院" = "#009E73")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "学歴・年齢階級別の所定内給与額",
       subtitle = "一般労働者、常用労働者10人以上の民営事業所、2025年6月分",
       x = "年齢（歳）", y = "千円／月", color = NULL,
       caption = "出所：厚生労働省「2025年賃金構造基本統計調査」") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        axis.text.x = element_text(angle = 45, hjust = 1))

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(wage, "output/33_wage_education.csv")
ggsave("output/33_wage_education.png", p, width = 8, height = 5, dpi = 140, bg = "white")
