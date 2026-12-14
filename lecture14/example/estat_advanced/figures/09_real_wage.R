# 図09 名目賃金と実質賃金の水準（毎月勤労統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/09_real_wage.R で保存したCSVです。

library(tidyverse)

# 1. 公表された前年比（%）の行を取り出します。現金給与総額、事業所規模5人以上、年平均です。
growth <- read_csv("data/09_real_wage.csv", col_types = cols(.default = col_character())) |>
  filter(種別 != "指数") |>
  transmute(year = as.integer(年),
            nominal_rate = as.numeric(現金給与総額),                    # 名目賃金の前年比です。
            real_rate = as.numeric(`実質賃金指数（現金給与総額）`)) |>  # 実質賃金の前年比です。
  arrange(year)

# 2. 1990年を100として、前年比を1991年から順に掛け合わせます。
#    cumprod() は、先頭からその行までの積を返します。
wage <- tibble(year = 1990L, nominal_rate = 0, real_rate = 0) |>
  bind_rows(growth) |>
  mutate(nominal = 100 * cumprod(1 + nominal_rate / 100),
         real = 100 * cumprod(1 + real_rate / 100))

# 3. 名目と実質を縦に並べ、線で結びます。
wage_long <- wage |>
  pivot_longer(c(nominal, real), names_to = "series", values_to = "level") |>
  mutate(series = recode(series, nominal = "名目賃金", real = "実質賃金"))

p <- ggplot(wage_long, aes(x = year, y = level, color = series)) +
  geom_hline(yintercept = 100, color = "grey40") +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = c("名目賃金" = "#999999", "実質賃金" = "#0072B2")) +
  labs(title = "名目賃金と実質賃金の水準",
       subtitle = "現金給与総額、事業所規模5人以上。公表前年比をつないだ指数",
       x = NULL, y = "1990年＝100", color = NULL,
       caption = "出所：厚生労働省「毎月勤労統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(wage, "output/09_real_wage.csv")
ggsave("output/09_real_wage.png", p, width = 8, height = 5, dpi = 140, bg = "white")
