# Advertising Budget & Sales Performance — Statistical Analysis in R

A comprehensive statistical analysis of advertising expenditure across TV, Radio, and Newspaper channels and their impact on sales performance, using a dataset of 200 market observations. Conducted as part of the MATH40031: Statistical Data Analysis & Visualisation module at the University of Leicester.

---

## Business Question

> **How should a company allocate its advertising budget across TV, Radio, and Newspaper channels to maximise sales?**

---

## Dataset

- **Source:** [Kaggle — Advertising Dataset](https://www.kaggle.com/datasets/ashydv/advertisingdataset?resource=download)
- **Observations:** 200 market-level records
- **Predictors:** TV, Radio, and Newspaper advertising expenditure (each in $1,000s)
- **Target variable:** Sales — product sales in millions of dollars ($M)

---

## Analysis Pipeline

This project follows a full statistical analysis workflow across five stages:

```
Raw Data
   │
   ▼
1. Exploratory Data Analysis (EDA)
   │  → Summary statistics, distributions, skewness, kurtosis
   ▼
2. Correlation Analysis
   │  → Pearson correlation + partial correlations
   ▼
3. Regression Modelling
   │  → Simple linear regression (TV only)
   │  → Multiple linear regression (all channels)
   │  → Model diagnostics & assumption testing
   ▼
4. Group Comparison Analysis
   │  → 2-group t-test (Low vs High sales)
   │  → 4-group ANOVA (sales quartiles)
   │  → Kruskal-Wallis non-parametric test
   │  → Tukey HSD post-hoc analysis
   ▼
5. Dimension Reduction & Pattern Recognition
      → Principal Component Analysis (PCA)
      → Hierarchical Clustering
```

---

## Key Findings

### Correlation
| Channel | Correlation with Sales | Significant? |

| TV | 0.901 |  Yes (p < 0.001) |
| Radio | 0.350 |  Yes (p < 0.001) |
| Newspaper | 0.158 | Weak (p = 0.025) |

Partial correlation analysis showed that Newspaper's relationship with Sales became negligible once TV and Radio were controlled for.

### Simple Linear Regression (TV → Sales)
- **Equation:** `Sales = 6.97 + 0.055 × TV`
- Every additional $1,000 spent on TV advertising is associated with a **$55,000 increase in sales**
- **R² = 0.81** — TV alone explains 81% of variation in sales
- 95% CI for TV coefficient: [0.052, 0.059]

### Multiple Linear Regression (All Channels)
- **Equation:** `Sales = 4.63 + 0.054·TV + 0.107·Radio + 0.0003·Newspaper`
- **R² = 0.903** — all three channels together explain 90.3% of sales variation
- TV and Radio are statistically significant predictors (p < 0.001)
- **Newspaper is not significant** (p = 0.954) once TV and Radio are included
- Radio has the **largest marginal impact** — each additional $1,000 on Radio yields ~$107,000 in sales vs $54,000 for TV

### Model Diagnostics
- **Breusch-Pagan test** (heteroscedasticity): p = 0.263 — no evidence of heteroscedasticity 
- **Shapiro-Wilk test** (normality): p = 0.0016 — slight deviation, but negligible given n = 200
- **VIF scores** — TV: 1.00, Radio: 1.14, Newspaper: 1.15 — no multicollinearity concerns 
- Cook's distance: no observations exert extreme influence on the model

### Group Comparison Analysis
- **Two-group t-test:** High-sales markets spend significantly more on TV (mean $221,960 vs $75,060) and slightly more on Radio — Newspaper difference was non-significant (p = 0.21)
- **One-way ANOVA:** TV (F = 277.7, p < 0.001) and Radio (F = 13.69, p < 0.001) expenditure differ significantly across sales quartiles — Newspaper does not (p = 0.245)
- **Kruskal-Wallis test:** Confirmed ANOVA results using a non-parametric approach
- **Tukey HSD:** All TV pairwise comparisons were significant — radio differences were primarily driven by the Extreme sales group

### PCA & Hierarchical Clustering
- PC1 and PC2 together explain **78.5%** of total variance in advertising patterns
- Radio and Newspaper load strongly on PC1; TV loads more strongly on PC2
- Hierarchical clustering revealed **3 distinct market types:**
  - **Cluster 1 (64 markets):** High spend across all channels — balanced multi-channel strategy
  - **Cluster 2 (60 markets):** Low advertising expenditure across all media
  - **Cluster 3 (76 markets):** Very high TV spend, low Radio and Newspaper — TV-dominant strategy

### Business Recommendation
> Allocate the majority of advertising budget to **TV** for consistent, long-term sales performance, and **Radio** for the highest short-term marginal return. **Newspaper advertising does not significantly contribute to sales** once TV and Radio are included and should be critically reassessed.

---

## Tech Stack

| Tool | Purpose |
|---|---|
| R / RStudio | Core statistical language and environment |
| Base R `stats` | `lm()`, `cor()`, `cor.test()`, `t.test()`, `aov()` |
| `pcor()` | Partial correlation analysis |
| `lmtest` | Breusch-Pagan heteroscedasticity test |
| `car` | VIF multicollinearity assessment |
| `ggplot2` | All visualisations — histograms, boxplots, scatter plots, residual plots |
| `FactoMineR` / Base R PCA | Principal Component Analysis |

---

## Repository Structure

```
├── advertising_analysis.R     # Full analysis script
└── README.md                  # Project documentation
```

---

## How to Run

```r
# Clone the repository and open in RStudio

# Install required packages
install.packages(c("ggplot2", "dplyr", "lmtest", "car", "ppcor"))

# Run the full analysis
source("advertising_analysis.R")
```

---

## What I Would Build Next

- Add **interaction terms** (e.g. TV × Radio) to test whether channels amplify each other's effect
- Apply **polynomial regression** to explore non-linear spend-to-sales relationships
- Build a **budget optimisation model** — given a fixed total budget, find the allocation across channels that maximises predicted sales
- Recreate the full pipeline in **Python** using `statsmodels` and `scikit-learn` for cross-language comparison
- Automate the analysis as an **R Markdown report** with embedded visualisations for a cleaner stakeholder-ready output

---

## Author

**Fridtjof Agbor** — MSc Data Science, University of Leicester
[GitHub](https://github.com/fridtjof365) | [LinkedIn](#)
