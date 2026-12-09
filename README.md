# Natural Gas Consumption and Winter Weather

**Course:** ADEC7900 Software Tools  
**Team:** Team 2  
**Members:** Anh Bui, Garrett Barnachez, Yiting Pei
**Project:** Final Report
**Branch:** Team_2Final

## Introduction

Massachusetts energy companies must anticipate winter natural gas demand to manage supply, control procurement costs, and maintain reliable service for households. Uncertainty in winter weather makes this decision challenging.

This project examines January residential natural gas consumption in Massachusetts from 2015 to 2025.

**Research question:** How does residential natural gas consumption differ between El Niño and La Niña winters, and how is it related to heating degree days (HDD)?

**Excursion question:** Does ENSO provide additional explanatory and predictive value beyond HDD alone?

Understanding these relationships can help energy companies improve demand planning, manage supply risks, and maintain reliable service for local communities.

## Data Summary

We selected two complementary datasets to examine the relationship between winter weather and natural gas demand. The U.S. Energy Information Administration (EIA) provides residential natural gas consumption data, while the National Oceanic and Atmospheric Administration (NOAA) provides weather and climate information.

Combining these datasets allows us to examine how local heating needs and ENSO phases relate to natural gas consumption. Our dataset contains 11 January observations from Massachusetts between 2015 and 2025. Given the small sample size, we focus on descriptive statistics and simple regression models to avoid unnecessary model complexity.

**Table 1. Data sources and coverage.**

| Source | Information used | Included file |
| --- | --- | --- |
| U.S. Energy Information Administration (EIA) | Massachusetts residential natural gas consumption, measured in million cubic feet (MMcf). | [Natural Gas EIA Data.xlsx](data/Natural%20Gas%20EIA%20Data.xlsx) |
| NOAA weather workbook | January average temperature, January HDD with a 65°F base, DJF RONI, and ENSO phase labels. | [NOAA_Massachusetts_January_2015_2025.xlsx](data/NOAA_Massachusetts_January_2015_2025.xlsx) |

The gas consumption values match the January 2015–2025 values in the [EIA Massachusetts residential consumption series](https://www.eia.gov/dnav/ng/hist/n3010ma2m.htm).

The merged dataset contains one row for each January from 2015 through 2025. ENSO labels come from the supplied NOAA workbook and are preserved during the merge.

### Combining and Checking the Data

The [merge script](code/MergedData.R):

1. Reads the EIA and NOAA Excel files.
2. Selects January EIA observations from 2015 through 2025.
3. Creates a year field and joins the EIA observations to the NOAA workbook by year.
4. Sorts the combined data by year.
5. Checks for 11 rows, duplicate years, and missing gas consumption values.
6. Exports [Massachusetts_January_Combined.csv](data/Massachusetts_January_Combined.csv).

The merged CSV has **11 observations, no duplicate years, and no missing values in any column**. These checks assess the merged file's completeness.

## Summary Statistics

**Table 2. Descriptive statistics.**

| Measure | Result |
| --- | ---: |
| January observations | 11 |
| Average January residential gas consumption (MMcf) | 22,823.09 |
| Lowest January residential gas consumption (MMcf), 2023 | 18,905 |
| Highest January residential gas consumption (MMcf), 2022 | 26,339 |
| Average January HDD, base 65°F | 1,114.45 |
| Correlation between January HDD and gas consumption | 0.915 |

**Table 3. Summary statistics by ENSO phase.**

| ENSO phase | Number of years | Average gas consumption (MMcf) | Average January HDD |
| --- | ---: | ---: | ---: |
| El Niño | 4 | 23,007.25 | 1,154.25 |
| La Niña | 6 | 23,105.83 | 1,108.83 |
| Neutral | 1 | 20,390.00 | 989.00 |

All statistics above use the 11 observations in the merged CSV.

## Data Analytics

The [visualization script](code/Initial_Visualizations.R) creates the following three images.

### 1. January Gas Use by Year

![January gas use in Massachusetts, 2015–2025](images/01_january_gas_by_year.png)

**Figure 1. January residential gas consumption in Massachusetts.**

January residential gas consumption varies across years. The highest value is 26,339 MMcf in 2022, and the lowest is 18,905 MMcf in 2023.

### 2. January Heating Needs and Gas Use

![January HDD and residential gas use](images/02_january_hdd_and_gas.png)

**Figure 2. Relationship between heating degree days and gas consumption.**

Higher HDD values generally go with higher gas consumption. The correlation is approximately 0.915. This shows a strong positive association within this sample. It does not establish causation.

### 3. January Gas Use by ENSO Phase

![January residential gas use by ENSO phase](images/03_january_gas_by_enso.png)

**Figure 3. Residential gas consumption by ENSO phase.**

Average gas consumption is similar for El Niño and La Niña years, and the individual observations overlap. This sample does not show a clear separation between these two groups. Only one Neutral year is available.


### 4. NOAA Weather Analysis — Checkpoint 2

For Checkpoint 2, we added a new analysis of January weather and residential natural gas consumption in Massachusetts from 2015 to 2025. The dataset includes 11 January observations.

**Weather Data Summary**

The average January temperature was 27.9°F, ranging from 21.8°F to 35.3°F. The average January heating degree days (HDD) was approximately 1,114.5.

**Temperature and Natural Gas Consumption**

We found a strong negative correlation between January average temperature and residential natural gas consumption (r = -0.917). This suggests that colder January temperatures were generally associated with higher gas consumption.

HDD and gas consumption showed a strong positive correlation (r = 0.915). Higher HDD values were generally associated with higher gas consumption.

**New Visualization**

![January Temperature and Residential Gas Use](images/04_january_temperature_vs_gas.png)

**Figure 4. Relationship between January temperature and gas consumption.**

The scatter plot shows that gas consumption generally decreases as January temperature increases.

**Limitations**

The analysis only includes 11 January observations from Massachusetts. These relationships are descriptive and do not prove causation.

**Supporting Files**

- [NOAA Analysis R Script](code/NOAA_Checkpoint2_Analysis.R)
- [NOAA Weather Summary](outputs/noaa_weather_summary.csv)
- [NOAA ENSO Summary](outputs/noaa_weather_by_enso.csv)
- [NOAA Data Documentation](NOAA_Checkpoint2_Data_Documentation.md)

### 5. EIA Regression Analysis — Checkpoint 2

Garrett's analysis compares two regression models:

- **ENSO only:** Compares gas consumption across ENSO phases.
- **ENSO + HDD:** Compares ENSO phases while accounting for January heating degree days.

El Niño is the reference category. Both models use the same 11 observations.

#### Two-Sample Difference-of-Means Test (La Niña vs. El Niño)

Before controlling for local temperatures, a Welch two-sample t-test was conducted to test whether average January residential gas consumption differs directly between La Niña and El Niño winters (excluding the single Neutral year).

**Table 4. Difference of means test of January residential gas use (La Niña vs. El Niño).**

| Comparison | La Niña Mean (MMcf) | El Niño Mean (MMcf) | Difference (MMcf) | 95% confidence interval (MMcf) | t-value | p-value |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| La Niña vs. El Niño | 23,106 | 23,007 | 99 | −4,950 to 5,147 | 0.05 | 0.964 |

January gas demand during La Niña years averaged **23,106 MMcf** which exceeds the **23,007 MMcf** average of El Niño year by **99 MMcf** (less than 0.5%). With a p-value of **0.964** and a 95% confidence interval that spans from **-4,950 MMcf to 5,147 MMcf.**This difference is not statistically significant which shows that ENSO phase alone does not clearly separate January gas demand without accounting for heating degree days (HDD).


**Table 5. Regression results.**

| Model | Term | Estimate (MMcf) | 95% confidence interval | p-value |
| --- | --- | ---: | ---: | ---: |
| ENSO only | La Niña relative to El Niño | 99 | −4,781 to 4,979 | 0.964 |
| ENSO only | Neutral relative to El Niño | −2,617 | −11,070 to 5,835 | 0.496 |
| ENSO + HDD | HDD, per additional degree-day | 24 | 15 to 32 | <0.001 |
| ENSO + HDD | La Niña relative to El Niño | 1,175 | −841 to 3,191 | 0.211 |
| ENSO + HDD | Neutral relative to El Niño | 1,299 | −2,402 to 5,001 | 0.434 |

![ENSO estimates before and after HDD adjustment](images/05_enso_model_comparison.png)

**Figure 5. ENSO regression estimates before and after HDD adjustment.**

The estimated La Niña–El Niño difference rises from approximately 99 MMcf to 1,175 MMcf after accounting for HDD. However, both confidence intervals include zero. This sample does not establish a clear difference between these phases.

In the combined model, an additional HDD is associated with approximately 23.70 MMcf more gas consumption, holding ENSO phase constant. These estimates describe associations and do not establish causation.

Neutral comparisons require particular caution because the dataset contains only one Neutral year.

### 6. Excursion: Does ENSO Add Information Beyond HDD?

Our additional question is: **Does including ENSO improve the explanation of January gas consumption beyond HDD alone?**

Anh added an HDD-only model and compared all three models.

**Table 6. Model performance comparison.**

| Model | Parameters, including intercept | R² | Adjusted R² | In-sample RMSE (MMcf) |
| --- | ---: | ---: | ---: | ---: |
| ENSO only | 3 | 0.0706 | −0.1617 | 2,795.86 |
| HDD only | 2 | 0.8363 | 0.8181 | 1,173.34 |
| ENSO + HDD | 4 | 0.8727 | 0.8182 | 1,034.65 |

![Observed and fitted gas consumption across three models](images/06_observed_vs_fitted.png)

**Figure 6. Observed and fitted gas consumption across three models.**

HDD alone explains approximately 83.6% of the variation in gas consumption within this sample. Adding ENSO increases R² to approximately 87.3%, but adjusted R² barely changes. The extra model parameters account for much of the apparent improvement.

A partial F test compares the HDD-only model with the combined model. The result is **F(2, 7) = 1.001, p = 0.415**. This small sample does not provide clear evidence that ENSO adds explanatory value after accounting for HDD. This does not prove that ENSO has no relationship with demand.

The chart shows fitted values from the same observations used to estimate the models. It does not measure forecast accuracy. Models containing the Neutral indicator fit that group's single observation exactly, which does not demonstrate an ability to predict other Neutral years.

Supporting files:

- [Regression analysis](code/Statistical_Analysis.R)
- [Model comparison and visualization script](code/Checkpoint2_Visualizations.R)
- [Regression estimates and confidence intervals](data/ENSO_Model_Results.csv)
- [Model-fit summary](outputs/model_fit_summary.csv)
- [Partial F test](outputs/hdd_enso_comparison.csv)
- [Observed and fitted values](outputs/model_fitted_values.csv)

### Model Validation and Robustness

To evaluate performance on unseen observations, we applied leave-one-year-out cross-validation. We excluded the single Neutral year to ensure a fair comparison across all three models.

![Model validation](images/07_model_validation.png)

**Figure 7. Cross-validation prediction errors by model.**

The HDD-only model achieved the lowest RMSE of 1,547 MMcf, while the combined model achieved the lowest MAE of 1,097 MMcf. Adding ENSO did not consistently improve prediction performance.

We also tested whether individual years influenced the HDD regression. The estimated HDD coefficient remained positive, ranging from 21.66 to 25.07 MMcf per additional heating degree-day when excluding one year at a time.

For energy companies, these findings suggest that local heating conditions provide more useful information than ENSO phase alone. However, the small sample and use of observed rather than forecast HDD limit the results' application to future demand planning.

### Using R: Advantages and Challenges

R allowed us to merge datasets, calculate statistics, fit regression models, and export charts through scripts that teammates can rerun.

Challenges included coordinating file paths, keeping the ENSO reference category consistent, and exporting regression results correctly. Restarting R exposed an undefined object in the original export code. We fixed this by explicitly creating the results table. Using relative paths from the project root helps teammates run the same scripts.

## Scope and Limitations

- The analysis covers Massachusetts residential gas consumption in January.
- The 11 observations do not represent all winter months or all natural gas use.
- ENSO groups have different sizes, with only one Neutral observation.
- The analysis describes historical patterns and associations. It is not a demand forecast.
- The NOAA weather values and ENSO classifications are taken from the supplied workbook.

## Conclusion

We combined EIA and NOAA data to examine the relationship between winter weather and residential natural gas consumption in Massachusetts from 2015 to 2025.

Our analysis found that HDD alone explains 83.6% of historical January gas consumption variation. We found no statistically significant difference between El Niño and La Niña after controlling for HDD.

Cross-validation showed that adding ENSO does not consistently improve prediction accuracy. Sensitivity analysis also confirmed that the positive relationship between HDD and gas consumption remains stable when excluding individual years.

However, our dataset contains only 11 January observations, including one Neutral year. These findings describe historical associations rather than causal effects or real-time forecasting performance.

Future research should expand the dataset, include additional demand factors, and evaluate prediction accuracy using forecast weather data.

## Policy Recommendation

Massachusetts energy companies face the challenge of determining how much natural gas to secure for January demand.

We recommend prioritizing HDD over ENSO phase when developing demand planning models. Our regression and cross-validation results show that HDD provides stronger and more consistent information about gas consumption.

**First-order effect:** Better alignment between planned gas supply and expected heating demand.

**Second-order effect:** Potential improvements in service reliability and reduced unnecessary procurement costs.

**Benefits:** A simpler, more interpretable, and evidence-based planning model.

**Risks:** Limited historical observations, uncertain weather forecasts, and other factors affecting gas demand.

Before implementing this approach, energy companies should validate the model using a larger dataset and forecast weather conditions.

## Team Contributions

| Team member | Contributions |
| --- | --- |
| Garrett Barnachez | Collected EIA data, prepared the merged dataset and merge script, calculated ENSO group KPIs, performed the La Niña vs. El Niño difference of means test, fitted the two main regression models, updated visualization formatting, and added EIA documentation and statisitcal findings. |
| Yiting Pei | Supplied NOAA weather data, calculated weather summaries and ENSO comparisons, created the temperature–gas chart, and added NOAA documentation and findings to the README. |
| Anh Bui | Organized GitHub, created initial visualizations, developed the excursion analysis, performed model cross-validation and regression diagnostics, improved analytical storytelling, and integrated the final report. |

## GitHub Collaboration

### Progress

- All three members have contributed their own commits to `Team_2Checkpoint_2.0`.
- Garrett and Yiting uploaded their analysis and documentation before Anh integrated the findings.
- We coordinated responsibilities through our group conversation to reduce overlapping work.
- We used separate scripts for weather analysis, regression analysis, and visualization.
- We committed and pushed completed changes using GitHub Desktop.

### Challenges and Remaining Hurdles

Earlier write-access problems delayed collaboration. Teammates have since been able to upload their own work.

Shared README edits require coordination. We need to fetch and pull the latest changes before editing shared files and confirm that we are working on the correct branch.

Before submission, we will review the integrated report, check that the chart images display on GitHub, and confirm that the run instructions reproduce the analysis.

## Repository Organization

| Location | Contents |
| --- | --- |
| Main folder | README.md, the RStudio project, and EIA/NOAA documentation. |
| `code` | Scripts for merging, weather analysis, regression analysis, and visualization. |
| `data` | Original EIA and NOAA workbooks, the merged CSV, ENSO KPIs, and regression results. |
| `images` | Six chart PNG files. |
| `outputs` | Weather summaries, model-fit comparisons, the partial F test, and fitted values. |

## How to Run the Analysis

1. Clone or download the repository and select `Team_2Checkpoint_2.0`.
2. Open `Group Project ADEC7900.Rproj` from the repository's main folder in RStudio.
3. Install these packages once if needed:

```r
install.packages(c("readxl", "readr", "dplyr", "ggplot2"))
```

4. Run the scripts in this order from the repository root:

```r
source("code/MergedData.R")
source("code/Initial_Visualizations.R")
source("code/NOAA_Checkpoint2_Analysis.R")
source("code/Statistical_Analysis.R")
source("code/Checkpoint2_Visualizations.R")
source("code/Final_Model_Validation.R")
```

The merge script recreates the combined CSV from the two workbooks. The remaining scripts recreate the charts, summary tables, regression results, and model comparisons.

5. After running the scripts, use this code to reproduce the overall gas-use statistics:

```r
gas_compare %>%
  summarise(
    Years = n(),
    Average_gas_MMcf = mean(Gas),
    Minimum_gas_MMcf = min(Gas),
    Maximum_gas_MMcf = max(Gas),
    Average_HDD = mean(HDD),
    HDD_gas_correlation = cor(HDD, Gas)
  )
```

All inputs needed to rerun the current analysis are included in the repository. Charts save to `images`. Statistical results save to `data` and `outputs`.

## Video Presentation Outline

The five-minute presentation is structured as follows:

- **Minute 1:** Business context, decision maker, and research question.
- **Minute 2:** Data sources, January coverage, and merging method.
- **Minutes 3–4:** Weather relationships, ENSO regression results, and the HDD-only excursion.
- **Minute 5:** Limitations and implications for further winter-demand analysis.

## Final Markdown Report Structure

The final report follows the required sections:

1. **Introduction:** Business context, decision maker, and research question.
2. **Data Summary:** Sources, coverage, variables, and descriptive statistics.
3. **Data Analytics:** Visualizations, comparisons, and supporting analysis.
4. **Conclusion:** Findings, limitations, and future work.
5. **Policy Recommendation:** A recommendation supported by the completed analysis, including benefits and risks.
