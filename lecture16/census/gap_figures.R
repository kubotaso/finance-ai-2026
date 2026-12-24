# 配布用の集計表から2枚の図を作ります。
library(ggplot2)
library(data.table)
font <- if (Sys.info()[["sysname"]]=="Darwin") "Hiragino Sans" else "sans"
ink <- "#17233c"
navy <- "#255682"
red <- "#B23B2E"
green <- "#007360"
countries <- c("ハンガリー","アイルランド","ポルトガル")
style <- theme_minimal(base_family=font,base_size=15)+
  theme(text=element_text(colour=ink),axis.text=element_text(colour=ink),
        panel.grid.minor=element_blank(),panel.grid.major.x=element_blank(),
        strip.text=element_text(size=16,colour=ink,face="bold"),
        panel.spacing=grid::unit(1,"lines"),legend.position="top",legend.title=element_blank(),
        legend.margin=margin(0,0,0,0),axis.title.x=element_text(margin=margin(t=8)),
        plot.margin=margin(6,10,8,6))
save_fig <- function(name,plot,h) {
  dir.create("figures",showWarnings=FALSE)
  ggsave(paste0("figures/",name,".png"),plot=plot,width=11,height=h,dpi=190,
         device=ragg::agg_png,bg="white")
}
x <- fread("tables/gap_distribution.csv")
x[,country:=factor(country,levels=countries)]
x[,status:=factor(fcase(years<= -10,"妻が10歳以上年上",years>=10,"夫が10歳以上年上",
                         default="年齢差が10歳未満"),
                    levels=c("妻が10歳以上年上","年齢差が10歳未満","夫が10歳以上年上"))]
g <- ggplot(x,aes(years,pct,fill=status))+style+facet_wrap(~country,nrow=1)+
  geom_vline(xintercept=c(-9.5,9.5),linetype="dashed",colour="#97A4B3",linewidth=.4)+
  geom_col(width=.86)+scale_fill_manual(values=c(green,navy,red))+
  scale_y_continuous(breaks=c(0,5,10,15),limits=c(0,15),expand=expansion(mult=c(0,.04)))+
  scale_x_continuous(breaks=seq(-15,15,5),labels=c("≤−15","−10","−5","0","5","10","≥15"),
                     expand=expansion(add=.9))+
  theme(axis.text.x=element_text(size=11.5))+
  labs(x="夫の年齢 − 妻の年齢（歳）",y="各国の夫婦に占める割合（%）")
save_fig("age_gap",g,3.7)
# 平均年齢の異なる二つの層で、妻だけが就業する割合を比較します。
a <- fread("tables/employment_40_44.csv")[,age:="40歳以上45歳未満"]
b <- fread("tables/employment_55_59.csv")[,age:="55歳以上60歳未満"]
d <- rbind(a,b)[band %in% c("0〜2歳差","夫が10歳以上年上")]
d[,country:=factor(country,levels=countries)]
d[,band:=factor(band,levels=c("0〜2歳差","夫が10歳以上年上"))]
g2 <- ggplot(d,aes(country,wife_pct,fill=band))+style+facet_wrap(~age,nrow=1)+
  geom_col(width=.78,position=position_dodge(.8))+
  geom_text(aes(label=sprintf("%.1f",wife_pct)),colour=ink,family=font,size=4.7,vjust=-.4,position=position_dodge(.8))+
  scale_fill_manual(values=c(navy,red))+
  scale_y_continuous(limits=c(0,53),breaks=seq(0,50,10),expand=expansion(mult=c(0,.02)))+
  labs(x=NULL,y="妻だけが就業している割合（%）")
save_fig("wife_only",g2,3.95)
