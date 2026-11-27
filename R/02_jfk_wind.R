# Reproduces the 24-hour JFK example in the article.
# Source: nycflights13::weather; ASOS observations via Iowa Environmental Mesonet.
if (!file.exists('data/jfk_wind_2013_01_15.csv')) stop('Set working directory to repository root')
d <- read.csv('data/jfk_wind_2013_01_15.csv')
stopifnot(nrow(d)==24, all(is.finite(d$wind_dir)))
raw_mean <- mean(d$wind_dir)
zero_mean <- mean(d$wind_dir %% 360)
# Equivalent signed representation on (-180, 180] degrees.
recoded_dir <- ifelse(d$wind_dir > 180, d$wind_dir - 360, d$wind_dir)
recoded_mean <- mean(recoded_dir)
a <- (d$wind_dir %% 360)*pi/180
C <- mean(cos(a)); S <- mean(sin(a))
mu <- (atan2(S,C)*180/pi) %% 360
Rbar <- sqrt(C*C+S*S)
cat(sprintf('JFK: n=%d; ordinary mean (360 coding)=%.1f; ordinary mean (0 coding)=%.1f; local recoding mean=%.1f; circular mean=%.2f; Rbar=%.3f\n', nrow(d),raw_mean,zero_mean,recoded_mean,mu,Rbar))
stopifnot(abs(raw_mean-232.5)<1e-8,abs(zero_mean-82.5)<1e-8)
stopifnot(abs(recoded_mean-7.5)<1e-8)
stopifnot(sum(d$wind_dir==360)==10, sum(d$wind_dir==350)==5)
stopifnot(all((recoded_dir %% 360)==(d$wind_dir %% 360)))
stopifnot(abs(mu-6.3)<0.2,abs(Rbar-0.94)<0.02)
png('figures/jfk_wind.png',width=900,height=900,res=130)
plot(NA,xlim=c(-1.2,1.2),ylim=c(-1.2,1.2),asp=1,xlab='East',ylab='North',main='JFK wind directions, 15 Jan 2013')
t <- seq(0,2*pi,length.out=400); lines(sin(t),cos(t),col='gray50')
for (ang in a) arrows(0,0,0.85*sin(ang),0.85*cos(ang),length=0.06,col='#3973a8')
arrows(0,0,Rbar*sin(mu*pi/180),Rbar*cos(mu*pi/180),length=0.1,lwd=3,col='#d35400')
legend('bottomleft',c('Hourly direction','Circular mean'),col=c('#3973a8','#d35400'),lty=1,lwd=c(1,3),bty='n')
dev.off()

# A second teaching figure: compare two equivalent numerical codings.
png('figures/jfk_wind_recoding.png',width=1200,height=650,res=130)
par(mfrow=c(1,2),mar=c(4.5,4.5,3,1))
plot(d$hour,d$wind_dir,pch=19,ylim=c(0,360),yaxt='n',
     xlab='Hour',ylab='Wind bearing (degrees)',main='Original bearings')
axis(2,at=c(0,90,180,270,360),labels=c('0 (N)','90','180','270','360 (N)'),las=1,cex.axis=.85)
abline(h=raw_mean,lty=2,col='#d35400',lwd=2)
legend('right',sprintf('Mean = %.1f degrees',raw_mean),lty=2,col='#d35400',bty='n',cex=.85)
plot(d$hour,recoded_dir,pch=19,ylim=c(-20,100),
     xlab='Hour',ylab='Signed bearing (degrees)',main='Locally recoded bearings')
abline(h=recoded_mean,lty=2,col='#d35400',lwd=2)
legend('topright',sprintf('Mean = %.1f degrees',recoded_mean),lty=2,col='#d35400',bty='n',cex=.85)
dev.off()
