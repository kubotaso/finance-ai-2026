# 図16 給与階級別の給与所得者の分布（民間給与実態統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/16_salary_dist.R で取得したCSVです。

library(tidyverse)

salary <- read_csv("data/16_salary_dist.csv", col_types = cols(.default = col_character())) |>
  filter(cat02_code %in% c("1", "2")) |>
  transmute(sex = recode(cat02_code, "1" = "男性", "2" = "女性"),
            class_code = as.integer(cat01_code),
            tab_code,
            value = as.numeric(value))

# 1. 男女別の平均給与（千円）を万円に直します。給与階級15が「計」です。
means <- salary |>
  filter(tab_code == "0180", class_code == 15) |>
  transmute(sex, mean_man_yen = value / 10,
            label = paste0("平均 ", round(mean_man_yen), "万円"))

# 2. 給与階級別の人数に、階級の下限と上限（万円）を付けます。
#    原表は1,000万円まで100万円刻み、その先は500万円刻みです。最後の階級は2,500万円超です。
bounds <- tibble(class_code = 1:14,
                 lower = c(seq(0, 900, by = 100), 1000, 1500, 2000, 2500),
                 upper = c(seq(100, 1000, by = 100), 1500, 2000, 2500, NA))

# 3. 男女それぞれの合計に占める割合を求め、100万円幅当たりの割合に直します。
dist <- salary |>
  filter(tab_code == "0120", class_code <= 14) |>
  left_join(bounds, by = "class_code") |>
  group_by(sex) |>
  mutate(share = 100 * value / sum(value)) |>
  ungroup() |>
  mutate(share_per_100 = share / ((upper - lower) / 100),
         sex = factor(sex, levels = c("男性", "女性")))
means <- means |> mutate(sex = factor(sex, levels = c("男性", "女性")))

# 4. 男女を上下に並べます。棒の高さは100万円幅当たりの割合、縦線は平均給与です。
p <- ggplot(filter(dist, !is.na(upper))) +
  geom_rect(aes(xmin = lower, xmax = upper, ymin = 0, ymax = share_per_100, fill = sex),
            color = "white") +
  geom_vline(data = means, aes(xintercept = mean_man_yen)) +
  geom_text(data = means, aes(x = mean_man_yen + 30, y = 17, label = label),
            hjust = 0, size = 4) +
  facet_wrap(~sex, ncol = 1) +
  scale_fill_manual(values = c("男性" = "#0072B2", "女性" = "#D55E00"), guide = "none") +
  scale_x_continuous(breaks = seq(0, 2500, by = 500), labels = scales::label_comma()) +
  labs(title = "給与階級別の給与所得者の分布",
       subtitle = "1年を通じて勤務した給与所得者、2025年分の給与",
       x = "年間の給与（万円）", y = "男女それぞれに占める割合（%、100万円幅当たり）",
       caption = "出所：国税庁「民間給与実態統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())

# 5. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
dist |>
  transmute(sex, lower, upper, persons = value, share = round(share, 2),
            share_per_100 = round(share_per_100, 2)) |>
  write_csv("output/16_salary_dist.csv")
ggsave("output/16_salary_dist.png", p, width = 8, height = 6.5, dpi = 140, bg = "white")
