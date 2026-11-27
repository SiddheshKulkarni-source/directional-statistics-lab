# Illustrative iris measurements, NOT learned ML embeddings.
normalize <- function(x) x/sqrt(sum(x*x))
x <- as.numeric(iris[1,c('Petal.Length','Petal.Width')]); y <- as.numeric(iris[101,c('Petal.Length','Petal.Width')])
u <- normalize(x); v <- normalize(y)
cosine <- sum(u*v)
stopifnot(abs(sum((u-v)^2)-2*(1-cosine))<1e-12)
cat(sprintf('Iris example: cosine similarity = %.4f\n',cosine))
png('figures/cosine_similarity.png',width=900,height=900,res=130)
plot(NA,xlim=c(0,1.15),ylim=c(0,1.15),asp=1,xlab='Normalized petal length',ylab='Normalized petal width',main='Cosine similarity of normalized vectors')
arrows(0,0,u[1],u[2],col='#3973a8',lwd=3,length=0.1)
arrows(0,0,v[1],v[2],col='#d35400',lwd=3,length=0.1)
legend('topleft',c('Iris row 1','Iris row 101'),col=c('#3973a8','#d35400'),lty=1,lwd=3,bty='n')
dev.off()

# Constructed document vectors in Section 10.1; not learned embeddings.
A <- c(1,0); B <- c(0.8,0.6); C <- c(0,1)
sim <- function(x,y) sum(normalize(x)*normalize(y))
stopifnot(abs(sim(A,B)-0.8)<1e-12,abs(sim(A,C))<1e-12,
          abs(sim(A,5*B)-0.8)<1e-12)
cat(sprintf('Constructed text example: A/B = %.1f; A/C = %.1f; A/(5B) = %.1f\n',
            sim(A,B),sim(A,C),sim(A,5*B)))
