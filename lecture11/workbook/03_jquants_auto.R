# J-Quantsで自動車3社の株価を取得し、ggplot2で比較します。
# Lecture11/を作業場所にして実行します。JSONの読み込みにjsonliteを使います。
# APIキーはapi_key.txtまたは環境変数JQUANTS_API_KEYから読みます。

library(tidyverse)

companies <- tibble(
  Code = c("72030", "72670", "72010"),
  Name = c("Toyota", "Honda", "Nissan")
)
start_date <- "2025-01-01"
end_date <- "2025-06-30"
out_dir <- "output"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# APIキーを表示せずに読みます。
read_api_key <- function() {
  key <- trimws(Sys.getenv("JQUANTS_API_KEY"))
  if (nzchar(key)) return(key)
  directory <- normalizePath(getwd())
  paths <- Sys.getenv("JQUANTS_API_KEY_FILE")
  for (i in 1:6) {
    paths <- c(paths, file.path(directory, "api_key.txt"))
    directory <- dirname(directory)
  }
  paths <- unique(paths[nzchar(paths) & file.exists(paths)])
  if (!length(paths)) stop("api_key.txtが見つかりません。", call. = FALSE)
  entries <- trimws(readLines(paths[1], warn = FALSE, encoding = "UTF-8"))
  entries <- sub("^\ufeff", "", entries)
  named <- grep("^(export +)?JQUANTS_API_KEY *=", entries, value = TRUE)
  if (length(named)) {
    key <- trimws(sub("^[^=]*=", "", named[1]))
  } else {
    entries <- entries[nzchar(entries) & !startsWith(entries, "#")]
    if (length(entries) != 1) stop("JQUANTS_API_KEYの行を確認できます。", call. = FALSE)
    key <- entries[1]
  }
  key <- gsub("^['\"]|['\"]$", "", key)
  if (!length(key) || !nzchar(key)) stop("APIキーが空です。", call. = FALSE)
  key
}
api_key <- read_api_key()

# V2のGETリクエストです。続きのページがあれば取得します。
# 依頼の間隔を13秒あけ、無料プランの回数制限内で進めます。
last_request <- Sys.time() - 13
request_page <- function(endpoint, params) {
  wait <- 13 - as.numeric(difftime(Sys.time(), last_request, units = "secs"))
  if (wait > 0) Sys.sleep(wait)
  last_request <<- Sys.time()
  query <- paste(paste0(names(params), "=", vapply(params, utils::URLencode,
                 character(1), reserved = TRUE)), collapse = "&")
  con <- url(paste0("https://api.jquants.com/v2", endpoint, "?", query),
             headers = c("x-api-key" = api_key), method = "libcurl")
  on.exit(try(close(con), silent = TRUE))
  jsonlite::fromJSON(con)
}
fetch <- function(endpoint, params) {
  pages <- list()
  repeat {
    body <- request_page(endpoint, params)
    if (!is.data.frame(body$data) || !nrow(body$data)) {
      stop("取得データが空です。銘柄・期間・契約プランを確認できます。", call. = FALSE)
    }
    pages[[length(pages) + 1]] <- body$data
    cursor <- body$pagination_key
    if (is.null(cursor) || !nzchar(cursor)) break
    params$pagination_key <- cursor
  }
  bind_rows(pages)
}

# 銘柄名・業種と、日次株価を順に取得します。
master_list <- price_list <- vector("list", nrow(companies))
for (i in seq_len(nrow(companies))) {
  code <- companies$Code[i]
  master_list[[i]] <- fetch("/equities/master", list(code = code, date = end_date))
  price_list[[i]] <- fetch("/equities/bars/daily",
                          list(code = code, from = start_date, to = end_date))
  message(companies$Name[i], ": ", nrow(price_list[[i]]), " rows")
}
company_check <- bind_rows(master_list) |> select(Code, CoName, S33Nm)
if (!all(company_check$S33Nm == "輸送用機器")) {
  stop("銘柄一覧の業種を確認できます。", call. = FALSE)
}
print(company_check)
auto_prices <- bind_rows(price_list) |>
  select(Date, Code, C, AdjC, Vo) |>
  mutate(Date = as.Date(Date), Code = as.character(Code)) |>
  arrange(Code, Date)
stopifnot(nrow(distinct(auto_prices, Code, Date)) == nrow(auto_prices))

# 1銘柄・1日の表で、3社の調整済み終値がそろう日を残します。
common <- auto_prices |>
  inner_join(companies, by = "Code") |>
  drop_na(AdjC) |>
  group_by(Date) |>
  filter(n() == nrow(companies)) |>
  ungroup() |>
  arrange(Date, Code)
if (!nrow(common)) stop("3社共通の価格がありません。", call. = FALSE)
if (any(common$AdjC <= 0)) stop("価格が0以下の行があります。", call. = FALSE)

indexed <- common |>
  group_by(Code) |>
  mutate(Index = 100 * AdjC / first(AdjC)) |>
  ungroup()

colors <- c(Toyota = "#2266AA", Honda = "#CC5533", Nissan = "#228866")
p_close <- ggplot(indexed, aes(x = Date, y = AdjC, color = Name)) +
  geom_line(linewidth = 0.8) +
  scale_color_manual(values = colors, breaks = companies$Name) +
  labs(title = "Japanese automakers: adjusted closing prices",
       x = "Date", y = "Adjusted close (JPY/share)", color = "Company",
       caption = "Source: J-Quants API V2 | Adjusted close | Jan-Jun 2025") +
  theme_minimal() +
  theme(legend.position = "bottom")
p_index <- p_close + aes(y = Index) +
  geom_hline(yintercept = 100, linetype = "dashed", color = "grey60") +
  labs(title = "Japanese automakers: price performance",
       y = "Index (first common trading day = 100)")
ggsave(file.path(out_dir, "jquants_auto_close.png"), p_close,
       width = 9, height = 5, dpi = 150, bg = "white")
ggsave(file.path(out_dir, "jquants_auto_index.png"), p_index,
       width = 9, height = 5, dpi = 150, bg = "white")
if (interactive()) print(p_index)

write_csv(auto_prices, file.path(out_dir, "jquants_auto_prices.csv"))
write_csv(company_check, file.path(out_dir, "jquants_auto_companies.csv"))
summary_by_code <- indexed |>
  group_by(Code) |>
  summarise(start_date = first(Date), end_date = last(Date), common_days = n(),
            start_close = first(AdjC), end_close = last(AdjC),
            end_index = last(Index), change_pct = end_index - 100,
            .groups = "drop")
comparison <- companies |>
  left_join(summary_by_code, by = "Code") |>
  relocate(Name, Code)
write_csv(comparison, file.path(out_dir, "jquants_auto_comparison.csv"))
print(comparison)
message("2枚の図と確認用の表をoutput/に保存しました。")
