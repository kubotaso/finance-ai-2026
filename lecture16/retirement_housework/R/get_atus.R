library(ipumsr)
# 金融論/Lecture16 の教材では、作業フォルダの2階層上にキーがあります。
key_file <- "../../ipums_api_key.txt"
if (!file.exists(key_file)) key_file <- path.expand("~/Documents/金融論/ipums_api_key.txt")
if (file.exists(key_file)) {
  key <- trimws(readLines(key_file, n = 1L, warn = FALSE))
  if (length(key) != 1L || !nzchar(key)) stop("ipums_api_key.txt の1行目が空です。")
  Sys.setenv(IPUMS_API_KEY = key)
  rm(key)
}
options(timeout = 1200)
years <- setdiff(2003:2025, 2020)
samps <- paste0("at", years)
defs <- list(
  weights = define_extract_micro("atus", "Lecture 15. Replicate weights for married respondents",
    samples = samps, variables = c("WT06", "RWT06")),
  roster = define_extract_micro("atus", "Lecture 15. Married couples and CPS work status",
    samples = samps, variables = c("AGE", "SEX", "EMPSTAT_CPS8", "RELATE", "DAY",
                                  "SPOUSEPRES", "EMPSTAT", "SPEMPSTAT", "WT06"),
    sample_members = "include_household_members"),
  diary = define_extract_micro("atus", "Lecture 15. Housework by diary activity",
    samples = samps, variables = c("ACTIVITY", "DURATION"), rectangular_on = "A")
)
for (i in names(defs)) {
  d <- file.path("data/raw", i)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  save_extract_as_json(defs[[i]], paste0("src/", i, ".json"), overwrite = TRUE)
  idfile <- file.path(d, "request.txt")
  if (!file.exists(idfile)) {
    stopifnot(all(samps %in% get_sample_info("atus")$name))
    x <- submit_extract(defs[[i]])
    writeLines(as.character(x$number), idfile)
    message(i, " ", x$number)
  }
}
for (i in names(defs)) {
  d <- file.path("data/raw", i)
  id <- as.integer(readLines(file.path(d, "request.txt")))
  flag <- file.path(d, "complete.txt")
  valid <- function(n) {
    dat <- list.files(d, pattern = "[.]dat.gz$",full.names = TRUE)
    length(dat)==1 && file.size(dat)==n && length(list.files(d, pattern = "[.]xml$"))==1
  }
  if (file.exists(flag) && valid(as.numeric(readLines(flag)))) next
  x <- wait_for_extract(c("atus", id), max_delay_seconds = 30)
  bytes <- x$download_links$data$bytes
  if (!valid(bytes)) download_extract(x, download_dir = d, overwrite = TRUE, progress = FALSE)
  stopifnot(valid(bytes))
  writeLines(as.character(bytes),flag)
  message(Sys.time(), " ", i, " ", id, " complete")
}
