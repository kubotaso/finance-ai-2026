# 同じ年、同じ夫年齢、同じ妻の就業区分で、夫が働き続けた組の平均変化と比べます。
library(data.table)
p <- readRDS("data/derived/psid.rds")
stopifnot(!anyDuplicated(p,by=c("couple","year")))
# すでに引退と答えた回がある夫婦は、その後の比較対象から外します。
p <- p[order(couple,year)]
p[,prior:=shift(cumsum(he %in% 4L),fill=0L),by=couple]
pre <- p[he %in% 1:2 & !is.na(we),.(couple,year=year+2,h0=hh,w0=wh,w_work=we %in% 1:2)]
post <- p[prior==0L & ha %in% 55:70 & he %in% c(1,2,4) & !is.na(we),
          .(couple,year,ha,w_work=we %in% 1:2,retired=he==4,h1=hh,w1=wh)]
z <- merge(pre,post,by=c("couple","year","w_work"))
z <- z[complete.cases(z)]
z[, ':='(husband=h1-h0,wife=w1-w0,total=(h1+w1)-(h0+w0))]
treat <- z[retired==TRUE]
ctrl <- z[retired==FALSE]
main <- fread("tables/psid_changes.csv")[retiree=="夫" & sample=="main"]
stopifnot(nrow(treat)==main$n[1],!anyDuplicated(treat$couple),
          max(abs(colMeans(treat[,.(husband,wife,total)])-main$delta[1:3]))<1e-9)
keys <- c("year","ha","w_work")
a <- ctrl[,.(c_husband=mean(husband),c_wife=mean(wife),c_total=mean(total),records=.N),by=keys]
matched <- merge(treat,a,by=keys)
stopifnot(nrow(matched)>0,!anyDuplicated(matched$couple))
used <- ctrl[unique(matched[,..keys]),on=keys,nomatch=NULL]
# 引退した夫婦1組に対し、対応する比較群の平均を1つ割り当てます。
res <- rbindlist(lapply(c("husband","wife","total"),function(v) {
  t_change <- mean(matched[[v]])
  c_change <- mean(matched[[paste0("c_",v)]])
  data.table(outcome=v,all_retired=nrow(treat),matched=nrow(matched),control_pairs=uniqueN(used$couple),
             control_intervals=nrow(used),cells=uniqueN(matched,by=keys),
             retired_change=t_change,employed_change=c_change,difference=t_change-c_change)
}))
stopifnot(abs(res$difference[1]+res$difference[2]-res$difference[3])<1e-10)
fwrite(res,"tables/compare_psid.csv")
print(res)
