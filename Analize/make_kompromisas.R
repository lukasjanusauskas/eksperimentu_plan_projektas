library(ggplot2)

d <- read.csv("C:/Users/zabit/Documents/GitHub/eksperimentu_plan_projektas/Generavimas/results_scored.csv")
p <- read.csv("C:/Users/zabit/Documents/GitHub/eksperimentu_plan_projektas/Pilotas/pilot_qwen3_4b_scored.csv")
bp <- subset(d, !(article_id %in% unique(p$article_id)))
set.seed(2026)
ids <- sample(sort(unique(bp$article_id[bp$n_gold_loci > 0])), 133)
orig <- subset(bp, article_id %in% ids)

veiksniai <- c("few_shot", "quantization", "thinking", "temperature", "prompt_language", "role_header")
konf <- do.call(rbind, lapply(sort(unique(orig$condition_id)), function(cid) {
  sub <- subset(orig, condition_id == cid)
  data.frame(
    condition_id = cid,
    sub[1, veiksniai],
    field_f1 = mean(sub$field_f1),
    lat_med_s = median(sub$latency_ms / 1000),
    stringsAsFactors = FALSE
  )
}))

konf$few_shot_lbl <- factor(
  ifelse(konf$few_shot == 3, "3 pavyzdžiai", "0 pavyzdžių"),
  levels = c("0 pavyzdžių", "3 pavyzdžiai")
)
konf$quant_lbl <- factor(konf$quantization, levels = c("Q4_K_M", "Q8_0"))

# Pareto frontier: sort by ascending latency, keep strictly increasing field_f1
ord <- konf[order(konf$lat_med_s, -konf$field_f1), ]
pareto_idx <- integer(0)
best_f1 <- -Inf
for (i in seq_len(nrow(ord))) {
  if (ord$field_f1[i] > best_f1) {
    pareto_idx <- c(pareto_idx, i)
    best_f1 <- ord$field_f1[i]
  }
}
pareto <- ord[pareto_idx, ]

lt_comma <- function(x) format(x, decimal.mark = ",", trim = TRUE)

g <- ggplot(konf, aes(x = lat_med_s, y = field_f1)) +
  geom_line(
    data = pareto,
    aes(x = lat_med_s, y = field_f1, linetype = "Pareto riba"),
    color = "gray35", linewidth = 0.85
  ) +
  geom_point(
    aes(color = few_shot_lbl, shape = quant_lbl),
    size = 2.7, alpha = 0.88
  ) +
  annotate("text", x = 1.9, y = 0.233, label = "Mąstymas išjungtas",
           size = 3.4, color = "gray35", fontface = "italic") +
  annotate("text", x = 31, y = 0.233, label = "Mąstymas įjungtas",
           size = 3.4, color = "gray35", fontface = "italic") +
  scale_x_log10(
    breaks = c(1, 2, 5, 10, 20, 40),
    labels = c("1", "2", "5", "10", "20", "40")
  ) +
  scale_y_continuous(
    limits = c(0.225, 0.54),
    breaks = seq(0.25, 0.55, by = 0.05),
    labels = lt_comma
  ) +
  scale_color_manual(
    name = "Pavyzdžių sk.",
    values = c("0 pavyzdžių" = "#4C78A8", "3 pavyzdžiai" = "#E4572E")
  ) +
  scale_shape_manual(
    name = "Kvantavimas",
    values = c("Q4_K_M" = 16, "Q8_0" = 17)
  ) +
  scale_linetype_manual(
    name = NULL,
    values = c("Pareto riba" = "dashed"),
    guide = guide_legend(keywidth = unit(1.15, "cm"))
  ) +
  labs(
    x = "Atsakymo trukmės mediana, s (logaritminė skalė)",
    y = expression("Vidutinis " * F[1])
  ) +
  theme_bw(base_size = 11) +
  theme(
    legend.position = "bottom",
    legend.location = "plot",
    legend.justification = "center",
    legend.box = "horizontal",
    legend.box.just = "center",
    legend.spacing.x = unit(0.25, "cm"),
    legend.margin = margin(0, 0, 0, 0),
    panel.grid.minor = element_blank(),
    axis.title = element_text(size = 11),
    legend.title = element_text(size = 9.2, face = "bold"),
    legend.text = element_text(size = 9.0)
  )

out_path <- "C:/Users/zabit/Documents/GitHub/eksperimentu_plan_projektas/overleaf/images/kompromisas.png"
ggsave(out_path, plot = g, width = 7.2, height = 4.3, dpi = 300, bg = "white")
cat("Saved:", out_path, "\n")
