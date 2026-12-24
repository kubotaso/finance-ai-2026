library(data.table)
library(ipumsr)
setDTthreads(4)
x <- readRDS("data/derived/atus.rds")
allvars <- c(unique(fread("tables/atus_codes.csv")$group),"合計","買い物を除く","日常の家事")
vars <- c("料理・後片付け","掃除","洗濯・裁縫","修理・手入れ","庭仕事","買い物","その他の家事",
          "合計","買い物を除く","日常の家事")
stopifnot(setequal(allvars,vars))
wnames <- paste0("RWT06_",1:160)
dd <- dir("data/raw/weights","[.]xml$",full.names=TRUE)
stopifnot(length(dd)==1)
rw <- as.data.table(read_ipums_micro(dd,vars=c("CASEID","YEAR","WT06",tidyselect::all_of(wnames)),
                                   verbose=FALSE,var_attrs=NULL))
stopifnot(!anyDuplicated(rw$CASEID),nrow(rw)==sum(fread("tables/atus_diaries.csv")$diaries))
idx <- match(x$CASEID,rw$CASEID)
stopifnot(!anyNA(idx),all(x$YEAR==rw$YEAR[idx]),all(x$WT06==rw$WT06[idx]))
wts <- as.matrix(rw[idx,c("WT06",wnames),with=FALSE])
rm(rw)
stopifnot(all(is.finite(wts)),all(wts>=0),all(colSums(wts)>0))
# 共通の年齢、年、曜日の分布にそろえ、夫の引退ダミーの係数を求めます。
estimate <- function(ix,replicates=TRUE) {
  d <- x[ix]
  y <- as.matrix(d[,..vars])
  X <- model.matrix(~ retired + I(ha-63) + I((ha-63)^2) + I(wa-60) + I((wa-60)^2) +
                      factor(YEAR) + factor(DAY), data=d)
  W <- wts[ix, ,drop=FALSE]
  fit <- function(w) {
    b <- lm.wfit(X,y,w)$coefficients
    stopifnot(all(is.finite(b)))
    b["retired",]
  }
  diff <- fit(W[,1])
  raw <- function(g) colSums(y[d$retired==g,,drop=FALSE]*d$WT06[d$retired==g])/sum(d$WT06[d$retired==g])
  zero <- colSums(y*d$WT06)/sum(d$WT06) - weighted.mean(d$retired,d$WT06)*diff
  se <- if (replicates) {
    reps <- apply(W[,-1],2,fit)
    sqrt((4/160)*rowSums((reps-diff)^2))
  } else rep(NA_real_,length(diff))
  stopifnot(abs(sum(diff[1:7])-diff[8])<1e-7)
  data.table(role=d$role[1],activity=vars,employed_n=sum(!d$retired),retired_n=sum(d$retired),
             raw_employed=raw(0),raw_retired=raw(1),employed=zero,retired=zero+diff,delta=diff,
             se=se,lower=diff-1.96*se,upper=diff+1.96*se)
}
compare <- function(s,replicates=FALSE) rbindlist(lapply(c("夫","妻"),function(k) estimate(which(x$role==k & s),replicates)))
main <- compare(rep(TRUE,nrow(x)),TRUE)
fwrite(main,"tables/atus_activity.csv")
print(main[,.(role,activity,employed,retired,delta,lower,upper)])
