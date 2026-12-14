# 図06 経常収支の四つの内訳（国際収支統計）
# 作業フォルダは estat_advanced です。入力は fetch/06_bop.R で取得したCSVです。

library(tidyverse)

# 1. 表を読みます。最初の31行は表題と見出しなので飛ばします。文字コードはCP932です。
#    3列目が「2025C.Y.」のような暦年、4列目は半期の行にだけ値が入ります。
raw <- read_csv("data/06_bop.csv", skip = 31, col_names = paste0("col", 1:20),
                col_types = cols(.default = col_character()),
                locale = locale(encoding = "CP932"))

# 2. 暦年の行を選び、経常収支と四つの内訳を取り出します。億円を兆円に直します。
bop <- raw |>
  filter(str_detect(col3, "^[0-9]{4}C\\.Y\\.$"), is.na(col4)) |>
  transmute(
    year = as.integer(substr(col3, 1, 4)),
    経常収支 = parse_number(col5) / 10000,
    貿易 = parse_number(col7) / 10000,
    サービス = parse_number(col10) / 10000,
    第一次所得 = parse_number(col11) / 10000,
    第二次所得 = parse_number(col12) / 10000
  ) |>
  filter(year >= 2015, year <= 2025)

# 3. 四つの内訳を縦に並べ、黒字は上に、赤字は下に積み上げます。点は経常収支です。
items <- c("貿易", "サービス", "第一次所得", "第二次所得")
bop_long <- bop |>
  pivot_longer(all_of(items), names_to = "item", values_to = "trillion_yen") |>
  mutate(item = factor(item, levels = items))

p <- ggplot(bop_long, aes(x = year, y = trillion_yen)) +
  geom_col(aes(fill = item), width = 0.8) +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_point(data = bop, aes(y = 経常収支), size = 2.5) +
  scale_fill_manual(values = c("貿易" = "#0072B2", "サービス" = "#56B4E9",
                               "第一次所得" = "#009E73", "第二次所得" = "#E69F00")) +
  scale_x_continuous(breaks = 2015:2025) +
  labs(title = "経常収支の四つの内訳",
       subtitle = "黒い点は四つを合計した経常収支",
       x = "暦年", y = "兆円", fill = NULL,
       caption = "出所：財務省・日本銀行「国際収支統計」") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(bop, "output/06_bop.csv")
ggsave("output/06_bop.png", p, width = 8, height = 5, dpi = 140, bg = "white")
