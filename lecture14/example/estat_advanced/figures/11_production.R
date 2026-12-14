# 図11 鉱工業の生産指数と在庫指数（鉱工業指数）
# 作業フォルダは estat_advanced です。入力は fetch/11_production.R で取得した4つのCSVです。

library(tidyverse)

# 1. 2020年基準（2018年1月～）の生産と在庫を読みます。6桁の年月が入った行だけを使います。
base_2020 <- bind_rows(
  read_csv("data/11_production_seisan_2020.csv",
           col_types = cols(.default = col_character())) |> mutate(series = "生産"),
  read_csv("data/11_production_zaiko_2020.csv",
           col_types = cols(.default = col_character())) |> mutate(series = "在庫")
) |>
  transmute(series,
            ym = str_extract(統計項目A_2020_Match, "[0-9]{6}"),
            index = as.numeric(value)) |>
  filter(!is.na(ym))

# 2. 2010年基準（2008年1月～2018年9月）の生産と在庫を読みます。
base_2010 <- bind_rows(
  read_csv("data/11_production_seisan_2010.csv",
           col_types = cols(.default = col_character())) |> mutate(series = "生産"),
  read_csv("data/11_production_zaiko_2010.csv",
           col_types = cols(.default = col_character())) |> mutate(series = "在庫")
) |>
  transmute(series,
            ym = str_extract(統計項目A, "[0-9]{6}"),
            index_2010 = as.numeric(value)) |>
  filter(!is.na(ym))

# 3. 両方の基準がそろう2018年1～9月の平均の比を求めます。
#    2017年以前の指数にこの比を掛けると、2020年＝100の水準につながります。
link <- inner_join(base_2020, base_2010, by = c("series", "ym")) |>
  group_by(series) |>
  summarise(ratio = mean(index) / mean(index_2010))

older <- base_2010 |>
  filter(ym < "201801") |>
  left_join(link, by = "series") |>
  transmute(series, ym, index = index_2010 * ratio)

industry <- bind_rows(older, base_2020) |>
  mutate(month = as.Date(paste0(ym, "01"), format = "%Y%m%d")) |>
  arrange(series, month)

# 4. 生産と在庫の色を変えて、月ごとの指数を線で結びます。
p <- ggplot(industry, aes(x = month, y = index, color = series)) +
  geom_line(linewidth = 0.7) +
  scale_color_manual(values = c("生産" = "#0072B2", "在庫" = "#E69F00"),
                     breaks = c("生産", "在庫")) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(title = "鉱工業の生産と在庫",
       subtitle = "全国、季節調整済指数。2017年以前は2010年基準の指数を接続",
       x = NULL, y = "指数（2020年＝100）", color = NULL,
       caption = "出所：経済産業省「鉱工業指数」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 5. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(transmute(industry, series, month, index = round(index, 1)),
          "output/11_production.csv")
ggsave("output/11_production.png", p, width = 8, height = 5, dpi = 140, bg = "white")
