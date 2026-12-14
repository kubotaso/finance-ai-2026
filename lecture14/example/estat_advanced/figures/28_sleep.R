# 図28 都道府県別の睡眠時間と95%信頼区間（社会生活基本調査）
# 作業フォルダは estat_advanced です。
# 入力は fetch/28_sleep.R で取得したCSVと、標準誤差率のExcelです。

library(tidyverse)

# 1. 睡眠の総平均時間（1日当たりの分）を読みます。地域コード00000は全国です。
sleep <- read_csv("data/28_sleep.csv", col_types = cols(.default = col_character())) |>
  transmute(code = area_code, prefecture = 地域区分, minutes = as.numeric(value))

# 2. 標準誤差率（%）を読みます。表は10～153行目で、G列が睡眠です。
#    地域ごとに総数・男・女の3行があるので、総数の行だけ使います。
#    地域の列は「04_宮城県」の形なので、先頭2文字から地域コードを作ります。
se <- readxl::read_excel(
  "data/28_sleep_se.xlsx", range = "A10:G153",
  col_names = c("day", "area", "sex", "day_en", "area_en", "sex_en", "se_pct")
) |>
  filter(sex == "0_総数") |>
  transmute(code = paste0(substr(area, 1, 2), "000"), se_pct = as.numeric(se_pct))

# 3. 地域コードで結び、標準誤差（分）と95%信頼区間を求めます。
#    標準誤差＝平均×標準誤差率÷100、95%信頼区間＝平均±1.96×標準誤差 です。
sleep <- sleep |>
  inner_join(se, by = "code") |>
  mutate(
    se_minutes = minutes * se_pct / 100,
    low = minutes - 1.96 * se_minutes,
    high = minutes + 1.96 * se_minutes,
    region = if_else(code %in% sprintf("%02d000", 2:7), "東北6県", "その他の都道府県")
  )

# 全国の平均（破線に使います）と、47都道府県の表に分けます。
japan <- sleep$minutes[sleep$code == "00000"]
prefectures <- filter(sleep, code != "00000")

# 4. 平均の短い順に下から並べ、点に信頼区間の横線を重ねます。
p <- ggplot(prefectures,
            aes(x = minutes, y = fct_reorder(prefecture, minutes), color = region)) +
  geom_vline(xintercept = japan, linetype = "dashed", color = "grey40") +
  geom_linerange(aes(xmin = low, xmax = high), linewidth = 0.6) +
  geom_point(size = 2.2) +
  scale_color_manual(values = c("東北6県" = "#D55E00", "その他の都道府県" = "#999999")) +
  scale_x_continuous(breaks = seq(465, 490, by = 5)) +
  labs(title = "都道府県別の睡眠時間",
       subtitle = "10歳以上、週全体の1日平均、2021年。横線は95%信頼区間、破線は全国平均",
       x = "分／日", y = NULL, color = NULL,
       caption = "出所：総務省「社会生活基本調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        plot.subtitle = element_text(size = 10.5))

# 5. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(sleep, "output/28_sleep.csv")
ggsave("output/28_sleep.png", p, width = 8, height = 9.5, dpi = 140, bg = "white")
