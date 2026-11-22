# 日次株価に、同じ会社・同じ月の架空の売上高を付けます。
# workbook のファイルを置いた Lecture11 を作業ディレクトリにします。
library(tidyverse)

prices <- read_csv("data/prices.csv",
                   col_types = cols(Date = col_date(), Code = col_character()))
dates <- as.Date(c("2024-08-01", "2024-08-05", "2024-09-02"))
daily <- prices |>
  filter(Code %in% c("01110", "03330"), Date %in% dates) |>
  select(Code, Date, C) |>
  mutate(Month = format(Date, "%Y-%m"))

monthly <- read_csv("data/monthly_sales.csv",
                    col_types = cols(Code = col_character(), Month = col_character(),
                                     Sales_million_yen = col_double())) |>
  mutate(monthly_row = TRUE)

# 結合前の2表を、本文と同じ列順・日付順で表示します。
print(daily |> arrange(Date, Code) |> select(Date, Code, Month, C))
print(monthly)

keys <- c("Code", "Month")
stopifnot(nrow(distinct(monthly, Code, Month)) == nrow(monthly))
joined <- daily |>
  left_join(monthly, by = keys) |>
  arrange(Date, Code)
joined |> select(Date, Code, Month, C, Sales_million_yen, monthly_row) |> print()

# 月次表にも行がある組だけを残すと、9月の Auto A が外れます。
matched <- daily |> inner_join(monthly, by = keys)
print(c(daily = nrow(daily), left_join = nrow(joined), inner_join = nrow(matched)))
