# 図22 都道府県別の20～29歳の転入超過数（住民基本台帳人口移動報告）
# 作業フォルダは estat_advanced です。入力は fetch/22_migration_pref.R で取得したCSVです。

library(tidyverse)

# 東北6県の地域コード（02000～07000）です。
tohoku <- sprintf("%02d000", 2:7)

# 1. 20～24歳と25～29歳の転入超過数を、都道府県ごとに合計します。
migration <- read_csv("data/22_migration_pref.csv",
                      col_types = cols(.default = col_character())) |>
  transmute(code = area_code, prefecture = 地域, net = as.numeric(value)) |>
  group_by(code, prefecture) |>
  summarise(net = sum(net), .groups = "drop") |>
  mutate(region = if_else(code %in% tohoku, "東北6県", "その他の都道府県"))

# 2. 転入超過数の順に並べ、東北6県だけ色を変えます。
p <- ggplot(migration, aes(x = net, y = fct_reorder(prefecture, net), fill = region)) +
  geom_col() +
  geom_vline(xintercept = 0, color = "grey40") +
  scale_fill_manual(values = c("東北6県" = "#D55E00", "その他の都道府県" = "#999999")) +
  scale_x_continuous(labels = scales::label_comma()) +
  labs(title = "20～29歳の転入超過数",
       subtitle = "都道府県間の移動、2025年。マイナスは転出超過",
       x = "転入者数－転出者数（人）", y = NULL, fill = NULL,
       caption = "出所：総務省「住民基本台帳人口移動報告」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(arrange(migration, desc(net)), "output/22_migration_pref.csv")
ggsave("output/22_migration_pref.png", p,
       width = 8, height = 9.5, dpi = 140, bg = "white")
