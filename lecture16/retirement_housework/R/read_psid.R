library(data.table)
library(stringr)
# 同じ年の世帯票と個人票だけを面接番号で結合します。
base <- Sys.getenv("PSID_DIR", "data/raw/psid")
zips <- list.files(base, pattern = "^(fam|ind)[0-9]{4}er[.]zip$", full.names = TRUE,
                   recursive = TRUE, ignore.case = TRUE)
names(zips) <- tolower(tools::file_path_sans_ext(basename(zips)))
stopifnot(!anyDuplicated(names(zips)))
fy <- as.integer(substr(grep("^fam", names(zips), value = TRUE), 4, 7))
iy <- as.integer(substr(grep("^ind", names(zips), value = TRUE), 4, 7))
if (!length(iy) || !length(fy)) stop("PSID_DIR に世帯票と通年個人票のZIPが必要です。")
last <- min(max(fy),max(iy))
waves <- seq(1997, last, 2)
stopifnot(last >= 2019, all(waves %in% fy))
# 付属する Stata の infix 定義から、必要な変数の桁だけを読み取ります。
read_zip <- function(stem, select) {
  z <- zips[[stem]]
  files <- unzip(z, list = TRUE)$Name
  member <- function(ext) {
    f <- files[tolower(basename(files)) == paste0(stem, ".", ext)]
    stopifnot(length(f) == 1)
    f
  }
  read_member <- function(f) {
    con <- unz(z, f, open = "r")
    on.exit(close(con))
    readLines(con, warn = FALSE, encoding = "bytes")
  }
  dict <- read_member(member("do"))
  Encoding(dict) <- "latin1"
  coord <- str_match_all(paste(dict, collapse = "\n"), "(ER[0-9]+[A-Z]?)\\s+([0-9]+)\\s*-\\s*([0-9]+)")[[1]]
  labels <- str_match(dict, 'label variable\\s+(ER[0-9]+[A-Z]?)\\s+"([^"]+)"')
  lab <- setNames(trimws(labels[,3]), labels[,2])
  lab <- lab[!is.na(names(lab))]
  vars <- select(lab)
  stopifnot(!anyNA(vars), all(vars %in% names(lab)), !anyDuplicated(vars))
  idx <- match(vars, coord[,2])
  stopifnot(!anyNA(idx))
  txt <- read_member(member("txt"))
  x <- as.data.table(lapply(idx, function(j) as.numeric(substr(txt, as.integer(coord[j,3]), as.integer(coord[j,4])))))
  setnames(x, names(vars))
  list(x = x, map = data.table(file = stem, name = names(vars), code = vars, label = unname(lab[vars]),
                               start = coord[idx,3], end = coord[idx,4]))
}
indvars <- function(lab) {
  ids <- c(house68 = "ER30001", person68 = "ER30002", sex = "ER32000")
  for (y in waves) {
    k <- names(lab)[lab == paste(y, "INTERVIEW NUMBER")]
    stopifnot(length(k) == 1)
    v <- paste0("ER", as.integer(sub("ER","",k)) + 0:3)
    v[4] <- names(lab)[grepl(paste0("^AGE OF INDIVIDUAL +",substr(y,3,4),"$"),lab)]
    stopifnot(grepl("SEQUENCE",lab[v[2]]),grepl("RELATION",lab[v[3]]),grepl("AGE OF INDIVIDUAL",lab[v[4]]))
    ids <- c(ids, setNames(v, paste0(c("fid","sq","rel","age"),y)))
  }
  ids
}
famvars <- function(lab) {
  key <- function(pattern) {
    v <- names(lab)[grepl(pattern, lab)]
    if (length(v)!=1) stop(paste(pattern, paste(v,collapse=" ")))
    v
  }
  c(fid = key("^[0-9]{4} (FAMILY INTERVIEW [(]ID[)] NUMBER|INTERVIEW #)$"),
    he = key("^(B1 1ST MENTION|BC1 EMPLOYMENT STATUS-1ST MENTION)$"),
    we = key("^(D1A? 1ST MENTION|DE1 EMPLOYMENT STATUS-1ST MENTION)$"),
    hh = key("^F[13]A? HOUSEWORK (HOURS|HRS)-(HEAD|REFERENCE PERSON|RP)$"),
    wh = key("^F[12]A? HOUSEWORK (HOURS|HRS)-(WIFE|SPOUSE|SP)$"))
}
ind <- read_zip(paste0("ind",max(iy),"er"), indvars)
ii <- ind$x
ii[, pid := house68*1000 + person68]
stopifnot(!anyDuplicated(ii$pid))
fam <- lapply(waves, function(y) read_zip(paste0("fam",y,"er"), famvars))
fwrite(rbindlist(c(list(ind$map),lapply(fam, function(f) f$map))),"tables/psid_dictionary.csv")
p <- rbindlist(lapply(seq_along(waves),function(k) {
  y <- waves[k]
  ids <- ii[,c("pid","sex",paste0(c("fid","sq","rel","age"),y)),with=FALSE]
  setnames(ids,c("pid","sex","fid","sq","rel","age"))
  h <- ids[fid>0 & sq==1 & rel==10 & sex==1,.(fid,hid=pid,ha=age)]
  w <- ids[fid>0 & sq %in% 1:20 & rel==20 & sex==2,.(fid,wid=pid,wa=age)]
  f <- fam[[k]]$x
  stopifnot(!anyDuplicated(h$fid),!anyDuplicated(w$fid),!anyDuplicated(f$fid),
            all(h$fid %in% f$fid),all(w$fid %in% f$fid))
  x <- merge(merge(h,w,by="fid"),f,by="fid")
  x[, year:=y]
  x
}))
stopifnot(!anyDuplicated(p[,.(hid,year)]),!anyDuplicated(p[,.(wid,year)]))
p[, couple:=.GRP, by=.(hid,wid)]
setorder(p,couple,year)
fwrite(p[,.(marriages=.N, valid_hours=sum(between(hh,0,112)&between(wh,0,112)),
            husband_retired=sum(he==4),wife_retired=sum(we==4)),by=year][order(year)],"tables/psid_waves.csv")
p[!between(hh,0,112),hh:=NA_real_]
p[!between(wh,0,112),wh:=NA_real_]
p[!he %in% 1:8,he:=NA_real_]
p[!we %in% 1:8,we:=NA_real_]
saveRDS(p,"data/derived/psid.rds")
print(fread("tables/psid_waves.csv"))
