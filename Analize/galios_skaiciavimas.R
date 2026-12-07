library(dplyr)
library(tidyr)

# Efekto dydžio skaičiavimas
pilot <- read.csv("Pilotas/pilot_qwen3_4b_scored.csv")

fit <- lm(field_f1 ~ few_shot + quantization + thinking + temperature + prompt_language + role_header,
          data = pilot)

alpha <- 0.05
df_resid <- df.residual(fit)
s_hat    <- sigma(fit)

# Optional: 95% CI for sigma (element 1 = lower, element 2 = upper)
ci_sigma <- s_hat * sqrt(df_resid / stats::qchisq(
  c(1 - alpha / 2, alpha / 2), df = df_resid))

delta <- 0.04

((8*ci_sigma[2]) / delta)^2 / 2^6
 