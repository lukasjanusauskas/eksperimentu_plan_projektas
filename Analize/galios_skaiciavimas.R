library(dplyr)
library(tidyr)
library(WebPower)

df <- read.csv("Pilotas/pilot_qwen3_4b_scored.csv")

factors <- c("few_shot", "quantization", "thinking", "temperature")

df_model <- df %>%
  dplyr::select(all_of(factors), field_f1) %>%
  tidyr::drop_na() %>%
  mutate(across(all_of(factors), as.factor))   # temperature etc. as categorical

# ---- Design ----
k  <- sapply(df_model[factors], nlevels)      # levels per factor
ng <- prod(k)                                 # number of treatment combinations
p1 <- sum(k - 1)                              # predictors in the additive model
print(k)

# ---- Error SD from the pilot ----
fit   <- lm(field_f1 ~ few_shot + quantization + thinking + temperature, data = df_model)
sigma <- sigma(fit)                           # residual SD of the additive model
sigma_raw <- sd(df_model$field_f1)            # raw SD, a more conservative choice
c(sigma_residual = sigma, sd_raw = sigma_raw)

# ---- Effect size from a 0.2 difference ----
# Worst case for a 0.2 gap between the best and worst level:
# two levels at +/-0.1, any other levels at the mean
d  <- 0.2
f  <- d / (sigma * sqrt(2 * k))
f2 <- f^2

# ---- Sample size per factor ----
res <- data.frame(
  factor = factors, levels = k, f = round(f, 3),
  n_regression = mapply(function(kk, ff2)
    wp.regression(n = NULL, p1 = p1, p2 = p1 - (kk - 1), f2 = ff2,
                  alpha = 0.05, power = 0.80)$n, k, f2),
  n_kanova = mapply(function(kk, ff)
    wp.kanova(n = NULL, ndf = kk - 1, f = ff, ng = ng,
              alpha = 0.05, power = 0.80)$n, k, f)
)
res$per_cell   <- ceiling(res$n_regression / ng)
res$N_balanced <- res$per_cell * ng
res

# Sample size for the whole experiment: the largest requirement
max(res$N_balanced)
