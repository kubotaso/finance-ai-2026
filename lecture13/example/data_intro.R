# 第13回　飲食店の売上と持続化給付金
# sales.csv を置いた作業フォルダで実行します。金額の単位は千円です。
library(tidyverse)

sales <- read_csv("sales.csv", show_col_types = FALSE)
print(head(sales, 4))

# 4月の売上が前年同月比で50%以上60%未満減った企業から、各群でID順に3社ずつ。
six <- sales |>
  filter(
    firm_id %in% c(100013, 100021, 100032, 100002, 100022, 100029),
    ym >= "2020-01"
  )
print(nrow(six))
write_csv(six, "sales_six.csv", na = "")

# 3.1〜3.3　同じ48行から8月の横断面、1社の時系列、6社のパネルを作ります。
august <- six |> filter(ym == "2020-08")
print(august)
one_firm <- six |> filter(firm_id == 100013)
print(one_firm)

sales_wide <- six |>
  pivot_wider(
    id_cols = c(firm_id, received_ym),
    names_from = ym,
    values_from = sales_ledger,
    names_sort = TRUE
  ) |>
  relocate(received_ym, .after = last_col())
print(head(sales_wide, 3))
write_csv(sales_wide, "sales_wide.csv", na = "")

sales_long <- sales_wide |>
  pivot_longer(
    cols = starts_with("2020-"),
    names_to = "ym",
    values_to = "sales_ledger"
  ) |>
  relocate(received_ym, .after = last_col())
print(head(sales_long, 8))
write_csv(sales_long, "sales_long.csv", na = "")
stopifnot(identical(sales_long, as_tibble(six)))

# 3.4　月の集計、企業の集計、売上規模別の集計
monthly_summary <- sales_long |>
  group_by(ym) |>
  summarise(
    firms = n(),
    total_sales = sum(sales_ledger),
    mean_sales = mean(sales_ledger),
    .groups = "drop"
  )
print(monthly_summary)
write_csv(monthly_summary, "monthly_summary.csv")

annual <- sales |>
  filter(ym < "2020-01") |>
  group_by(firm_id, received_ym) |>
  summarise(sales_man = sum(sales_ledger) / 10, .groups = "drop") |>
  mutate(may = received_ym %in% "2020-05")

annual |>
  summarise(firms = n(), may_firms = sum(may), may_pct = 100 * mean(may)) |>
  print()

# 区切りの金額は万円です。
breaks_man <- c(0, 300, 1000, 3000, 10000, 30000, 100000, 1000000, Inf)
band_labels <- c(
  "300万円未満", "300万円以上1,000万円未満",
  "1,000万円以上3,000万円未満", "3,000万円以上1億円未満",
  "1億円以上3億円未満", "3億円以上10億円未満",
  "10億円以上100億円未満", "100億円以上"
)

bands <- annual |>
  mutate(band = cut(sales_man, breaks_man, labels = band_labels, right = FALSE)) |>
  group_by(band, .drop = FALSE) |>
  summarise(
    firms = n(),
    total_sales_oku = sum(sales_man) / 10000,
    mean_sales_man = if (n() > 0) mean(sales_man) else NA_real_,
    may_firms = sum(may),
    .groups = "drop"
  )
print(bands)
write_excel_csv(bands, "sales_bands.csv", na = "")

# 図の共通設定
colors <- c("5月着金" = "#006780", "受給記録なし" = "#B34716")
plot_font <- switch(Sys.info()[["sysname"]],
                    Darwin = "Hiragino Sans", Windows = "Yu Gothic", "sans")
figure_theme <- theme_minimal(base_size = 13, base_family = plot_font) +
  theme(
    text = element_text(colour = "#172F3C"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(colour = "#DEE5E9"),
    legend.position = "top",
    legend.title = element_blank(),
    legend.key.width = grid::unit(1.3, "cm"),
    strip.text = element_text(size = 12, face = "bold"),
    plot.title = element_text(face = "bold", size = 15),
    plot.margin = margin(12, 16, 10, 10)
  )
months_axis <- scale_x_discrete(labels = paste0(1:8, "月"))
sales_axis <- scale_y_continuous(limits = c(0, NA), labels = scales::label_comma())
may_line <- geom_vline(xintercept = 5, linetype = "dotted", colour = "#657580")

cross_section <- august |>
  mutate(receipt = if_else(is.na(received_ym), "受給記録なし", "5月着金")) |>
  ggplot(aes(factor(firm_id, levels = firm_id), sales_ledger, fill = receipt)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = scales::comma(sales_ledger)), vjust = -0.55, size = 4) +
  scale_fill_manual(values = colors) +
  scale_y_continuous(labels = scales::label_comma(), expand = expansion(mult = c(0, 0.12))) +
  labs(title = "2020年8月の売上", x = "企業ID", y = "売上（千円）") +
  figure_theme

time_series <- ggplot(one_firm, aes(ym, sales_ledger, group = 1)) +
  may_line +
  geom_line(colour = colors[1], linewidth = 1.05) +
  geom_point(colour = colors[1], size = 2.8) +
  geom_text(aes(label = scales::comma(sales_ledger), vjust = if_else(ym == "2020-04", 1.9, -1)), size = 3.7) +
  annotate("text", x = 5.15, y = 5350, label = "5月に着金", hjust = 0, family = plot_font) +
  months_axis +
  scale_y_continuous(limits = c(0, 6650), labels = scales::label_comma()) +
  labs(title = "企業100013の月別売上", x = "2020年", y = "売上（千円）") +
  figure_theme

panel <- six |>
  mutate(
    receipt = if_else(is.na(received_ym), "受給記録なし", "5月着金"),
    label = fct_inorder(paste(firm_id, receipt, sep = "　"))
  ) |>
  ggplot(aes(ym, sales_ledger, group = firm_id, colour = receipt)) +
  may_line +
  geom_line(linewidth = 0.95) +
  geom_point(size = 2.1) +
  facet_wrap(vars(label), nrow = 2) +
  scale_colour_manual(values = colors, guide = "none") +
  scale_x_discrete(breaks = sprintf("2020-%02d", c(1, 4, 5, 8)), labels = c("1月", "4月", "5月", "8月")) +
  sales_axis +
  labs(title = "同じ6社の月別売上", x = "2020年", y = "売上（千円）") +
  figure_theme

# 3.5　売上指数は1月＝100、売上減少率は前年同月比です。
sales_2020 <- sales |>
  arrange(firm_id, ym) |>
  group_by(firm_id) |>
  mutate(
    sales_index = 100 * sales_ledger / sales_ledger[ym == "2020-01"],
    decline = 100 - 100 * sales_ledger / lag(sales_ledger, 12),
    april_decline = decline[ym == "2020-04"]
  ) |>
  ungroup() |>
  filter(ym >= "2020-01")

stopifnot(!anyDuplicated(sales_2020[c("firm_id", "ym")]),
          all(is.finite(sales_2020$sales_index)), all(is.finite(sales_2020$april_decline)),
          all(sales_2020$sales_index[sales_2020$ym == "2020-01"] == 100))

# （1）（2）5月着金と受給記録なしの企業を追い、4月から8月の変化を比べます。
by_receipt <- sales_2020 |>
  filter(received_ym == "2020-05" | is.na(received_ym)) |>
  mutate(receipt = if_else(is.na(received_ym), "受給記録なし", "5月着金")) |>
  group_by(receipt, ym) |>
  summarise(firms = n(), mean_index = mean(sales_index), .groups = "drop")
print(by_receipt, n = Inf)

# （3）受給の有無にかかわらず、4月の売上減少率で境目の左右に分けます。
rd_firms <- sales_2020 |>
  filter(april_decline >= 45, april_decline < 55) |>
  group_by(firm_id, received_ym, april_decline) |>
  summarise(
    recovery = sales_index[ym == "2020-08"] - sales_index[ym == "2020-04"],
    .groups = "drop"
  ) |>
  mutate(
    x = april_decline - 50,
    side = if_else(x < 0, "50%未満", "50%以上"),
    may = received_ym %in% "2020-05"
  )

by_cutoff <- rd_firms |>
  group_by(side) |>
  summarise(
    firms = n(),
    may_pct = 100 * coef(lm(may ~ x))[1],
    recovery_at_50 = coef(lm(recovery ~ x))[1],
    .groups = "drop"
  )
print(by_cutoff)

# 差の差は、2組それぞれの8月と4月の平均指数の差から計算します。
did_plot <- function(data, sample_label) {
  recovery <- data |>
    group_by(receipt) |>
    summarise(
      firms = first(firms),
      change = mean_index[ym == "2020-08"] - mean_index[ym == "2020-04"],
      .groups = "drop"
    )
  paid <- recovery$change[recovery$receipt == "5月着金"]
  unpaid <- recovery$change[recovery$receipt == "受給記録なし"]
  legend_labels <- with(recovery, setNames(
    paste0(receipt, "（", scales::comma(firms, accuracy = 1), "社）"), receipt
  ))
  note <- sprintf(
    "4月から8月の変化　　5月着金 %+.2fポイント　　受給記録なし %+.2fポイント　　差の差 %+.2fポイント",
    paid, unpaid, paid - unpaid
  )

  ggplot(data, aes(ym, mean_index, group = receipt, colour = receipt, linetype = receipt)) +
    geom_vline(xintercept = 4.5, linetype = "dotted", colour = "#657580") +
    geom_hline(yintercept = 100, colour = "#94A4AD") +
    geom_line(linewidth = 0.95) +
    geom_point(aes(shape = receipt), size = 2.7, stroke = 1) +
    scale_colour_manual(values = colors, labels = legend_labels) +
    scale_linetype_manual(values = c("5月着金" = "solid", "受給記録なし" = "32"),
                          labels = legend_labels) +
    scale_shape_manual(values = c("5月着金" = 16, "受給記録なし" = 2),
                       labels = legend_labels) +
    months_axis +
    scale_y_continuous(breaks = seq(40, 100, 10)) +
    coord_cartesian(ylim = c(40, 102)) +
    labs(title = paste("売上指数の推移", sample_label, sep = "　"), x = "2020年",
         y = "平均売上指数（2020年1月＝100）", caption = note) +
    figure_theme +
    theme(plot.caption = element_text(hjust = 0.5, size = 10.5, margin = margin(t = 10)),
          plot.caption.position = "plot")
}

# RDDの図。点は1ポイント幅の区間平均、回帰直線は企業ごとの値から求めます。
rd_points <- rd_firms |>
  group_by(side, bin = floor(april_decline)) |>
  summarise(
    april_decline = mean(april_decline),
    recovery = mean(recovery),
    .groups = "drop"
  )

left <- by_cutoff$recovery_at_50[by_cutoff$side == "50%未満"]
right <- by_cutoff$recovery_at_50[by_cutoff$side == "50%以上"]
rd_colors <- c("50%未満" = "#426B86", "50%以上" = "#704796")

# 左右とも50%まで直線を延ばし、境目での高さを比べます。
rd_line <- function(label, from, to) {
  geom_smooth(
    data = filter(rd_firms, side == label),
    method = "lm", formula = y ~ x, xseq = seq(from, to, length.out = 101),
    se = TRUE, level = 0.95, linewidth = 1, alpha = 0.13
  )
}

rd_plot <- ggplot(rd_points, aes(april_decline, recovery, colour = side, fill = side)) +
  geom_vline(xintercept = 50, colour = "#657580", linetype = "dashed") +
  rd_line("50%未満", 45, 50) +
  rd_line("50%以上", 50, 55) +
  geom_point(shape = 21, size = 3.4, stroke = 0.8, colour = "white") +
  scale_colour_manual(values = rd_colors) +
  scale_fill_manual(values = rd_colors) +
  scale_x_continuous(breaks = 45:55, expand = expansion(mult = 0.02)) +
  scale_y_continuous(breaks = seq(28, 40, 2)) +
  coord_cartesian(ylim = c(29, 39)) +
  labs(
    title = "売上減少率50%の境目で比べる売上の回復幅",
    subtitle = "点は1ポイント刻みの平均、直線は企業ごとのデータから推定した回帰直線です。",
    x = "4月の売上減少率（前年同月比、%）",
    y = "4月から8月の回復幅（ポイント）",
    caption = sprintf(
      "50%%での推定値　　左側 %.2fポイント　　右側 %.2fポイント　　差 %+.2fポイント",
      left, right, right - left
    )
  ) +
  figure_theme +
  theme(legend.position = "none",
        plot.subtitle = element_text(size = 10.5, margin = margin(t = 4, b = 10)),
        plot.caption = element_text(hjust = 0.5, size = 10.5, margin = margin(t = 10)),
        plot.caption.position = "plot")

ggsave("cross_section.png", cross_section, width = 7.6, height = 3.8, dpi = 160, bg = "white")
ggsave("time_series.png", time_series, width = 7.6, height = 3.8, dpi = 160, bg = "white")
ggsave("panel.png", panel, width = 9.4, height = 5, dpi = 160, bg = "white")
ggsave("recovery_monthly.png", did_plot(by_receipt, "比較対象の全企業"),
       width = 8.8, height = 4.9, dpi = 160, bg = "white")
ggsave("recovery_cutoff.png", rd_plot, width = 8.8, height = 4.9, dpi = 160, bg = "white")
