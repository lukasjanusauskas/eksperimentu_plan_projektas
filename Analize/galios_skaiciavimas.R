library(dplyr)
library(tidyr)
library(WebPower)

df <- read.csv("Pilotas/pilot_qwen3_4b_scored.csv")

factors <- c("few_shot", "quantization", "thinking", "temperature", "prompt_language", "role_header")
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

alpha <- 0.05
df_resid <- df.residual(fit)
ci_sigma <- sigma * sqrt(df_resid / stats::qchisq(c(1 - alpha / 2, alpha / 2), df = df_resid))

sigma <- ci_sigma[1]

# ---- Effect size from a 0.2 difference ----
# Worst case for a 0.2 gap between the best and worst level:
# two levels at +/-0.1, any other levels at the mean
d  <- 0.05
f  <- d / (sigma * sqrt(2 * k))
f2 <- f^2


# Replace with your actual factor levels and effect size f
levels_vec  <- k
f_target    <- unname(f[1])
alpha_level <- 0.05
target_pwr  <- 0.80

# Additive model parameter count (intercept + main effects)
ng_additive <- 1 + sum(levels_vec - 1)
ndfs        <- levels_vec - 1

# Candidate sample sizes starting safely above ng_additive
n_grid <- seq(from = ng_additive + 10, to = 10000, by = 1)

# Find minimum n for each main effect using wp.kanova(..., power = NULL)
req_n_per_factor <- sapply(ndfs, function(df) {
  powers <- WebPower::wp.kanova(
    n     = n_grid,
    ndf   = df,
    f     = f_target,
    ng    = ng_additive,
    alpha = alpha_level,
    power = NULL
  )$power
  
  valid <- which(!is.na(powers) & powers >= target_pwr)
  if (length(valid) == 0) return(NA_real_)
  n_grid[min(valid)]
})

names(req_n_per_factor) <- paste0("Factor_", seq_along(levels_vec), "_ndf_", ndfs)
print(req_n_per_factor)

# Overall required total observations N
max_n <- max(req_n_per_factor)
cat("Reikalingas straipsniu skaicius:", ceiling( max_n / prod(levels_vec) ) )
