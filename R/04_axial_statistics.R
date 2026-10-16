# An axis is unchanged when rotated by 180 degrees.
axial_summary <- function(deg) {
  th <- 2*(deg %% 180)*pi/180
  C <- mean(cos(th)); S <- mean(sin(th)); R <- sqrt(C*C+S*S)
  axis <- if(R<1e-12) NA_real_ else ((atan2(S,C)*180/pi) %% 360)/2
  c(mean_axis_deg=axis,axial_resultant_length=R)
}
angles <- c(8,10,12,188,190,192)
print(axial_summary(angles))
stopifnot(abs(axial_summary(angles)[1]-10)<1e-8)
png('figures/axial_statistics.png',width=900,height=900,res=130)
plot(NA,xlim=c(-1.2,1.2),ylim=c(-1.2,1.2),asp=1,xlab='',ylab='',main='Axial orientation: 10 degrees equals 190 degrees')
t<-seq(0,2*pi,length.out=400);lines(cos(t),sin(t),col='gray50')
for (a in angles[1:3]*pi/180) segments(-cos(a),-sin(a),cos(a),sin(a),col='#3973a8')
a<-axial_summary(angles)[1]*pi/180
segments(-cos(a),-sin(a),cos(a),sin(a),lwd=4,col='#d35400')
dev.off()
