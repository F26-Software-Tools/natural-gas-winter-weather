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












library(ggplot2)

# Prepare validation results
results <- as.data.frame(as.table(cv))
names(results) <- c("Model", "Metric", "Error")

# Create comparison chart
ggplot(results, aes(Model, Error, fill = Model)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = scales::comma(round(Error))),
            vjust = -0.5) +
  facet_wrap(~ Metric) +
  scale_y_continuous(labels = scales::label_comma(),
                     expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Local Heating Needs Improve Prediction Accuracy",
       subtitle = "Leave-one-year-out validation | 10 observations",
       x = NULL, y = "Prediction Error (MMcf)",
       caption = "Lower prediction errors indicate better performance.") +
  theme_minimal() +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"),
        plot.subtitle = element_text(hjust = 0.5),
        legend.position = "none")

ggsave("images/07_model_validation.png",
       width = 10, height = 5, dpi = 300, bg = "white")




# Reload all 11 observations, including Neutral
gas_full <- read_csv("data/Massachusetts_January_Combined.csv") %>%
  rename(Gas = Gas_usage_MMcf,
         HDD = `Jan HDD (base 65°F)`)

# HDD regression
m <- lm(Gas ~ HDD, data = gas_full)

# Identify influential years
data.frame(Year = gas_full$Year,
           Cook_D = round(cooks.distance(m), 3))

# Sensitivity analysis: exclude one year at a time
slopes <- sapply(1:nrow(gas_full), function(i) {
  coef(lm(Gas ~ HDD, data = gas_full[-i, ]))[2]
})

coef(m)
range(slopes)

# Export diagnostic and sensitivity results
write.csv(data.frame(
  Year = gas_full$Year,
  Cook_D = cooks.distance(m),
  HDD_Slope = slopes
), "outputs/model_diagnostics.csv", row.names = FALSE)





