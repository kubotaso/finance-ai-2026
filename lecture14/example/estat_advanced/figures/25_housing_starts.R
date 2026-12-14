# 図25 利用関係別の新設住宅着工戸数（建築着工統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/25_housing_starts.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。利用関係別の戸数がそろう1951年以降を使います。
#    内訳のない年の欄は「－」なので、欠測として読みます。
starts <- read_csv("data/25_housing_starts.csv", na = "－",
                   col_types = cols(.default = col_character())) |>
  transmute(
    year = as.integer(substr(time_code, 1, 4)),
    use = recode(利用関係, "計" = "総数"),
    homes = as.numeric(value)
  ) |>
  filter(year >= 1951) |>
  arrange(use, year)

# 2. 総数、持家、貸家、分譲住宅を線で描きます。単位は万戸です。
#    給与住宅（社宅など）は戸数が少ないので、線にはせず数表にだけ残します。
lines <- c("総数", "持家", "貸家", "分譲住宅")
p <- ggplot(filter(starts, use %in% lines),
            aes(x = year, y = homes / 10000, color = factor(use, levels = lines))) +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = c("総数" = "#999999", "持家" = "#0072B2",
                                "貸家" = "#D55E00", "分譲住宅" = "#009E73")) +
  scale_x_continuous(breaks = seq(1950, 2020, by = 10)) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(title = "利用関係別の新設住宅着工戸数",
       subtitle = "全国、暦年、1951～2024年",
       x = NULL, y = "万戸／年", color = NULL,
       caption = "出所：国土交通省「建築着工統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。表は1年を1行にします。
starts_wide <- starts |>
  pivot_wider(names_from = use, values_from = homes) |>
  select(year, 総数, 持家, 貸家, 給与住宅, 分譲住宅) |>
  arrange(year)
dir.create("output", showWarnings = FALSE)
write_csv(starts_wide, "output/25_housing_starts.csv")
ggsave("output/25_housing_starts.png", p, width = 8, height = 5, dpi = 140, bg = "white")
