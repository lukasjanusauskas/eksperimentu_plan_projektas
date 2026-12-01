library(dplyr)
library(tidyr)

# Efekto dydžio skaičiavimas
pilot <- read.csv("Pilotas/pilot_qwen3_4b_scored.csv")

fit <- lm(field_f1 ~ few_shot + quantization + thinking + temperature,
          data = pilot)

alpha <- 0.05
df_resid <- df.residual(fit)
s_hat    <- sigma(fit)

# Optional: 95% CI for sigma (element 1 = lower, element 2 = upper)
ci_sigma <- s_hat * sqrt(df_resid / stats::qchisq(
  c(1 - alpha / 2, alpha / 2), df = df_resid))

((8*ci_sigma[1]) / 0.25)^2
