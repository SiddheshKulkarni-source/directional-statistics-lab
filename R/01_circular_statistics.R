# Circular summaries; angles are in degrees.
circular_summary <- function(deg) {
  stopifnot(is.numeric(deg), length(deg)>0, all(is.finite(deg)))
  th <- (deg %% 360)*pi/180
  C <- mean(cos(th)); S <- mean(sin(th)); R <- sqrt(C*C+S*S)
  mu <- if (R < 1e-12) NA_real_ else (atan2(S,C)*180/pi) %% 360
  c(mean_direction_deg=mu, resultant_length=R, circular_variance=1-R)
}
print(circular_summary(c(359,1)))
mu0 <- unname(circular_summary(c(359,1))[1])
stopifnot(abs(((mu0+180) %% 360)-180) < 1e-9)
stopifnot(is.na(circular_summary(c(0,180))[1]))
