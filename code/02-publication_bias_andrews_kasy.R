###
# 02 - Andrews-Kasy Publication Bias Correction
# 260512
###

source("code/functions/coholding_helpers.R")

ensure_project_dirs()
obj <- load_coholding_data()

data_debt <- obj$data_debt
data_savings <- obj$data_savings
dataset <- obj$dataset

# =============================================================================
# Andrews-Kasy (2019) Publication Bias Correction
# Applied to current debt / savings datasets
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(RColorBrewer)
})

# =============================================================================
# ANDREWS-KASY GMM FUNCTIONS
# =============================================================================

Step_function_normal_cdf <- function(X, theta, sigma, betap, cutoffs, symmetric) {
  if (length(betap) != (length(cutoffs) + 1)) {
    stop("length of betap must be one greater than length of cutoffs")
  }
  if (symmetric == 1) {
    cutoffs_u <- matrix(0, 2 * length(cutoffs), 1)
    betap_u <- matrix(0, 1, 2 * length(cutoffs))
    for (n in 1:length(cutoffs)) {
      cutoffs_u[n] <- -cutoffs[length(cutoffs) + 1 - n]
      betap_u[n] <- betap[length(betap) + 1 - n]
    }
    for (n in 1:length(cutoffs)) {
      cutoffs_u[length(cutoffs) + n] <- cutoffs[n]
      betap_u[length(cutoffs) + n] <- betap[n]
    }
    betap_u[length(betap_u) + 1] <- 1
    betap_u <- as.matrix(betap_u)
  } else {
    cutoffs_u <- cutoffs
    betap_u <- betap
  }
  betap_u <- as.matrix(betap_u)
  prob_vec <- matrix(0, length(cutoffs_u) + 2, 1)
  for (m in 1:length(cutoffs_u)) {
    prob_vec[m + 1] <- pnorm((cutoffs_u[m] - theta) / sigma)
  }
  prob_vec[length(prob_vec)] <- 1
  mean_Z1 <- as.matrix(prob_vec[2:length(prob_vec), 1]) - as.matrix(prob_vec[1:(length(prob_vec) - 1), 1])
  denominator <- t(mean_Z1) %*% betap_u
  cutoffs_u[length(cutoffs_u) + 1] <- Inf
  if (X <= cutoffs_u[1]) {
    numerator <- pnorm((X - theta) / sigma) * betap_u[1]
  } else {
    numerator <- pnorm((cutoffs_u[1] - theta) / sigma) * betap_u[1]
    m <- 1
    while (X > cutoffs_u[m]) {
      Xcap <- min(X, cutoffs_u[m + 1])
      numerator <- numerator + (pnorm((Xcap - theta) / sigma) - pnorm((cutoffs_u[m] - theta) / sigma)) * betap_u[m + 1]
      m <- m + 1
    }
  }
  cdf <- numerator / denominator
  return(cdf)
}

MetastudyMoments <- function(betap, cutoffs, symmetric, X, sigma) {
  n <- length(X)
  betap <- as.matrix(betap)
  betap <- rbind(betap, 1)
  T <- X / sigma
  Tpowers <- matrix(0, n, length(cutoffs) + 1)
  if (symmetric == 1) {
    Tpowers[, 1] <- ifelse(abs(T) < cutoffs[1], 1, 0)
    if (length(cutoffs) > 1) {
      for (m in 2:length(cutoffs)) {
        Tpowers[, m] <- (ifelse(abs(T) < cutoffs[m], 1, 0)) * (ifelse(abs(T) >= cutoffs[m - 1], 1, 0))
      }
    }
    Tpowers[, length(cutoffs) + 1] <- ifelse(abs(T) >= cutoffs[length(cutoffs)], 1, 0)
  } else {
    Tpowers[, 1] <- ifelse(T < cutoffs[1], 1, 0)
    if (length(cutoffs) > 1) {
      for (m in 2:length(cutoffs)) {
        Tpowers[, m] <- (ifelse(T < cutoffs[m], 1, 0)) * (ifelse(T >= cutoffs[m - 1], 1, 0))
      }
    }
    Tpowers[, length(cutoffs) + 1] <- ifelse(T >= cutoffs[length(cutoffs)], 1, 0)
  }
  phat <- Tpowers %*% betap
  Xmat1 <- matrix(X, length(X), length(X))
  Xmat2 <- t(Xmat1)
  sigmamat1 <- matrix(sigma, length(X), length(X))
  sigmamat2 <- t(sigmamat1)
  indicator <- ifelse(sigmamat1 >= sigmamat2, 1, 0)
  sigmadiff <- sqrt(indicator * (sigmamat1^2 - sigmamat2^2)) + sqrt((1 - indicator) * (sigmamat2^2 - sigmamat1^2))
  sigmadiff <- Re(sigmadiff)
  pmat1 <- matrix(phat, length(X), length(X))
  pmat2 <- t(pmat1)
  moment_mean <- matrix(0, 1, length(cutoffs))
  rhat <- matrix(0, n, length(cutoffs))
  if (symmetric == 1) {
    for (k in 1:length(cutoffs)) {
      c <- cutoffs[k]
      base_moments <- (pmat2^-1) * (pmat1^-1) * indicator * ((pnorm((c * sigmamat1 - Xmat2) / sigmadiff) - pnorm((-c * sigmamat1 - Xmat2) / sigmadiff)) - (((ifelse(Xmat1 <= c * sigmamat1, 1, 0)) - (ifelse(Xmat1 <= -c * sigmamat1, 1, 0))))) + (pmat2^-1) * (pmat1^-1) * (1 - indicator) * ((pnorm((c * sigmamat2 - Xmat1) / sigmadiff) - pnorm((-c * sigmamat2 - Xmat1) / sigmadiff)) - (((ifelse(Xmat2 <= c * sigmamat2, 1, 0)) - (ifelse(Xmat2 <= -c * sigmamat2, 1, 0)))))
      base_moments <- base_moments - diag(diag(base_moments))
      base_moments[is.nan(base_moments)] <- 0
      moment_mean[1, k] <- ((choose(n, 2)^-1) / 2) * sum(base_moments)
      rhat[, k] <- 2 * ((n - 1)^-1) * as.matrix(rowSums(base_moments, na.rm = FALSE))
    }
  } else {
    for (k in 1:length(cutoffs)) {
      c <- cutoffs[k]
      base_moments <- (pmat2^-1) * (pmat1^-1) * indicator * (pnorm((c * sigmamat1 - Xmat2) / sigmadiff) - (ifelse(Xmat1 <= c * sigmamat1, 1, 0))) + (pmat2^-1) * (pmat1^-1) * (1 - indicator) * (pnorm((c * sigmamat2 - Xmat1) / sigmadiff) - (ifelse(Xmat2 <= c * sigmamat2, 1, 0)))
      base_moments <- base_moments - diag(diag(base_moments))
      base_moments[is.nan(base_moments)] <- 0
      moment_mean[1, k] <- ((choose(n, 2)^-1) / 2) * sum(base_moments)
      rhat[, k] <- 2 * ((n - 1)^-1) * as.matrix(rowSums(base_moments, na.rm = FALSE))
    }
  }
  moment_var <- cov(rhat)
  raw_moments <- rhat
  return(list("moment_mean" = moment_mean, "moment_var" = moment_var, "raw_moments" = raw_moments))
}

ComputingMetastudyMoments <- function(betap, cutoffs, symmetric, X, sigma) {
  n <- length(X)
  gamma_1 <- as.matrix(betap[1])
  gamma_2 <- as.matrix(betap[2])
  betap <- as.matrix(betap[3:length(betap)])
  T <- X / sigma
  Tpowers <- matrix(0, n, length(cutoffs) + 1)
  if (symmetric == 1) {
    Tpowers[, 1] <- ifelse(abs(T) < cutoffs[1], 1, 0)
    if (length(cutoffs) > 1) {
      for (m in 2:length(cutoffs)) {
        Tpowers[, m] <- (ifelse(abs(T) < cutoffs[m], 1, 0)) * (ifelse(abs(T) >= cutoffs[m - 1], 1, 0))
      }
    }
    Tpowers[, length(cutoffs) + 1] <- ifelse(abs(T) >= cutoffs[length(cutoffs)], 1, 0)
  } else {
    Tpowers[, 1] <- ifelse(T < cutoffs[1], 1, 0)
    if (length(cutoffs) > 1) {
      for (m in 2:length(cutoffs)) {
        Tpowers[, m] <- (ifelse(T < cutoffs[m], 1, 0)) * (ifelse(T >= cutoffs[m - 1], 1, 0))
      }
    }
    Tpowers[, length(cutoffs) + 1] <- ifelse(T >= cutoffs[length(cutoffs)], 1, 0)
  }
  phat <- Tpowers %*% betap
  Xmat1 <- matrix(X, length(X), length(X))
  Xmat2 <- t(Xmat1)
  sigmamat1 <- matrix(sigma, length(X), length(X))
  sigmamat2 <- t(sigmamat1)
  indicator <- ifelse(sigmamat1 >= sigmamat2, 1, 0)
  sigmadiff <- sqrt(indicator * (sigmamat1^2 - sigmamat2^2)) + sqrt((1 - indicator) * (sigmamat2^2 - sigmamat1^2))
  sigmadiff <- Re(sigmadiff)
  pmat1 <- matrix(phat, length(X), length(X))
  pmat2 <- t(pmat1)
  moment_mean <- matrix(0, 1, length(cutoffs))
  rhat <- matrix(0, n, length(cutoffs))
  if (symmetric == 1) {
    for (k in 1:length(cutoffs)) {
      c <- cutoffs[k]
      base_moments <- (pmat2^-1) * (pmat1^-1) * indicator * ((pnorm((c * sigmamat1 - Xmat2) / sigmadiff) - pnorm((-c * sigmamat1 - Xmat2) / sigmadiff)) - (((ifelse(Xmat1 <= c * sigmamat1, 1, 0)) - (ifelse(Xmat1 <= -c * sigmamat1, 1, 0))))) + (pmat2^-1) * (pmat1^-1) * (1 - indicator) * ((pnorm((c * sigmamat2 - Xmat1) / sigmadiff) - pnorm((-c * sigmamat2 - Xmat1) / sigmadiff)) - (((ifelse(Xmat2 <= c * sigmamat2, 1, 0)) - (ifelse(Xmat2 <= -c * sigmamat2, 1, 0)))))
      base_moments <- base_moments - diag(diag(base_moments))
      base_moments[is.nan(base_moments)] <- 0
      moment_mean[1, k] <- ((choose(n, 2)^-1) / 2) * sum(base_moments)
      rhat[, k] <- 2 * ((n - 1)^-1) * as.matrix(rowSums(base_moments, na.rm = FALSE))
    }
  } else {
    for (k in 1:length(cutoffs)) {
      c <- cutoffs[k]
      base_moments <- (pmat2^-1) * (pmat1^-1) * indicator * (pnorm((c * sigmamat1 - Xmat2) / sigmadiff) - (ifelse(Xmat1 <= c * sigmamat1, 1, 0))) + (pmat2^-1) * (pmat1^-1) * (1 - indicator) * (pnorm((c * sigmamat2 - Xmat1) / sigmadiff) - (ifelse(Xmat2 <= c * sigmamat2, 1, 0)))
      base_moments <- base_moments - diag(diag(base_moments))
      base_moments[is.nan(base_moments)] <- 0
      moment_mean[1, k] <- ((choose(n, 2)^-1) / 2) * sum(base_moments)
      rhat[, k] <- 2 * ((n - 1)^-1) * as.matrix(rowSums(base_moments, na.rm = FALSE))
    }
  }
  base_mean_moment <- (phat^-1) * (X - as.vector(gamma_1))
  base_sd_moment <- (phat^-1) * ((X - as.vector(gamma_1))^2 - sigma^2 - as.vector(gamma_2)^2)
  mean_moment <- (1 / n) * sum(base_mean_moment, na.rm = FALSE)
  sd_moment <- (1 / n) * sum(base_sd_moment, na.rm = FALSE)
  moment_mean <- cbind(mean_moment, sd_moment, moment_mean)
  rhat <- cbind(base_mean_moment, base_sd_moment, rhat)
  moment_var <- cov(rhat)
  raw_moments <- rhat
  return(list("moment_mean" = moment_mean, "moment_var" = moment_var, "raw_moments" = raw_moments))
}

Clustered_covariance_estimate <- function(g, cluster_index) {
  sorted <- sort(cluster_index, decreasing = FALSE, index.return = TRUE)
  cluster_index <- as.matrix(sorted$x)
  I <- as.matrix(sorted$ix)
  g <- as.matrix(g[I, ])
  g <- g - matrix(rep(colMeans(g), dim(g)[1]), ncol = dim(g)[2], byrow = TRUE)
  gsum <- matrix(cumsum(g), dim(g)[1], dim(g)[2])
  index_diff <- as.matrix(ifelse(cluster_index[2:length(cluster_index), 1] != cluster_index[1:(length(cluster_index) - 1), 1], 1, 0))
  index_diff <- rbind(index_diff, 1)
  gsum <- subset(gsum, index_diff == 1)
  gsum <- rbind(gsum[1, ], diff(gsum))
  Sigma <- (1 / (dim(g)[1] - 1)) * (t(gsum) %*% gsum)
  return(Sigma)
}

MetastudyGMMObjective <- function(betap, cutoffs, symmetric, X, sigma, cluster_ID) {
  mom <- MetastudyMoments(betap, cutoffs, symmetric, X, sigma)
  moments_mean <- mom$moment_mean
  rhat <- mom$raw_moments
  Sigma_hat <- Clustered_covariance_estimate(rhat, cluster_ID)
  objective <- length(X) * moments_mean %*% solve(Sigma_hat) %*% t(moments_mean)
  return(objective)
}

ComputingMetastudyGMMObjective <- function(beta_theta, betap, cutoffs, symmetric, X, sigma, cluster_ID) {
  betap <- c(beta_theta, betap)
  betap <- as.matrix(betap)
  betap <- t(betap)
  betap <- cbind(betap, 1)
  mom <- ComputingMetastudyMoments(betap, cutoffs, symmetric, X, sigma)
  moments_mean <- mom$moment_mean
  rhat <- mom$raw_moments
  Sigma_hat <- Clustered_covariance_estimate(rhat, cluster_ID)
  objective <- length(X) * moments_mean %*% solve(Sigma_hat) %*% t(moments_mean)
  return(objective)
}

EstimateAK <- function(X, sigma, cluster_ID, symmetric, cutoffs) {
  Psihat0 <- matrix(1, 1, length(cutoffs))
  Psihat0_theta <- matrix(0:1, 1, 2)
  
  GMM_obj <- function(Psi) {
    MetastudyGMMObjective(Psi, cutoffs, symmetric, X, sigma, cluster_ID) + max(-min(Psi), 0) * 10^5
  }
  
  mini <- optim(par = Psihat0, fn = GMM_obj, method = "BFGS", control = list(abstol = 10^-8, maxit = 10^5))
  Psihat <- mini$par
  
  GMM_obj_new <- function(Psi) {
    ComputingMetastudyGMMObjective(Psi, Psihat, cutoffs, symmetric, X, sigma, cluster_ID)
  }
  
  mini <- optim(par = Psihat0_theta, fn = GMM_obj_new, method = "BFGS", control = list(abstol = 10^-8, maxit = 10^5))
  Psihat_theta <- mini$par
  Psihat_theta[2] <- abs(Psihat_theta[2])
  
  Psihat_all <- cbind(Psihat_theta, Psihat)
  mom <- ComputingMetastudyMoments(cbind(Psihat_all, 1), cutoffs, symmetric, X, sigma)
  rhat <- mom$raw_moments
  Sigma_hat <- Clustered_covariance_estimate(rhat, cluster_ID)
  
  stepsize <- 10^-3
  G <- matrix(0, dim(mom$moment_mean)[2], length(Psihat_all))
  for (n1 in 1:length(Psihat_all)) {
    beta_plus <- Psihat_all
    beta_plus[n1] <- beta_plus[n1] + stepsize
    mom_plus <- ComputingMetastudyMoments(c(beta_plus, 1), cutoffs, symmetric, X, sigma)
    moments_plus <- mom_plus$moment_mean
    beta_minus <- Psihat_all
    beta_minus[n1] <- beta_minus[n1] - stepsize
    mom_minus <- ComputingMetastudyMoments(cbind(beta_minus, 1), cutoffs, symmetric, X, sigma)
    moments_minus <- mom_minus$moment_mean
    G[, n1] <- t(moments_plus - moments_minus) / (2 * stepsize)
  }
  
  Varhat_all <- solve(t(G) %*% solve(Sigma_hat) %*% G) / length(X)
  se_robust <- sqrt(diag(Varhat_all))
  
  list(
    theta = Psihat_theta[1],
    theta_se = se_robust[1],
    sigma_theta = Psihat_theta[2],
    sigma_theta_se = se_robust[2],
    betap = Psihat,
    betap_se = se_robust[3:length(se_robust)]
  )
}

# =============================================================================
# RUN ANALYSIS ON CURRENT DATA
# =============================================================================

cat("\n")
cat("==============================================================================\n")
cat("       ANDREWS-KASY (2019) PUBLICATION BIAS CORRECTION\n")
cat("==============================================================================\n\n")

symmetric <- 1
cutoffs <- 1.96

# Full sample
debt_full <- data_debt %>%
  filter(!is.na(yi), !is.na(vi), vi > 0)

savings_full <- data_savings %>%
  filter(!is.na(yi), !is.na(vi), vi > 0)

# Increase-only sample
debt_outcomes <- obj$debt_outcomes
savings_outcomes <- obj$savings_outcomes

debt_increase <- dataset %>%
  filter(outcomesubsub %in% debt_outcomes, !is.na(yi), !is.na(vi), vi > 0)

savings_increase <- dataset %>%
  filter(outcomesubsub %in% savings_outcomes, !is.na(yi), !is.na(vi), vi > 0)

common_studies <- intersect(unique(debt_increase$study_id),
                            unique(savings_increase$study_id))

debt_increase <- debt_increase %>%
  filter(study_id %in% common_studies)

savings_increase <- savings_increase %>%
  filter(study_id %in% common_studies)

run_ak <- function(df, label) {
  X <- as.matrix(df$yi)
  sigma <- as.matrix(sqrt(df$vi))
  cluster_ID <- as.matrix(df$study_id)
  
  cat(label, "\n")
  cat(strrep("-", nchar(label)), "\n", sep = "")
  cat("Effects:", length(X), "| Studies:", length(unique(cluster_ID)), "\n")
  cat("Running estimation...\n")
  
  res <- tryCatch(
    EstimateAK(X, sigma, cluster_ID, symmetric, cutoffs),
    error = function(e) e
  )
  
  if (inherits(res, "error")) {
    cat("  Estimation failed:", conditionMessage(res), "\n\n")
    return(tibble(
      Outcome = label,
      theta = NA_real_,
      theta_se = NA_real_,
      ci_lb = NA_real_,
      ci_ub = NA_real_,
      sigma_theta = NA_real_,
      sigma_theta_se = NA_real_,
      betap = NA_real_,
      betap_se = NA_real_,
      error = conditionMessage(res)
    ))
  }
  
  cat("\n")
  cat("  Bias-corrected effect (θ): ", sprintf("%.4f", res$theta),
      " (SE: ", sprintf("%.4f", res$theta_se), ")\n", sep = "")
  cat("  95% CI:                    [",
      sprintf("%.4f", res$theta - 1.96 * res$theta_se), ", ",
      sprintf("%.4f", res$theta + 1.96 * res$theta_se), "]\n", sep = "")
  cat("  SD of true effects (σ_θ):  ", sprintf("%.4f", res$sigma_theta),
      " (SE: ", sprintf("%.4f", res$sigma_theta_se), ")\n", sep = "")
  cat("  Selection parameter (β_p): ", sprintf("%.4f", res$betap),
      " (SE: ", sprintf("%.4f", res$betap_se), ")\n", sep = "")
  cat("  → β_p < 1 indicates publication bias against insignificant results\n\n")
  
  tibble(
    Outcome = label,
    theta = res$theta,
    theta_se = res$theta_se,
    ci_lb = res$theta - 1.96 * res$theta_se,
    ci_ub = res$theta + 1.96 * res$theta_se,
    sigma_theta = res$sigma_theta,
    sigma_theta_se = res$sigma_theta_se,
    betap = res$betap,
    betap_se = res$betap_se,
    error = NA_character_
  )
}

res_debt_full <- run_ak(debt_full, "All debt")
res_savings_full <- run_ak(savings_full, "All savings")
res_debt_inc <- run_ak(debt_increase, "Debt increase")
res_savings_inc <- run_ak(savings_increase, "Savings increase")

results_ak <- bind_rows(
  res_debt_full,
  res_savings_full,
  res_debt_inc,
  res_savings_inc
)

cat("==============================================================================\n")
cat("                           SUMMARY TABLE\n")
cat("==============================================================================\n\n")
print(results_ak)

data.table::fwrite(results_ak, "output/tables/publication_bias_andrews_kasy.csv")
