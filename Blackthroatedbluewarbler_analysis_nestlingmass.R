# R and JAGS code for estimating long-term trends and top-down and bottom-up effects
#   on nestling mass of black-throated blue warblers (Setophaga caerulescens)
#   studied across an elevation gradient at the trailing edge (North Carolina) 
#   and core (New Hampshire) of the breeding range.
# From Lewis, W. B., R. B. Chandler, U. Gupta, T. S. Sillett, M. S. Webster, and
#   R. J. Cooper. Top-down and bottom-up effects on nestling mass as a potential
#   mechanism underlying range shifts in a montane-breeding songbird.
# Contact: Will Lewis, University of Georgia, wblewis7@gmail.com


library(jagsUI)



# Nestling mass data were collected from 2002 - 2019 at three study plots
#   within each range position. Trailing edge plots were located near the Coweeta
#   Hydrologic Laboratory in the southern Appalachian Mountains of North Carolina, USA,
#   while the range core plots were at the Hubbard Brook Experimental Forest within
#   the White Mountains of New Hampshire, USA. The three plots (low, mid, and high
#   elevation) roughly span the elevation breeding range within the trailing edge
#   and range core. Data were collected from 2003 - 2008 (trailing edge, low elevation),
#   2003 - 2019 (trailing edge, mid elevation), 2003 - 2019 (trailing edge, high elevation),
#   2002 - 2016 (range core, low and high elevations), and 2002 - 2018 (range core, mid-
#   elevation).
# Nests were located predominantly via behavioral cues and monitored every ~2 days. Nestlings
#   were weighed 6 days after hatching.
# We model nestling mass in two ways via linear regression. First, we model long-term
#   temporal trends in nestling mass. We model mass (M) of nestling i as a function
#   of a linear effect of year (R). We include a binary effect of 1st vs. 2nd broods
#   B and an effect of brood ID (e.Q) to account for seasonal variation or parent quality.
# We also model both top-down effects predation risk and bottom-up effects of food resources
#   on nestling abundance. We assess predation risk as the nest daily failure rate
#   estimated from each year/plot. We incorporate uncertainty in estimates by modeling
#   the true nest daily failure rate based on a Normal distribution
#   parameterized with the mean, sd, and truncated to the lower/upper 95% credible intervals
#   of posterior samples estimating year-and-plot-specific daily failure rate from a previous 
#   analysis. We assess food resources based on herbivorous insect larvae (caterpillars of 
#   order Lepidoptera and sawflies of order Hymenoptera) counts and length. We estimated 
#   larvae counts/50-leaf sample and larvae length (mm). We incorporate uncertainty as above,
#   though modified to estimate larvae counts and lengths for each bi-weekly sampling period
#   in each year at each plot.
# For the second analysis, we model nestling mass M based on year/plot estimates of true daily
#   nest failure rate (theta). Larvae counts and lengths can vary throughout the breeding
#   season. We calculated a weighted average (mu.C,mu.L) of counts/lengths using the estimated
#   true values of these parameters in each period/year and the number of days in each
#   sampling period between the hatch date and the weigh date. For example, if the nestling
#   period (hatch - weigh day) spanned 2 days in period 3 and 5 days in period 4, mu.C was
#   calculated as:
#     (estimated.counts[period.3] * 2 + estimated.counts[period.4] * 5) / 7
#   We incorporated effects of brood and nest ID as in the first analysis, but incorporate
#   linear effects of theta, mu.C, and mu.L rather than a time-trend.
# We run models separately for each method and each study plot.


# loading in data
load("data.blackthroatedbluewarbler.nestlingmass.gzip")
str(data.warbler.nestlingmass)

# The dataset is composed of 18 data sources, the first 6 are used for the temporal-trend
#   analysis (denoted with ".1") while the rest are used for the top-down/bottom-up analysis
#   (denoted with ".2"). Note that sample sizes are slightly lower for the second analysis
#   because a few nestlings had incomplete data recorded. Each data source is composed of 
#   a 6-element list giving the data for each study plot. The plots are ordered as: 
#   low-elevation trailing edge, mid-elevation trailing edge, high-elevation trailing edge,
#   low-elevation range core, mid-elevation range core, and high-elevation range core.

# Nnests.1 and Nnests.2 give the total number of unique nests from which nestlings were 
#   weighed at each plot. This is used for estimating nest effects on mass.
# Nind.1 and Nind.2 give the total number of nestlings with data from each plot.
# year.1 and year.2 give the year for each nestling in Nind.1 or Nind.2, respectively.
#   The first analysis utilizes a continuous time-trend and so values of year.1 are
#   standardized. The second analysis utilizes effects of nest failure, larvae counts, 
#   and larvae lengths, which are indexed by year. As such, year.2 refers to the study
#   year (with 1 being the first year that nestling mass was measured at the plot, see above).
# brood.1 and brood.2 are binary data giving whether (1) or not (0) each nestling in
#   Nind.1/Nind.2 was from a second brood.
# nest.1 and nest.2 give the nest ID for each nestling in Nind.1/Nind.2.
# Mass.1 and Mass.2 give the nestling mass (g) for each nestling in Nind.1/Nind.2.
# Nyears.2 gives the total number of years of nestling data at each plot for the
#   second analysis.
# Nperiods.2 gives the total number of bi-weekly larvae survey periods used
#   for estimating larvae counts/lengths during the nestling stage for each
#   nestling. Larvae were surveyed for 5 bi-weekly periods at the trailing
#   edge; however, the first period occurred before nestlings hatched. As such,
#   period 1 at the trailing edge was omitted.
# PeriodWeights.2 gives matrices listing, for each nestling in Nind.2 and each
#   sampling period in Nperiods.2, the percentage of the individual's nestling
#   period (hatch-weigh day) in the sampling period. Periods correspond to 2-5
#   (trailing edge) or 1-4 (range core).
# lam.sum.2 gives matrices listing summary statistics of posterior samples from a
#   previous analysis estimating daily nest failure rates in each year (rows).
#   Columns correspond to the mean (1st), precision (2nd), and lower/upper 95%
#   credible intervals (3rd/4th, respectively) of the posterior samples.
# mu.C.sum.2 gives 3-D arrays listing summary statistics of posterior samples
#   from a previous analysis estimating larvae counts/50-leaf sample in each
#   b-weekly sampling period in each year (1st dimension). The second dimension 
#   corresponds to bi-weekly sampling periods while the third dimension corresponds
#   to summary statistics (mean, precision, and lower/upper 95% credible intervals).
# mu.L.sum.2 gives 3-D arrays listing summary statistics of posterior samples
#   from a previous analysis estimating larvae lengths (mm) in each
#   bi-weekly sampling period in each year (1st dimension). The second dimension 
#   corresponds to bi-weekly sampling periods while the third dimension corresponds
#   to summary statistics (mean, precision, and lower/upper 95% credible intervals).






# Temporal-trend Model ---------------------------------------------------------

# JAGS model
sink("NestlingMass.Temporal.jags")
cat("
    model{
    
      # Priors
      for(k in 1:K){
        e.Q[k] ~ dnorm(0, tau.Q)
      }
      tau.Q <- 1/(sd.Q * sd.Q)
      sd.Q ~ dunif(0, 100)
      e.0 ~ dnorm(0, 0.001)
      e.1 ~ dnorm(0, 0.001)
      e.2 ~ dnorm(0, 0.001)
      tau.M <- 1/(sd.M * sd.M)
      sd.M ~ dunif(0, 100)
      
      # Model
      for(i in 1:Nind){
        mu[i] <- e.0 + e.1 * R[i] + e.2 * B[i] + e.Q[Q[i]]
        M[i] ~ dnorm(mu[i], tau.M)
      }
    }
    ", fill=TRUE)
sink()

params.temporal <- c("e.0","e.1","e.2","e.Q","sd.Q","sd.M")


# Running the model for each plot
jags.post.samples.temporal.nestlingmass <- vector(mode="list", length=length(data.warbler.nestlingmass[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.temporal.nestlingmass)){
  
  mod.data <- list(K = data.warbler.nestlingmass$Nnests.1[[o]],
                   Nind = data.warbler.nestlingmass$Nind.1[[o]],
                   R = data.warbler.nestlingmass$year.1[[o]],
                   B = data.warbler.nestlingmass$brood.1[[o]],
                   Q = data.warbler.nestlingmass$nest.1[[o]],
                   M = data.warbler.nestlingmass$Mass.1[[o]])
  mod.inits <- function() list(e.0 = runif(1, -2, 2),
                               e.1 = runif(1, -2, 2),
                               e.2 = runif(1, -2, 2),
                               e.Q = runif(mod.data$K, -2, 2),
                               sd.Q = runif(1, 1, 5),
                               sd.M = runif(1, 1, 5))
  jags.post.samples.temporal.nestlingmass[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                                   parameters.to.save=params.temporal,
                                                                   model.file="NestlingMass.Temporal.jags",
                                                                   n.chains=3, n.adapt=3000, n.burnin=3000,
                                                                   n.iter=30000, parallel=TRUE)
}





# Top-down and Bottom-up Effect Model ------------------------------------------

# JAGS model
sink("NestlingMass.TBeffect.jags")
cat("
    model{
    
      # Priors
      for(k in 1:K){
        e.Q[k] ~ dnorm(0, tau.Q)
      }
      tau.Q <- 1/(sd.Q * sd.Q)
      sd.Q ~ dunif(0, 100)
      e.0 ~ dnorm(0, 0.001)
      e.2 ~ dnorm(0, 0.001)
      e.3 ~ dnorm(0, 0.001)
      e.4 ~ dnorm(0, 0.001)
      e.5 ~ dnorm(0, 0.001)
      tau.M <- 1/(sd.M * sd.M)
      sd.M ~ dunif(0, 100)
      
      
      # Parameter uncertainty, by year (daily nest failure rate, lam) and 
      #   year/period (larvae counts (mu.C) and lengths (mu.L)).
      #   Standardizing after estimation.
      for(y in 1:Nyears){
        lam[y] ~ dnorm(lam.sum[y,1], lam.sum[y,2])T(lam.sum[y,3], lam.sum[y,4])
        lam.stand[y] <- (lam[y] - mean.lam)/sd.lam
        for(p in 1:Nperiods){
          mu.C[y,p] ~ dnorm(mu.C.sum[y,p,1], mu.C.sum[y,p,2])T(mu.C.sum[y,p,3], mu.C.sum[y,p,4])
          mu.C.stand[y,p] <- (mu.C[y,p] - mean.mu.C)/sd.mu.C
          mu.L[y,p] ~ dnorm(mu.L.sum[y,p,1], mu.L.sum[y,p,2])T(mu.L.sum[y,p,3], mu.L.sum[y,p,4])
          mu.L.stand[y,p] <- (mu.L[y,p] - mean.mu.L)/sd.mu.L
        }
      }
      mean.lam <- mean(lam[1:Nyears])
      sd.lam <- sd(lam[1:Nyears])
      mean.mu.C <- mean(mu.C[1:Nyears,1:Nperiods])
      sd.mu.C <- sd(mu.C[1:Nyears,1:Nperiods])
      mean.mu.L <- mean(mu.L[1:Nyears,1:Nperiods])
      sd.mu.L <- sd(mu.L[1:Nyears,1:Nperiods])
      
      
      # Model
      for(i in 1:Nind){
      
        # Calculating measure of larvae counts/lengths for each nestling by
        #   weighting counts and lengths by period for each nestling
        mu.C.w[i] <- PW[i,1:Nperiods] %*% mu.C.stand[R[i],1:Nperiods]
        mu.L.w[i] <- PW[i,1:Nperiods] %*% mu.L.stand[R[i],1:Nperiods]
        
        # Likelihood
        mu[i] <- e.0 + e.2 * B[i] + e.3 * lam.stand[R[i]] + e.4 * mu.C.w[i] + e.5 * mu.L.w[i] + e.Q[Q[i]]
        M[i] ~ dnorm(mu[i], tau.M)
      }
    }
    ", fill=TRUE)
sink()

params.effect <- c("e.0","e.2","e.3","e.4","e.5","e.Q","sd.Q","sd.M","lam","mu.C","mu.L")


# Running the model for each plot
jags.post.samples.TBeffect.nestlingmass <- vector(mode="list", length=length(data.warbler.nestlingmass[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.TBeffect.nestlingmass)){
  
  mod.data <- list(K = data.warbler.nestlingmass$Nnests.2[[o]],
                   Nyears = data.warbler.nestlingmass$Nyears.2[[o]],
                   Nperiods = data.warbler.nestlingmass$Nperiods.2[[o]],
                   lam.sum = data.warbler.nestlingmass$lam.sum.2[[o]],
                   mu.C.sum = data.warbler.nestlingmass$mu.C.sum.2[[o]],
                   mu.L.sum = data.warbler.nestlingmass$mu.L.sum.2[[o]],
                   Nind = data.warbler.nestlingmass$Nind.2[[o]],
                   PW = data.warbler.nestlingmass$PeriodWeights.2[[o]],
                   R = data.warbler.nestlingmass$year.2[[o]],
                   B = data.warbler.nestlingmass$brood.2[[o]],
                   Q = data.warbler.nestlingmass$nest.2[[o]],
                   M = data.warbler.nestlingmass$Mass.2[[o]])
  mod.inits <- function() list(e.0 = runif(1, -2, 2),
                               e.2 = runif(1, -2, 2),
                               e.3 = runif(1, -2, 2),
                               e.4 = runif(1, -2, 2),
                               e.5 = runif(1, -2, 2),
                               e.Q = runif(mod.data$K, -2, 2),
                               sd.Q = runif(1, 1, 5),
                               sd.M = runif(1, 1, 5),
                               lam = data.warbler.nestlingmass$lam.sum.2[[o]][,"Mean"],
                               mu.C = data.warbler.nestlingmass$mu.C.sum.2[[o]][,,"Mean"],
                               mu.L = data.warbler.nestlingmass$mu.L.sum.2[[o]][,,"Mean"])
  jags.post.samples.TBeffect.nestlingmass[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                             parameters.to.save=params.effect,
                                                             model.file="NestlingMass.TBeffect.jags",
                                                             n.chains=3, n.adapt=3000, n.burnin=3000,
                                                             n.iter=30000, parallel=TRUE)
}
