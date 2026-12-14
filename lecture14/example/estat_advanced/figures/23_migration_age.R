# 図23 宮城県と東京都の年齢階級別の転入超過数（住民基本台帳人口移動報告）
# 作業フォルダは estat_advanced です。入力は fetch/23_migration_age.R で取得したCSVです。

library(tidyverse)

# 1. 地域・年齢階級ごとに、転入者数・転出者数・転入超過数を横に並べます。
#    全国の行では、転入者数が都道府県の境を越えて移動した人数です。
migration <- read_csv("data/23_migration_age.csv",
                      col_types = cols(.default = col_character())) |>
  transmute(
    prefecture = factor(地域, levels = c("全国", "宮城県", "東京都")),
    age_code = cat01_code,
    age = 年齢,
    item = recode(tab_code, "02" = "inflow", "03" = "outflow", "04" = "net"),
    people = as.numeric(value)
  ) |>
  pivot_wider(names_from = item, values_from = people) |>
  # 0～4歳から順に並べます。総数（000）は先頭、90歳以上（402）は最後にします。
  arrange(prefecture, age_code == "402", age_code) |>
  mutate(age = fct_inorder(age),
         direction = if_else(net >= 0, "転入超過", "転出超過"))

# 2. 宮城県と東京都の年齢階級別の転入超過数を棒で描きます。
#    横軸の目盛りは県ごとに変えます。全国の行と、年齢の総数の行は図に使いません。
p <- ggplot(filter(migration, prefecture != "全国", age != "総数"),
            aes(x = net, y = age, fill = direction)) +
  geom_col() +
  geom_vline(xintercept = 0, color = "grey40") +
  facet_wrap(~prefecture, scales = "free_x") +
  scale_fill_manual(values = c("転入超過" = "#0072B2", "転出超過" = "#D55E00")) +
  scale_x_continuous(labels = scales::label_comma()) +
  labs(title = "年齢階級別の転入超過数",
       subtitle = "都道府県間の移動、2025年。横軸の目盛りは県ごとに異なります",
       x = "転入者数－転出者数（人）", y = NULL, fill = NULL,
       caption = "出所：総務省「住民基本台帳人口移動報告」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        plot.margin = margin(6, 24, 6, 6))

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(migration, "output/23_migration_age.csv")
ggsave("output/23_migration_age.png", p, width = 8, height = 6, dpi = 140, bg = "white")
