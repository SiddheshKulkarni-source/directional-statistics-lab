# Directional Statistics Lab v0.2.0 — edge-case and numerical checks
# Run from the repository root:
#   source("R/06_edge_case_tests.R")
# Uses base R only. No testthat or other packages required.
# Note: sourcing the demonstration scripts also regenerates their PNG figures.

if (!file.exists("R/01_circular_statistics.R") ||
    !file.exists("data/jfk_wind_2013_01_15.csv")) {
  stop("Set your R working directory to the repository root before running tests.")
}
if (!dir.exists("figures")) dir.create("figures")

# Load the exact functions from the v0.2.0 demonstrations.
# Separate environment avoids replacing objects in your global workspace.
test_env <- new.env(parent = globalenv())
for (f in c("01_circular_statistics.R", "03_von_mises.R",
            "04_axial_statistics.R", "05_cosine_similarity.R")) {
  source(file.path("R", f), local = test_env)
}

n_pass <- 0L
n_fail <- 0L
failures <- character()

check <- function(name, expr) {
  result <- tryCatch(isTRUE(force(expr)), error = function(e) e)
  if (identical(result, TRUE)) {
    n_pass <<- n_pass + 1L
    cat(sprintf("PASS  %s\n", name))
  } else {
    n_fail <<- n_fail + 1L
    detail <- if (inherits(result, "error")) conditionMessage(result) else "assertion returned FALSE"
    failures <<- c(failures, paste0(name, ": ", detail))
    cat(sprintf("FAIL  %s — %s\n", name, detail))
  }
}

near <- function(x, y, tol = 1e-8) {
  is.numeric(x) && is.numeric(y) && length(x) == length(y) &&
    all(is.finite(x)) && all(is.finite(y)) && all(abs(x - y) <= tol)
}

# Shortest separation of two directions, in degrees (0..180).
angular_difference <- function(a, b) abs(((a - b + 180) %% 360) - 180)

# Shortest separation of two axes, in degrees (0..90).
axial_difference <- function(a, b) abs(((a - b + 90) %% 180) - 90)

raises_error <- function(expr) {
  inherits(tryCatch(force(expr), error = function(e) e), "error")
}

cat("\n========== Circular statistics ==========\n")
cs <- test_env$circular_summary
check("Boundary: 359 and 1 degrees -> circular mean 0",
      angular_difference(unname(cs(c(359, 1))["mean_direction_deg"]), 0) < 1e-8)
check("Identical angles -> resultant length 1 and variance 0",
      near(unname(cs(rep(42, 8))["resultant_length"]), 1) &&
      near(unname(cs(rep(42, 8))["circular_variance"]), 0))
check("Antipodal pair -> mean undefined (NA)",
      is.na(cs(c(0, 180))["mean_direction_deg"]))
check("Uniform quarter-turns -> near-zero resultant",
      unname(cs(c(0, 90, 180, 270))["resultant_length"]) < 1e-12)
check("Adding full turns does not change direction",
      angular_difference(unname(cs(c(20, 40))["mean_direction_deg"]),
                         unname(cs(c(380, -320))["mean_direction_deg"])) < 1e-8)
check("Rotating observations by 73 degrees rotates mean by 73",
      angular_difference(unname(cs(c(350, 10, 20) + 73)["mean_direction_deg"]),
                         unname(cs(c(350, 10, 20))["mean_direction_deg"]) + 73) < 1e-8)
check("Single observation has its own direction as mean",
      angular_difference(unname(cs(275)["mean_direction_deg"]), 275) < 1e-8)
check("Empty input is rejected", raises_error(cs(numeric(0))))
check("Nonfinite input is rejected", raises_error(cs(c(10, NA_real_))))
check("Nonnumeric input is rejected", raises_error(cs(c("10", "20"))))

cat("\n========== von Mises density ==========\n")
vm <- test_env$vm_density
check("kappa=0 is uniform", near(vm(c(-pi, 0, pi), kappa = 0), rep(1/(2*pi), 3)))
check("Density is 2*pi periodic", near(vm(0.4, mu = 0.1, kappa = 3),
                                          vm(0.4 + 2*pi, mu = 0.1, kappa = 3)))
check("Density symmetric around mu", near(vm(c(0.4, -0.4), mu = 0, kappa = 3),
                                              rev(vm(c(0.4, -0.4), mu = 0, kappa = 3))))
check("Increasing kappa increases peak at mu",
      vm(0, kappa = 8) > vm(0, kappa = 3) && vm(0, kappa = 3) > vm(0, kappa = 0))
for (k in c(0, 1, 3, 8, 100)) {
  check(sprintf("Density integrates to 1 (kappa=%g)", k),
        abs(integrate(function(x) vm(x, kappa = k), -pi, pi,
                      rel.tol = 1e-9)$value - 1) < 1e-6)
}
check("Negative kappa is rejected", raises_error(vm(0, kappa = -1)))

cat("\n========== Axial statistics ==========\n")
ax <- test_env$axial_summary
check("10 and 190 degrees represent same axis",
      axial_difference(unname(ax(c(10, 190))["mean_axis_deg"]), 10) < 1e-8)
check("180-degree recoding leaves mean axis unchanged",
      axial_difference(unname(ax(c(8, 10, 12))["mean_axis_deg"]),
                       unname(ax(c(188, 190, 192))["mean_axis_deg"])) < 1e-8)
check("180-degree recoding leaves axial resultant unchanged",
      near(unname(ax(c(8, 10, 12))["axial_resultant_length"]),
           unname(ax(c(188, 190, 192))["axial_resultant_length"])))
check("Orthogonal axes -> undefined mean axis",
      is.na(ax(c(0, 90))["mean_axis_deg"]))
check("Axes near 0/180 boundary average correctly",
      axial_difference(unname(ax(c(179, 1))["mean_axis_deg"]), 0) < 1e-8)
check("Axial concentration is in [0,1] for finite sample",
      {r <- unname(ax(c(5, 45, 85))["axial_resultant_length"]); r >= 0 && r <= 1 + 1e-12})

cat("\n========== Cosine similarity ==========\n")
norm_vec <- test_env$normalize
x <- c(3, 4); y <- c(-4, 3)
check("Normalized vector has unit length", near(sum(norm_vec(x)^2), 1))
check("Orthogonal vectors have cosine 0", near(sum(norm_vec(x)*norm_vec(y)), 0))
check("Same direction has cosine 1", near(sum(norm_vec(x)*norm_vec(5*x)), 1))
check("Opposite direction has cosine -1", near(sum(norm_vec(x)*norm_vec(-x)), -1))
u <- norm_vec(c(1, 2, 3)); v <- norm_vec(c(3, 2, 1))
check("Unit-vector distance identity", near(sum((u-v)^2), 2*(1-sum(u*v))))

cat("\n========== JFK wind data ==========\n")
d <- read.csv("data/jfk_wind_2013_01_15.csv")
check("Exactly 24 hourly rows, 0 through 23",
      nrow(d) == 24 && identical(sort(d$hour), 0:23))
check("Wind directions finite and in expected coding range",
      all(is.finite(d$wind_dir)) && all(d$wind_dir >= 0 & d$wind_dir <= 360))
check("Original arithmetic mean is 232.5", near(mean(d$wind_dir), 232.5))
check("Recoded arithmetic mean is 82.5", near(mean(d$wind_dir %% 360), 82.5))
jfk <- cs(d$wind_dir)
check("Circular mean is approximately 6.3425 degrees",
      angular_difference(unname(jfk["mean_direction_deg"]), 6.3425) < 0.001)
check("Mean resultant length is approximately 0.94111",
      near(unname(jfk["resultant_length"]), 0.94111, tol = 0.00001))
check("360-to-0 recoding leaves circular mean unchanged",
      angular_difference(unname(cs(d$wind_dir)["mean_direction_deg"]),
                         unname(cs(d$wind_dir %% 360)["mean_direction_deg"])) < 1e-8)

cat("\n========== New checks for v0.2.0 ==========\n")
# Run the actual revised wind demonstration in a separate environment.
wind_env <- new.env(parent = globalenv())
source("R/02_jfk_wind.R", local = wind_env)
check("Local recoding arithmetic mean is 7.5",
      near(wind_env$recoded_mean, 7.5))
check("Local recoding preserves the physical bearings",
      near(wind_env$recoded_dir %% 360, d$wind_dir %% 360))
check("Local recoding preserves the circular mean and resultant length",
      angular_difference(unname(cs(wind_env$recoded_dir)["mean_direction_deg"]),
                         unname(jfk["mean_direction_deg"])) < 1e-8 &&
      near(unname(cs(wind_env$recoded_dir)["resultant_length"]),
           unname(jfk["resultant_length"])))
check("Axial eigenvector and doubling agree at 10 degrees",
      axial_difference(test_env$axial_eigen_summary(test_env$example_angles), 10) < 1e-8 &&
      axial_difference(test_env$axial_eigen_summary(test_env$example_angles),
                       unname(ax(test_env$example_angles)["mean_axis_deg"])) < 1e-8)
check("Tied axial eigenvalues give an undefined mean axis",
      is.na(test_env$axial_eigen_summary(c(0, 90))))
check("Constructed vectors A and B have cosine 0.8",
      near(test_env$sim(test_env$A, test_env$B), 0.8))
check("Constructed vectors A and C have cosine 0",
      near(test_env$sim(test_env$A, test_env$C), 0))
check("Scaling B by five preserves cosine similarity",
      near(test_env$sim(test_env$A, 5*test_env$B), 0.8))

cat("\n==========================================\n")
cat(sprintf("EDGE-CASE TEST SUMMARY: %d passed, %d failed\n", n_pass, n_fail))
cat("==========================================\n")
if (n_fail > 0L) {
  cat("Failures:\n", paste0(" - ", failures, collapse = "\n"), "\n", sep = "")
  stop("Some edge-case tests failed. Do not publish v0.2.0 until resolved.")
} else {
  cat("All tested cases passed. Note: this is a targeted test suite, not a full software audit.\n")
}
cat("\nKnown limitation: The axial_summary, axial_eigen_summary and normalize functions do not\n")
cat("yet explicitly reject invalid/zero-length inputs. Add those guards in a\n")
cat("future revision if exposing these as user-facing functions.\n")
