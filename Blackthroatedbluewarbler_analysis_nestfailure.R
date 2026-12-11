# R and JAGS code for estimating long-term trends in nest failure rates of black-
#   throated blue warblers (Setophaga caerulescens) studied across an elevation
#   gradient at the trailing edge (North Carolina) and core (New Hampshire) of the
#   breeding range.
# From Lewis, W. B., R. B. Chandler, U. Gupta, T. S. Sillett, M. S. Webster, and
#   R. J. Cooper. Top-down and bottom-up effects on nestling mass as a potential
#   mechanism underlying range shifts in a montane-breeding songbird.
# Contact: Will Lewis, University of Georgia, wblewis7@gmail.com


library(jagsUI)


# Warbler nest survival data were collected from 2002 - 2019 at three study plots
#   within each range position. Trailing edge plots were located near the Coweeta
#   Hydrologic Laboratory in the southern Appalachian Mountains of North Carolina, USA,
#   while the range core plots were at the Hubbard Brook Experimental Forest within
#   the White Mountains of New Hampshire, USA. The three plots (low, mid, and high
#   elevation) roughly span the elevation breeding range within the trailing edge
#   and range core. Data were collected from 2002 - 2008 (trailing edge, low elevation),
#   2002 - 2019 (trailing edge, mid elevation), 2003 - 2019 (trailing edge, high elevation),
#   2002 - 2016 (range core, low and high elevations), and 2002 - 2018 (range core, mid-
#   elevation).
# Nests were located predominantly via behavioral cues and were monitored every ~2 days until
#   failing or fledging at least one young. Nests were classified fledged if found empty
#   near the expected fledge date and either: 1) fledglings were located, 2) adults were
#   observed carrying food, 3) adults were agitated at the presence of observers near the
#   nests, or 4) fecal sacs were observed on the rim or underneath nests. We assume that 
#   temporal trends in nest failure represent long-term trends in predation risk.
# We model nest failure rates of warbler nests via a known-fate model (White & Garrott. 1990.
#   Analysis of wildlife radio-tracking data). We model the ecological state (z) of each
#   nest (e) on each day (t) between the found date + 1 and the last checked date based on
#   the daily failure rate (theta). We model theta based on a time-trend effect of year (R).
#   Models are run separately for each study plot. 


# loading in data
load("data.blackthroatedbluewarbler.nestfailure.gzip")
str(data.warbler.nestfailure)

# The dataset is composed of 6 data sources. Each is composed of a 6-element list
#   giving the data for each study plot. The plots are ordered as: low-elevation 
#   trailing edge, mid-elevation trailing edge, high-elevation trailing edge,
#   low-elevation range core, mid-elevation range core, and high-elevation range
#   core.

# Nnests gives the total number of nests used in analysis for each study plot.
# Year gives the year of each nests in Nnests. Values are standardized.
# z.dat are matrices giving encounter histories for each nests at each plot. Rows
#   correspond to Nnests while columns correspond to maximum number of days during
#   the breeding season for which nests were checked at each plot. Values of 1 denote
#   the nest was known to be active (i.e., starting on the found date and going to
#   the last checked alive date), values of 0 denote the nest was checked and confirmed
#   failed, and values of NA between the first found date and last checked date indicate
#   an unknown z-state (e.g., a nest was active one day but found failed when checked
#   again 2 days later, leading to uncertainty in the timing of failure).
# found gives the first found date for each nest in Nnests. Nests are known to be alive
#   on the found date, so the model estimates the likelihood starting on the day after
#   being found.
# last gives the last date that each nest in Nnests was checked. The last value in z.dat
#   for each nest is 1 for successful nests and 0 for failed nests.
# z.init provides initial values for z.dat. The dimensions are the same as z.dat, and 
#   provides initial values for the z-state in cases where values of z.dat between found
#   and last are NA (see above).


# JAGS model
sink("NestFailure.jags")
cat("
    model{
    
      # Priors
      a.0 ~ dnorm(0, 0.001)
      a.1 ~ dnorm(0, 0.001)
      
      # Likelihood
      for(e in 1:Nnests){
        logit(theta[e]) <- a.0 + a.1 * R[e]
        for(t in (found[e]+1):last[e]) {
          z[e,t] ~ dbern(z[e,t-1]*(1-theta[e]))
        }
      }
    }
    ", fill=TRUE)
sink()

params <- c("a.0","a.1")


# Running the model for each plot
jags.post.samples.nestfailure <- vector(mode="list", length=length(data.warbler.nestfailure[[1]])) # Empty list to store posterior samples

for(o in 1:length(data.warbler.nestfailure)){
  
  mod.data <- list(Nnests = data.warbler.nestfailure$Nnests[[o]],
                   R = data.warbler.nestfailure$Year[[o]],
                   found = data.warbler.nestfailure$found[[o]],
                   last = data.warbler.nestfailure$last[[o]],
                   z = data.warbler.nestfailure$z.dat[[o]])
  mod.inits <- function() list(a.0 = runif(1, -2, 2),
                               a.1 = runif(1, -2, 2),
                               z = data.warbler.nestfailure$z.init[[o]])
  jags.post.samples.nestfailure[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                              parameters.to.save=params,
                                              model.file="NestFailure.jags",
                                              n.chains=3, n.adapt=3000, n.burnin=3000,
                                              n.iter=30000, parallel=TRUE)
}
