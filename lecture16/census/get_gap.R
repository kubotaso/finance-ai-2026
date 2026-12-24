# census フォルダで実行します。比較用に婚姻区分も取得します。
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
options(timeout=1200)
out <- "data/age_gap"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
samples <- c("ie2011a","pt2011a","hu2011a")
spec <- define_extract_micro(
  collection="ipumsi",description="Finance 15. Spousal age gaps and employment, 2011 censuses",
  samples=samples,
  variables=c("COUNTRY","YEAR","SAMPLE","SERIAL","PERNUM","SPLOC","AGE","SEX","MARST","EMPSTAT","PERWT"))
save_extract_as_json(spec,"age_gap.json",overwrite=TRUE)
request_file <- file.path(out,"request.txt")
size_file <- file.path(out,"size.txt")
if (!file.exists(request_file)) {
  stopifnot(all(samples %in% get_sample_info("ipumsi")$name))
  req <- submit_extract(spec)
  writeLines(as.character(req$number),request_file)
}
id <- readLines(request_file)
valid <- function(n) {
  path <- list.files(out,"[.]dat.gz$",full.names=TRUE)
  length(path)==1 && file.size(path)==n && length(list.files(out,"[.]xml$"))==1
}
if (!file.exists(size_file) || !valid(as.numeric(readLines(size_file)))) {
  request <- wait_for_extract(c("ipumsi",id),max_delay_seconds=25)
  bytes <- request$download_links$data$bytes
  if (!valid(bytes)) download_extract(request,download_dir=out,overwrite=TRUE,progress=FALSE)
  stopifnot(valid(bytes))
  writeLines(as.character(bytes),size_file)
}
message("IPUMS International ",id," を確認しました。")
