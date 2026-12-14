# 図08 1年後の物価の見通し（消費動向調査）
# 作業フォルダは estat_advanced です。入力は fetch/08_price_outlook.R で取得したExcelです。

library(tidyverse)

# 1. 月ごとの行を読みます。7行目が2004年4月、277行目が2026年10月です。
#    A列が年月のコード、P列が「上昇する（5%以上）」、Q列が「上昇する（計）」の回答割合です。
raw <- readxl::read_excel("data/08_price_outlook.xlsx", range = "A7:Q277",
                          col_names = paste0("col", 1:17), col_types = "text")

# 2. 郵送調査になった2013年4月以降を使います。コードの先頭4文字が年、末尾2文字が月です。
outlook <- raw |>
  transmute(
    month = as.Date(paste(substr(col1, 1, 4), substr(col1, 9, 10), "01", sep = "-")),
    up_5_or_more = as.numeric(col16),   # 5%以上上昇すると答えた世帯の割合（%）です。
    up_total = as.numeric(col17)        # 上昇すると答えた世帯の割合の合計（%）です。
  ) |>
  filter(month >= as.Date("2013-04-01"))

# 3. 2つの割合を縦に並べ、線で結びます。
outlook_long <- outlook |>
  pivot_longer(c(up_total, up_5_or_more), names_to = "answer", values_to = "percent") |>
  mutate(answer = recode(answer, up_total = "上昇する（計）",
                         up_5_or_more = "うち5%以上上昇する"))

p <- ggplot(outlook_long, aes(x = month, y = percent, color = answer)) +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = c("上昇する（計）" = "#999999", "うち5%以上上昇する" = "#0072B2"),
                     breaks = c("上昇する（計）", "うち5%以上上昇する")) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(title = "1年後の物価は上がると答えた世帯の割合",
       subtitle = "二人以上の世帯、原数値",
       x = NULL, y = "回答した世帯の割合（%）", color = NULL,
       caption = "出所：内閣府「消費動向調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(outlook, "output/08_price_outlook.csv")
ggsave("output/08_price_outlook.png", p, width = 8, height = 5, dpi = 140, bg = "white")
