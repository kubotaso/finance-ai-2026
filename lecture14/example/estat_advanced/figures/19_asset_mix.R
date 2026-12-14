# 図19 世帯主の年齢階級別の金融資産の構成（全国家計構造調査）
# 作業フォルダは estat_advanced です。入力は fetch/19_asset_mix.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出し、千円を万円に直します。年齢階級は分類コードの順に並べます。
mix <- read_csv("data/19_asset_mix.csv", col_types = cols(.default = col_character())) |>
  transmute(
    age_code = cat05_code,
    age_group = str_remove(世帯主の年齢階級32区分, "（10歳階級2）"),
    item = recode(cat04_code, "21" = "合計", "211" = "預貯金", "212" = "生命保険など",
                  "213" = "有価証券", "214" = "その他"),
    man_yen = as.numeric(value) / 10
  ) |>
  arrange(age_code) |>
  mutate(age_group = factor(age_group, levels = unique(age_group)))

# 2. 種類ごとの残高を、同じ年齢階級の金融資産の合計で割ります。
shares <- mix |>
  filter(item != "合計") |>
  left_join(mix |> filter(item == "合計") |> select(age_group, total_man_yen = man_yen),
            by = "age_group") |>
  mutate(share = 100 * man_yen / total_man_yen,
         item = factor(item, levels = c("その他", "有価証券", "生命保険など", "預貯金")))

# 3. 年齢階級ごとに、4種類の割合を積み上げます。
p <- ggplot(shares, aes(x = age_group, y = share, fill = item)) +
  geom_col() +
  scale_fill_manual(values = c("預貯金" = "#0072B2", "生命保険など" = "#009E73",
                               "有価証券" = "#D55E00", "その他" = "#999999"),
                    breaks = c("預貯金", "生命保険など", "有価証券", "その他")) +
  labs(title = "世帯主の年齢階級別の金融資産の構成",
       subtitle = "全国の総世帯、2024年10月末",
       x = "世帯主の年齢（歳）", y = "金融資産残高に占める割合（%）", fill = NULL,
       caption = "出所：総務省「2024年全国家計構造調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(select(shares, -age_code), "output/19_asset_mix.csv")
ggsave("output/19_asset_mix.png", p, width = 8, height = 5, dpi = 140, bg = "white")
