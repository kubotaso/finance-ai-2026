# 同じ回帰式で、平日と土日を別々に推定します。retirement_housework フォルダで実行します。
library(data.table)
library(ipumsr)
setDTthreads(4)
x <- readRDS("data/derived/atus.rds")
stopifnot(!anyDuplicated(x$CASEID),all(x$DAY %in% 1:7))
x[,period:=fifelse(DAY %in% c(1,7),"土日","平日")]
xml <- list.files("data/raw/weights","[.]xml$",full.names=TRUE)
stopifnot(length(xml)==1)
wn <- paste0("RWT06_",1:160)
rw <- as.data.table(read_ipums_micro(xml,vars=c("CASEID","WT06",tidyselect::all_of(wn)),
                                     verbose=FALSE,var_attrs=NULL))
idx <- match(x$CASEID,rw$CASEID)
stopifnot(!anyDuplicated(rw$CASEID),!anyNA(idx),all(rw$WT06[idx]==x$WT06))
reps <- as.matrix(rw[idx,..wn])
rm(rw)
fit <- function(i) {
  d <- x[i]
  X <- model.matrix(~ retired + I(ha-63) + I((ha-63)^2) + I(wa-60) + I((wa-60)^2) +
                      factor(YEAR) + factor(DAY),data=d)
  estimate <- function(w) unname(lm.wfit(X,d$合計,w)$coefficients["retired"])
  gap <- estimate(d$WT06)
  employed <- weighted.mean(d$合計-d$retired*gap,d$WT06)
  b <- apply(reps[i,,drop=FALSE],2,estimate)
  se <- sqrt(4/160*sum((b-gap)^2))
  list(diaries=nrow(d),employed=employed,retired=employed+gap,gap=gap,lo=gap-1.96*se,hi=gap+1.96*se)
}
ref <- fread("tables/atus_activity.csv")[activity=="合計"]
total <- x[,fit(.I),by=role]
stopifnot(merge(total,ref,by="role")[,max(abs(c(gap-delta,lo-lower,hi-upper)))]<1e-6)
out <- x[,fit(.I),by=.(role,period)]
stopifnot(sum(out$diaries)==nrow(x))
fwrite(out,"tables/weekdays.csv")
print(out)
# 家事をしなかった日を除いたときに、平均がどのくらい動くかを集計します。
zeros <- x[,.(n=.N,zero=sum(合計==0),all_days=weighted.mean(合計,WT06),
               positive_days=weighted.mean(合計[合計>0],WT06[合計>0])),by=.(role,retired)]
fwrite(zeros,"tables/zero_days.csv")
