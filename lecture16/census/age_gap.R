# 2011年の国勢調査。夫婦を1組1行にし、年齢差の分布と就業の組み合わせを集計します。
library(ipumsr)
library(data.table)
setDTthreads(4)
dir.create("tables",showWarnings=FALSE)
xml <- list.files("data/age_gap","[.]xml$",full.names=TRUE)
stopifnot(length(xml)==1)
x <- as.data.table(read_ipums_micro(xml,verbose=FALSE,var_attrs=NULL))
stopifnot(!anyDuplicated(x,by=c("SAMPLE","SERIAL","PERNUM")),all(x$YEAR==2011),
          setequal(x$SAMPLE,c(372201101,620201101,348201101)))
countries <- c("348"="ハンガリー","620"="ポルトガル","372"="アイルランド")
x[,country:=countries[as.character(COUNTRY)]]
stopifnot(!anyNA(x$country))
w <- x[SEX==2 & SPLOC>0,.(country,SAMPLE,SERIAL,fid=PERNUM,mid=SPLOC,wa=AGE,
                             we=EMPSTAT,wm=MARST,wt=PERWT)]
m <- x[SEX==1 & SPLOC>0,.(SAMPLE,SERIAL,mid=PERNUM,fid=SPLOC,ha=AGE,
                             he=EMPSTAT,hm=MARST)]
# 同じ世帯の中で双方の番号が一致する組を残します。
pairs <- merge(w,m,by=c("SAMPLE","SERIAL","fid","mid"))
stopifnot(!anyDuplicated(pairs,by=c("SAMPLE","SERIAL","fid")),
          !anyDuplicated(pairs,by=c("SAMPLE","SERIAL","mid")))
married <- pairs[hm==2 & wm==2]
p <- married[ha %in% 18:84 & wa %in% 18:84]
stopifnot(all(is.finite(p$wt)),all(p$wt>0),all(p[,uniqueN(wt),by=country]$V1==1))
p[,gap:=ha-wa]
p[,band:=fcase(gap>=10,"夫が10歳以上年上",gap>=3,"夫が3〜9歳年上",
              gap>= -2,"0〜2歳差",gap>= -9,"妻が3〜9歳年上",default="妻が10歳以上年上")]
p[,known:=we %in% 1:3 & he %in% 1:3]
p[,pairage:=(ha+wa)/2]
# 記述統計は各国内で重みが一定です。国をプールせず国別に計算します。
flow <- Reduce(function(a,b) merge(a,b,by="country"),list(
  x[,.(persons=.N,households=uniqueN(SERIAL)),by=country],
  pairs[,.(linked=.N),by=country],married[,.(married=.N),by=country],
  p[,.(eligible=.N,weight=unique(wt),known=sum(known),excluded=sum(!known)),by=country]))
fwrite(flow,"tables/gap_flow.csv")
freq <- p[,.(n=.N,husband10=sum(gap>=10),wife10=sum(gap<= -10),gap10=sum(abs(gap)>=10),
              husband10_pct=100*weighted.mean(gap>=10,wt),
              wife10_pct=100*weighted.mean(gap<= -10,wt),
              gap10_pct=100*weighted.mean(abs(gap)>=10,wt),
              gap5_pct=100*weighted.mean(abs(gap)>=5,wt),
              gap15_pct=100*weighted.mean(abs(gap)>=15,wt)),by=country]
fwrite(freq,"tables/gap_frequency.csv")
# 差が1なら夫が1歳年上です。両端は15歳以上をまとめます。
hist <- p[,.(n=.N),by=.(country,years=pmin(pmax(gap,-15L),15L))]
hist[,pct:=100*n/sum(n),by=country]
fwrite(hist[order(country,years)],"tables/gap_distribution.csv")
# 二人の就業状態が分かる組で、四つのパターンが全組を覆うことを確認します。
patterns <- function(d) {
  ans <- d[,.(pairs=.N,n=sum(known),unknown=sum(!known),husband_age=mean(ha[known]),wife_age=mean(wa[known]),
          both=sum(known & he==1 & we==1),husband=sum(known & he==1 & we!=1),
          wife=sum(known & he!=1 & we==1),neither=sum(known & he!=1 & we!=1)),by=.(country,band)]
  stopifnot(all(ans$both+ans$husband+ans$wife+ans$neither==ans$n),all(ans$n>0))
  for (j in c("both","husband","wife","neither")) ans[,(paste0(j,"_pct")):=100*get(j)/n]
  ans[,share:=100*pairs/sum(pairs),by=country]
  ans[]
}
main <- patterns(p)
byage <- patterns(p[pairage>=55 & pairage<60])
fwrite(main,"tables/employment.csv")
fwrite(byage,"tables/employment_55_59.csv")
fwrite(patterns(p[pairage>=40 & pairage<45]),"tables/employment_40_44.csv")
stopifnot(sum(main$pairs)==nrow(p),sum(main$n)==sum(p$known),all(freq$gap10==freq$husband10+freq$wife10))
# 同じ閾値について、年齢差の向きによらず10歳以上の組も集計します。
coarse <- copy(p)
coarse[,band:=fcase(abs(gap)>=10,"10歳以上",abs(gap)>=3,"3〜9歳",default="0〜2歳差")]
fwrite(patterns(coarse),"tables/employment_absolute.csv")
print(flow)
print(freq)
for(tab in list(main,byage)) print(tab[,.(country,band,n,both_pct,husband_pct,wife_pct,neither_pct)][order(country,band)],digits=3)
