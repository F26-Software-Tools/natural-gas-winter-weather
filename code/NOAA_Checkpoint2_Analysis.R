# NOAA Weather Analysis — ADEC 7900 Group 2, Final Report
# Author: Yiting Pei
# Run from the repository root (open Group Project ADEC7900.Rproj first).
# Uses the merged CSV to create Figure 4 and the NOAA weather summaries.
# install.packages(c("readr", "dplyr", "ggplot2", "scales")) # Run once if needed

library(readr)
library(dplyr)
library(ggplot2)

weather <- read_csv("data/Massachusetts_January_Combined.csv", show_col_types = FALSE)
stopifnot(nrow(weather) == 11, !anyDuplicated(weather$Year))
stopifnot(!anyNA(weather[, c("Avg Temp (°F)", "Jan HDD (base 65°F)", "Gas_usage_MMcf")]))

weather <- weather %>%
  rename(Temp_F = `Avg Temp (°F)`, HDD = `Jan HDD (base 65°F)`,
         ENSO = `ENSO Phase`, Gas_MMcf = Gas_usage_MMcf)

# NOAA weather descriptive statistics (new material for Checkpoint 2).
weather_summary <- weather %>%
  summarise(Years = n(), Mean_Temp_F = mean(Temp_F),
            Min_Temp_F = min(Temp_F), Max_Temp_F = max(Temp_F),
            Mean_HDD = mean(HDD), Min_HDD = min(HDD), Max_HDD = max(HDD))
print(weather_summary)

# Compare January weather across ENSO groups (small group sizes: descriptive only).
enso_weather <- weather %>%
  group_by(ENSO) %>%
  summarise(Years = n(), Mean_Temp_F = mean(Temp_F),
            Mean_HDD = mean(HDD), .groups = "drop")
print(enso_weather)

# Associations with EIA gas use (not causal estimates).
cat("Temperature vs gas correlation:", cor(weather$Temp_F, weather$Gas_MMcf), "\n")
cat("HDD vs gas correlation:", cor(weather$HDD, weather$Gas_MMcf), "\n")

# Figure 4: January temperature and residential natural gas use.
p_temp <- ggplot(weather, aes(x = Temp_F, y = Gas_MMcf)) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
              color = "#64748B", linewidth = 0.8) +
  geom_point(color = "steelblue", size = 2.7) +
  scale_x_continuous(breaks = scales::breaks_width(2)) +
  scale_y_continuous(breaks = scales::breaks_width(2000),
                     labels = scales::label_comma()) +
  labs(
    title = "January Temperature and Residential Natural Gas Use",
    subtitle = "Massachusetts, 2015–2025",
    x = "Average January temperature (°F)",
    y = "Residential gas use (million cubic feet)",
    caption = paste("Each dot represents one January. The line shows the fitted linear trend.",
                    "Data from NOAA (temperature) and EIA (gas consumption).", sep = "\n")
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(hjust = 0.5, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5, margin = margin(b = 12)),
    plot.caption.position = "plot",
    plot.caption = element_text(hjust = 0, margin = margin(t = 10)),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    axis.title.x = element_text(margin = margin(t = 7)),
    axis.title.y = element_text(margin = margin(r = 7)),
    plot.margin = margin(14, 16, 14, 16)
  )
print(p_temp)

dir.create("images", showWarnings = FALSE)
ggsave("images/04_january_temperature_vs_gas.png", p_temp,
       width = 8, height = 5, dpi = 300, bg = "white")

# Optional: keep the summary output reproducible for README integration.
dir.create("outputs", showWarnings = FALSE)
write_csv(weather_summary, "outputs/noaa_weather_summary.csv")
write_csv(enso_weather, "outputs/noaa_weather_by_enso.csv")
