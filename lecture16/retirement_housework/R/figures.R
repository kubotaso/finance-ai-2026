library(data.table)
library(ggplot2)
font <- if (Sys.info()[["sysname"]]=="Darwin") "Hiragino Sans" else "sans"
ink <- "#152A32"
cols <- c("夫"="#B93E32","妻"="#007457")
base_plot <- theme_minimal(base_size=16,base_family=font)+
  theme(panel.grid.minor=element_blank(),text=element_text(colour=ink),
        axis.text=element_text(colour=ink),panel.grid.major=element_line(colour="#D8E1E1",linewidth=.35),
        axis.title.y=element_text(margin=margin(r=10)),axis.title.x=element_text(margin=margin(t=8)),
        legend.position="top",legend.title=element_blank(),legend.margin=margin(0,0,0,0),
        plot.margin=margin(7,14,7,10),strip.text=element_text(face="bold",size=16,colour=ink),
        panel.spacing=grid::unit(1.5,"lines"))
save_fig <- function(name,plot,h=4.05) {
  ggsave(file.path("figures",paste0(name,".png")),plot=plot,width=10.8,height=h,dpi=190,device=ragg::agg_png,bg="white")
}
z <- fread("tables/psid_profile.csv")
z[,panel:=paste0(retiree,"の引退（",couples,"組）")]
z <- melt(z,id.vars=c("t","panel"),measure.vars=c("husband","wife"),variable.name="role",value.name="hours")
z[,role:=ifelse(role=="husband","夫","妻")]
g <- ggplot(z,aes(t,hours,colour=role))+
  facet_wrap(~panel,nrow=1)+base_plot+theme(panel.grid.major.x=element_blank())+
  geom_vline(xintercept=0,colour="#7A60A6",linetype=2,linewidth=.75)+
  geom_line(linewidth=1.25)+geom_point(aes(shape=role),size=3.4)+
  geom_label(data=z[t %in% c(-2,0)],aes(label=sprintf("%.1f",hours),y=hours+ifelse(role=="夫",-2,2)),
             label.padding=grid::unit(.04,"lines"),linewidth=0,fill="white",
             show.legend=FALSE,size=4.8,family=font)+
  scale_colour_manual(values=cols)+scale_shape_manual(values=c("夫"=16,"妻"=17))+
  scale_y_continuous(breaks=seq(0,25,5),limits=c(0,23),expand=expansion(mult=c(.02,.02)))+
  scale_x_continuous(breaks=seq(-4,4,2),labels=c("−4","−2","0","+2","+4"),expand=expansion(mult=.075))+
  labs(x="初めて「引退」と答えた調査からの年数",y="家事時間（時間／週）")
save_fig("psid_event",g,4.15)

a <- fread("tables/atus_activity.csv")
a <- a[!activity %in% c("合計","日常の家事","買い物を除く")]
a[,activity:=factor(activity,levels=rev(unique(activity)))]
g <- ggplot(a,aes(delta,activity,colour=role))+
  facet_wrap(~role,nrow=1,labeller=as_labeller(c("夫"="夫の日記","妻"="妻の日記")))+base_plot+
  theme(panel.grid.major.y=element_blank(),legend.position="none",axis.text.y=element_text(size=14))+
  geom_vline(xintercept=0,colour="#596878",linewidth=.55)+
  geom_segment(aes(x=lower,xend=upper,yend=activity),linewidth=1.2)+
  geom_point(aes(shape=role),size=3.6)+
  scale_colour_manual(values=cols)+scale_shape_manual(values=c("夫"=16,"妻"=17))+
  scale_x_continuous(breaks=seq(-30,30,10),limits=c(-22,22))+
  labs(x="夫が引退している世帯と就業している世帯の調整後の差（分／日）",y=NULL)
save_fig("atus_breakdown",g,4.35)
