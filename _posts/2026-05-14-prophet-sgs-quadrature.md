---
title: "Subgrid Quadrature, Water-Filling, and Phase Partitioning (PROPHET Draft Notes)"
date: 2026-05-14
excerpt: "Working notes from the May 2026 PROPHET SGS quadrature memo: reviewing shape-function reconstruction, continuous water-filling, branchless root-solving, and 2D liquid-ice Relational Potential Partitioning (RPP)."
header:
  teaser: blog/prophet-sgs-quadrature/rootfinding_loss_heatmaps.png
tags:
  - draft
  - clouds
  - microphysics
  - sgs
  - quadrature
---

> **Work in progress.** This post is a structured draft built from the *PROPHET SGS Quadrature Note* (May 14, 2026). Several pieces are still open or unimplemented (the 67 ns rational root-solver is not yet operationalized, and 2D RPP is not yet implemented). Companion draft on bulk vs. quadrature convergence: [Partitioning the Saturated Regime in Bulk Microphysics Schemes](/sgs-bulk-condensate-partitioning/).

Subgrid-scale (SGS) quadrature closures evaluate cloud fraction and bulk microphysical tendencies on a shared Gauss-Hermite grid over the joint $$(h_s, q_t)$$ distribution. These notes document the current shape-function implementation, a few issues flagged during review, an alternative variational ("water-filling") formulation in 1D, fast branchless root-solving approaches, and an early sketch of a 2D liquid-ice extension (Relational Potential Partitioning, RPP).

## 1. Current Implementation and Review Notes

In the baseline scheme, a single 2D Gauss-Hermite pass ($$n_j = n_k = 3$$ by default) maps a standard Gaussian latent variable $$\vec{\xi} \sim \mathcal{N}(\vec{0}, \mathbf{I})$$ to $$(h_s, q_t)$$ (Gaussian or lognormal $$q_t$$) and caches moments of the saturation variable $$S^{(m)}(\vec{\xi})$$ and local equilibrium cloud condensate $$q_\mu^{*,\text{eq}}(\vec{\xi})$$:

$$\mu_S^{(m)} = \langle S^{(m)} \rangle, \qquad \sigma_S^{2,(m)} = \langle (S^{(m)})^2 \rangle - (\mu_S^{(m)})^2, \qquad M_\mu^{(m)} = \langle q_\mu^{*,\text{eq}} \rangle \quad (\mu \in \{l, i\})$$

The liquid fraction $$\lambda^{(m)}$$ is taken from the prognostic phase ratio $$q_l^{(m)}/q_c^{(m)}$$ when $$q_c^{(m)} > 0$$ (falling back to a Heaviside step in $$T^{(m)} - T_{\text{freeze}}$$ when clear), preserving non-equilibrium supercooled liquid memory.

Cloud fraction uses a variance-matched expression in $$S^{(m)}$$ with an activation-scaled spread $$\sigma_{q_c}^{(m)} = \alpha_c^{(m)} \sigma_S^{(m)}$$, and microphysical rates are aggregated over reconstructed local condensates:

$$q_\mu^{\text{local}}(\vec{\xi}_{jk}) = q_\mu^{(m)} \left[\gamma_\mu^{(m)} q_\mu^{*,\text{eq}}(\vec{\xi}_{jk}) + \beta_\mu^{(m)}\right]$$

with $$\gamma_\mu^{(m)} = M_\mu^{(m)} / \big((M_*^{(m)})^2 + (M_\mu^{(m)})^2\big)$$ and $$\beta_\mu^{(m)} = (M_*^{(m)})^2 / \big((M_*^{(m)})^2 + (M_\mu^{(m)})^2\big)$$, satisfying $$\gamma_\mu^{(m)} M_\mu^{(m)} + \beta_\mu^{(m)} = 1$$ so the prognostic mean is conserved exactly.

### Issues flagged in review

- **Oversubscription without deviation clamping:** Working directly as $$q_c = \overline{q_c} + \overline{q_c}\gamma_l (q_c^{\prime *} - \overline{q_c^*})$$ can exceed the true saturation span when $$\overline{q_c} > \overline{q_c^*}$$. Capping deviations requires $$\gamma = \min(\gamma_0, 1/\overline{q_c})$$, with $$\beta = 1 - M/\overline{q_c}$$ when clamped. Need to verify smooth behavior across the subsat/sat transition after clamping.
- **Discontinuous uniform fallback:** As $$M_\mu^{(m)} \to 0$$, $$\beta_\mu^{(m)} \to 1$$ spreads stale condensate uniformly across the entire cell. A cell that is slightly subsaturated with $$q_c = 10^{-5}$$ and a cell with a single barely saturated quadrature point ($$q_c^* > M_*$$) get treated very differently (uniform spread vs. all condensate piled onto one point).
- **Cloud fraction heuristic ($$c_f$$):** The tuning factor $$c_f$$ and the rule that subsaturated clouds only count once large enough to evaporate to saturation need a clearer physical justification when non-equilibrium condensate is present.

## 2. Mass-Conserving Continuous Variational Scheme ("Water-Filling")

To avoid uniform plateaus in subsaturated regions while preserving local thermodynamic gradients, the 1D subgrid condensate distribution can be framed as a shifted/scaled potential over $$S' = S - \overline{S}$$:

$$P = \lambda_0 + (\overline{S} + \alpha S') = \lambda + \alpha S'$$

where $$\alpha$$ controls how strongly condensate tracks SGS fluctuations and $$\lambda$$ encodes the non-equilibrium offset ($$\lambda_0 = 0, \alpha = 1$$ at equilibrium).

<!-- TODO: Reformulate with fluctuations pre-scaled into Δq space instead of ΔS (avoiding Δqc ≈ ΔS/Γc linearization error; check negative-condensate adjustment or first-order Δqc). -->

Let $$q_{c,\alpha}^*$$ be the equilibrium condensate under response $$\alpha$$. Two regimes arise:

1. **$$q_c \le q_{c,\alpha}^*$$ (sub-equilibrium condensate):** Scale the local equilibrium condensate proportionally by $$q_c / q_{c,\alpha}^*$$. This avoids stripping condensate out of moderately supersaturated points (which shifting $$\lambda$$ would do) and avoids over-damping variability (which reducing $$\alpha$$ can do).
2. **$$q_c > q_{c,\alpha}^*$$ (excess condensate):** Solve for a positive shift $$\lambda$$ such that the Gaussian integral matches the prognostic mean:

$$q_c^{(m)}(\lambda) = \frac{\alpha \sigma_S}{\sqrt{2\pi}} \exp\left(-\frac{\lambda^2}{2\alpha^2 \sigma_S^2}\right) + \lambda\left[\frac{1}{2} + \frac{1}{2}\operatorname{erf}\left(\frac{\lambda}{\alpha \sigma_S \sqrt{2}}\right)\right] = q_c^{(m)}$$

with corresponding allocated cloud fraction:

$$\operatorname{CF}(\lambda) = \frac{1}{2} + \frac{1}{2}\operatorname{erf}\left(\frac{\lambda}{\alpha \sigma_S \sqrt{2}}\right)$$

Note that for slow ice processes or subsaturated cells carrying remnant condensate, $$\operatorname{CF}(\lambda)$$ reports where condensate is allocated rather than the equilibrium cloud fraction (it returns $$1$$ when condensate is spread everywhere).

<!-- TODO: Check whether ClimaAtmos already has a branch pattern like this, and investigate blending smoothly between scaling and shifting. -->

### Discrete quadrature form

On $$N_q$$ quadrature points with raw excess $$S_k = q_{t,k} - q_{s,k}^*$$ and $$\Delta S_k = S_k - \sum_j w_j S_j$$:

$$q_{\mu,k}^{\text{local}} = \max(0, \lambda + \alpha_\mu^{(m)} \Delta S_k), \qquad \mathcal{R}(\lambda) = \sum_{k=1}^{N_q} w_k \max(0, \lambda + \alpha_\mu^{(m)} \Delta S_k) - q_\mu^{(m)} \to 0$$

Exact discrete mass conservation across quadrature points requires $$O(N^2)$$ work inside root-finding (or ~$$2N^2$$ under a first-order linearization plus corrective factor). At moderate $$N$$ (e.g., $$N=5$$), the discrepancy can reach 10–20%, so enforcing pointwise analytical exactness vs. exact discrete conservation is an explicit speed/consistency trade-off.

### Controlling homogeneity with $$\alpha$$

- **$$\alpha \to 1$$ (fast microphysics / water-filling limit):** Condensate tracks the full amplitude of thermodynamic perturbations and concentrates in the wettest pockets.
- **$$\alpha \to 0$$ (well-mixed limit):** Perturbations vanish and condensate becomes uniform across the cell.

Rather than fixing $$\alpha$$ globally, a future option is a Damköhler-number scaling:

$$\alpha_{\text{hom}} = k \frac{\tau_{\text{mix}}}{\tau_{\text{mix}} + \tau_{\text{micro}}}, \qquad 0 \le \alpha \lesssim 1$$

This is preferable to linearly blending $$q_c = \alpha_{\text{hom}} q_{c,\text{WF}} + (1 - \alpha_{\text{hom}}) q_c^{(m)}$$, which imposes artificial homogenization.

## 3. Fast Branchless Root-Solving

In the tails of the Gaussian, exponential decay makes combining linear shifts with tail mass stiff. Naive bracketing or Newton-Raphson typically reaches `<1%` accuracy in 5–8 iterations; online GCM/GPU execution favors single-iteration, branchless, special-function-free solvers.

- **Winitzki approximation (~230 ns/solve on CPU, `sampo`):** Invertible approximation for $$\operatorname{erf}(x)$$ and $$\Phi(x)$$:

$$\operatorname{erf}(x) \approx \sqrt{1 - \exp\left(-x^2 \frac{\frac{4}{\pi} + a x^2}{1 + a x^2}\right)}, \qquad \Phi(x) \approx \frac{1}{2} + \frac{1}{2}\sqrt{1 - \exp\left(-\frac{x^2}{2}\frac{\frac{8}{\pi} + \frac{a}{2}x^2}{1 + \frac{a}{2}x^2}\right)}$$

  <!-- TODO: Add Winitzki citation; verify accuracy loss above x ≈ 3 and whether a branched log-asymptotic fallback is needed. -->

- **Dry-tail edge case:** Small condensate far out in a dry tail is numerically difficult (e.g., representing $$q_c = 10^{-6}$$ from $$\rho = 1$$, $$T = 280$$, $$\mu = -3\times 10^{-3}$$, $$\sigma_q = 10^{-10}$$, $$\sigma_T^2 = 0.25$$, $$r_{Tq} = 0$$, $$\text{LF} = 0.4$$).
- **Offline rational approximation (~67 ns/solve on CPU, `sampo`):** Smoothly blends between moist and dry limits followed by a single log-space Newton refinement step. Prototyped in `ClimaAtmos.jl::jb/sgs_quadrature` (not yet operationalized as of May 17, 2026).

## 4. Separating Phases: Relational Potential Partitioning (RPP)

*(Design sketch — not yet implemented.)*

Holding a fixed liquid fraction across all SGS points ignores that liquid responds quickly to supersaturation fluctuations while ice responds slowly and competes with liquid in the Wegener-Bergeron-Findeisen (WBF) regime. RPP defines separate 1D potentials:

$$P_l(\lambda_l) = \lambda_l + (\overline{S_l} + \alpha_l S'), \qquad P_i(\lambda_i) = \lambda_i + (\overline{S_i} + \alpha_i S')$$

with a phase overlap parameter $$\Omega \in [0, 1]$$:
- **$$\Omega \to 0$$:** Liquid and ice do not overlap; each is solved independently ($$q_x = \max(0, P_x)$$).
- **$$\Omega \to 1$$:** Full shared-envelope competition with $$Q_{\text{tot}} = \max(P_l, P_i)$$.

A provisional linear blend between the two limits is:

$$q_\ell(\psi) = (1 - \Omega) P_\ell + \Omega \left[Q_{\text{tot}} \frac{P_\ell}{P_\ell + P_i + \epsilon}\right], \qquad q_i(\psi) = (1 - \Omega) P_i + \Omega \left[Q_{\text{tot}} \frac{P_i}{P_\ell + P_i + \epsilon}\right]$$

Matching both prognostic targets gives a closed 2-equation, 2-unknown system for $$(\lambda_l, \lambda_i)$$:

$$q_\ell^{(m)} = \int d\psi\, q_\ell(\psi, \lambda_\ell, \lambda_i), \qquad q_i^{(m)} = \int d\psi\, q_i(\psi, \lambda_\ell, \lambda_i)$$

with shared WBF overlap $$\operatorname{CF}_{\text{shared}} = \Omega \min(\operatorname{CF}_l, \operatorname{CF}_i)$$.

<!-- TODO: Add overlap literature citations; work out sub-equilibrium scaling under Ω; avoid recombining liquid and ice onto one shared N^2 quadrature (pass Ω into microphysics solvers with separate T/qt or split all-liquid/all-ice/mixed); document the exact loss function and investigate stiffness in the 2D root solve. -->

## 5. Preliminary Figures

Figures below are converted from the PDFs in `Condensate_SGS_Quadrature/Figures/` (generated by `Condensate_Quadrature_Tests.ipynb`).

### 1D quadrature and water-filling comparisons

![Three-case comparison of analytical versus continuous water-filling condensate partitioning](/images/blog/prophet-sgs-quadrature/condensate_quadrature_tests_sfinal.png)
*Figure 1. Three test cases (fully saturated cloud, sub-grid partial cloud, and anti-correlated updrafts) comparing the analytical and continuous schemes in $$(T, q_t)$$ space (left), initial vs. final local supersaturation (center), and summary partitioning tables (right).*

![Final supersaturation across four partitioning methods and three test cases](/images/blog/prophet-sgs-quadrature/final_supersaturation_comparison.png)
*Figure 2. Final supersaturation $$S_{\text{final}}$$ across four methods (`Original`, `Orig Shifted`, `Mass-Consv (Trunc)`, and `Mass-Consv (Cont)`) for the same three test cases.*

![Initial versus final supersaturation phase space across four methods](/images/blog/prophet-sgs-quadrature/Sfinal_vs_S_phase_space.png)
*Figure 3. Phase-space view plotting initial supersaturation $$S$$ against final supersaturation $$S_{\text{final}}$$ for each method and test case, bounded by the no-condensation diagonal and the $$S_{\text{final}} = 0$$ equilibrium line.*

### 2D mixed-phase partitioning and root-finding stiffness

![Assigned liquid and ice and final supersaturations across four mixed-phase test cases](/images/blog/prophet-sgs-quadrature/WBF_mutually_depleted_quadrature.png)
*Figure 4. Four mixed-phase test cases (`WBF Straddle`, `Subsaturated Excess`, `Supersaturated Dearth`, and `Anti-correlated Split`) from the June 2026 notebook: assigned liquid ($$q_l$$), assigned ice ($$q_i$$), final liquid supersaturation, final ice supersaturation, and integrated mass/overlap diagnostics.*

![L2 residual magnitude heatmaps over liquid and ice shift space](/images/blog/prophet-sgs-quadrature/rootfinding_loss_heatmaps.png)
*Figure 5. L2 residual magnitude heatmaps over $$(\lambda_l, \lambda_i)$$ shift space for the four mixed-phase test cases, showing the narrow diagonal valley and stiffness around the grid minimum (cyan star).*

![Liquid- and ice-relative initial versus final supersaturation across five RPP cases](/images/blog/prophet-sgs-quadrature/rpp_phase_space_c1_c5.png)
*Figure 6. Liquid-relative and ice-relative initial vs. final supersaturation phase space across five cases (`C1: WBF Straddle` through `C5: Hyper-WBF Divergence`).*

![Eight-case RPP test suite with alpha_l = 1.0, alpha_i = 0.01, Omega = 1.0](/images/blog/prophet-sgs-quadrature/rpp_8case_alpha_i_001.png)
*Figure 7. Eight-case RPP suite ($$\alpha_l = 1.0$$, $$\alpha_i = 0.01$$, $$\Omega = 1.0$$, $$N = 7$$) from the June 2026 notebook: liquid and ice distributions, liquid and ice supersaturation phase spaces, and 2D loss landscapes.*

### Still to export from the May 2026 note

> **BOMEX 12 h profile:** Uncalibrated BOMEX NEQ 1M comparing $$\alpha = 0$$ (WF off) vs. $$\alpha = 1$$ (WF on). Note that online runs diverge via TKE evolution, and relative to FastEddy condensate is still low (~4×), suggesting $$\alpha$$ decaying toward cloud top may be worth testing.

> **$$N = 5$$ quadrature points ($$\alpha = 0, 0.5, 1$$):** Shifted water-filling boundaries across 9 challenging test cases. *(Regenerate with the 67 ns rational-approximation solver.)*

## Open Questions and Next Steps

- **Real-data validation:** Compare predicted subgrid distributions against non-equilibrium 3D LES output (e.g., `MOSAiC_AYiL` / Schnierstein et al. 2024, [doi:10.1029/2024MS004296](https://doi.org/10.1029/2024MS004296)), binned by $$\overline{S}, \sigma_S^2, r_{Tq}, q_c, \Delta h$$, and temperature.
- **Operationalize fast 1D solver:** Regenerate the quadrature diagnostics with the 67 ns rational-approximation solver and check tail behavior past $$x = 3$$.
- **Better $$\Omega$$ and non-Gaussian formulation:** Replace linear blending in RPP if needed, check how sub-equilibrium scaling interacts with $$\Omega$$, and test keeping liquid, ice, and mixed-phase states separated into microphysics.
- **2D solver stability:** Analyze and smooth the stiff RPP loss landscape before attempting a fast 2D root solve.
- **References to fill in:** Winitzki approximation citation, SGS liquid-ice overlap references, and original Overleaf citations (`Lopez-Gomez22a`, Sommeria-Deardorff references).
