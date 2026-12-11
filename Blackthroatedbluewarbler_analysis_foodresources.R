# R and JAGS code for estimating long-term trends in food resources of black-
#   throated blue warblers (Setophaga caerulescens) studied across an elevation
#   gradient at the trailing edge (North Carolina) and core (New Hampshire) of the
#   breeding range.
# From Lewis, W. B., R. B. Chandler, U. Gupta, T. S. Sillett, M. S. Webster, and
#   R. J. Cooper. Top-down and bottom-up effects on nestling mass as a potential
#   mechanism underlying range shifts in a montane-breeding songbird.
# Contact: Will Lewis, University of Georgia, wblewis7@gmail.com


library(jagsUI)



# Food abundance data were collected from 2002 - 2019 at three study plots
#   within each range position. Trailing edge plots were located near the Coweeta
#   Hydrologic Laboratory in the southern Appalachian Mountains of North Carolina, USA,
#   while the range core plots were at the Hubbard Brook Experimental Forest within
#   the White Mountains of New Hampshire, USA. The three plots (low, mid, and high
#   elevation) roughly span the elevation breeding range within the trailing edge
#   and range core. Data were collected from 2002 - 2008 (trailing edge, low elevation),
#   2002 - 2019 (trailing edge, mid elevation), 2003 - 2019 (trailing edge, high elevation),
#   2002 - 2016 (range core, low and high elevations), and 2002 - 2018 (range core, mid-
#   elevation).
# Herbivorous insect larvae, predominantly caterpillars (order Lepidoptera) and sawflies
#   (order Hymenoptera) are a major food source for black-throated blue warblers and are
#   a major prey source provisioned to nestlings. As such, we assessed temporal changes
#   in larvae as a measure of long-term changes in food availability. Larvae
#   abundance was assessed at a series of survey points spaced ~50 points along transects
#   on study plots. At each point, observers inspected 50 leaves from two specimens each
#   of common understory plant species within 0.04 circular area around the points. Observers
#   recorded the number of length of all detected larvae. Northern/scarlet red oak 
#   (Quercus rubra/coccinea), red maple (Acer rubrum), striped maple (A. pensylvanicum),
#   and American chestnut (Castanea dentata) were sampled at the trailing edge, while
#   American beech (Fagus grandifolia), sugar maple (A. saccharum), and hobblebush 
#   (Viburnum lantanoides) were sampled at the range core.
# Larvae sampling was varied slightly from 2003 - 2006 at the low-and-high-elevation plots
#   at the range core. The modified sampling used the same basic methodology of bi-weekly 
#   surveying two 50-leaf samples from the same focal understory species; however, sampling 
#   points were spaced 10m in each of the cardinal directions from the center of individual 
#   warbler territories rather than at points located along transects. To better match the 
#   transect surveys, we randomly subset the territory-level survey data to only include two
#   50-leaf samples from each of the focal plant species at each territory in each sampling 
#   period. Surveys started in May (early May at the trailing edge and mid-May at the range
#   core) and were repeated over five (trailing edge) or four (range core) bi-weekly sampling
#   periods.
# We analyze the larvae data via two methods. First, we model the number of larvae
#   counted per 50-leaf sample based on a Zero-inflated Poisson regression. We model the 
#   probability (p) of detecting at least one larvae on 50-leaf sample (c) based on
#   sampling-period-specific intercepts (b.0) and a linear time-trend effect (b.1) of year (R).
#   We then model the number of larvae detected (N) based on the expected count (lam),
#   conditional on having at least one detection (Y). We model lam similarly to p.
# Second, we model the length of detected larvae via linear regression. We model the length (L)
#   of larvae g based on a mean (mu) and standard deviation, with mu calculated based on 
#   period-specific intercepts (d.1) and a time-trend effect (d.1) as above.
# Late-season food resources can be critical determinants of warbler productivity, post-fledging
#   survival, and population growth, so we model larval counts and lengths based on: 
#   1) the full-season dataset as described above
#   2) larvae counts and lengths subset down to only the late-breeding period (periods 3-5
#       at the trailing edge and 3-4 at the range core). Modeling was similar for late-season
#       larvae as above, except using a single intercept (b.1,d.1) rather than period-specific
#       intercepts.
# We run models separately for each method and each study plot.


# loading in data
load("data.blackthroatedbluewarbler.foodresources.gzip")
str(data.warbler.foodresources)

# The dataset is composed of 11 data sources. Each is composed of a 6-element list
#   giving the data for each study plot. The plots are ordered as: low-elevation 
#   trailing edge, mid-elevation trailing edge, high-elevation trailing edge,
#   low-elevation range core, mid-elevation range core, and high-elevation range
#   core.

# Nperiods.c and Nperiods.l give the total number of bi-weekly survey periods during
#   the breeding season at each plot. Varies from 4 (range core) to 5 (trailing edge).
# Ncounts.c and Ncounts.l give the total number of 50-leaf samples or larvae detected
#   for the larvae count and length datasets, respectively.
# year.c and year.l give the year of each 50-leaf count or detected larvae for
#   the larvae count and length datasets, respectively. Values are standardized.
# period.c and period.l give the bi-weekly sampling period of each 50-leaf count or
#   detected larvae for the larvae count and length datasets, respectively.
# Count.c gives the number of larvae detected on each 50-leaf sample in Ncounts.c
#   for the larvae count dataset.
# Y.c gives binary vectors denoting whether (1) or not (0) at least one larvae was
#   detected on each 50-leaf sample in Ncounts.c for the larvae count dataset. Used
#   for initial values.
# Length.l gives the measured length (mm) for each detected larvae in Ncounts.l
#   for the larvae length dataset.





# Full-season Larvae -----------------------------------------------------------



## Larvae Counts ---------------------------------------------------------------

## JAGS model
sink("LarvaeCounts.fullseason.jags")
cat("
    model{
    
      # Priors
      b.1 ~ dnorm(0, 0.001)
      g.1 ~ dnorm(0, 0.001)
      for(u in 1:Nperiods){
        b.0[u] ~ dnorm(0, 0.001)
        g.0[u] ~ dnorm(0, 0.001)
      }
      
      # Likelihood
      for(c in 1:Ncounts){
        logit(p[c]) <- b.0[P[c]] + b.1 * R[c]
        Y[c] ~ dbern(p[c])
        lam[c] <- exp(g.0[P[c]] + g.1 * R[c])
        N[c] ~ dpois(Y[c] * lam[c])
      }
    }
    ", fill=TRUE)
sink()

params.full.count <- c("b.0","g.0","b.1","g.1")


## Running the model for each plot
jags.post.samples.fullseason.larvaecount <- vector(mode="list", length=length(data.warbler.foodresources[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.fullseason.larvaecount)){
  
  mod.data <- list(Nperiods = data.warbler.foodresources$Nperiods.c[[o]],
                   Ncounts = data.warbler.foodresources$Ncounts.c[[o]],
                   P = data.warbler.foodresources$period.c[[o]],
                   R = data.warbler.foodresources$year.c[[o]],
                   N = data.warbler.foodresources$Count.c[[o]])
  mod.inits <- function() list(b.0 = runif(mod.data$Nperiods, -2, 2),
                               b.1 = runif(1, -2, 2),
                               g.0 = runif(mod.data$Nperiods, -2, 2),
                               g.1 = runif(1, -2, 2),
                               Y = data.warbler.foodresources$Y.c[[o]])
  jags.post.samples.fullseason.larvaecount[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                                   parameters.to.save=params.full.count,
                                                                   model.file="LarvaeCounts.fullseason.jags",
                                                                   n.chains=3, n.adapt=3000, n.burnin=3000,
                                                                   n.iter=30000, parallel=TRUE)
}




## Larvae Length ---------------------------------------------------------------

## JAGS model
sink("LarvaeLength.fullseason.jags")
cat("
    model{
    
      # Priors
      d.1 ~ dnorm(0, 0.001)
      for(u in 1:Nperiods){
        d.0[u] ~ dnorm(0, 0.001)
      }
      sd ~ dunif(0, 100)
      tau <- 1/(sd * sd)
      
      # Likelihood
      for(g in 1:Ncounts){
        mu[g] <- d.0[P[g]] + d.1 * R[g]
        L[g] ~ dnorm(mu[g], tau)
      }
    }
    ", fill=TRUE)
sink()

params.full.length <- c("d.0","d.1")


## Running the model for each plot
jags.post.samples.fullseason.larvaelength <- vector(mode="list", length=length(data.warbler.foodresources[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.fullseason.larvaelength)){
  
  mod.data <- list(Nperiods = data.warbler.foodresources$Nperiods.l[[o]],
                   Ncounts = data.warbler.foodresources$Ncounts.l[[o]],
                   P = data.warbler.foodresources$period.l[[o]],
                   R = data.warbler.foodresources$year.l[[o]],
                   L = data.warbler.foodresources$Length.l[[o]])
  mod.inits <- function() list(d.0 = runif(mod.data$Nperiods, -2, 2),
                               d.1 = runif(1, -2, 2))
  jags.post.samples.fullseason.larvaelength[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                                   parameters.to.save=params.full.length,
                                                                   model.file="LarvaeLength.fullseason.jags",
                                                                   n.chains=3, n.adapt=3000, n.burnin=3000,
                                                                   n.iter=30000, parallel=TRUE)
}







# Late-season Larvae -----------------------------------------------------------



## Larvae Counts ---------------------------------------------------------------

## JAGS model
sink("LarvaeCounts.lateseason.jags")
cat("
    model{
    
      # Priors
      b.1 ~ dnorm(0, 0.001)
      g.1 ~ dnorm(0, 0.001)
      b.0 ~ dnorm(0, 0.001)
      g.0 ~ dnorm(0, 0.001)
      
      # Likelihood
      for(c in 1:Ncounts){
        logit(p[c]) <- b.0 + b.1 * R[c]
        Y[c] ~ dbern(p[c])
        lam[c] <- exp(g.0 + g.1 * R[c])
        N[c] ~ dpois(Y[c] * lam[c])
      }
    }
    ", fill=TRUE)
sink()

params.late.count <- c("b.0","g.0","b.1","g.1")


## Running the model for each plot
jags.post.samples.lateseason.larvaecount <- vector(mode="list", length=length(data.warbler.foodresources[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.lateseason.larvaecount)){
  
  ## Subsetting down to only larvae in late-season. This is periods 4-5 at
  ##  the trailing edge and 3-4 at the range core.
  whichlate <- data.warbler.foodresources$period.c[[o]] %in% (data.warbler.foodresources$Nperiods.c[[o]]-1):data.warbler.foodresources$Nperiods.c[[o]]
  
  mod.data <- list(Ncounts = sum(whichlate),
                   R = data.warbler.foodresources$year.c[[o]][whichlate],
                   N = data.warbler.foodresources$Count.c[[o]][whichlate])
  mod.inits <- function() list(b.0 = runif(1, -2, 2),
                               b.1 = runif(1, -2, 2),
                               g.0 = runif(1, -2, 2),
                               g.1 = runif(1, -2, 2),
                               Y = data.warbler.foodresources$Y.c[[o]][whichlate])
  jags.post.samples.lateseason.larvaecount[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                                   parameters.to.save=params.late.count,
                                                                   model.file="LarvaeCounts.lateseason.jags",
                                                                   n.chains=3, n.adapt=3000, n.burnin=3000,
                                                                   n.iter=30000, parallel=TRUE)
}




## Larvae Length ---------------------------------------------------------------

## JAGS model
sink("LarvaeLength.lateseason.jags")
cat("
    model{
    
      # Priors
      d.1 ~ dnorm(0, 0.001)
      d.0 ~ dnorm(0, 0.001)
      sd ~ dunif(0, 100)
      tau <- 1/(sd * sd)
      
      # Likelihood
      for(g in 1:Ncounts){
        mu[g] <- d.0 + d.1 * R[g]
        L[g] ~ dnorm(mu[g], tau)
      }
    }
    ", fill=TRUE)
sink()

params.late.length <- c("d.0","d.1")


## Running the model for each plot
jags.post.samples.lateseason.larvaelength <- vector(mode="list", length=length(data.warbler.foodresources[[1]])) # Empty list to store posterior samples

for(o in 1:length(jags.post.samples.lateseason.larvaelength)){
  
  ## Subsetting down to only larvae in late-season. This is periods 4-5 at
  ##  the trailing edge and 3-4 at the range core.
  whichlate <- data.warbler.foodresources$period.l[[o]] %in% (data.warbler.foodresources$Nperiods.l[[o]]-1):data.warbler.foodresources$Nperiods.l[[o]]
  
  mod.data <- list(Ncounts = sum(whichlate),
                   R = data.warbler.foodresources$year.l[[o]][whichlate],
                   L = data.warbler.foodresources$Length.l[[o]][whichlate])
  mod.inits <- function() list(d.0 = runif(1, -2, 2),
                               d.1 = runif(1, -2, 2))
  jags.post.samples.lateseason.larvaelength[[o]] <- jags.basic(data=mod.data, inits=mod.inits,
                                                                    parameters.to.save=params.late.length,
                                                                    model.file="LarvaeLength.lateseason.jags",
                                                                    n.chains=3, n.adapt=3000, n.burnin=3000,
                                                                    n.iter=30000, parallel=TRUE)
}
