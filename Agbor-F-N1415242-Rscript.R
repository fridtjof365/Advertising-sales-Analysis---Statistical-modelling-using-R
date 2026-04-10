getwd()


#Environment Setup

# Import relevant libraries
library(tidyverse)
library(psych)
library(ggplot2)
library(lmtest)
library(car)
library(corrplot)
library(ppcor)
library(GGally)

#Data Loading and Summary

#Task 1: Data import and initial inspection 

# Summarise the data set
advertising_data <- read.csv("advertising.csv", header = TRUE)
advertising_data
attach(advertising_data)
summary(advertising_data)
glimpse(advertising_data)
describe(advertising_data)


#Data Quality Check

# Check missing values
colSums(is.na(advertising_data))


#Outlier Check (Boxplots)

# Boxplots to identify outliers
ggplot(advertising_data, mapping = aes(y = TV)) +
  geom_boxplot() +
  labs(title = "TV expenditure boxplot", y = "TV(1000$)")

ggplot(advertising_data, mapping = aes(y = Radio)) +
  geom_boxplot() +
  labs(title = "Radio expenditure boxplot", y = "Radio(1000$)")

ggplot(advertising_data, mapping = aes(y = Sales)) +
  geom_boxplot() +
  labs(title = "Sales boxplot", y = "Sales(M$)")

ggplot(advertising_data, mapping = aes(y = Newspaper)) +
  geom_boxplot() +
  labs(title = "Newspaper expenditure boxplot", y = "Newspaper(1000$)")


# Distribution Check (Histograms)
#Histo gram graphs for each varriable includinglines to help better understand the distribution

# Histogram for expenditures on TV
ggplot(advertising_data, aes(x = TV)) +
  geom_histogram(aes(y = ..density..), bins = 20, fill = "skyblue") +
  geom_density(color = "darkblue", linewidth = 1)+    
  labs(title = "TV expenditure distribution",
       x = "TV(1000$)",
       y = "Density")

# Histogram for expenditures on Radio
ggplot(advertising_data, aes(x = Radio)) +
  geom_histogram(aes(y = ..density..), bins = 20, fill = "lightgreen") +
  geom_density(color = "darkgreen", linewidth = 1)+
  labs(title = "Radio Expenditure Distribution",
       x = "Radio(1000$)",
       y = "Density")

# Histogram for expenditures on Newspaper 
ggplot(advertising_data, aes(x = Newspaper)) +
  geom_histogram(aes(y = ..density..), bins = 20, fill = "orange") +
  geom_density(color = "red", linewidth = 1)+
  labs(title = "Newspaper Expenditure Distribution",
       x = "Newspaper(1000$)",
       y = "Density")

# Histogram for Sales
ggplot(advertising_data, aes(x = Sales)) +
  geom_histogram(aes(y = ..density..), bins = 20, fill = "plum") +
  geom_density(color = "purple4", linewidth = 1) +
  labs(title = " Sales Distribution",
       x = "Sales(M$)",
       y = "Density")

# Task 2 – Correlation Analysis

# Pearson correlation matrix
cor_matrix <- cor(advertising_data[, c("TV", "Radio", "Newspaper", "Sales")])
cor_matrix

# Visualise the correlation matrix
corrplot(cor_matrix,
         method = "number",
         type = "upper",
         tl.col = "black")

# Individual Pearson correlation tests with Sales
cor.test(advertising_data$TV, advertising_data$Sales)
cor.test(advertising_data$Radio, advertising_data$Sales)
cor.test(advertising_data$Newspaper, advertising_data$Sales)

# Check correlation among predictors (multicollinearity check)
cor(advertising_data[, c("TV", "Radio", "Newspaper")])

# Optional: Non-parametric correlation (robust check)
cor(advertising_data[, c("TV", "Radio", "Newspaper", "Sales")],
    method = "spearman")

# Partial correlation controlling for other predictors
pcor(advertising_data[, c("TV", "Radio", "Newspaper", "Sales")])

#Task 3  Simple linear regression

# Regression models
lm_sales <- lm(Sales ~ TV, data = advertising_data)
summary(lm_sales)
confint(lm_sales)

# Scatter plot with fitted Lm line for Tv expenditure against Slales
ggplot(advertising_data, aes(x = TV, y = Sales)) +
  geom_point(color = "steelblue") +
  geom_smooth(method = "lm", se = FALSE, color = "red") +
  labs(
    title = "Relationship between TV Advertising and Sales",
    x = "TV Advertising Expenditure ($1000)",
    y = "Sales (thousands of units)"
  ) +
  theme_minimal()

#Task 4: Multiple linear regression 

# Multiple regression model
lm_sales_multi <- lm(Sales ~ TV + Radio + Newspaper, data = advertising_data)
summary(lm_sales_multi)
confint(lm_sales_multi)

# Simple regression for Newspaper (for comparison)
lm_news_simple <- lm(Sales ~ Newspaper, data = advertising_data)
summary(lm_news_simple)

# Scatter plots with labels
ggplot(advertising_data, aes(x = TV, y = Sales)) +
  geom_point(color = "steelblue") +
  geom_smooth(method = "lm", se = FALSE, color = "red") +
  labs(
    title = "Sales vs TV Advertising",
    x = "TV Expenditure ($1000)",
    y = "Sales (M$)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Radio, y = Sales)) +
  geom_point(color = "darkgreen") +
  geom_smooth(method = "lm", se = FALSE, color = "red") +
  labs(
    title = "Sales vs Radio Advertising",
    x = "Radio Expenditure ($1000)",
    y = "Sales (M$)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Newspaper, y = Sales)) +
  geom_point(color = "orange") +
  geom_smooth(method = "lm", se = FALSE, color = "red") +
  labs(
    title = "Sales vs Newspaper Advertising",
    x = "Newspaper Expenditure ($1000)",
    y = "Sales (M$)"
  ) +
  theme_minimal()

#Task 5: Model diagnostics and assumptions 

# Diagnostic plots and tests
# Diagnostic plots
par(mfrow = c(1,2))

plot(
  lm_sales_multi$fitted.values,
  resid(lm_sales_multi),
  xlab = "Fitted Values",
  ylab = "Residuals",
  main = "Residuals vs Fitted"
)
abline(h = 0, col = "red")

qqnorm(resid(lm_sales_multi))
qqline(resid(lm_sales_multi), col = "red")

# Outlier detection
std_res <- rstandard(lm_sales_multi)
which(abs(std_res) > 2)   # potential outliers

# Leverage
lev <- hatvalues(lm_sales_multi)
threshold_lev <- 2*(length(coef(lm_sales_multi)))/nrow(advertising_data)

which(lev > threshold_lev)

# Influential points (Cook's distance)
cook <- cooks.distance(lm_sales_multi)
threshold_cook <- 4/nrow(advertising_data)

which(cook > threshold_cook)

# Heteroscedasticity test
bptest(lm_sales_multi)

# Normality test
shapiro.test(resid(lm_sales_multi))

# Multicollinearity
vif(lm_sales_multi)


# Extract regression coefficients
coef(lm_sales_multi)

beta_TV <- coef(lm_sales_multi)["TV"]
beta_Radio <- coef(lm_sales_multi)["Radio"]

# Additional marketing budget (in $1000)
extra_budget <- 10

# Expected change in sales
sales_increase_TV <- beta_TV * extra_budget
sales_increase_Radio <- beta_Radio * extra_budget

sales_increase_TV
sales_increase_Radio

# Task7: ANOVA and T-Tests 

#  Create Sales groups

# Compute the median Sales value.
# This will be used to split the dataset into two groups for the t-tests.
median_sales <- median(advertising_data$Sales)

# Create a new variable Sales_split2 to classify markets into Low or High sales.
# This allows comparison of advertising expenditure between two sales levels.
advertising_data$Sales_split2 <- ifelse(
  advertising_data$Sales <= median_sales,
  "Low",
  "High"
)

# Convert to factor so R treats this as a categorical variable in statistical tests.
advertising_data$Sales_split2 <- factor(
  advertising_data$Sales_split2,
  levels = c("Low", "High")
)

# Display group sizes to confirm the split worked correctly.
table(advertising_data$Sales_split2)

#  Four-group split using quartiles
# Compute quartiles of the Sales variable.
# This allows us to examine more detailed differences across sales performance levels.
q <- quantile(advertising_data$Sales, probs = c(0, 0.25, 0.5, 0.75, 1))

# Create four categories: Low, Medium, High, Extreme.
# This grouping is required for the ANOVA analysis.
advertising_data$Sales_split4 <- cut(
  advertising_data$Sales,
  breaks = q,
  include.lowest = TRUE,
  labels = c("Low", "Medium", "High", "Extreme")
)

# Check the number of observations in each quartile group.
table(advertising_data$Sales_split4)

# 3. Descriptive statistics by group
# Calculate mean advertising expenditure for each group.
# This helps understand how spending patterns differ across sales levels.
aggregate(cbind(TV, Radio, Newspaper) ~ Sales_split2,
          data = advertising_data,
          mean)

aggregate(cbind(TV, Radio, Newspaper) ~ Sales_split4,
          data = advertising_data,
          mean)


# Assumption checks (variance equality)
# Levene's Test checks whether group variances are equal.
# This is an important assumption for both t-tests and ANOVA.
# If variances differ strongly, alternative tests may be needed.
leveneTest(TV ~ Sales_split2, data = advertising_data)
leveneTest(Radio ~ Sales_split2, data = advertising_data)
leveneTest(Newspaper ~ Sales_split2, data = advertising_data)


# Two-group comparisons: t-tests
# Independent t-tests compare the mean expenditure between Low and High sales groups.
# This determines whether advertising spending differs significantly between these markets.
t.test(TV ~ Sales_split2, data = advertising_data)
t.test(Radio ~ Sales_split2, data = advertising_data)
t.test(Newspaper ~ Sales_split2, data = advertising_data)

# 6. Visualisation for two groups

# Boxplots visually show the distribution of advertising expenditure
# between Low and High sales markets.
ggplot(advertising_data, aes(x = Sales_split2, y = TV, fill = Sales_split2)) +
  geom_boxplot() +
  labs(
    title = "TV Expenditure by Sales Group",
    x = "Sales Group",
    y = "TV Expenditure ($1000)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Sales_split2, y = Radio, fill = Sales_split2)) +
  geom_boxplot() +
  labs(
    title = "Radio Expenditure by Sales Group",
    x = "Sales Group",
    y = "Radio Expenditure ($1000)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Sales_split2, y = Newspaper, fill = Sales_split2)) +
  geom_boxplot() +
  labs(
    title = "Newspaper Expenditure by Sales Group",
    x = "Sales Group",
    y = "Newspaper Expenditure ($1000)"
  ) +
  theme_minimal()

# Assumption checks for ANOVA
# Levene’s test is repeated for the four-group split to ensure
# the equal variance assumption is satisfied before running ANOVA.
leveneTest(TV ~ Sales_split4, data = advertising_data)
leveneTest(Radio ~ Sales_split4, data = advertising_data)
leveneTest(Newspaper ~ Sales_split4, data = advertising_data)

#  ANOVA models
# One-way ANOVA tests whether mean advertising expenditure differs
# across the four Sales groups (Low, Medium, High, Extreme).
anova_tv <- aov(TV ~ Sales_split4, data = advertising_data)
anova_radio <- aov(Radio ~ Sales_split4, data = advertising_data)
anova_news <- aov(Newspaper ~ Sales_split4, data = advertising_data)

summary(anova_tv)
summary(anova_radio)
summary(anova_news)

# Non-parametric robustness check
# Kruskal-Wallis is a non-parametric alternative to ANOVA.
# This is included to confirm results even if normality assumptions are weak.
kruskal.test(TV ~ Sales_split4, data = advertising_data)
kruskal.test(Radio ~ Sales_split4, data = advertising_data)
kruskal.test(Newspaper ~ Sales_split4, data = advertising_data)

#Post-hoc comparisons
# Tukey's HSD identifies exactly which group pairs differ significantly
# after ANOVA finds a significant overall difference.
TukeyHSD(anova_tv)
TukeyHSD(anova_radio)
TukeyHSD(anova_news)

#  Visualisation across quartiles
# Boxplots help visualise how advertising expenditure varies
# across the four levels of Sales performance.
ggplot(advertising_data, aes(x = Sales_split4, y = TV, fill = Sales_split4)) +
  geom_boxplot() +
  labs(
    title = "TV Expenditure Across Sales Quartiles",
    x = "Sales Group",
    y = "TV Expenditure ($1000)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Sales_split4, y = Radio, fill = Sales_split4)) +
  geom_boxplot() +
  labs(
    title = "Radio Expenditure Across Sales Quartiles",
    x = "Sales Group",
    y = "Radio Expenditure ($1000)"
  ) +
  theme_minimal()

ggplot(advertising_data, aes(x = Sales_split4, y = Newspaper, fill = Sales_split4)) +
  geom_boxplot() +
  labs(
    title = "Newspaper Expenditure Across Sales Quartiles",
    x = "Sales Group",
    y = "Newspaper Expenditure ($1000)"
  ) +
  theme_minimal()
#PCA acnalysis(Task 7)

# Select only advertising expenditure variables
advertising_pca_data <- advertising_data[, c("TV", "Radio", "Newspaper")]

# Standardise variables
advertising_scaled <- scale(advertising_pca_data)
# Run PCA
pca_model <- prcomp(advertising_scaled, center = TRUE, scale. = TRUE)

# View PCA results
summary(pca_model)

# Scree plot
plot(pca_model, type = "l", main = "Scree Plot for Advertising PCA")
# PCA loadings
pca_model$rotation
# PCA scores
head(pca_model$x)
biplot(pca_model, main = "PCA Biplot of Advertising Expenditure")
# Variance explained
pca_variance <- pca_model$sdev^2
pca_variance_ratio <- pca_variance / sum(pca_variance)

pca_variance_ratio

# Select advertising variables
advertising_cluster_data <- advertising_data[, c("TV", "Radio", "Newspaper")]

# Compute distance matrix
dist_matrix <- dist(advertising_scaled, method = "euclidean")

# Perform hierarchical clustering using Ward's method
hc_model <- hclust(dist_matrix, method = "ward.D2")

# Plot dendrogram
plot(hc_model,
     main = "Hierarchical Clustering of Markets Based on Advertising Expenditure",
     xlab = "",
     sub = "",
     cex = 0.6,
     hang = -1)

# Add rectangles to highlight clusters (example: 3 clusters)
rect.hclust(hc_model, k = 3, border = "red")

# Cut the dendrogram into clusters
clusters <- cutree(hc_model, k = 3)

# View number of observations in each cluster
table(clusters)

# Attach cluster labels to the original dataset
advertising_data$Cluster <- factor(clusters)

# Examine average advertising expenditure within each cluster
aggregate(cbind(TV, Radio, Newspaper) ~ Cluster,
          data = advertising_data,
          mean)
writeLines(readLines("Agbor-F-N1415242-Rscript.R"), "Agbor-F-N1415242-Rscript.txt")
detach(advertising_data)
