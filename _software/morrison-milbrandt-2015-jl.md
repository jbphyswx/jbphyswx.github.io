---
title: "MorrisonMilbrandt2015.jl"
category: "Atmosphere & Climate"
tagline: "Allocation-free Julia solvers for mixed-phase condensation, evaporation, deposition, and sublimation of a homogeneous air parcel after Appendix C of Morrison & Milbrandt (2015)."
excerpt: "Computes mean liquid and ice phase-change rates over a time step with WBF exchange, phase exhaustion, and activation, in three accuracy/cost tiers."
collection: software
repo: "https://github.com/jbphyswx/MorrisonMilbrandt2015.jl"
docs: "https://jbphyswx.github.io/MorrisonMilbrandt2015.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/MorrisonMilbrandt2015.jl")'
hero_image: /images/software/morrison-milbrandt-2015-jl/step_change_between_saturations.png
hero_alt: "Change of liquid, ice, and total condensate over one step against step length, with relative error against a reference solution"
hero_caption: "Change of liquid, ice, and their sum over one step at 261 K between ice and liquid saturation, with relative differences from the Radau IIA reference below."
stats:
  - { value: "3 schemes", label: "PiecewiseLinear, FixedT, MM2015" }
  - { value: "0 bytes", label: "allocation-free calls across schemes and types" }
  - { value: "2 bases", label: "specific humidity and dry-air mixing ratio" }
  - { value: "v0.1.0", label: "Julia 1.10+, zero core deps" }
summary: "Given a parcel's temperature, pressure, moisture variables, liquid and ice relaxation times, and external forcing (`dp/dt`, `dT/dt`, `dq_v/dt`), the package returns the mean phase-change rates of liquid and ice over a time step. It handles Wegener-Bergeron-Findeisen exchange, exhaustion of either phase, and activation from clear air."
highlights:
  - icon: fa-sliders-h
    title: Three solver schemes
    text: "`MM2015PiecewiseLinear()` holds rates constant per segment (up to 14 segments). `MM2015FixedT()` evaluates the exact Appendix C solution with frozen start-of-step coefficients (up to 9 segments). `MM2015()` integrates the nonlinear parcel model with evolving temperature."
  - icon: fa-memory
    title: Zero allocations
    text: "All calls to `tendencies` and `trajectory` are allocation-free across every scheme, moisture basis, floating-point type (`Float32`, `Float64`), and thermodynamics backend. Common combinations are precompiled."
  - icon: fa-balance-scale
    title: Two moisture bases
    text: "Problems and returned rates are parameterized by `SpecificHumidity()` (per unit moist-air mass) or `DryAirMixingRatio()` (per unit dry-air mass), with basis-consistent psychrometric factors and forcing."
  - icon: fa-thermometer-half
    title: Pluggable thermodynamics
    text: "Includes a dependency-free `DefaultThermodynamicsBackend`. Loading `Thermodynamics` enables `ThermodynamicsParameters` sets. Host models can also pass precomputed `ThermodynamicInputs` to skip duplicate saturation evaluations."
  - icon: fa-check-circle
    title: Reference-validated numerics
    text: "Tested against an independent order-5 Radau IIA integrator (`test/reference/parcel_ode.jl`) and 256-/512-bit depletion-time roots. Handles near-tangent exhaustion roots with a Lambert W seed and Newton polish."
  - icon: fa-chart-line
    title: Trajectories and plotting
    text: "`trajectory` returns the step with its segments or integrator steps recorded. Loading `CairoMakie` adds `plot_evolution` and `plot_step_change`."
why_intro: "Concrete design details documented in the package and test suite."
why:
  - title: Zero core dependencies
    text: "`Project.toml` has an empty `[deps]` section. `CairoMakie`, `RootSolvers`, and `Thermodynamics` are declared as weak dependencies loaded via package extensions."
  - title: Exact frozen-coefficient solution with event handling
    text: "`MM2015FixedT()` implements the closed-form Appendix C exponentials (one `expm1` per segment) and solves saturation-crossing and phase-exhaustion events rather than allowing liquid to evaporate past `-q_l`."
  - title: Independent error and invariant checks
    text: "The validation suite verifies mass bounds (no phase loses more mass than it holds), no ice growth above the triple point when not crossed, `Float32` precision, and `MM2015()` convergence against its relative tolerance."
  - title: Host-supplied coefficient entry point
    text: "Calling `tendencies(scheme, k::Coefficients, Δt)` reuses saturation pressures and derivatives already computed by a host model, removing the two saturation evaluations from the per-call cost floor."
related:
  - socrates-single-column-forcings-jl
  - mosaic-ayil
gallery:
  - src: /images/software/morrison-milbrandt-2015-jl/regime_map.png
    title: "Regimes at the start of a step"
    caption: "Sign of the initial ice rate at 800 hPa with 0.1 g kg⁻¹ liquid and ice and no forcing, showing the five gallery test states (dots)."
  - src: /images/software/morrison-milbrandt-2015-jl/evolution_between_saturations.png
    title: "One step between ice and liquid saturation"
    caption: "Condensate, supersaturation over liquid and ice, and temperature over 300 s at 261 K and r_v/r_sl = 0.95. Dots mark saturation and exhaustion events."
  - src: /images/software/morrison-milbrandt-2015-jl/accuracy.png
    title: "Error against the Radau IIA reference"
    caption: "Left: relative error of mean rates against step length at 261 K (MM2015 stays below 1e-9; MM2015FixedT between 1.1e-4 and 1.1e-3; MM2015PiecewiseLinear up to 0.28). Right: MM2015 error versus relative tolerance."
  - src: /images/software/morrison-milbrandt-2015-jl/depletion.png
    title: "Depletion-time root accuracy"
    caption: "Relative error in units of machine epsilon against 256-bit roots over initial supersaturation and forcing (gray: phase not exhausted). Largest error on the grid is below 8 eps."
    wide: true
  - src: /images/software/morrison-milbrandt-2015-jl/forcing.png
    title: "External forcing"
    caption: "Step change without forcing and under ascent (1 m s⁻¹), cooling (-1 mK s⁻¹), and moistening (2 mg kg⁻¹ s⁻¹), where latent warming eventually brings the parcel back to liquid saturation."
  - src: /images/software/morrison-milbrandt-2015-jl/speed.png
    title: "Time per call against the transcendental floor"
    caption: "Measured time per call (filled) and transcendental-function cost floor (open) for each scheme across the 17 test states in Float64 and Float32."
---

Construct a parcel problem at 261 K between ice and liquid saturation rising at roughly 0.5 m s⁻¹, validate inputs, and compute mean phase-change rates over a 300 s step:

```julia
using MorrisonMilbrandt2015

problem = MM2015Problem(
    SpecificHumidity(),
    DefaultThermodynamicsBackend(),
    MM2015State(261.0, 8.0e4, 2.07e-3, 2.0e-4, 1.0e-4),  # T [K], p [Pa], q_t, q_l, q_i [kg kg⁻¹]
    MM2015Timescales(8.0, 60.0),                        # τ_liq, τ_ice [s]
    MM2015Forcing(-5.0, 0.0, 0.0),                      # dp/dt [Pa s⁻¹], dT/dt [K s⁻¹], dq_v/dt [s⁻¹]
)
validate(problem, 300.0)
tendencies(MM2015FixedT(), problem, 300.0)  # (liq = -6.67e-7, ice = 1.20e-6) kg kg⁻¹ s⁻¹
tendencies(MM2015(), problem, 300.0)        # (liq = -6.67e-7, ice = 1.21e-6) kg kg⁻¹ s⁻¹
```

The liquid evaporates onto the ice and is exhausted after about 76 s, so the mean liquid rate over 300 s is `-q_l/Δt`. Use `trajectory(scheme, problem, Δt)` to inspect individual segments or integrator steps.

### Schemes

| Scheme | Temperature | Work per call |
|---|---|---|
| `MM2015PiecewiseLinear()` | Coefficients frozen at step start; rates frozen per segment | Arithmetic per segment, at most 14 segments |
| `MM2015FixedT()` | Coefficients frozen at step start; exact Appendix C solution | One `expm1` per segment and a closed-form root per exhaustion, at most 9 segments |
| `MM2015()` | Evolves; nonlinear parcel model solved with `exprb43` to a tolerance | Integrator steps, fewer at looser tolerance |

### Reference

Morrison, H., and J. A. Milbrandt, 2015: Parameterization of cloud microphysics based on the prediction of bulk ice particle properties. Part I: Scheme description and idealized tests. *J. Atmos. Sci.*, **72**, 287-311, [doi:10.1175/JAS-D-14-0065.1](https://doi.org/10.1175/JAS-D-14-0065.1).

See the [documentation](https://jbphyswx.github.io/MorrisonMilbrandt2015.jl/dev/) for derivations, moisture-basis conversions, validation tables, and benchmark scripts.
