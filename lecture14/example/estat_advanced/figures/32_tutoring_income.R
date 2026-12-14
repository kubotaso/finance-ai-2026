# 図32 世帯の年間収入別の補助学習費（子供の学習費調査）
# 作業フォルダは estat_advanced です。入力は fetch/32_tutoring_income.R で取得したExcelです。

library(tidyverse)

# 世帯の年間収入の6つの段階です。原表のC～H列の順です。
income_groups <- c("400万円未満", "400万～599万円", "600万～799万円",
                   "800万～999万円", "1,000万～1,199万円", "1,200万円以上")

# 1. 学校種ごとに、平均額（千円）の行と、その標準誤差（千円）の行を読みます。
#    公立小学校は25・26行目、公立中学校は39・40行目です。
elementary <- readxl::read_excel("data/32_tutoring_income.xlsx", range = "C25:H26",
                                 col_names = income_groups)
junior_high <- readxl::read_excel("data/32_tutoring_income.xlsx", range = "C39:H40",
                                  col_names = income_groups)

# 2. 1行目を平均、2行目を標準誤差として縦に並べ、千円を万円に直します。
#    95%信頼区間は、平均の前後に標準誤差の1.96倍を取った範囲です。
tutoring <- bind_rows(mutate(elementary, school = "公立小学校", value = c("mean", "se")),
                      mutate(junior_high, school = "公立中学校", value = c("mean", "se"))) |>
  pivot_longer(all_of(income_groups), names_to = "income", values_to = "thousand_yen") |>
  pivot_wider(names_from = value, values_from = thousand_yen) |>
  mutate(income = factor(income, levels = income_groups),
         mean = mean / 10, se = se / 10,
         low = mean - 1.96 * se, high = mean + 1.96 * se)

# 3. 学校種ごとに色を変え、平均を点と線で、95%信頼区間を縦線で描きます。
p <- ggplot(tutoring, aes(x = income, y = mean, color = school, group = school)) +
  geom_line(linewidth = 0.8) +
  geom_errorbar(aes(ymin = low, ymax = high), width = 0.15) +
  geom_point(size = 2) +
  scale_color_manual(values = c("公立小学校" = "#0072B2", "公立中学校" = "#D55E00")) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "世帯の年間収入別の補助学習費",
       subtitle = "学習塾や家庭教師などの費用。子供1人当たり、2023年度。縦線は95%信頼区間",
       x = "世帯の年間収入", y = "万円／年", color = NULL,
       caption = "出所：文部科学省「子供の学習費調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        axis.text.x = element_text(size = 9))

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(tutoring, "output/32_tutoring_income.csv")
ggsave("output/32_tutoring_income.png", p, width = 8, height = 5, dpi = 140, bg = "white")
