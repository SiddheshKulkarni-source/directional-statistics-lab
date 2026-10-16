# Reproduces the 24-hour JFK example in the article.
# Source: nycflights13::weather; ASOS observations via Iowa Environmental Mesonet.
if (!file.exists('data/jfk_wind_2013_01_15.csv')) stop('Set working directory to repository root')
d <- read.csv('data/jfk_wind_2013_01_15.csv')
stopifnot(nrow(d)==24, all(is.finite(d$wind_dir)))
raw_mean <- mean(d$wind_dir)
zero_mean <- mean(d$wind_dir %% 360)
a <- (d$wind_dir %% 360)*pi/180
C <- mean(cos(a)); S <- mean(sin(a))
mu <- (atan2(S,C)*180/pi) %% 360
Rbar <- sqrt(C*C+S*S)
cat(sprintf('JFK: n=%d; ordinary mean (360 coding)=%.1f; ordinary mean (0 coding)=%.1f; circular mean=%.2f; Rbar=%.3f\n', nrow(d),raw_mean,zero_mean,mu,Rbar))
stopifnot(abs(raw_mean-232.5)<1e-8,abs(zero_mean-82.5)<1e-8)
stopifnot(abs(mu-6.3)<0.2,abs(Rbar-0.94)<0.02)
png('figures/jfk_wind.png',width=900,height=900,res=130)
plot(NA,xlim=c(-1.2,1.2),ylim=c(-1.2,1.2),asp=1,xlab='East',ylab='North',main='JFK wind directions, 15 Jan 2013')
t <- seq(0,2*pi,length.out=400); lines(sin(t),cos(t),col='gray50')
for (ang in a) arrows(0,0,0.85*sin(ang),0.85*cos(ang),length=0.06,col='#3973a8')
arrows(0,0,Rbar*sin(mu*pi/180),Rbar*cos(mu*pi/180),length=0.1,lwd=3,col='#d35400')
legend('bottomleft',c('Hourly direction','Circular mean'),col=c('#3973a8','#d35400'),lty=1,lwd=c(1,3),bty='n')
dev.off()
