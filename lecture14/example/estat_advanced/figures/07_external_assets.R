# 図07 年末の対外資産・負債と対外純資産（本邦対外資産負債残高）
# 作業フォルダは estat_advanced です。入力は fetch/07_external_assets.R で取得したExcelです。

library(tidyverse)

# 1. 年末ごとの行を読みます。9行目が1996年末、38行目が2025年末です。
#    B列が年、C列が資産残高、D～H列が資産の内訳、I列が負債残高、N列が対外純資産です。
raw <- readxl::read_excel("data/07_external_assets.xls", range = "B9:N38",
                          col_names = paste0("col", 1:13), col_types = "text")

# 2. 使う列を取り出し、10億円を兆円に直します。
external <- raw |>
  transmute(
    year = as.integer(str_extract(col1, "[0-9]{4}")),   # 「End of 2025」の西暦です。
    assets = as.numeric(col2) / 1000,                   # 対外資産です。
    direct = as.numeric(col3) / 1000,                   # うち直接投資です。
    portfolio = as.numeric(col4) / 1000,                # うち証券投資です。
    reserves = as.numeric(col7) / 1000,                 # うち外貨準備です。
    liabilities = as.numeric(col8) / 1000,              # 対外負債です。
    net = as.numeric(col13) / 1000                      # 対外純資産です。
  ) |>
  filter(year >= 2000)

# 3. 上段を資産と負債の線、下段を純資産の線にします。
panels <- c("対外資産と対外負債（兆円）", "対外純資産（兆円）")
external_long <- external |>
  pivot_longer(c(assets, liabilities, net), names_to = "series", values_to = "trillion_yen") |>
  mutate(series = recode(series, assets = "対外資産", liabilities = "対外負債",
                         net = "対外純資産"),
         panel = if_else(series == "対外純資産", panels[2], panels[1]),
         panel = factor(panel, levels = panels))

p <- ggplot(external_long, aes(x = year, y = trillion_yen, color = series)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.5) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = c("対外資産" = "#0072B2", "対外負債" = "#D55E00",
                                "対外純資産" = "#009E73"),
                     breaks = c("対外資産", "対外負債", "対外純資産")) +
  scale_y_continuous(limits = c(0, NA), labels = scales::label_comma()) +
  labs(title = "日本の対外資産・負債と対外純資産",
       x = "年末", y = NULL, color = NULL,
       caption = "出所：財務省・日本銀行「本邦対外資産負債残高」") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(external, "output/07_external_assets.csv")
ggsave("output/07_external_assets.png", p, width = 8, height = 6, dpi = 140, bg = "white")
