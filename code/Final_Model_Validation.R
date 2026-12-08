library(readr)
library(dplyr)

# Load data and exclude the single Neutral year
gas <- read_csv("data/Massachusetts_January_Combined.csv") %>%
  rename(Gas = Gas_usage_MMcf,
         HDD = `Jan HDD (base 65°F)`,
         ENSO = `ENSO Phase`) %>%
  filter(ENSO != "Neutral")

# Three regression models
models <- list(
  "ENSO only" = lm(Gas ~ ENSO, data = gas),
  "HDD only" = lm(Gas ~ HDD, data = gas),
  "HDD + ENSO" = lm(Gas ~ HDD + ENSO, data = gas)
)

# Leave-one-out cross-validation
cv <- t(sapply(models, function(m) {
  error <- residuals(m) / (1 - hatvalues(m))
  c(RMSE = sqrt(mean(error^2)),
    MAE = mean(abs(error)))
}))

print(round(cv, 0))

dir.create("outputs", showWarnings = FALSE)
write.csv(cv, "outputs/cv_summary.csv")
