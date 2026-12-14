# 図30 都道府県別の大学等進学率（学校基本調査）
# 作業フォルダは estat_advanced です。入力は fetch/30_university_rate_pref.R で取得したExcelです。

library(tidyverse)

# 1. 男女計の表は、国立・公立・私立の3枚のシートに分かれています。
#    7～53行目が47都道府県で、A列が県名、B列が卒業者数、C列が大学等進学者数です。
national <- readxl::read_excel("data/30_university_rate_pref.xlsx", sheet = "ey0289-1",
                               range = "A7:C53", col_names = c("prefecture", "graduates", "advanced"))
public <- readxl::read_excel("data/30_university_rate_pref.xlsx", sheet = "ey0289-2",
                             range = "A7:C53", col_names = c("prefecture", "graduates", "advanced"))
private <- readxl::read_excel("data/30_university_rate_pref.xlsx", sheet = "ey0289-3",
                              range = "A7:C53", col_names = c("prefecture", "graduates", "advanced"))

# 2. 3枚を縦に重ね、県ごとに合計してから、進学者数を卒業者数で割ります。
tohoku <- c("青森県", "岩手県", "宮城県", "秋田県", "山形県", "福島県")
advance <- bind_rows(national, public, private) |>
  group_by(prefecture) |>
  summarise(graduates = sum(graduates), advanced = sum(advanced), .groups = "drop") |>
  mutate(rate = 100 * advanced / graduates,
         region = if_else(prefecture %in% tohoku, "東北6県", "その他の都道府県"))

# 3. 進学率の順に並べ、東北6県だけ色を変えます。破線は全国の進学率です。
japan_rate <- 100 * sum(advance$advanced) / sum(advance$graduates)
p <- ggplot(advance, aes(x = rate, y = fct_reorder(prefecture, rate), color = region)) +
  geom_vline(xintercept = japan_rate, linetype = "dashed", color = "grey40") +
  geom_point(size = 2.5) +
  scale_color_manual(values = c("東北6県" = "#D55E00", "その他の都道府県" = "#999999")) +
  scale_x_continuous(limits = c(0, NA)) +
  labs(title = "高等学校卒業者の大学等進学率",
       subtitle = "全日制・定時制、2025年3月の卒業者。破線は全国",
       x = "大学等進学率（%）", y = NULL, color = NULL,
       caption = "出所：文部科学省「学校基本調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(arrange(advance, desc(rate)), "output/30_university_rate_pref.csv")
ggsave("output/30_university_rate_pref.png", p, width = 8, height = 9.5, dpi = 140, bg = "white")
