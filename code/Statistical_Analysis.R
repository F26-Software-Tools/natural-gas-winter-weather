# Open Group Project ADEC7900.Rproj from the repository root first.
library(readr)
library(dplyr)

# Load merged dataset
gas <- read_csv("data/Massachusetts_January_Combined.csv", show_col_types = FALSE) %>%
  rename(
    Gas = Gas_usage_MMcf,
    HDD = `Jan HDD (base 65°F)`,
    ENSO = `ENSO Phase`
  )

# Summary KPIs by ENSO Phase
enso_kpis <- gas %>%
  group_by(ENSO) %>%
  summarise(
    Years = n(),
    Mean_Gas_MMcf = mean(Gas),
    SD_Gas_MMcf = sd(Gas),
    Median_Gas_MMcf = median(Gas),
    Mean_HDD = mean(HDD),
    .groups = "drop"
  )

print(enso_kpis)

#Difference of Means Test: La Niña vs El Niño
gas_two_enso <- gas %>%
  filter(ENSO %in% c("La Niña", "El Niño")) %>%
  droplevels()

t_res <- t.test(Gas ~ ENSO, data = gas_two_enso)
w_res <- wilcox.test(Gas ~ ENSO, data = gas_two_enso)

diff_means_table <- data.frame(
  Comparison = "La Niña vs. El Niño",
  La_Nina_Mean_MMcf = round(mean(gas_two_enso$Gas[gas_two_enso$ENSO == "La Niña"]), 0),
  El_Nino_Mean_MMcf = round(mean(gas_two_enso$Gas[gas_two_enso$ENSO == "El Niño"]), 0),
  Difference_MMcf = round(
    mean(gas_two_enso$Gas[gas_two_enso$ENSO == "La Niña"]) -
      mean(gas_two_enso$Gas[gas_two_enso$ENSO == "El Niño"]), 0
  ),
  CI95_Lower_MMcf = round(-t_res$conf.int[2], 0),
  CI95_Upper_MMcf = round(-t_res$conf.int[1], 0),
  t_value = round(as.numeric(t_res$statistic), 2),
  p_value = round(t_res$p.value, 3)
)

print(diff_means_table)
# Model 1: Unadjusted January gas demand by ENSO phase
m_unadjusted <- lm(Gas ~ ENSO, data = gas)
print(summary(m_unadjusted))

# Model 2: Temperature-controlled January gas demand (ENSO + HDD)
m_controlled <- lm(Gas ~ HDD + ENSO, data = gas)
print(summary(m_controlled))

# Collect each model's results into a table
extract_results <- function(model, label) {
  s <- summary(model)
  coefficients <- as.data.frame(s$coefficients)
  intervals <- confint(model)
  
  data.frame(
    Model = label,
    Term = rownames(coefficients),
    coefficients,
    R_squared = s$r.squared,
    Adj_R_squared = s$adj.r.squared,
    CI95_Lower = intervals[, 1],
    CI95_Upper = intervals[, 2],
    row.names = NULL,
    check.names = FALSE
  )
}

# Combine the two models
model_results <- bind_rows(
  extract_results(m_unadjusted, "Model 1: Gas ~ ENSO"),
  extract_results(m_controlled, "Model 2: Gas ~ HDD + ENSO")
)


# Export the summary KPIs and regression models to CSV
write_excel_csv(enso_kpis, "data/ENSO_Summary_KPIs.csv")
write_excel_csv(diff_means_table, "data/ENSO_Difference_of_Means.csv")
write_excel_csv(model_results, "data/ENSO_Model_Results.csv")

