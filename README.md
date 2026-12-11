# blackthroatedbluewarbler_nestlingmass_topdownbottomup
R and JAGS code for: Top-down and bottom-up effects on nestling mass as a potential mechanism underlying range shifts in a montane-breeding songbird.
----
Authors: William B. Lewis, Richard B. Chandler, Urvi Gupta, T. Scott Sillett, Michael S. Webster, and Robert J. Cooper.
* corresponding author: William B. Lewis, University of Georgia, wblewis7@gmail.com
---

---

# Metadata

This repository contains data and code for analyzing the long-term black-throated blue warbler (Setophaga caerulescens) demographic data and assessing top-down effects of predation an bottom-up effects of food on nestling mass. Data were collected from 2002 - 2019 at two sites within the breeding range: a trailing edge site near the Coweeta Hydrologic Laboratory in the southern Appalachian Mountains of North Carolina, USA, and a range core site in the Hubbard Brook Experimental Forest in New Hampshire, USA. Demographic data was collected each breeding season (May - July) at three study plots spanning the elevational gradient at each site (Low, Mid, and High). The years of data collection varied by study plot and dataset. Observers performed intensive nest-searching on study plots, monitoring located nests every ~2 days until either of fledging at least one young. Nests found empty near the expected fledge date (~9 days after hatching) were confirmed to have fledged if fledglings were located or adults were observed carrying food. Otherwise, these nests were assumed to have fledged if parents were agitated at the presence of observers near nests or fecal sacs were observed underneath or on the rim of nests. Adult warbler survival is high during the breeding season, while the primary cause of nest failure is predation. We therefore use rates of nest failure as a proxy for predation risk. Nestlings were banded and weighed 6 days after hatching. Herbivorous insect larvae (hereafter, larvae), primarily caterpillars (order Lepidoptera) and sawflies (order Hymenoptera), are a major food source for warblers during the breeding season and are the primary prey provisioned to nestlings. We performed surveys of understory larvae to estimate food abundance for warblers. Larvae abundance was assessed at a series of survey points spaced ~50 points along transects on study plots. At each point, observers inspected 50 leaves from two specimens each of common understory plant species within 0.04 circular area around the points. Observers recorded the number of length of all detected larvae. Northern/scarlet red oak (Quercus rubra/coccinea), red maple (Acer rubrum), striped maple (A. pensylvanicum), and American chestnut (Castanea dentata) were sampled at the trailing edge, while American beech (Fagus grandifolia), sugar maple (A. saccharum), and hobblebush (Viburnum lantanoides) were sampled at the range core. Larvae sampling was varied slightly from 2003 - 2006 at the low-and-high-elevation plots at the range core. The modified sampling used the same basic methodology of bi-weekly surveying two 50-leaf samples from the same focal understory species; however, sampling points were spaced 10m in each of the cardinal directions from the center of individual warbler territories rather than at points located along transects. To better match the transect surveys, we randomly subset the territory-level survey data to only include two 50-leaf samples from each of the focal plant species at each territory in each sampling period. Surveys started in May (early May at the trailing edge and mid-May at the range core) and were repeated over five (trailing edge) or four (range core) bi-weekly sampling periods. We first analyze long-term trends in each of the three datasets (nest failure, larvae, and nestling mass), then re-analyze the nestling mass data by incorporating effects of nest failure and larvae abundance rather than with a time trend. We perform analyses separately at each of the six study plots.

<br>
<br>
<br>

----

# Nest Failure Analysis

Data and R/JAGS code for analyzing the nest-failure dataset are provided in "data.blackthroatedbluewarbler.nestfailure.gzip" and "Blackthroatedbluewarbler_analysis_nestfailure.R", respectively. We model daily failure rates (DFR) of nests based on a known-fate model, with DFR being 1 - daily survival rate. We model the ecological state (z) of each nest (e) on each day (t) between the found date + 1 and the last checked date based on the daily failure rate (theta), which is modeled via a time-trend effect of year (R).

<br>

## data.blackthroatedbluewarbler.nestfailure.gzip
Data for analyzing temporal trends in warbler DFR are stored in "data.blackthroatedbluewarbler.nestfailure.gzip". The dataset is composed of 6 data sources. Each is composed of a 6-element list giving the data for each study plot. The plots are ordered as: low-elevation trailing edge, mid-elevation trailing edge, high-elevation trailing edge, low-elevation range core, mid-elevation range core, and high-elevation range core.
### Nnests 
List giving the total number of nests used in analysis for each study plot.
### Year 
List giving the year of each nests in Nnests. Values are standardized.
### z.dat
List of matrices giving encounter histories for each nests at each plot. Rows correspond to Nnests while columns correspond to maximum number of days during the breeding season for which nests were checked at each plot. Values of 1 denote the nest was known to be active (i.e., starting on the found date and going to the last checked alive date), values of 0 denote the nest was checked and confirmed failed, and values of NA between the first found date and last checked date indicate an unknown z-state (e.g., a nest was active one day but found failed when checked again 2 days later, leading to uncertainty in the timing of failure).
### found
List giving the first found date for each nest in Nnests. Nests are known to be alive on the found date, so the model estimates the likelihood starting on the day after being found.
### last
List giving the last date that each nest in Nnests was checked. The last value in z.dat for each nest is 1 for successful nests and 0 for failed nests.
### z.init
List providing initial values for z.dat. The dimensions are the same as z.dat, and provides initial values for the z-state in cases where values of z.dat between found and last are NA (see above).

<br />

## Blackthroatedbluewarbler_analysis_nestfailure.R
R and JAGS code for running the known-fate model on the nest failure data.


<br>
<br>

----

# Larvae Surveys

Data and R/JAGS code for analyzing the larval dataset are provided in "data.blackthroatedbluewarbler.foodresources.gzip" and "Blackthroatedbluewarbler_analysis_foodresources.R", respectively. We analyze temporal trends in larvae counts and larvae lengths. First, we model the number of larvae counted per 50-leaf sample based on a Zero-inflated Poisson regression. We model the probability (p) of detecting at least one larvae on 50-leaf sample (c) based on sampling-period-specific intercepts (b.0) and a linear time-trend effect (b.1) of year (R). We then model the number of larvae detected (N) based on the expected count (lam), conditional on having at least one detection (Y). We model lam similarly to p. Second, we model the length of detected larvae via linear regression. We model the length (L) of larvae g based on a mean (mu) and standard deviation, with mu calculated based on period-specific intercepts (d.1) and a time-trend effect (d.1) as above. Late-season food abundance is a primary determinant of rates of double-brooding and annual productivity for warblers in the range core; therefore, we analyzed the larval count dataset in two ways. First, we used the full dataset across the breeding season, accounting for seasonal variation in larval phenology via modeling separate intercepts for each sampling period. Second, we subset down to only data from the late breeding season (sampling periods 4 – 5 at the trailing edge and 3 – 4 at the range core), modeled using a single intercept rather than period-specific intercepts.

<br>

## data.blackthroatedbluewarbler.foodresources.gzip
Data for analyzing temporal trends in the counts and lengths of larvae, both across the full and late-breeding season, are stored in "data.blackthroatedbluewarbler.foodresources.gzip". The dataset is composed of 11 data sources. Each is composed of a 6-element list giving the data for each study plot. The plots are ordered as: low-elevation trailing edge, mid-elevation trailing edge, high-elevation trailing edge, low-elevation range core, mid-elevation range core, and high-elevation range core.
### Nperiods.c and Nperiods.l
List giving the total number of bi-weekly survey periods during the breeding season at each plot. Varies from 4 (range core) to 5 (trailing edge).
### Ncounts.c and Ncounts.l
List giving the total number of 50-leaf samples or larvae detected for the larvae count and length datasets, respectively.
### year.c and year.l
List giving the year of each 50-leaf count or detected larvae for the larvae count and length datasets, respectively. Values are standardized.
### period.c and period.l
List giving the bi-weekly sampling period of each 50-leaf count or detected larvae for the larvae count and length datasets, respectively.
### Count.c
List giving the number of larvae detected on each 50-leaf sample in Ncounts.c for the larvae count dataset.
### Y.c
List giving binary vectors denoting whether (1) or not (0) at least one larvae was detected on each 50-leaf sample in Ncounts.c for the larvae count dataset. Used for initial values.
### Length.l
List giving the measured length (mm) for each detected larvae in Ncounts.l for the larvae length dataset.

<br />

## Blackthroatedbluewarbler_analysis_foodresources.R
R and JAGS code for running the zero-inflated Poisson and linear regression models on the larvae count and length data, respectively.


<br>
<br>

----

# Nestling Mass

Data and R/JAGS code for analyzing the larval dataset are provided in "data.blackthroatedbluewarbler.nestlingmass.gzip" and "Blackthroatedbluewarbler_analysis_nestlingmass.R", respectively. We analyze nestling mass via two methods. First, we analyze long-term trends in nestling mass via linear regression. We model mass (M) of nestling i as a function of a linear effect of year (R). We include a binary effect of 1st vs. 2nd broods and an effect of brood ID (e.Q) to account for seasonal variation or parent quality. Second, we model top-down (DFR) and bottom-up (larvae counts/lengths) effects on nestling mass. We first performed preliminary analyses similar to the nest failure rate, larvae count, and larvae length analyses described above but modeling via year-specific intercepts (for DFR) and year-and-biweekly-sampling-period-specific intercepts (for larvae counts/lengths) rather than temporal trends. We then predict demographic in each year (for DFR) and in each year and sampling period (for larvae); we calculated the predicted larvae count in each period/year as the product of predicted values of (p) and (lam). We record the mean, standard deviation, and the lower and upper 95% credible intervals of the posterior samples, an use these summary statistics to incorporate uncertainty in DFR, larvae counts, and larvae lengths. In the second analysis, we model mean posterior samples for each year (for DFR) and sampling period/year (for larvae) via a Normal distribution based on the true covariate value and the standard deviation, truncated to the lower and upper credible interval bounds. Larvae counts and lengths can vary throughout the breeding season. We calculated a weighted average of counts/lengths using the estimated true covariate values in each period/year and the number of days in each sampling period between the hatch date and the weigh date for a given nestling. For example, if the nestling period (hatch - weigh day) spanned 2 days in period 3 and 5 days in period 4, (mu.C) was calculated as:
<br />
(estimated.counts[period.3] * 2 + estimated.counts[period.4] * 5) / 7
<br />
We then modeled nestling mass via a linear model with covariate effects of DFR, larvae count, larvae length, nest ID, and brood number.

<br>

## data.blackthroatedbluewarbler.nestlingmass.gzip
Data for analyzing both temporal trends and top-down/bottom-up effects on nestling mass are stored in "data.blackthroatedbluewarbler.nestlingmass.gzip". The dataset is composed of 18 data sources, the first 6 are used for the temporal-trend analysis (denoted with ".1") while the rest are used for the top-down/bottom-up analysis (denoted with ".2"). Note that sample sizes are slightly lower for the second analysis because a few nestlings had incomplete data recorded. Each data source is composed of a 6-element list giving the data for each study plot. The plots are ordered as: low-elevation trailing edge, mid-elevation trailing edge, high-elevation trailing edge, low-elevation range core, mid-elevation range core, and high-elevation range core.
### Nnests.1 and Nnests.2
List giving the total number of unique nests from which nestlings were weighed at each plot. This is used for estimating nest effects on mass.
### Nind.1 and Nind.2
List giving the total number of nestlings with data from each plot.
### year.1 and year.2
List giving the year for each nestling in Nind.1 or Nind.2, respectively. The first analysis utilizes a continuous time-trend and so values of year.1 are standardized. The second analysis utilizes effects of nest failure, larvae counts, and larvae lengths, which are indexed by year. As such, year.2 refers to the study year (with 1 being the first year that nestling mass was measured at the plot, see above).
### brood.1 and brood.2
List of binary data giving whether (1) or not (0) each nestling in Nind.1/Nind.2 was from a second brood.
### nest.1 and nest.2
List giving the nest ID for each nestling in Nind.1/Nind.2.
### Mass.1 and Mass.2
List giving the nestling mass (g) for each nestling in Nind.1/Nind.2.
### Nyears.2
List giving the total number of years of nestling data at each plot for the second analysis.
### Nperiods.2
List giving the total number of bi-weekly larvae survey periods used for estimating larvae counts/lengths during the nestling stage for each nestling. Larvae were surveyed for 5 bi-weekly periods at the trailing edge; however, the first period occurred before nestlings hatched. As such, period 1 at the trailing edge was omitted.
### PeriodWeights.2
List giving matrices listing, for each nestling in Nind.2 and each sampling period in Nperiods.2, the percentage of the individual's nestling period (hatch-weigh day) in the sampling period. Periods correspond to 2-5 (trailing edge) or 1-4 (range core).
### lam.sum.2
List giving matrices listing summary statistics of posterior samples from a previous analysis estimating daily nest failure rates in each year (rows). Columns correspond to the mean (1st), precision (2nd), and lower/upper 95% credible intervals (3rd/4th, respectively) of the posterior samples.
### mu.C.sum.2 
List giving 3-D arrays listing summary statistics of posterior samples from a previous analysis estimating larvae counts/50-leaf sample in each b-weekly sampling period in each year (1st dimension). The second dimension corresponds to bi-weekly sampling periods while the third dimension corresponds to summary statistics (mean, precision, and lower/upper 95% credible intervals).
### mu.L.sum.2
List giving 3-D arrays listing summary statistics of posterior samples from a previous analysis estimating larvae lengths (mm) in each bi-weekly sampling period in each year (1st dimension). The second dimension corresponds to bi-weekly sampling periods while the third dimension corresponds to summary statistics (mean, precision, and lower/upper 95% credible intervals).

<br />

## Blackthroatedbluewarbler_analysis_nestlingmass.R
R and JAGS code for running the linear regression models on the nestling mass data.
