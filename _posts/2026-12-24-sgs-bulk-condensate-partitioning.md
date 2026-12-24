---
title: "Partitioning the Saturated Regime in Bulk Microphysics Schemes (Draft Notes)"
date: 2026-12-24
excerpt: "Working notes and preliminary figures on convergence rates of Sommeria-Deardorff-style saturation partitioning versus quadrature in BulkSchemeSGSCondensatePartitioning.jl."
header:
  teaser: blog/sgs-partitioning/variance_sweep_gaussian.png
tags:
  - draft
  - clouds
  - microphysics
  - sgs
---

> **Work in progress.** These are working notes pulled from an internal draft and early tests in [`BulkSchemeSGSCondensatePartitioning.jl`](https://github.com/jbphyswx/BulkSchemeSGSCondensatePartitioning.jl). So far, results cover a narrow slice of idealized profiles derived from a single LES case (SOCRATES RF09). Testing on broader real-cloud regimes (for example `MOSAiC_AYiL` 3D fields) and tightening the math and text are still to do.

When a single-column or GCM-scale model carries prognostic subgrid-scale (SGS) variances of total water $$q_t$$ and liquid-ice potential temperature $$\theta_{li}$$, using only the grid-mean state ($$N=1$$ bulk) underestimates condensate whenever the SGS distribution straddles saturation. A standard alternative is high-order quadrature over the joint distribution, which increases cost linearly with the number of quadrature points.

A cheaper baseline is to partition the SGS distribution into a saturated fraction ($$\lambda$$) and an unsaturated fraction ($$1 - \lambda$$) before applying saturation adjustment or microphysical rates. The question behind these notes is how fast that two-regime partition converges toward the true SGS condensate and tendency compared to quadrature of order $$N$$.

## Setup and Test Distributions

The current tests use the last 2 hours of the RF09 SOCRATES LES profiles from Atlas et al. (2020) as a steady-state baseline, keeping only condensation/evaporation, a threshold-relaxation loss term (representing liquid-snow accretion and autoconversion), and nudging back toward the LES profile.

To probe sensitivity to distribution shape without running a full LES online, four analytical PDFs are constructed with matched moments at each level:

- **Gaussian**
- **Skewed-right** (gamma, $$k = 2.0$$)
- **Skewed-left** (negative gamma, $$k = 2.0$$)
- **Bimodal** (two-Gaussian mixture, separation `1.25`)

![Comparison of four SGS total-water PDFs against the saturation threshold at z = 2359 m](/images/blog/sgs-partitioning/pdf_shapes.png)
*Figure 1. Example SGS $$q_t$$ distributions matched to observed LES moments at $$z = 2359\text{ m}$$, with the saturation threshold $$q^*$$ marked.*

<!-- TODO: Replace or supplement with joint PDFs sampled directly from real LES fields (e.g., MOSAiC_AYiL). -->

## Truncated-Gaussian Saturation Partitioning

Linearizing the saturation curve about the grid mean state $$\mathbf{X} = \text{state}(p, \theta_{li}, q_t)$$ with $$\Lambda = \frac{1}{c_{pm}} \frac{\partial q^*}{\partial T}$$ and mean saturation deficit $$\bar{s} = q_v - q^*(\mathbf{X})$$, the joint variance projects onto saturation deficit as:

$$\sigma_s^2 = \sigma_{q_t}^2 - 2\Lambda \sigma_{q_t, \theta_{li}} + \Lambda^2 \sigma_{\theta_{li}}^2$$

$$\sigma_{q_t, s} = \sigma_{q_t}^2 - \Lambda \sigma_{q_t, \theta_{li}}, \qquad \sigma_{\theta_{li}, s} = \sigma_{q_t, \theta_{li}} - \Lambda \sigma_{\theta_{li}}^2$$

For a Gaussian PDF with normalized deficit $$\mu = \bar{s}/\sigma_s$$, the saturated fraction is $$\lambda = \Phi(\mu)$$ and the conditional shift factors are $$\alpha_+ = \varphi(\mu)/\lambda$$ and $$\alpha_- = \varphi(\mu)/(1-\lambda)$$:

$$q_{t\pm} = q_t \pm \frac{\sigma_{q_t, s}}{\sigma_s}\alpha_\pm, \qquad \theta_{li\pm} = \theta_{li} \pm \frac{\sigma_{\theta_{li}, s}}{\sigma_s}\alpha_\pm$$

In equilibrium, saturation adjustment gives $$q_{c+} = \bar{s} + \sigma_s \alpha_+$$ and $$q_{c-} = 0$$. Conservation of the grid-mean scalars is enforced via the unsaturated partition:

$$q_{t-} = \frac{q_t - \lambda q_{t+}}{1 - \lambda}, \qquad \theta_{li-} = \frac{\theta_{li} - \lambda \theta_{li+}}{1 - \lambda}$$

<!-- TODO: Clean up the non-equilibrium branch (qc+ scaling and phase relaxation time τ_l, cf. Field et al. 2014 and Gutiérrez & Furtado 2024). -->
<!-- TODO: Check whether partitioning can be extended cleanly to skewed/bimodal PDFs beyond the Gaussian assumption. -->

## Preliminary Figures

### 1. Vertical profile verification (RF09, original variance scaling)

Each profile compares the Monte Carlo reference ($$10^6$$ samples, split into saturated and unsaturated regions), unsplit bulk ($$N=1$$), quadrature ($$N = 2, 5, 10, 50, 100$$), and the two-regime partition.

![Partition verification for a Gaussian SGS distribution at s = 1.0](/images/blog/sgs-partitioning/partition_gaussian_s1.png)
*Figure 2. Gaussian distribution at $$s = 1.0$$. Top: conditional liquid water $$q_c$$, cloud fraction $$f_{\text{sup}}$$, and bulk $$q_c$$. Bottom: partitioned $$q_t$$ and $$\theta_{li}$$ alongside the legend.*

![Joint (q_t, theta_l) distribution at z = 2350 m for the Gaussian case at N = 100](/images/blog/sgs-partitioning/joint_dist_gaussian.png)
*Figure 3. Joint $$(q_t, \theta_{li})$$ density sampled at $$N = 100$$ ($$10^4$$ points) against the equilibrium saturation curve (red).*

![Partition verification for a left-skewed SGS distribution at s = 1.0](/images/blog/sgs-partitioning/partition_skewed_left_s1.png)
*Figure 4. Same split as Figure 2 for the left-skewed distribution ($$s = 1.0$$). Early runs suggest left skew matches the LES cloud fraction more closely while keeping bulk condensate close to the Gaussian case.*

<!-- TODO: Add commentary on energy-conservation cancellation between qt and θli shifts under skew, and check against true qt skewness from LES instead of inferring from w'^3. -->

### 2. Variance scaling and convergence vs. quadrature

Scaling the observed SGS variance by $$s \in [0.1, 10]$$ tests how quickly unsplit bulk ($$N=1$$) degrades and how high $$N$$ needs to be for quadrature to match the Monte Carlo reference.

![Mean condensate and relative error versus variance scaling factor for the Gaussian case](/images/blog/sgs-partitioning/variance_sweep_gaussian.png)
*Figure 5. Grid-mean condensate $$q_{\text{con}}$$ (top) and relative error against $$10^6$$ Monte Carlo samples (bottom) as variance scales by $$s$$.*

![Vertical profiles of condensate across variance scaling factors s = 1, 2, 5, and 10](/images/blog/sgs-partitioning/variance_sweep_profiles.png)
*Figure 6. Vertical $$q_{\text{con}}$$ profiles at $$s = 1.0, 2.0, 5.0, 10.0$$ comparing MC truth, unsplit bulk, quadrature ($$N = 2$$ to $$100$$), and partitioning.*

<!-- TODO: Replace qualitative "faster than quadrature" claims with measured error vs. FLOP / call-count table across Gaussian, skewed, and bimodal cases. -->

### 3. Downstream tendencies and $$q_t$$ shift tests

If a downstream microphysics tendency is evaluated without partitioning first, an effective shift in $$q_t$$ (roughly scaling with $$1 - \text{CF}$$ in early tests) partially compensates for dilution. With partitioning already applied, equilibrium shifts drop close to zero, while non-equilibrium runs still show a residual shift.

![Combined shift profiles for equilibrium dq_c/dt source at s = 1.0](/images/blog/sgs-partitioning/shifts_eq_dqcdt.png)
*Figure 7a. Equilibrium `dqcdt_source` under baseline (shift = 0) and optimized shifts (`Opt shifted`, `Opt shifted_scaled`, `Opt shifted_supsat`) compared against $$N=100$$ truth.*

![Combined shift profiles for non-equilibrium dq_c/dt source at s = 1.0](/images/blog/sgs-partitioning/shifts_noneq_dqcdt.png)
*Figure 7b. Same comparison for the non-equilibrium case, showing residual shift when mass weighting and finite relaxation time are active.*

<!-- TODO: Explain why the optimized shifted_supsat curve behaves nearly flat / investigate residual non-equilibrium shift at τ_l = 10. -->

## Open Questions and Next Steps

- **Real cloud distributions:** Extend beyond idealized RF09 profiles to full 3D LES fields (e.g., `MOSAiC_AYiL` Arctic mixed-phase cases, shallow cumulus, deep convection, and varying aerosol regimes).
- **Non-Gaussian partitioning:** Test whether analytical or lightweight corrections work for skewed and bimodal distributions, not just Gaussians.
- **Mixed-phase and vertical velocity coupling:** Incorporate phase relaxation times and ice-supersaturation variability (Field et al. 2014; Gutiérrez and Furtado 2024), and check how strongly `w'q_i'` and liquid-ice overlap matter at cloud top.
- **Quantitative cost-accuracy benchmark:** Measure wall-clock cost and error curves for partitioning vs. $$N = 2, 3, 4, 5, 10, 20, 50, 100$$ quadrature for both saturation adjustment and nonlinear downstream rates (autoconversion, accretion, WBF).
- **Online SCM tests:** Compare cloud-top growth, buoyancy fluxes, and TKE production when starting from scratch rather than from a steady-state LES profile.

## References

- Atlas, R., C. S. Bretherton, P. N. Blossey, A. Gettelman, C. Bardeen, P. Lin, and Y. Ming (2020). How well do large-eddy simulations and global climate models represent observed boundary layer structures and low clouds over the summertime Southern Ocean? *J. Adv. Model. Earth Syst.*, 12(11), e2020MS002205. [doi:10.1029/2020MS002205](https://doi.org/10.1029/2020MS002205)
- Bogenschutz, P. A., and S. K. Krueger (2013). A simplified PDF parameterization of subgrid-scale clouds and turbulence for cloud-resolving models. *J. Adv. Model. Earth Syst.*, 5(2), 195–211. [doi:10.1002/jame.20018](https://doi.org/10.1002/jame.20018)
- Field, P. R., A. A. Hill, K. Furtado, and A. Korolev (2014). Mixed-phase clouds in a turbulent environment. Part 2: Analytic treatment. *Q. J. R. Meteorol. Soc.*, 140(680), 870–880. [doi:10.1002/qj.2175](https://doi.org/10.1002/qj.2175)
- Gutiérrez, M. S., and K. Furtado (2024). Steady-state supersaturation distributions for clouds under turbulent forcing. *J. Atmos. Sci.*, 81(1), 209–224. [doi:10.1175/JAS-D-23-0155.1](https://doi.org/10.1175/JAS-D-23-0155.1)
