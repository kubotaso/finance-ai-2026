# 図01 水稲の作付面積と収穫量（作物統計調査）
# 作業フォルダは estat_advanced です。入力は fetch/01_rice_crop.R で取得したExcelです。

library(tidyverse)

# 1. 年次の行だけを読みます。9行目が明治16年産、151行目が令和7年産です。
#    A列が年次、B列が作付面積（子実用、ha）、AA列が10a当たり収量（kg）、
#    AB列が収穫量（子実用、t）です。
crop <- readxl::read_excel("data/01_rice_crop.xls", range = "A9:AB151",
                           col_names = paste0("col", 1:28), col_types = "text") |>
  transmute(
    year = as.integer(str_extract(col1, "(?<=\\()[0-9]{4}")),   # 「昭.35(1960)」の西暦です。
    area_man_ha = as.numeric(col2) / 10000,                     # ha を 万ha に直します。
    yield_kg_10a = as.numeric(col27),                           # 10a当たり収量（kg）です。
    harvest_man_t = as.numeric(col28) / 10000                   # t を 万t に直します。
  ) |>
  filter(year >= 1960)

# 2. 2つの系列を縦に並べた形にして、上下2段に分けて描きます。
crop_long <- crop |>
  pivot_longer(c(area_man_ha, harvest_man_t), names_to = "series", values_to = "value") |>
  mutate(series = recode(series,
                         area_man_ha = "作付面積（万ha）",
                         harvest_man_t = "収穫量（万t）"))

p <- ggplot(crop_long, aes(x = year, y = value)) +
  geom_line(color = "#0072B2", linewidth = 0.8) +
  facet_wrap(~series, ncol = 1, scales = "free_y") +
  scale_y_continuous(limits = c(0, NA), labels = scales::label_comma()) +
  labs(title = "水稲の作付面積と収穫量（全国、子実用）",
       x = "年産", y = NULL,
       caption = "出所：農林水産省「作物統計調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 3. 表と図を保存します。
dir.create("output", showWarnings = FALSE)
write_csv(crop, "output/01_rice_crop.csv")
ggsave("output/01_rice_crop.png", p, width = 8, height = 6, dpi = 140, bg = "white")
