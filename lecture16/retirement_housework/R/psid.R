library(data.table)
p <- readRDS("data/derived/psid.rds")
stopifnot(all(diff(sort(unique(p$year)))==2))
result <- function(person) {
  z <- copy(p)
  if (person=="夫") z[,`:=`(status=he,age=ha,other=we)] else z[,`:=`(status=we,age=wa,other=he)]
  z[, employed:=fifelse(is.na(other),NA,other %in% 1:2)]
  # 同じ夫婦で最初に「引退」と回答した回を特定し、直前の調査を照合します。
  first <- z[status==4, .(event=min(year)), by=couple]
  z <- merge(z,first,by="couple")
  z[,t:=year-event]
  ids <- z[t==0 & age %in% 55:70,couple]
  lastwork <- z[t== -2 & status %in% 1:2 & couple %in% ids,couple]
  pair <- z[couple %in% lastwork & t %in% c(-2,0)]
  observed <- pair[,.(ok=all(complete.cases(hh,wh)), stable=all(!is.na(employed)) && uniqueN(employed)==1),by=couple]
  raw <- observed[ok==TRUE,couple]
  main <- observed[ok & stable,couple]
  stopifnot(length(main)>0)
  eventrows <- z[couple %in% main & t %in% seq(-4,4,2)]
  balanced <- eventrows[,.(ok=.N==5 && all(complete.cases(hh,wh,employed)) && uniqueN(employed)==1),by=couple][ok==TRUE,couple]
  plotset <- eventrows[couple %in% balanced]
  long <- plotset[,.(couples=.N,husband=mean(hh),wife=mean(wh),total=mean(hh+wh),
                      retired_pct=100*mean(status==4,na.rm=TRUE)),by=t][order(t)]
  stopifnot(nrow(long)==5, all(long$couples==length(balanced)))
  cases <- list(main=main, nonworking=pair[t==0 & couple %in% main & employed==FALSE,couple],
                working=pair[t==0 & couple %in% main & employed==TRUE,couple],
                all=raw, balanced=balanced, unchanged_question=pair[t==0 & couple %in% main & year!=2017,couple],
                retired_next=z[t==2 & couple %in% main & status==4,couple])
  changes <- rbindlist(lapply(names(cases),function(nm) {
    x <- pair[couple %in% cases[[nm]]][order(couple,t)]
    stopifnot(nrow(x)==2*length(cases[[nm]]), identical(x[t== -2,couple],x[t==0,couple]))
    x[,`:=`(total=hh+wh,gap=wh-hh)]
    out <- rbindlist(lapply(c("hh","wh","total","gap"),function(key) {
      a <- x[t== -2][[key]]
      b <- x[t==0][[key]]
      dif <- b-a
      margin <- qt(.975,length(dif)-1)*sd(dif)/sqrt(length(dif))
      data.table(sample=nm,measure=key,n=length(a),before=mean(a),after=mean(b),delta=mean(dif),
                 lower=mean(dif)-margin,upper=mean(dif)+margin,
                 increase=mean(dif>0),equal=mean(dif==0),decrease=mean(dif<0))
    }))
    stopifnot(abs(sum(out$delta[1:2])-out$delta[3])<1e-9)
    out
  }))
  flow <- data.table(step=c("first_retired","age55_70","previously_working","hours_both","partner_stable","five_waves"),
                     n=c(nrow(first),length(ids),length(lastwork),length(raw),length(main),length(balanced)))
  diff2 <- pair[couple %in% main][order(couple,t),.(dh=diff(hh),dw=diff(wh)),by=couple]
  direction <- function(v) fifelse(v>0,"増加",fifelse(v==0,"同じ","減少"))
  joint <- diff2[,.(n=.N),by=.(husband=direction(dh),wife=direction(dw))]
  joint[,pct:=100*n/sum(n)]
  stopifnot(sum(joint$n)==length(main))
  list(changes=changes,profile=long,flow=flow,joint=joint)
}
out <- lapply(c("夫","妻"), result)
for (k in names(out[[1]])) {
  tmp <- rbindlist(lapply(1:2,function(i) cbind(retiree=c("夫","妻")[i], out[[i]][[k]])))
  fwrite(tmp,paste0("tables/psid_",k,".csv"))
}
print(fread("tables/psid_changes.csv")[sample %in% c("main","balanced","nonworking","working"),1:9])
print(fread("tables/psid_profile.csv"))
