# 図20 出生数・死亡数と自然増減（人口動態調査）
# 作業フォルダは estat_advanced です。入力は fetch/20_births_deaths.R で取得したCSVです。

library(tidyverse)

# 1. 必要な列を取り出します。time_code の先頭4文字が年です。
vital <- read_csv("data/20_births_deaths.csv",
                  col_types = cols(.default = col_character())) |>
  transmute(
    year = as.integer(substr(time_code, 1, 4)),
    item = 人口動態総覧,
    people = as.numeric(value)
  ) |>
  arrange(year)

# 2. 上段に出生数と死亡数、下段に自然増減を置くための列を作ります。単位は万人です。
panels <- c("出生数と死亡数", "自然増減（出生数－死亡数）")
vital_plot <- vital |>
  mutate(
    man = people / 10000,
    panel = factor(if_else(item == "自然増減数", panels[2], panels[1]), levels = panels)
  )

# 1966年（丙午）に添える文字です。上段にだけ表示します。
note <- tibble(year = 1966, man = 108, label = "1966年\n（丙午）",
               panel = factor(panels[1], levels = panels))

# 3. 上段は折れ線、下段は0からの縦棒で描きます。
p <- ggplot(vital_plot, aes(x = year, y = man)) +
  geom_line(data = filter(vital_plot, item != "自然増減数"),
            aes(color = item), linewidth = 0.8) +
  geom_linerange(data = filter(vital_plot, item == "自然増減数"),
                 aes(ymin = 0, ymax = man), color = "#0072B2", linewidth = 2.2) +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_text(data = note, aes(label = label), size = 3.3, lineheight = 0.9) +
  facet_wrap(~panel, ncol = 1, scales = "free_y") +
  scale_color_manual(values = c("出生数" = "#0072B2", "死亡数" = "#D55E00")) +
  scale_x_continuous(breaks = seq(1950, 2020, by = 10)) +
  labs(title = "出生数・死亡数と自然増減",
       subtitle = "日本における日本人、1947～2024年",
       x = NULL, y = "万人", color = NULL,
       caption = "出所：厚生労働省「人口動態調査」（e-Stat）") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

# 4. 表と図を保存します。表は1年を1行にします。
vital_wide <- vital |> pivot_wider(names_from = item, values_from = people)
dir.create("output", showWarnings = FALSE)
write_csv(vital_wide, "output/20_births_deaths.csv")
ggsave("output/20_births_deaths.png", p, width = 8, height = 7, dpi = 140, bg = "white")
