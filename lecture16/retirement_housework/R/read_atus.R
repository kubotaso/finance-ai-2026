library(data.table)
library(ipumsr)
setDTthreads(4)
ddi_path <- function(i) {
  f <- list.files(file.path("data/raw",i),pattern="[.]xml$",full.names=TRUE)
  stopifnot(length(f)==1)
  f
}
read_micro <- function(i, vars=NULL) {
  as.data.table(read_ipums_micro(ddi_path(i), vars=if (is.null(vars)) tidyselect::everything() else tidyselect::all_of(vars),
                                 verbose=FALSE, var_attrs=NULL))
}
roster <- read_micro("roster")
diary <- read_micro("diary",c("YEAR","CASEID","ACTIVITY","DURATION"))
r <- roster[RELATE==10]
s <- roster[RELATE==20,.(CASEID,YEAR,sp_age=AGE,sp_sex=SEX,sp_cps=EMPSTAT_CPS8)]
stopifnot(!anyDuplicated(r$CASEID),!anyDuplicated(s$CASEID),all(r$WT06>0),
          setequal(unique(r$YEAR),setdiff(2003:2025,2020)))
minutes <- diary[,.(mins=sum(DURATION)),by=.(CASEID,YEAR)]
stopifnot(nrow(minutes)==nrow(r),all(minutes$mins==1440),all(diary$DURATION>=0),
          nrow(merge(r,minutes,by=c("YEAR","CASEID")))==nrow(r))
# ATUSの活動分類の大分類02と07を、重複しない7項目に分けます。
categories <- c("料理・後片付け","掃除","洗濯・裁縫","修理・手入れ","庭仕事","買い物","その他の家事")
code <- function(v) {
  g <- v %/% 100
  fcase(g==202,1L, v %in% c(20101,20401),2L,v %in% c(20102,20103),3L,
        g %in% c(203,204,207,208),4L,g==205,5L,v %/% 10000==7,6L,
        v %/% 10000==2 & !v %in% c(20903,20904),7L,default=NA_integer_)
}
dd <- read_ipums_ddi(ddi_path("diary"))
v <- as.data.table(dd$var_info$val_labels[[which(dd$var_info$var_name=="ACTIVITY")]])
v <- v[val %in% unique(diary$ACTIVITY) & !is.na(code(val))]
fwrite(v[,.(activity=sprintf("%06d",val),label=lbl,group=categories[code(val)])],"tables/atus_codes.csv")
diary[,group:=code(ACTIVITY)]
a <- dcast(diary[!is.na(group)], CASEID ~ group, value.var="DURATION", fun.aggregate=sum,fill=0)
setnames(a,as.character(1:7),categories)
hrs <- merge(r,a,by="CASEID",all.x=TRUE)
for (j in categories) set(hrs, which(is.na(hrs[[j]])),j,0)
hrs[,合計:=rowSums(.SD),.SDcols=categories]
hrs[,買い物を除く:=合計-買い物]
hrs[,日常の家事:=`料理・後片付け`+掃除+`洗濯・裁縫`]
check <- diary[,.(total=sum(DURATION*(ACTIVITY %/% 10000 %in% c(2,7) & !ACTIVITY %in% c(20903,20904))),
                   travel=sum(DURATION*(ACTIVITY %/% 100==1802))),by=CASEID]
stopifnot(all(hrs$合計==check$total[match(hrs$CASEID,check$CASEID)]))
hrs[,travel:=check$travel[match(CASEID,check$CASEID)]]
annual <- hrs[,.(diaries=.N,household_hours=weighted.mean(買い物を除く,WT06)/60,
                 bls_hours=weighted.mean(買い物を除く+travel,WT06)/60),by=YEAR]
annual <- merge(annual,minutes[,.(minutes_min=min(mins),minutes_max=max(mins)),by=YEAR],by="YEAR")
annual <- merge(annual,diary[,.(activities=.N),by=YEAR],by="YEAR")
fwrite(annual,"tables/atus_diaries.csv")
x <- merge(hrs[SPOUSEPRES==1],s,by=c("CASEID","YEAR"))
x <- x[SEX+sp_sex==3 & AGE %in% 18:85 & sp_age %in% 18:85]
x[,`:=`(ha=fifelse(SEX==1,AGE,sp_age),wa=fifelse(SEX==2,AGE,sp_age),
       he=fifelse(SEX==1,EMPSTAT_CPS8,sp_cps),we=fifelse(SEX==2,EMPSTAT_CPS8,sp_cps),
       role=fifelse(SEX==1,"夫","妻"))]
x <- x[ha %in% 55:70 & he %in% c(1,2,5) & we %in% 3:7]
x[,retired:=as.integer(he==5)]
stopifnot(!anyDuplicated(x$CASEID))
fwrite(x[,.(diaries=.N,husband_age=weighted.mean(ha,WT06),wife_age=weighted.mean(wa,WT06),
           total=weighted.mean(合計,WT06)),by=.(role,retired)][order(role,retired)],"tables/atus_sample.csv")
saveRDS(x,"data/derived/atus.rds")
print(annual[order(YEAR)])
print(fread("tables/atus_sample.csv"))
