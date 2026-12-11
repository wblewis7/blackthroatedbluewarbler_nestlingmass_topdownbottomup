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

Data and R/JAGS code for analyzing the nest-failure dataset are provided in "data.blackthroatedbluewarbler.nestfailure.gzip" and "Blackthroatedbluewarbler_analysis_nestfailure.R", respectively. We model daily failure rates (DFR) of nests based on a known-fate model (White & Garrott. 1990. Analysis of wildlife radio-tracking data), with DFR being 1 - daily survival rate. We model the ecological state (z) of each nest (e) on each day (t) between the found date + 1 and the last checked date based on the daily failure rate (theta), which is modeled via a time-trend effect of year (R).

<br>

## data.blackthroatedbluewarbler.nestfailure.gzip
Date for analyzing temporal trends in warbler DFR are stored in "data.blackthroatedbluewarbler.nestfailure.gzip". The dataset is composed of 6 data sources. Each is composed of a 6-element list giving the data for each study plot. The plots are ordered as: low-elevation trailing edge, mid-elevation trailing edge, high-elevation trailing edge, low-elevation range core, mid-elevation range core, and high-elevation range core.
### Nnests 
A list giving the total number of nests used in analysis for each study plot.
### Year 
A list giving the year of each nests in Nnests. Values are standardized.
### z.dat
A list of matrices giving encounter histories for each nests at each plot. Rows correspond to Nnests while columns correspond to maximum number of days during the breeding season for which nests were checked at each plot. Values of 1 denote the nest was known to be active (i.e., starting on the found date and going to the last checked alive date), values of 0 denote the nest was checked and confirmed failed, and values of NA between the first found date and last checked date indicate an unknown z-state (e.g., a nest was active one day but found failed when checked again 2 days later, leading to uncertainty in the timing of failure).
### found
A list giving the first found date for each nest in Nnests. Nests are known to be alive on the found date, so the model estimates the likelihood starting on the day after being found.
### last
A list giving the last date that each nest in Nnests was checked. The last value in z.dat for each nest is 1 for successful nests and 0 for failed nests.
### z.init
A list providing initial values for z.dat. The dimensions are the same as z.dat, and provides initial values for the z-state in cases where values of z.dat between found and last are NA (see above).
