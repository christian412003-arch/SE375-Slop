# SE375-Slop[README.md](https://github.com/user-attachments/files/35958850/README.md)
<div align="center">

# Statapult Design of Experiments
### Analytical Write-Up · 2³ Full Factorial Screening Experiment

**SE375 – Statistics for Engineers** · United States Military Academy, West Point

CDT Dawson Jones · CDT Christian Yousefzadeh · CDT Bryson Hosea

![Course](https://img.shields.io/badge/Course-SE375-1f3a5f?style=flat-square)
![Design](https://img.shields.io/badge/Design-2%C2%B3%20Full%20Factorial-257de0?style=flat-square)
![Runs](https://img.shields.io/badge/Runs-32%20shots-4a4a4a?style=flat-square)
![Target](https://img.shields.io/badge/Target-30%20in-dc3c3d?style=flat-square)
![Language](https://img.shields.io/badge/Analysis-R%20%2B%20ggplot2-276DC3?style=flat-square&logo=r&logoColor=white)

</div>

---

## Results at a Glance

<table>
<tr>
<td align="center" width="25%"><h3>98.5%</h3><sub>of variation in launch distance explained by the model (R²)</sub></td>
<td align="center" width="25%"><h3>±3.5 in</h3><sub>shot-to-shot standard deviation</sub></td>
<td align="center" width="25%"><h3>Hook 1 · Stop 2 · Pin 4</h3><sub>recommended setting, predicted 30.0 in</sub></td>
<td align="center" width="25%"><h3>57%</h3><sub>chance the 3-shot average lands within ±2 in of target</sub></td>
</tr>
</table>

> [!IMPORTANT]
> **Bottom line:** All three factors and all four interactions are statistically significant. **Tension Pin** has the largest effect. The recommended setting of **Hook 1, Stop 2, Pin 4** is predicted to land at 30.0 in. The 95% prediction interval for a 3-shot average is **24.9 to 35.1 in**.

---

## Table of Contents

| | Section | | Section |
|:-:|:--|:-:|:--|
| 1 | [Problem Statement](#1-problem-statement) | 6 | [Q3 – Targeting Solution](#6-q3--targeting-solution) |
| 2 | [Experimental Design](#2-experimental-design) | 7 | [Q4 – Uncertainty](#7-q4--uncertainty-in-launch-outcomes) |
| 3 | [Data](#3-data) | 8 | [Model Adequacy](#8-model-adequacy) |
| 4 | [Q1 – Main Effects](#4-q1--main-effects) | 9 | [Limitations](#9-limitations) |
| 5 | [Q2 – Interactions](#5-q2--interaction-effects) | 10 | [Conclusions & Recommendations](#10-conclusions--recommendations) |

<sub>Appendices: [A. Statistical Model](#appendix-a--statistical-model) · [B. Reproducing the Analysis](#appendix-b--reproducing-the-analysis) · [C. Acknowledgment of Assistance](#appendix-c--acknowledgment-of-assistance)</sub>

---

## 1. Problem Statement

The team was assigned to configure the Statapult so that the ball lands at a target distance of **30 inches**. The analysis answers four questions:

| # | Question | Answer in brief |
|:-:|:--|:--|
| **Q1** | Which main factors significantly influence launch distance? | All three: Pin > Hook > Stop |
| **Q2** | Do notable interaction effects exist? | Yes. Stop × Pin and Hook × Stop are strong |
| **Q3** | What settings hit the 30 in target? | Hook 1, Stop 2, Pin 4 |
| **Q4** | How uncertain are the outcomes? | σ̂ = 3.5 in; 57% chance the 3-shot average lands within ±2 in |

---

## 2. Experimental Design

<table>
<tr><td valign="top" width="55%">

**Factors and levels**

| Factor | Code | Low (−1) | High (+1) |
|:--|:-:|:-:|:-:|
| Hook Position | A | 1 | 5 |
| Stop Angle | B | 1 | 6 |
| Tension Pin | C | 1 | 4 |

</td><td valign="top" width="45%">

**Design summary**

| | |
|:--|:--|
| Design | 2³ full factorial |
| Treatment combinations | 8 |
| Replicates | 4 |
| Total shots | 32 |
| Error degrees of freedom | 24 |

</td></tr>
</table>

**Why a full factorial.** The team chose the full factorial over the fractional design in the project proposal. A full factorial runs every high/low combination, so all main effects and interactions can be estimated without confounding them with one another. This mattered here, because three of the four interactions turned out to be large.

**Why replicate.** Four replicates of each combination provide a direct estimate of pure shot-to-shot error. Every significance test and prediction interval in this report depends on that estimate.

---

## 3. Data

| Hook | Stop | Pin | Rep 1 | Rep 2 | Rep 3 | Rep 4 | **Mean** | **SD** |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 5 | 1 | 4 | 0 | 0 | 0 | 0 | **0.0** | 0.0 |
| 1 | 1 | 4 | 26 | 23 | 24 | 25 | **24.5** | 1.3 |
| 5 | 6 | 4 | 33 | 32 | 36 | 33 | **33.5** | 1.7 |
| 5 | 1 | 1 | 36 | 41 | 43 | 42 | **40.5** | 3.1 |
| 1 | 6 | 4 | 51 | 54 | 52 | 51 | **52.0** | 1.4 |
| 5 | 6 | 1 | 60 | 59 | 61 | 60 | **60.0** | 0.8 |
| 1 | 6 | 1 | 69 | 67 | 75 | 86 | **74.3** | 8.5 |
| 1 | 1 | 1 | 83 | 82 | 79 | 77 | **80.3** | 2.8 |

<sub>All distances in inches. Rows are sorted by mean distance.</sub>

> [!NOTE]
> **Field observations**
> - **No-launch shots.** At Hook 5 / Stop 1 / Pin 4, the ball struck the frame on every shot and never cleared the device. These shots were recorded as 0 in.
> - **Measurement difficulty.** At high-energy settings, landing spots were hard to pinpoint. This likely explains the 8.5 in spread at Hook 1 / Stop 6 / Pin 1.
> - **Operator change.** A different operator ran the Statapult on targeting day, which added variation the experiment did not control.

---

## 4. Q1 – Main Effects

<p align="center"><img src="presentation_graphs/Q1_main_effects.png" width="90%" alt="Main effects plot"></p>

| Factor | Mean at Low | Mean at High | **Effect** | t | p |
|:--|:-:|:-:|:-:|:-:|:-:|
| Tension Pin (1 → 4) | 63.8 in | 27.5 in | **−36.3 in** | −29.37 | < 0.001 |
| Hook Position (1 → 5) | 57.8 in | 33.5 in | **−24.3 in** | −19.65 | < 0.001 |
| Stop Angle (1 → 6) | 36.3 in | 54.9 in | **+18.6 in** | +15.09 | < 0.001 |

### Interpretation

- **Tension Pin dominates.** Moving from Pin 1 to Pin 4 shortens the average shot by about 36 in, more than ten times the shot-to-shot noise. Pin is also the only factor whose high-level mean (27.5 in) falls below the target, which makes it the primary lever for reaching 30 in.
- **Hook Position is second.** Moving from Hook 1 to Hook 5 shortens the shot by about 24 in.
- **Stop Angle works in the opposite direction.** It is the only factor that *increases* distance as its setting rises (+18.6 in).

---

## 5. Q2 – Interaction Effects

<p align="center"><img src="presentation_graphs/Q2_interactions.png" width="90%" alt="Interaction plots"></p>

| Interaction | **Effect** | t | p | Assessment |
|:--|:-:|:-:|:-:|:--|
| Stop × Pin | **+11.9 in** | 9.62 | < 0.001 | Strong |
| Hook × Stop | **+7.9 in** | 6.38 | < 0.001 | Strong |
| Hook × Stop × Pin | **−4.9 in** | −3.95 | < 0.001 | Moderate; driven by the no-launch cell |
| Hook × Pin | **+2.8 in** | 2.23 | 0.036 | Marginal |

<p align="center"><img src="presentation_graphs/Q1Q2_significance_pareto.png" width="90%" alt="Pareto chart of effects"></p>

### Interpretation

- **Stop × Pin is the key interaction.** At Pin 1, raising the stop angle adds little distance. At Pin 4, it adds roughly 30 in. This is why Stop Angle works well as a fine-tuning control once the pin is set.
- **Hook × Stop.** Stop Angle has a stronger effect when the hook is at position 5.
- **The three-way term** is inflated by the Hook 5 / Stop 1 / Pin 4 corner. The model treats that failure to launch as a true distance of 0 in.
- **Hook × Pin** passes the cutoff only narrowly and is the result most sensitive to the assumption violations in [Section 8](#8-model-adequacy).

> [!TIP]
> **Practical takeaway:** Because the interactions are significant, the main effects cannot simply be added together. All predictions in this report use the full factorial model.

---

## 6. Q3 – Targeting Solution

The model was used to predict the distance at all **120 allowable settings** (5 hooks × 6 stops × 4 pins). Settings were ranked by how close the prediction was to 30 in. Ties were broken in favor of settings that require less interpolation between tested levels.

<p align="center"><img src="presentation_graphs/Q3_targeting_map.png" width="95%" alt="Targeting map"></p>

| Rank | Hook | Stop | Pin | Predicted | 95% PI (3-shot average) | Untested levels |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 🥇 | **1** | **2** | **4** | **30.0 in** | **24.9 – 35.1 in** | 1 |
| 2 | 2 | 3 | 4 | 30.0 in | 25.3 – 34.6 in | 2 |
| 3 | 3 | 4 | 4 | 30.6 in | 26.0 – 35.1 in | 2 |
| 4 | 5 | 4 | 3 | 30.8 in | 26.2 – 35.4 in | 2 |

### The adjustment dial

<p align="center"><img src="presentation_graphs/Q3_adjustment_dial.png" width="90%" alt="Stop angle adjustment dial"></p>

With Hook 1 and Pin 4 locked, each step in Stop Angle moves the shot by about **5.5 in**:

| Stop Angle | 1 | **2** | 3 | 4 | 5 | 6 |
|:--|:-:|:-:|:-:|:-:|:-:|:-:|
| **Predicted distance** | 24.5 in | **30.0 in** | 35.5 in | 41.0 in | 46.5 in | 52.0 in |

### Interpretation

- **Coarse adjustment comes from Pin and Hook.** At Pins 1 and 2, every allowable combination overshoots the target.
- **Fine adjustment comes from Stop Angle,** in steps of about 5.5 in.
- **Why Hook 1 / Stop 2 / Pin 4.** It is one step away from a tested corner (Hook 1 / Stop 1 / Pin 4, which averaged 24.5 in with SD = 1.3 in), so only one factor requires interpolation. Two tested corners bracket the target, at 24.5 in and 33.5 in, but neither hits 30 in directly.
- **Correction rule.** If shots land about 5 in short, raise the stop angle by one step. If they land about 5 in long, lower it by one step.

---

## 7. Q4 – Uncertainty in Launch Outcomes

<p align="center"><img src="presentation_graphs/Q4_shot_variability.png" width="90%" alt="Shot variability by setting"></p>

The pooled shot-to-shot standard deviation is **3.5 in**. Within individual settings, the SD ranged from about **1 to 9 in**. The largest spread occurred at the long-range settings, where landing spots were hardest to observe.

<p align="center"><img src="presentation_graphs/Q4_targeting_uncertainty.png" width="90%" alt="Predicted outcome distribution at targeting setting"></p>

**Uncertainty at Hook 1 · Stop 2 · Pin 4**

| Quantity | Single shot | **Average of 3 shots** |
|:--|:-:|:-:|
| Predicted mean | 30.0 in | **30.0 in** |
| Standard error of prediction | 3.78 in | **2.48 in** |
| 95% prediction interval | 22.2 – 37.8 in | **24.9 – 35.1 in** |
| P(within ±2 in of target) | 40% | **57%** |

### Interpretation

- The **prediction interval** combines two sources of uncertainty: error in the fitted model and the random shot-to-shot noise of the Statapult. It describes where a *future 3-shot average* is expected to land. It is not a confidence interval for the true mean.
- **Averaging three shots** reduces the spread by about one third, which raises the chance of landing within ±2 in from about 40% to about 57%.
- Even at the best setting, there is roughly a **43% chance of missing by more than 2 in**. This reflects the device's inherent variability, not a flaw in the targeting solution.

---

## 8. Model Adequacy

<p align="center"><img src="presentation_graphs/Backup_model_checks.png" width="90%" alt="Residual diagnostics"></p>

| Assumption | Test | Result | Verdict |
|:--|:--|:--|:-:|
| Normality of residuals | Shapiro–Wilk | W = 0.831, p < 0.001 | ❌ Fails |
| Equal variance across settings | Brown–Forsythe | F = 3.25, p = 0.014 | ❌ Fails |
| Independence | Run order | Standard order, not randomized | ⚠️ Not verified |

> [!WARNING]
> **The model does not pass the LINE assumptions.** The main cause is the no-launch cell, where four identical 0 in values have zero spread. A second contributor is measurement noise at the high-energy settings.

### What still holds

| Finding | Robust? | Reason |
|:--|:-:|:--|
| Main effects significant | ✅ Yes | \|t\| from 15 to 29, far beyond the 2.06 cutoff |
| Stop × Pin and Hook × Stop significant | ✅ Yes | \|t\| from 6 to 10 |
| Hook × Pin significant | ⚠️ Uncertain | t = 2.23, just above the cutoff |
| Prediction interval and 57% hit probability | ⚠️ Approximate | These depend directly on normality and a single pooled variance |

The observed spread near the recommended setting (SD ≈ 1.3 in) is smaller than the pooled σ̂, so the true prediction interval may be narrower than reported.

---

## 9. Limitations

| # | Limitation | Impact |
|:-:|:--|:--|
| 1 | **No-launch outcomes recorded as 0 in** | Inflates the three-way interaction and causes the assumption violations |
| 2 | **Stop 2 was interpolated, not tested** | Assumes distance changes linearly between Stop 1 and Stop 6; a two-level design cannot detect curvature |
| 3 | **Run order not randomized** | Drift over time (band fatigue, operator fatigue) could be confounded with the factor effects |
| 4 | **Landing-point measurement error** | Adds noise beyond the device's true variability, especially at long range |
| 5 | **Operator change** | A source of variation the experiment did not estimate |
| 6 | **Single device** | Results apply only to this Statapult, ball and setup |

---

## 10. Conclusions & Recommendations

### Conclusions

1. **All three factors significantly affect launch distance.** In order of influence: Tension Pin, Hook Position, Stop Angle.
2. **The factors interact.** Stop × Pin and Hook × Stop are the interactions that matter in practice.
3. **Hook 1 · Stop 2 · Pin 4 is the recommended targeting solution,** with a predicted distance of 30.0 in.
4. **The Statapult is inherently variable** (σ̂ ≈ 3.5 in). The 3-shot average has about a 57% chance of landing within ±2 in of the target.

### Recommendations for future work

- [ ] Fire **confirmation shots** at Hook 1 / Stop 2 / Pin 4 to validate the interpolated prediction
- [ ] Add **center points**, or test Stop 2 directly, to check for curvature
- [ ] **Randomize run order** to guard against drift over time
- [ ] Improve **landing measurement**, for example with a marked surface or video
- [ ] **Exclude or separately model** no-launch outcomes instead of recording them as 0 in
- [ ] **Standardize the operator**, or include the operator as a blocking factor

---

## Appendix A – Statistical Model

Factors were coded to a −1 to +1 scale. The coding is linear, so the model can predict intermediate settings:

```text
A = (Hook − 3) / 2        B = (Stop − 3.5) / 2.5        C = (Pin − 2.5) / 1.5
```

Full factorial regression model:

```text
Distance = β0 + β1·A + β2·B + β3·C + β12·AB + β13·AC + β23·BC + β123·ABC + ε
```

| Statistic | Value |
|:--|:-:|
| R² | 0.985 |
| Residual SD (σ̂) | 3.49 in |
| Residual degrees of freedom | 24 |
| Critical t (α = 0.05, two-sided) | 2.064 |

An **effect** is the change in mean distance from a factor's low level to its high level, which equals 2 × its coded coefficient.

<details>
<summary><b>Prediction interval formula</b></summary>

<br>

For the average of *n* shots at a new setting **x₀**:

```text
SE = sqrt( SE(fit)² + σ̂² / n )
PI = ŷ(x₀) ± t(0.975, 24) · SE
```

</details>

---

## Appendix B – Reproducing the Analysis

**Requirements:** R ≥ 4.0 and the `ggplot2` package (installed automatically if missing).

**Run:** Open `FInalSlopject375.R` in RStudio and click **Source**. Results print to the console, and slide-ready graphs are saved to `presentation_graphs/`.

<details>
<summary><b>Output graphs</b></summary>

<br>

| File | Content |
|:--|:--|
| `Q1Q2_significance_pareto.png` | Pareto chart of \|t\| for all effects, with significance cutoff |
| `Q1_main_effects.png` | Main effects plot with ±2 SE error bars |
| `Q2_interactions.png` | Two-factor interaction plots |
| `Q3_targeting_map.png` | Predicted distance at all 120 settings |
| `Q3_adjustment_dial.png` | Stop Angle dial at Hook 1 / Pin 4 |
| `Q4_shot_variability.png` | Every shot at every setting, with per-setting SD |
| `Q4_targeting_uncertainty.png` | Predicted distribution at the targeting setting |
| `Backup_model_checks.png` | Residual and Q-Q diagnostics |

</details>

<details>
<summary><b>Adjustable parameters</b></summary>

<br>

| Parameter | Default | Meaning |
|:--|:--|:--|
| `TARGET` | `30` | Target distance (in) |
| `ALPHA` | `0.05` | Significance level |
| `N_SHOTS` | `3` | Shots averaged on targeting day |
| `WINDOW` | `2` | "On target" tolerance (± in) |
| `targeting_setting` | Hook 1, Stop 2, Pin 4 | Setting used on targeting day |
| `targeting_shots` | `NA, NA, NA` | Targeting-day distances; when entered, they are overlaid on the Q4 graph |

</details>

<details>
<summary><b>Repository structure</b></summary>

<br>

```text
.
├── README.md                     ← this write-up
├── FInalSlopject375.R            ← complete analysis script
├── Project_Proposal_Excel.xlsx   ← experimental setup and raw data
├── SE375_Project_Slides.pdf      ← final presentation
└── presentation_graphs/          ← generated by the R script
```

</details>

---

## Appendix C – Acknowledgment of Assistance

**Claude (Anthropic).** Claude helped develop the R analysis code and drafted this write-up from the team's code, data and slides. All results come from the team's own experimental data, and the team reviewed the interpretations.

**ChatGPT (OpenAI).** ChatGPT generated a 15-slide outline for the presentation template. The team wrote all slide content.

Full documentation, including prompts and conversation links, is on slide 15 of `SE375_Project_Slides.pdf`.

---

<div align="center">
<sub>SE375 – Statistics for Engineers · West Point, NY · December 2026</sub>
</div>
