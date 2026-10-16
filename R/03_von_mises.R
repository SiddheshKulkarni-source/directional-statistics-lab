# von Mises probability density, in radians, computed with scaled Bessel for stability.
vm_density <- function(theta,mu=0,kappa=1) {
  stopifnot(is.finite(kappa),kappa>=0)
  exp(kappa*(cos(theta-mu)-1))/(2*pi*besselI(kappa,nu=0,expon.scaled=TRUE))
}
theta <- seq(-pi,pi,length.out=500); kappas <- c(0,1,3,8)
png('figures/von_mises.png',width=1000,height=700,res=130)
matplot(theta*180/pi,sapply(kappas,function(k) vm_density(theta,0,k)),type='l',lty=1,lwd=2,
        xlab='Angle (degrees)',ylab='Density',main='von Mises: concentration changes with kappa')
legend('topright',paste('kappa =',kappas),col=seq_along(kappas),lty=1,lwd=2,bty='n')
dev.off()
stopifnot(abs(vm_density(0,kappa=0)-1/(2*pi))<1e-12)
