# =============================================================================
# SE375 DOE Project - Statapult Screening Experiment
# Design : 2^3 full factorial, 4 replicates (32 shots), target = 30 in
# Factors: A = Hook Position (1 / 5)
#          B = Stop Angle    (1 / 6)
#          C = Tension Pin   (1 / 4)
#
# The analysis is organized around the four questions in the project
# background:
#   Q1. Which main factors significantly influence launch distance?
#   Q2. Do any notable interaction effects exist between the factors?
#   Q3. Which variables must be adjusted to hit the 30 in target
#       (the targeting solution)?
#   Q4. How much uncertainty is there in launch outcomes, and how likely is
#       the targeting solution to land near 30 in?
#
# HOW TO RUN: open in RStudio and click "Source". Results print in the
# Console; slide-ready graphs (16:9 PNG) save to the folder
# "presentation_graphs" in your working directory.
# =============================================================================

# ---- 0. Setup -----------------------------------------------------------------
if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
library(ggplot2)

TARGET  <- 30     # assigned target distance (in)
ALPHA   <- 0.05   # significance level
N_SHOTS <- 3      # shots averaged on targeting day
WINDOW  <- 2      # "on target" = within +/- 2 in of TARGET (change if desired)

# Lesson 29 targeting-day results. Enter your 3 distances and the setting you
# used; leave as NA to skip.
targeting_setting <- c(hook = 1, stop = 2, pin = 4)
targeting_shots   <- c(NA, NA, NA)

# ---- 1. Data --------------------------------------------------------------------
statapult <- data.frame(
  trial    = 1:32,
  hook     = rep(c(1, 1, 1, 1, 5, 5, 5, 5), 4),
  stop     = rep(c(1, 1, 6, 6, 1, 1, 6, 6), 4),
  pin      = rep(c(1, 4, 1, 4, 1, 4, 1, 4), 4),
  distance = c(83, 26, 69, 51, 36, 0, 60, 33,
               82, 23, 67, 54, 41, 0, 59, 32,
               79, 24, 75, 52, 43, 0, 61, 36,
               77, 25, 86, 51, 42, 0, 60, 33)
)

# Coded units: -1 = low, +1 = high. Linear so in-between settings can be predicted.
code_hook <- function(x) (x - 3)   / 2     # 1..5 -> -1..+1
code_stop <- function(x) (x - 3.5) / 2.5   # 1..6 -> -1..+1
code_pin  <- function(x) (x - 2.5) / 1.5   # 1..4 -> -1..+1
statapult$A <- code_hook(statapult$hook)
statapult$B <- code_stop(statapult$stop)
statapult$C <- code_pin(statapult$pin)
statapult$setting <- paste0("Hook ", statapult$hook, " | Stop ", statapult$stop,
                            " | Pin ", statapult$pin)

# ---- 2. Graph style ----------------------------------------------------------------
BLUE <- "#257de0"; ORANGE <- "#f47230"; RED <- "#dc3c3d"
INK  <- "#191919"; GREY   <- "#666666"; LIGHT <- "#b0b0b0"

theme_slide <- theme_minimal(base_size = 18) +
  theme(plot.title    = element_text(face = "bold", size = 23, colour = INK),
        plot.subtitle = element_text(size = 15, colour = GREY,
                                     margin = margin(b = 14)),
        axis.title    = element_text(colour = GREY),
        axis.text     = element_text(colour = GREY),
        strip.text    = element_text(face = "bold", size = 16, colour = INK),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = "#e8e8e8", linewidth = 0.4),
        legend.position  = "top",
        plot.margin      = margin(20, 30, 20, 20))

OUT <- "presentation_graphs"
dir.create(OUT, showWarnings = FALSE)
save_slide <- function(p, file) {
  print(p)
  ggsave(file.path(OUT, file), p, width = 13.33, height = 7.5, dpi = 200,
         bg = "white")
}
fmt_p <- function(p) ifelse(p < 0.001, "p < 0.001", sprintf("p = %.3f", p))

# =============================================================================
# 3. MODEL: full factorial regression / ANOVA
# =============================================================================
model <- lm(distance ~ A * B * C, data = statapult)
aov_tab <- anova(model)
sm      <- summary(model)
sigma   <- sm$sigma
df_res  <- df.residual(model)

cat("\n================ ANOVA: full 2^3 factorial ================\n")
print(aov_tab)
cat("\nR-squared =", round(sm$r.squared, 3),
    "| residual SD (shot-to-shot noise) =", round(sigma, 2), "in\n")

# Effect of each term (low -> high), t value and p-value
ct <- sm$coefficients[-1, ]
eff <- data.frame(
  code   = rownames(ct),
  term   = c("Hook Position", "Stop Angle", "Tension Pin", "Hook x Stop",
             "Hook x Pin", "Stop x Pin", "Hook x Stop x Pin"),
  type   = c(rep("Main effect", 3), rep("Interaction", 4)),
  effect = 2 * ct[, "Estimate"],
  t      = ct[, "t value"],
  p      = ct[, "Pr(>|t|)"],
  row.names = NULL
)
eff$significant <- eff$p < ALPHA
cat("\n================ Effects (inches, low -> high) ================\n")
print(eff[order(-abs(eff$t)), c("term", "type", "effect", "t", "p", "significant")],
      row.names = FALSE, digits = 3)

# Model adequacy checks
sw <- shapiro.test(residuals(model))
statapult$absdev <- abs(statapult$distance -
                          ave(statapult$distance, statapult$setting, FUN = median))
bf_p <- anova(lm(absdev ~ setting, data = statapult))[1, "Pr(>F)"]
cat("\nShapiro-Wilk normality p =", signif(sw$p.value, 3),
    "| Brown-Forsythe equal-variance p =", signif(bf_p, 3), "\n")

# =============================================================================
# Q1 + Q2: WHICH FACTORS AND INTERACTIONS ARE SIGNIFICANT?
# =============================================================================
t_crit <- qt(1 - ALPHA / 2, df_res)
eff$term_f <- factor(eff$term, levels = eff$term[order(abs(eff$t))])
eff$type   <- factor(eff$type, levels = c("Main effect", "Interaction"))

g1 <- ggplot(eff, aes(x = abs(t), y = term_f, fill = type)) +
  geom_col(width = 0.65) +
  geom_vline(xintercept = t_crit, colour = RED, linetype = "dashed",
             linewidth = 1) +
  annotate("text", x = t_crit + 0.6, y = 0.55, hjust = 0, colour = RED,
           size = 5, label = sprintf("Significance cutoff (t = %.2f)", t_crit)) +
  geom_text(aes(label = sprintf("%+.1f in", effect)), hjust = -0.15,
            size = 5, colour = INK) +
  scale_fill_manual(values = c("Main effect" = BLUE, "Interaction" = ORANGE)) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(title = sprintf("Q1 & Q2: %d of 3 main effects and %d of 4 interactions are significant",
                       sum(eff$significant[1:3]), sum(eff$significant[4:7])),
       subtitle = "Bar length = |t| statistic from the full factorial model. Label = effect on distance moving low -> high",
       x = "|t| statistic", y = NULL, fill = NULL) +
  theme_slide + theme(panel.grid.major.y = element_blank())
save_slide(g1, "Q1Q2_significance_pareto.png")

# ---- Q1: Main effects plot ------------------------------------------------------
me <- do.call(rbind, lapply(1:3, function(i) {
  v  <- c("A", "B", "C")[i]
  lv <- list(c(1, 5), c(1, 6), c(1, 4))[[i]]
  m  <- tapply(statapult$distance, statapult[[v]], mean)
  s  <- tapply(statapult$distance, statapult[[v]], sd) / sqrt(16)
  data.frame(panel = sprintf("%s\n(effect %+.1f in, %s)", eff$term[i],
                             eff$effect[i], fmt_p(eff$p[i])),
             level = factor(c(paste("Low:", lv[1]), paste("High:", lv[2])),
                            levels = c(paste("Low:", lv[1]), paste("High:", lv[2]))),
             x = c(1, 2), mean = m, se = s)
}))

g2 <- ggplot(me, aes(x = x, y = mean)) +
  geom_hline(yintercept = TARGET, colour = RED, linetype = "dashed") +
  geom_line(colour = BLUE, linewidth = 1.4) +
  geom_errorbar(aes(ymin = mean - 2 * se, ymax = mean + 2 * se),
                width = 0.08, colour = BLUE) +
  geom_point(colour = BLUE, size = 5) +
  geom_text(aes(label = sprintf("%.1f", mean)), nudge_x = 0.18, size = 5) +
  geom_text(aes(label = level, y = 3), size = 4.5, colour = GREY) +
  facet_wrap(~ panel) +
  scale_x_continuous(limits = c(0.7, 2.3), breaks = NULL) +
  scale_y_continuous(limits = c(0, 80)) +
  labs(title = "Q1: Tension pin has the largest effect, then hook position, then stop angle",
       subtitle = "Mean distance at each level (n = 16 per level, error bars = +/- 2 SE). Dashed line = 30 in target",
       x = NULL, y = "Mean launch distance (in)") +
  theme_slide
save_slide(g2, "Q1_main_effects.png")

# ---- Q2: Interaction plots --------------------------------------------------------
pairs <- list(c("A", "B", "Hook Position", "Stop Angle", "A:B"),
              c("A", "C", "Hook Position", "Tension Pin", "A:C"),
              c("B", "C", "Stop Angle", "Tension Pin", "B:C"))
ia <- do.call(rbind, lapply(pairs, function(pr) {
  m <- aggregate(list(mean = statapult$distance),
                 by = list(x = statapult[[pr[1]]], tr = statapult[[pr[2]]]),
                 FUN = mean)
  row <- eff[eff$code == pr[5], ]
  data.frame(panel = sprintf("%s x %s\n(effect %+.1f in, %s)", pr[3], pr[4],
                             row$effect, fmt_p(row$p)),
             x = ifelse(m$x < 0, 1, 2),
             trace = ifelse(m$tr < 0, "Second factor LOW", "Second factor HIGH"),
             xname = pr[3], mean = m$mean)
}))
ia$trace <- factor(ia$trace, levels = c("Second factor LOW", "Second factor HIGH"))

g3 <- ggplot(ia, aes(x = x, y = mean, colour = trace, group = trace)) +
  geom_line(linewidth = 1.4) +
  geom_point(size = 5) +
  geom_text(aes(label = sprintf("%.0f", mean)), nudge_x = 0.15, size = 4.5,
            show.legend = FALSE) +
  facet_wrap(~ panel) +
  scale_colour_manual(values = c(BLUE, ORANGE)) +
  scale_x_continuous(limits = c(0.8, 2.25), breaks = c(1, 2),
                     labels = c("Low", "High")) +
  scale_y_continuous(limits = c(0, 85)) +
  labs(title = "Q2: Stop x Pin is the strongest interaction; Hook x Pin is small",
       subtitle = "x-axis = first factor named in each panel; line colour = second factor. Non-parallel lines = interaction",
       x = "Level of first factor", y = "Mean launch distance (in)", colour = NULL) +
  theme_slide
save_slide(g3, "Q2_interactions.png")

# =============================================================================
# Q3: TARGETING SOLUTION - WHICH VARIABLES TO ADJUST?
# =============================================================================
# Predict every allowable setting. PI is for the AVERAGE of N_SHOTS shots:
#   SE = sqrt( SE(fit)^2 + sigma^2 / N_SHOTS )
predict_setting <- function(hook, stop, pin, n = N_SHOTS) {
  nd <- data.frame(A = code_hook(hook), B = code_stop(stop), C = code_pin(pin))
  pr <- predict(model, newdata = nd, se.fit = TRUE)
  se <- sqrt(pr$se.fit^2 + sigma^2 / n)
  data.frame(hook, stop, pin, predicted = pr$fit, se = se,
             lower = pr$fit - qt(0.975, df_res) * se,
             upper = pr$fit + qt(0.975, df_res) * se)
}

grid <- expand.grid(hook = 1:5, stop = 1:6, pin = 1:4)
grid <- predict_setting(grid$hook, grid$stop, grid$pin)
grid$miss <- abs(grid$predicted - TARGET)
# Prefer settings that sit on tested levels (less interpolation)
grid$n_between <- (!grid$hook %in% c(1, 5)) + (!grid$stop %in% c(1, 6)) +
                  (!grid$pin %in% c(1, 4))
grid <- grid[order(round(grid$miss, 1), grid$n_between), ]
best <- grid[1, ]

cat("\n================ Q3: Top 5 settings for", TARGET, "in ================\n")
print(round(head(grid[, c("hook", "stop", "pin", "predicted", "lower", "upper")], 5), 1),
      row.names = FALSE)

# ---- Q3 graph 1: targeting map ------------------------------------------------------
grid$pin_lab <- paste("Tension Pin", grid$pin)
grid$txt     <- ifelse(grid$predicted > 45, "white", INK)
near   <- grid[grid$miss <= WINDOW, ]
bestpt <- transform(best, pin_lab = paste("Tension Pin", pin))

g4 <- ggplot(grid, aes(x = factor(hook), y = factor(stop))) +
  geom_tile(aes(fill = predicted), colour = "white", linewidth = 1) +
  geom_tile(data = near, fill = NA, colour = ORANGE, linewidth = 1.6) +
  geom_text(aes(label = round(predicted), colour = txt), size = 4.5) +
  geom_point(data = bestpt, shape = 4, size = 9, stroke = 2.2, colour = RED) +
  scale_colour_identity() +
  scale_fill_gradient(low = "#cce3fd", high = "#0e3d7e",
                      name = "Predicted\ndistance (in)") +
  facet_wrap(~ pin_lab, nrow = 1) +
  labs(title = "Q3: Only high tension-pin settings bring the shot down to 30 in",
       subtitle = sprintf("Predicted distance at every setting. Orange = within +/- %d in of target; red X = recommended (Hook %d, Stop %d, Pin %d)",
                          WINDOW, best$hook, best$stop, best$pin),
       x = "Hook position", y = "Stop angle") +
  theme_slide + theme(panel.grid = element_blank(), legend.position = "right")
save_slide(g4, "Q3_targeting_map.png")

# ---- Q3 graph 2: adjustment dial -------------------------------------------------
# Hold hook and pin at the recommended values; show how stop angle moves the shot.
dial <- predict_setting(best$hook, seq(1, 6, by = 0.05), best$pin)
step <- diff(predict_setting(best$hook, c(1, 2), best$pin)$predicted)
obs  <- statapult[statapult$hook == best$hook & statapult$pin == best$pin, ]

g5 <- ggplot(dial, aes(x = stop, y = predicted)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = BLUE, alpha = 0.15) +
  geom_hline(yintercept = TARGET, colour = RED, linetype = "dashed",
             linewidth = 1) +
  geom_line(colour = BLUE, linewidth = 1.5) +
  geom_point(data = obs, aes(x = stop, y = distance), colour = GREY,
             size = 3, alpha = 0.7,
             position = position_jitter(width = 0.06, height = 0, seed = 2)) +
  geom_point(data = best, aes(x = stop, y = predicted), colour = RED, size = 6) +
  annotate("text", x = best$stop + 0.15, y = best$predicted - 4, hjust = 0,
           size = 5.5, colour = INK,
           label = sprintf("Stop %d -> %.1f in\n95%% PI (avg of %d): %.1f to %.1f in",
                           best$stop, best$predicted, N_SHOTS, best$lower, best$upper)) +
  scale_x_continuous(breaks = 1:6) +
  labs(title = sprintf("Q3: Lock Hook %d and Pin %d, then use Stop Angle to dial in the range",
                       best$hook, best$pin),
       subtitle = sprintf("Each stop-angle step adds about %.1f in. Band = 95%% prediction interval for a %d-shot average; grey = shots from the experiment",
                          step, N_SHOTS),
       x = "Stop angle setting", y = "Predicted launch distance (in)") +
  theme_slide
save_slide(g5, "Q3_adjustment_dial.png")

# =============================================================================
# Q4: UNCERTAINTY IN LAUNCH OUTCOMES
# =============================================================================
cells <- aggregate(distance ~ setting, data = statapult,
                   FUN = function(y) c(mean = mean(y), sd = sd(y)))
cells <- data.frame(setting = cells$setting, mean = cells$distance[, "mean"],
                    sd = cells$distance[, "sd"])
lvl <- cells$setting[order(cells$mean)]
cells$setting     <- factor(cells$setting, levels = lvl)
statapult$setting <- factor(statapult$setting, levels = lvl)

cat("\n================ Q4: Shot-to-shot spread by setting ================\n")
print(cells[order(cells$mean), ], row.names = FALSE, digits = 3)

# ---- Q4 graph 1: spread of every shot at every setting ---------------------------
g6 <- ggplot(statapult, aes(x = distance, y = setting)) +
  geom_vline(xintercept = TARGET, colour = RED, linetype = "dashed",
             linewidth = 1) +
  geom_point(colour = BLUE, size = 4, alpha = 0.6,
             position = position_jitter(height = 0.12, width = 0, seed = 1)) +
  geom_point(data = cells, aes(x = mean), shape = 124, size = 9, colour = INK) +
  geom_text(data = cells, aes(x = 95, label = sprintf("SD = %.1f in", sd)),
            hjust = 1, size = 5, colour = GREY) +
  scale_x_continuous(limits = c(-2, 96), breaks = seq(0, 90, 15)) +
  labs(title = "Q4: Repeat shots at the same setting vary by about 1 to 9 in",
       subtitle = sprintf("Each dot = one shot (n = 4 per setting); black tick = mean. Pooled shot-to-shot SD = %.1f in. Dashed line = target",
                          sigma),
       x = "Launch distance (in)", y = NULL) +
  theme_slide + theme(panel.grid.major.y = element_blank())
save_slide(g6, "Q4_shot_variability.png")

# ---- Q4 graph 2: expected outcome at the targeting setting -----------------------
ts  <- targeting_setting
tp  <- predict_setting(ts["hook"], ts["stop"], ts["pin"])           # 3-shot avg
tp1 <- predict_setting(ts["hook"], ts["stop"], ts["pin"], n = 1)    # single shot
p_hit <- pt((TARGET + WINDOW - tp$predicted) / tp$se, df_res) -
         pt((TARGET - WINDOW - tp$predicted) / tp$se, df_res)

xs <- seq(tp$predicted - 4.5 * tp1$se, tp$predicted + 4.5 * tp1$se,
          length.out = 400)
dens <- rbind(
  data.frame(x = xs, y = dt((xs - tp$predicted) / tp1$se, df_res) / tp1$se,
             curve = "Single shot"),
  data.frame(x = xs, y = dt((xs - tp$predicted) / tp$se, df_res) / tp$se,
             curve = sprintf("Average of %d shots", N_SHOTS)))
dens$curve <- factor(dens$curve, levels = c("Single shot",
                                            sprintf("Average of %d shots", N_SHOTS)))
shade <- dens[dens$curve != "Single shot" &
              dens$x >= TARGET - WINDOW & dens$x <= TARGET + WINDOW, ]

g7 <- ggplot(dens, aes(x = x, y = y)) +
  annotate("rect", xmin = TARGET - WINDOW, xmax = TARGET + WINDOW,
           ymin = -Inf, ymax = Inf, fill = RED, alpha = 0.07) +
  geom_area(data = shade, fill = BLUE, alpha = 0.35) +
  geom_line(aes(colour = curve, linetype = curve), linewidth = 1.4) +
  geom_vline(xintercept = TARGET, colour = RED, linetype = "dashed",
             linewidth = 1) +
  annotate("text", x = TARGET + WINDOW + 0.5, y = max(dens$y) * 0.9,
           hjust = 0, size = 5.5, colour = INK,
           label = sprintf("P(%d-shot average within\n+/- %d in of target) = %.0f%%",
                           N_SHOTS, WINDOW, 100 * p_hit)) +
  scale_colour_manual(values = c(LIGHT, BLUE)) +
  scale_linetype_manual(values = c("dashed", "solid")) +
  labs(title = sprintf("Q4: Expected outcome at Hook %d, Stop %d, Pin %d",
                       ts["hook"], ts["stop"], ts["pin"]),
       subtitle = sprintf("Model-predicted distribution (mean %.1f in). Averaging %d shots shrinks the spread; shaded = within +/- %d in of target",
                          tp$predicted, N_SHOTS, WINDOW),
       x = "Launch distance (in)", y = "Probability density",
       colour = NULL, linetype = NULL) +
  theme_slide + theme(axis.text.y = element_blank())

# Add targeting-day results if entered
if (!all(is.na(targeting_shots))) {
  shots <- targeting_shots[!is.na(targeting_shots)]
  g7 <- g7 +
    geom_vline(xintercept = mean(shots), colour = ORANGE, linewidth = 1.4) +
    annotate("text", x = mean(shots), y = max(dens$y) * 1.02, colour = ORANGE,
             size = 5, label = sprintf("Lesson 29 average: %.1f in", mean(shots)))
}
save_slide(g7, "Q4_targeting_uncertainty.png")

# ---- Backup slide: model assumption checks -----------------------------------------
res <- data.frame(fitted = fitted(model), std = rstandard(model))
res$theoretical <- qqnorm(res$std, plot.it = FALSE)$x
checks <- rbind(
  data.frame(panel = "Residuals vs. fitted (look for even spread)",
             x = res$fitted, y = res$std),
  data.frame(panel = sprintf("Normal Q-Q (Shapiro-Wilk %s)", fmt_p(sw$p.value)),
             x = res$theoretical, y = res$std))
qq_line <- data.frame(panel = checks$panel[33], slope = 1, intercept = 0)

g8 <- ggplot(checks, aes(x = x, y = y)) +
  geom_hline(yintercept = 0, colour = LIGHT, linetype = "dashed") +
  geom_abline(data = qq_line, aes(slope = slope, intercept = intercept),
              colour = RED) +
  geom_point(colour = BLUE, size = 3.5, alpha = 0.7) +
  facet_wrap(~ panel, scales = "free_x") +
  labs(title = "Backup: model assumption checks",
       subtitle = sprintf("Equal-variance (Brown-Forsythe) %s. The 0 in setting (no launch) has zero spread and drives most of the departure",
                          fmt_p(bf_p)),
       x = NULL, y = "Standardized residual") +
  theme_slide
save_slide(g8, "Backup_model_checks.png")

# =============================================================================
# 4. ANSWERS TO THE PROJECT QUESTIONS (printed summary)
# =============================================================================
sig_main <- eff$term[eff$type == "Main effect" & eff$significant]
sig_int  <- eff$term[eff$type == "Interaction" & eff$significant]
cat("\n================ ANSWERS ================\n")
cat("Q1. Significant main effects (alpha =", ALPHA, "):",
    paste(sig_main, collapse = ", "), "\n")
cat("Q2. Significant interactions:", paste(sig_int, collapse = ", "), "\n")
cat(sprintf("Q3. Targeting solution: Hook %d, Stop %d, Pin %d -> predicted %.1f in\n",
            best$hook, best$stop, best$pin, best$predicted))
cat(sprintf("    Coarse adjustment = Tension Pin and Hook; fine adjustment = Stop Angle (~%.1f in per step)\n",
            step))
cat(sprintf("Q4. Shot-to-shot SD = %.1f in. 95%% PI for the %d-shot average: %.1f to %.1f in.\n",
            sigma, N_SHOTS, tp$lower, tp$upper))
cat(sprintf("    Probability the %d-shot average lands within +/- %d in of %d in: %.0f%%\n",
            N_SHOTS, WINDOW, TARGET, 100 * p_hit))
if (!all(is.na(targeting_shots))) {
  cat(sprintf("    Lesson 29 result: average %.1f in (miss of %+.1f in)\n",
              mean(shots), mean(shots) - TARGET))
}
cat("\nGraphs saved to:", normalizePath(OUT), "\n")
