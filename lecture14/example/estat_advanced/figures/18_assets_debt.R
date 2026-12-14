# 図18 世帯主の年齢階級別の貯蓄と負債（全国家計構造調査）
# 作業フォルダは estat_advanced です。入力は fetch/18_assets_debt.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出し、千円を万円に直します。年齢階級は分類コードの順に並べます。
assets <- read_csv("data/18_assets_debt.csv", col_types = cols(.default = col_character())) |>
  transmute(
    age_code = cat05_code,
    age_group = str_remove(世帯主の年齢階級32区分, "（10歳階級2）"),
    item = recode(cat04_code, "2" = "純金融資産", "21" = "貯蓄", "22" = "負債"),
    man_yen = as.numeric(value) / 10
  ) |>
  arrange(age_code) |>
  mutate(age_group = factor(age_group, levels = unique(age_group)))

# 2. 貯蓄は上向き、負債は下向きの棒にします。純金融資産（貯蓄－負債）は点で重ねます。
bars <- assets |>
  filter(item != "純金融資産") |>
  mutate(signed_man_yen = if_else(item == "負債", -man_yen, man_yen))
net <- assets |> filter(item == "純金融資産")

p <- ggplot(bars, aes(x = age_group, y = signed_man_yen)) +
  geom_col(aes(fill = item)) +
  geom_hline(yintercept = 0) +
  geom_point(data = net, aes(y = man_yen, shape = "純金融資産（貯蓄－負債）"), size = 3) +
  scale_fill_manual(values = c("貯蓄" = "#0072B2", "負債" = "#D55E00"),
                    breaks = c("貯蓄", "負債")) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = "世帯主の年齢階級別の貯蓄と負債",
       subtitle = "全国の総世帯、2024年10月末",
       x = "世帯主の年齢（歳）", y = "万円／世帯", fill = NULL, shape = NULL,
       caption = "出所：総務省「2024年全国家計構造調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(pivot_wider(select(assets, -age_code), names_from = item, values_from = man_yen),
          "output/18_assets_debt.csv")
ggsave("output/18_assets_debt.png", p, width = 8, height = 5, dpi = 140, bg = "white")
