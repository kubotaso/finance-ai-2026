# 図17 世帯所得の分布（国民生活基礎調査）
# 作業フォルダは estat_advanced です。入力は fetch/17_income_dist.R で取得したCSVです。

library(tidyverse)

income <- read_csv("data/17_income_dist.csv", col_types = cols(.default = col_character()))

# 1. 世帯類型別の平均と中央値（万円）を表にします。所得金額階級110が「総数」です。
summary_table <- income |>
  filter(tab_code %in% c("2760", "2950"), cat02_code == "110") |>
  transmute(type = str_remove(世帯類型_103, "（再掲）"),
            item = recode(tab_code, "2760" = "mean", "2950" = "median"),
            man_yen = as.numeric(value)) |>
  pivot_wider(names_from = item, values_from = man_yen)
mean_income <- summary_table |> filter(type == "総数") |> pull(mean)
median_income <- summary_table |> filter(type == "総数") |> pull(median)

# 2. 全世帯（世帯類型100）の相対度数分布を取り出し、階級の下限と上限（万円）を付けます。
#    原表は1,000万円まで50万円刻み、その先は100万円、300万円、500万円の幅です。
classes <- income |>
  filter(tab_code == "2735", cat01_code == "100", cat02_code != "110") |>
  arrange(cat02_code) |>
  transmute(share = as.numeric(value),
            lower = c(seq(0, 950, by = 50), 1000, 1100, 1200, 1500, 2000),
            upper = c(seq(50, 1000, by = 50), 1100, 1200, 1500, 2000, NA))

# 3. 1,200万円未満は100万円刻みにまとめます。幅の広い階級は、100万円幅当たりの割合に直します。
top_share <- classes |> filter(lower == 2000) |> pull(share)
bins <- classes |>
  filter(lower < 2000) |>
  mutate(bin_lower = if_else(lower < 1200, floor(lower / 100) * 100, lower)) |>
  group_by(bin_lower) |>
  summarise(share = round(sum(share), 1), upper = max(upper)) |>
  mutate(share_per_100 = share / ((upper - bin_lower) / 100))

# 4. 横軸を所得金額、棒の高さを100万円幅当たりの世帯の割合にします。
p <- ggplot(bins) +
  geom_rect(aes(xmin = bin_lower, xmax = upper, ymin = 0, ymax = share_per_100),
            fill = "#0072B2", color = "white") +
  geom_vline(xintercept = median_income, linetype = "dashed") +
  geom_vline(xintercept = mean_income) +
  annotate("text", x = median_income - 15, y = 16, hjust = 1, size = 4,
           label = paste0("中央値 ", median_income, "万円")) +
  annotate("text", x = mean_income + 15, y = 16, hjust = 0, size = 4,
           label = paste0("平均 ", mean_income, "万円")) +
  annotate("text", x = 2000, y = 3, hjust = 1, size = 4,
           label = paste0("2,000万円以上は", top_share, "%")) +
  scale_x_continuous(breaks = seq(0, 2000, by = 200), labels = scales::label_comma()) +
  labs(title = "世帯所得の分布",
       subtitle = "全世帯、2023年1～12月の所得（2024年調査）",
       x = "所得金額（万円）", y = "世帯の割合（%、100万円幅当たり）",
       caption = "出所：厚生労働省「2024年国民生活基礎調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())

# 5. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(bins, "output/17_income_dist.csv")
write_csv(summary_table, "output/17_income_dist_summary.csv")
ggsave("output/17_income_dist.png", p, width = 8, height = 5, dpi = 140, bg = "white")
