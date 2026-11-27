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
# Compare the angle-doubling estimator with the leading eigenvector
# of the orientation matrix. A tied leading eigenvalue gives no unique axis.
axial_eigen_summary <- function(deg) {
  th <- deg*pi/180
  X <- cbind(cos(th),sin(th))
  e <- eigen(crossprod(X)/nrow(X),symmetric=TRUE)
  if (abs(e$values[1]-e$values[2]) < 1e-12) return(NA_real_)
  v <- e$vectors[,1]
  (atan2(v[2],v[1])*180/pi) %% 180
}
example_angles <- c(10,190,12,192,8,188)
doubled <- (2*example_angles) %% 360
print(data.frame(original=example_angles,doubled_mod360=doubled))
axis_double <- unname(axial_summary(example_angles)[1])
axis_eigen <- axial_eigen_summary(example_angles)
cat(sprintf('Mean axis: doubling = %.2f; eigenvector = %.2f degrees\n',axis_double,axis_eigen))
stopifnot(identical(doubled,c(20,20,24,24,16,16)))
stopifnot(abs(axis_double-10)<1e-8,abs(axis_eigen-10)<1e-8)
stopifnot(is.na(axial_eigen_summary(c(0,90))),is.na(axial_summary(c(0,90))[1]))
png('figures/axial_statistics.png',width=900,height=900,res=130)
plot(NA,xlim=c(-1.2,1.2),ylim=c(-1.2,1.2),asp=1,xlab='',ylab='',main='Axial orientation: 10 degrees equals 190 degrees')
t<-seq(0,2*pi,length.out=400);lines(cos(t),sin(t),col='gray50')
for (a in angles[1:3]*pi/180) segments(-cos(a),-sin(a),cos(a),sin(a),col='#3973a8')
a<-axial_summary(angles)[1]*pi/180
segments(-cos(a),-sin(a),cos(a),sin(a),lwd=4,col='#d35400')
dev.off()
