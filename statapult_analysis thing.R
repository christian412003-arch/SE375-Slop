# =============================================================================
# SE375 DOE Project - Statapult 2^3 Full Factorial Analysis
# Target distance: 30 inches
# Factors: Hook Position (1 / 5), Stop Angle (1 / 6), Tension Pin (1 / 4)
# 8 settings x 4 replicates = 32 shots
#
# Run the whole file. Statistical output prints in the Console; presentation
# graphs (16:9, slide-ready) are saved to a folder called "presentation_graphs"
# in your working directory and also shown in the Plots pane.
# =============================================================================

# ---- 0. Packages ------------------------------------------------------------
if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
library(ggplot2)

# ---- 1. Data ------------------------------------------------------------------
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

# Coded factors: -1 = low setting, +1 = high setting
statapult$A <- ifelse(statapult$hook == 5, 1, -1)   # Hook Position
statapult$B <- ifelse(statapult$stop == 6, 1, -1)   # Stop Angle
statapult$C <- ifelse(statapult$pin  == 4, 1, -1)   # Tension Pin

target <- 30

# ---- 2. Graph style (used by every chart) ------------------------------------
BLUE   <- "#257de0"   # main data color
ORANGE <- "#f47230"   # second color (negative effects, "high" lines)
RED    <- "#dc3c3d"   # target line only
INK    <- "#191919"   # titles
GREY   <- "#666666"   # axis text, subtitles

theme_slide <- theme_minimal(base_size = 18) +
  theme(
    plot.title         = element_text(face = "bold", size = 24, colour = INK),
    plot.subtitle      = element_text(size = 16, colour = GREY,
                                      margin = margin(b = 12)),
    plot.caption       = element_text(size = 12, colour = GREY),
    axis.title         = element_text(colour = GREY),
    axis.text          = element_text(colour = GREY),
    strip.text         = element_text(face = "bold", size = 17, colour = INK),
    panel.grid.minor   = element_blank(),
    panel.grid.major   = element_line(colour = "#e6e6e6", linewidth = 0.4),
    legend.position    = "top",
    legend.title       = element_text(colour = GREY),
    plot.margin        = margin(20, 30, 20, 20)
  )

out_dir <- "presentation_graphs"
dir.create(out_dir, showWarnings = FALSE)
save_slide <- function(p, name) {
  print(p)
  ggsave(file.path(out_dir, name), p, width = 13.33, height = 7.5, dpi = 200,
         bg = "white")
}

# ---- 3. Summary of each setting -----------------------------------------------
cells <- aggregate(distance ~ hook + stop + pin, data = statapult, FUN = mean)
cells$sd <- aggregate(distance ~ hook + stop + pin, data = statapult,
                      FUN = sd)$distance
cells$label <- paste0("Hook ", cells$hook, "  |  Stop ", cells$stop,
                      "  |  Pin ", cells$pin)
cat("\n===== Mean and SD of distance at each setting =====\n")
print(cells[order(cells$distance), c("hook", "stop", "pin", "distance", "sd")],
      row.names = FALSE, digits = 3)

# ---- 4. Full factorial model and ANOVA ----------------------------------------
model <- lm(distance ~ A * B * C, data = statapult)

cat("\n===== ANOVA table =====\n")
print(anova(model))
cat("\n===== Model coefficients =====\n")
print(summary(model))

# Effect = change in distance going from low to high = 2 x coefficient
coefs   <- summary(model)$coefficients[-1, ]
effects <- data.frame(
  term   = c("Hook Position", "Stop Angle", "Tension Pin",
             "Hook x Stop", "Hook x Pin", "Stop x Pin", "Hook x Stop x Pin"),
  effect = 2 * coefs[, "Estimate"],
  p      = coefs[, "Pr(>|t|)"]
)
cat("\n===== Effect estimates (inches, low -> high) =====\n")
print(effects[order(-abs(effects$effect)), ], row.names = FALSE, digits = 3)

cat("\n===== Shapiro-Wilk test (normality of residuals) =====\n")
print(shapiro.test(residuals(model)))

# ---- 5. Targeting solution -------------------------------------------------------
# Predict every possible setting; PI is for the AVERAGE of 3 targeting shots.
grid <- expand.grid(hook = 1:5, stop = 1:6, pin = 1:4)
grid$A <- (grid$hook - 3) / 2      # 1..5 -> -1..+1
grid$B <- (grid$stop - 3.5) / 2.5  # 1..6 -> -1..+1
grid$C <- (grid$pin - 2.5) / 1.5   # 1..4 -> -1..+1

pr     <- predict(model, newdata = grid, se.fit = TRUE)
se_avg <- sqrt(pr$se.fit^2 + summary(model)$sigma^2 / 3)
tcrit  <- qt(0.975, df.residual(model))
grid$predicted <- pr$fit
grid$lower     <- pr$fit - tcrit * se_avg
grid$upper     <- pr$fit + tcrit * se_avg
grid$miss      <- abs(grid$predicted - target)
grid <- grid[order(grid$miss), ]

cat("\n===== Settings predicted closest to", target, "inches =====\n")
print(round(head(grid[, c("hook", "stop", "pin", "predicted",
                          "lower", "upper")], 5), 1), row.names = FALSE)
best <- grid[1, ]

# =============================================================================
# 6. PRESENTATION GRAPHS
# =============================================================================

# ---- Graph 1: Every setting vs. the target ------------------------------------
statapult$label <- paste0("Hook ", statapult$hook, "  |  Stop ", statapult$stop,
                          "  |  Pin ", statapult$pin)
lvl <- cells$label[order(cells$distance)]
statapult$label <- factor(statapult$label, levels = lvl)
cells$label     <- factor(cells$label, levels = lvl)

g1 <- ggplot(cells, aes(y = label, x = distance)) +
  geom_vline(xintercept = target, colour = RED, linetype = "dashed",
             linewidth = 1) +
  annotate("text", x = target + 1, y = 0.6, label = "Target: 30 in",
           colour = RED, hjust = 0, size = 5.5, fontface = "bold") +
  geom_errorbar(aes(xmin = distance - sd, xmax = distance + sd),
                width = 0.25, colour = BLUE, linewidth = 0.8,
                orientation = "y") +
  geom_point(data = statapult, aes(x = distance), colour = GREY,
             alpha = 0.5, size = 2.5, position = position_jitter(height = 0.12,
                                                                  seed = 1)) +
  geom_point(colour = BLUE, size = 5) +
  geom_text(aes(label = sprintf("%.1f", distance)), vjust = -1.1,
            size = 5, colour = INK) +
  scale_x_continuous(limits = c(-2, 92), breaks = seq(0, 90, 15)) +
  labs(title = "No tested setting hits 30 in: the closest bracket it",
       subtitle = "Mean launch distance at each setting (blue = mean +/- 1 SD, grey = individual shots, n = 4 each)",
       x = "Launch distance (in)", y = NULL) +
  theme_slide + theme(panel.grid.major.y = element_blank())
save_slide(g1, "01_settings_vs_target.png")

# ---- Graph 2: Effect sizes (which factors matter) ------------------------------
effects$direction <- ifelse(effects$effect > 0, "Increases distance",
                            "Decreases distance")
effects$p_label <- ifelse(effects$p < 0.001, "p < 0.001",
                          sprintf("p = %.3f", effects$p))
effects$term <- factor(effects$term,
                       levels = effects$term[order(abs(effects$effect))])

g2 <- ggplot(effects, aes(x = effect, y = term, fill = direction)) +
  geom_col(width = 0.65) +
  geom_vline(xintercept = 0, colour = INK) +
  geom_text(aes(label = paste0(sprintf("%+.1f in", effect), "   (", p_label, ")"),
                hjust = ifelse(effect > 0, -0.08, 1.08)),
            size = 5, colour = INK) +
  scale_fill_manual(values = c("Increases distance" = BLUE,
                               "Decreases distance" = ORANGE)) +
  scale_x_continuous(limits = c(-72, 46), breaks = seq(-40, 20, 20)) +
  labs(title = "Tension pin, hook position, and stop angle drive distance",
       subtitle = "Effect = change in mean distance moving the factor from its low to high setting. All 7 terms significant at alpha = 0.05",
       x = "Effect on launch distance (in)", y = NULL, fill = NULL) +
  theme_slide + theme(panel.grid.major.y = element_blank())
save_slide(g2, "02_effect_sizes.png")

# ---- Graph 3: Main effects ---------------------------------------------------------
me <- function(var, name) {
  m  <- tapply(statapult$distance, statapult[[var]], mean)
  s  <- tapply(statapult$distance, statapult[[var]], sd) / sqrt(16)
  data.frame(factor = name, level = c("Low", "High"), mean = m, se = s)
}
main <- rbind(me("A", "Hook Position (1 to 5)"),
              me("B", "Stop Angle (1 to 6)"),
              me("C", "Tension Pin (1 to 4)"))
main$level <- factor(main$level, levels = c("Low", "High"))

g3 <- ggplot(main, aes(x = level, y = mean, group = factor)) +
  geom_hline(yintercept = target, colour = RED, linetype = "dashed") +
  geom_line(colour = BLUE, linewidth = 1.4) +
  geom_errorbar(aes(ymin = mean - 2 * se, ymax = mean + 2 * se),
                width = 0.08, colour = BLUE) +
  geom_point(colour = BLUE, size = 5) +
  geom_text(aes(label = sprintf("%.1f", mean)), hjust = -0.5, size = 5) +
  facet_wrap(~ factor) +
  scale_y_continuous(limits = c(0, 80)) +
  labs(title = "Main effects: raising the pin or hook shortens the shot",
       subtitle = "Mean distance at each level (error bars = +/- 2 SE, n = 16 per level). Dashed line = 30 in target",
       x = "Factor level", y = "Mean launch distance (in)") +
  theme_slide
save_slide(g3, "03_main_effects.png")

# ---- Graph 4: Interaction plots ---------------------------------------------------
ip <- function(xvar, tvar, title) {
  m <- aggregate(list(mean = statapult$distance),
                 by = list(x = statapult[[xvar]], tr = statapult[[tvar]]),
                 FUN = mean)
  data.frame(pair = title,
             x = factor(ifelse(m$x < 0, "Low", "High"), levels = c("Low", "High")),
             trace = ifelse(m$tr < 0, "Second factor LOW", "Second factor HIGH"),
             mean = m$mean)
}
inter <- rbind(ip("A", "B", "Hook (x-axis)  by  Stop (lines)"),
               ip("A", "C", "Hook (x-axis)  by  Pin (lines)"),
               ip("B", "C", "Stop (x-axis)  by  Pin (lines)"))
inter$trace <- factor(inter$trace,
                      levels = c("Second factor LOW", "Second factor HIGH"))

g4 <- ggplot(inter, aes(x = x, y = mean, colour = trace, group = trace)) +
  geom_line(linewidth = 1.4) +
  geom_point(size = 5) +
  facet_wrap(~ pair) +
  scale_colour_manual(values = c(BLUE, ORANGE)) +
  scale_y_continuous(limits = c(0, 80)) +
  labs(title = "Interactions: the Stop x Pin effect is the strongest",
       subtitle = "Non-parallel lines mean one factor's effect depends on the other's setting",
       x = "Level of x-axis factor", y = "Mean launch distance (in)",
       colour = NULL) +
  theme_slide
save_slide(g4, "04_interactions.png")

# ---- Graph 5: Residual checks -------------------------------------------------------
res <- data.frame(fitted = fitted(model), resid = residuals(model),
                  std = rstandard(model))

g5a <- ggplot(res, aes(x = fitted, y = resid)) +
  geom_hline(yintercept = 0, colour = GREY, linetype = "dashed") +
  geom_point(colour = BLUE, size = 4, alpha = 0.8) +
  labs(title = "Residuals vs. fitted values",
       subtitle = "Spread should be similar across fitted values. The 0-in setting has no spread at all",
       x = "Fitted distance (in)", y = "Residual (in)") +
  theme_slide
save_slide(g5a, "05a_residuals_vs_fitted.png")

g5b <- ggplot(res, aes(sample = std)) +
  geom_qq_line(colour = RED, linewidth = 1) +
  geom_qq(colour = BLUE, size = 4, alpha = 0.8) +
  labs(title = "Normal Q-Q plot of residuals",
       subtitle = sprintf("Points should follow the line. Shapiro-Wilk p = %.4f",
                          shapiro.test(residuals(model))$p.value),
       x = "Theoretical quantile", y = "Standardized residual") +
  theme_slide
save_slide(g5b, "05b_qq_plot.png")

# ---- Graph 6: Targeting map (predicted distance at every setting) ----------------
grid$pin_label <- paste("Tension Pin", grid$pin)
grid$txt_col   <- ifelse(grid$predicted > 45, "white", INK)
near <- grid[grid$miss <= 2, ]

g6 <- ggplot(grid, aes(x = factor(hook), y = factor(stop))) +
  geom_tile(aes(fill = predicted), colour = "white", linewidth = 1) +
  geom_tile(data = near, fill = NA, colour = ORANGE, linewidth = 1.6) +
  geom_text(aes(label = round(predicted), colour = txt_col), size = 4.5) +
  scale_colour_identity() +
  scale_fill_gradient(low = "#cce3fd", high = "#0e3d7e",
                      name = "Predicted\ndistance (in)") +
  facet_wrap(~ pin_label, nrow = 1) +
  labs(title = "Targeting map: predicted distance at every setting",
       subtitle = "Orange outline = predicted within 2 in of the 30 in target. Settings between tested levels assume a linear effect",
       x = "Hook position", y = "Stop angle") +
  theme_slide + theme(panel.grid = element_blank(),
                      legend.position = "right")
save_slide(g6, "06_targeting_map.png")

# ---- Graph 7: Best candidate settings with uncertainty ---------------------------
top <- head(grid, 5)
top$label <- paste0("Hook ", top$hook, "  |  Stop ", top$stop, "  |  Pin ", top$pin)
top$label <- factor(top$label, levels = rev(top$label))
top$pick  <- ifelse(seq_len(nrow(top)) == 1, "Recommended", "Alternative")

g7 <- ggplot(top, aes(x = predicted, y = label, colour = pick)) +
  geom_vline(xintercept = target, colour = RED, linetype = "dashed",
             linewidth = 1) +
  geom_errorbar(aes(xmin = lower, xmax = upper), width = 0.25,
                linewidth = 1, orientation = "y") +
  geom_point(size = 5) +
  geom_text(aes(label = sprintf("%.1f in  [%.1f, %.1f]", predicted, lower, upper)),
            vjust = -1.2, size = 5, colour = INK) +
  scale_colour_manual(values = c(Recommended = BLUE, Alternative = GREY)) +
  labs(title = sprintf("Recommended setting: Hook %d, Stop %d, Pin %d",
                       best$hook, best$stop, best$pin),
       subtitle = "Predicted average of 3 shots with 95% prediction interval. Dashed line = 30 in target",
       x = "Predicted distance (in)", y = NULL, colour = NULL) +
  theme_slide + theme(panel.grid.major.y = element_blank())
save_slide(g7, "07_recommended_setting.png")

cat("\nGraphs saved to:", normalizePath(out_dir), "\n")
