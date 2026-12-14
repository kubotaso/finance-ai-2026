# 図05 日本の輸出入額と貿易収支（普通貿易統計）
# 作業フォルダは estat_advanced です。入力は fetch/05_trade.R で取得したCSVです。

library(tidyverse)

# 1. 月別の表を読みます。最初の4行は表題なので飛ばします。文字コードはCP932です。
monthly <- read_csv("data/05_trade.csv", skip = 4,
                    col_names = c("year_month", "exports", "imports"),
                    col_types = cols(.default = col_character()),
                    locale = locale(encoding = "CP932")) |>
  transmute(year = as.integer(substr(year_month, 1, 4)),
            exports = as.numeric(exports),      # 輸出額（千円）です。
            imports = as.numeric(imports))      # 輸入額（千円）です。

# 2. 12か月を足して暦年の額にし、千円を兆円に直します。差額が貿易収支です。
trade <- monthly |>
  filter(year >= 2000, year <= 2025) |>
  summarise(exports = sum(exports) / 1e9, imports = sum(imports) / 1e9, .by = year) |>
  mutate(balance = exports - imports)

# 3. 上段を輸出と輸入の線、下段を貿易収支の棒にします。
panels <- c("輸出額と輸入額（兆円）", "貿易収支（兆円）")
trade_lines <- trade |>
  pivot_longer(c(exports, imports), names_to = "series", values_to = "value") |>
  mutate(series = recode(series, exports = "輸出", imports = "輸入"),
         panel = factor(panels[1], levels = panels))
trade_bars <- trade |>
  transmute(year, value = balance, panel = factor(panels[2], levels = panels))

p <- ggplot(trade_lines, aes(x = year, y = value)) +
  geom_line(aes(color = series), linewidth = 0.8) +
  geom_col(data = trade_bars, fill = "#0072B2", width = 0.8) +
  geom_hline(data = trade_bars, aes(yintercept = 0), color = "grey40") +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = c("輸出" = "#0072B2", "輸入" = "#D55E00"),
                     breaks = c("輸出", "輸入")) +
  labs(title = "日本の輸出入額と貿易収支",
       x = "暦年", y = NULL, color = NULL,
       caption = "出所：財務省「貿易統計」（輸出はFOB、輸入はCIF、確定値）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(trade, "output/05_trade.csv")
ggsave("output/05_trade.png", p, width = 8, height = 6, dpi = 140, bg = "white")
