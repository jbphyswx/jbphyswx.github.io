---
title: "SOCRATESSingleColumnForcings.jl"
category: "Atmosphere & Climate"
tagline: "Builds single-column model forcings from the SOCRATES field campaign using the Atlas (2020) LES input and output datasets."
excerpt: "Reads artifact-backed SOCRATES/Atlas NetCDF profiles, regrids vertically, and returns concretely typed time interpolants for single-column models."
collection: software
repo: "https://github.com/jbphyswx/SOCRATESSingleColumnForcings.jl"
docs: "https://jbphyswx.github.io/SOCRATESSingleColumnForcings.jl/"
doi: "https://doi.org/10.5281/zenodo.14945665"
install: 'Pkg.add(url="https://github.com/jbphyswx/SOCRATESSingleColumnForcings.jl")'
stats:
  - { value: "6 flights", label: "RF01, RF09, RF10, RF11 (ERA5 only), RF12, RF13" }
  - { value: "11 variables", label: "nudging, advection, subsidence, radiation" }
  - { value: "6 extensions", label: "Thermodynamics, PCHIP, Dierckx, NNLS, Interpolations, CairoMakie" }
  - { value: "v0.16.4", label: "Julia 1.10+" }
summary: "Given a SOCRATES flight number and a forcing source (`ObsForcing()` or `ERA5Forcing()`), `get_column_forcing` loads the Atlas (2020) NetCDF files, computes thermodynamic state and geometric altitudes, regrids onto a target vertical grid, and returns a concretely typed `NamedTuple` of per-level time interpolants (or time-0 profiles when `initial_condition = true`)."
highlights:
  - icon: fa-database
    title: Lazy artifact-backed I/O
    text: "Input, output, and grid metadata files are declared in `Artifacts.toml` and downloaded on first use via `LazyArtifacts`. Raw mirror download helpers (`download_atlas_les_inputs`, `download_atlas_les_outputs`) are provided for rebuilding artifacts or inspecting original NetCDF files."
  - icon: fa-layer-group
    title: Eleven forcing variables
    text: "Produces horizontal advective tendencies (`:dTdt_hadv`, `:dqtdt_hadv`), nudging targets (`:H_nudge`, `:T_nudge`, `:qt_nudge`, `:u_nudge`, `:v_nudge`, `:ug_nudge`, `:vg_nudge`), `:subsidence`, and LES radiative heating (`:dTdt_rad`). Only requested fields and their dependencies are computed."
  - icon: fa-sliders-h
    title: Separate vertical and time regridding
    text: "`z_regrid_opts` and `t_regrid_opts` (`RegriddingOpts`) configure the interpolation method, boundary condition, collinear pruning, and optional mass-conservative vertical regridding independently."
  - icon: fa-clock
    title: Configurable interpolant storage
    text: "Callers choose node and value storage via `Tuple{Backing, Eltype}` type parameters, including `StepRangeLen`, `UniformRange` (O(1) evaluation with precomputed `inv_step`), `Vector`, `SVector`, `Constant`, and `ConstantVector`."
  - icon: fa-thermometer-half
    title: Thermodynamics backends
    text: "Ships a built-in `DefaultThermodynamicsBackend` with no `Thermodynamics.jl` dependency. Loading `Thermodynamics` activates `SOCRATESSingleColumnForcingsThermodynamicsExt` for `ThermodynamicsParameters` saturation adjustment and liquid-ice potential temperature."
  - icon: fa-cubes
    title: Surface and reference profiles
    text: "Also exposes `get_surface_reference_state` (t = 0 scalars), `get_surface_forcing` (time interpolants aligned to model clock t = 0), and `les_reference_profiles` (center and face pressure and density)."
why_intro: "Key implementation choices in the package."
why:
  - title: Concretely typed returns for runtime evaluation
    text: "Interpolant backing and element types are passed as type parameters so `get_column_forcing` returns a concretely typed `NamedTuple` whose per-level callables evaluate without heap allocations when paired with static or uniform-range storage."
  - title: Optional dependencies as package extensions
    text: "Core dependencies are limited to `NCDatasets`, `StaticArrays`, and Julia stdlibs. `Thermodynamics`, `NonNegLeastSquares`, `PCHIPInterpolation`, `ForwardDiff`, `Dierckx`, `Interpolations`, and `CairoMakie` load only when imported."
  - title: Qualified Interpolation submodule
    text: "1D linear interpolation, boundary conditions, node coercion, collinear pruning, and conservative mass matrices live in `SOCRATESSingleColumnForcings.Interpolation` with no dependency on `NCDatasets` or `Thermodynamics`. Nothing is exported into the parent namespace."
  - title: Conservative regridding with cached mass matrices
    text: "When `z_regrid_opts.conservative` holds a `ConservativeRegridingOpts`, vertical regridding solves a mass-matrix system whose factorizations are cached in `MassMatrixCache{FT}` keyed by method, boundary condition, refinement factor, and target grid."
related:
  - morrison-milbrandt-2015-jl
  - mosaic-ayil
---

Load `SOCRATESSingleColumnForcings` (qualified access; nothing is exported). Artifacts download automatically on first read:

```julia
using SOCRATESSingleColumnForcings: SOCRATESSingleColumnForcings as SSCF
using Thermodynamics: Thermodynamics as TD
using ClimaParams: ClimaParams as CP

FT = Float32
tp = TD.Parameters.ThermodynamicsParameters(CP.create_toml_dict(FT))

# Build all forcing variables on the default Atlas vertical grid for RF09 (obs-based)
forcing = SSCF.get_column_forcing(
    9, SSCF.ObsForcing();
    thermodynamics_backend = tp,
)

# Evaluate at model time t = 3600 s, vertical level k = 10
t = FT(3600)
k = 10
forcing.H_nudge[k](t)     # liquid-ice potential temperature [K]
forcing.subsidence[k](t)  # large-scale subsidence [m/s]
```

Request a subset of variables and a custom vertical grid:

```julia
new_z = collect(0.0:100.0:4000.0)
forcing = SSCF.get_column_forcing(
    9, SSCF.ObsForcing(),
    (:dTdt_hadv, :H_nudge, :subsidence);
    new_z = new_z,
    thermodynamics_backend = tp,
)
```

Use `UniformRange` for O(1) time-axis indexing with `Float32` values:

```julia
forcing = SSCF.get_column_forcing(
    9, SSCF.ObsForcing(),
    SSCF.supported_forcing_variables,
    Tuple{SSCF.Interpolation.UniformRange, Float32},
    Tuple{Vector, Float32};
    thermodynamics_backend = tp,
)
```

### Supported forcing variables

| Symbol | Description | Source |
|---|---|---|
| `:dTdt_hadv` | Horizontal advective temperature tendency | Atlas input (`divT`) |
| `:dqtdt_hadv` | Horizontal advective moisture tendency | Atlas input (`divq`) |
| `:H_nudge` | Liquid-ice potential temperature nudging target | Derived from `T`, `p`, `q` |
| `:T_nudge` | Absolute temperature nudging target | `T` (+ surface `Tg`) |
| `:qt_nudge` | Total specific humidity nudging target | `q` (+ surface `qg`) |
| `:subsidence` | Large-scale subsidence | Derived from `omega`, `Ps` tendency |
| `:u_nudge`, `:v_nudge` | Horizontal wind components | Atlas input (ERA5-sourced) |
| `:ug_nudge`, `:vg_nudge` | Geostrophic wind components | Atlas input (ERA5-sourced) |
| `:dTdt_rad` | Radiative temperature tendency | LES output (`RADQR`) |

Winds, geostrophic winds, and subsidence are always ERA5-sourced regardless of `forcing_type`; nudging targets follow `ObsForcing()` or `ERA5Forcing()`. RF11 is ERA5-only; RF12 and RF13 use 192-level grids, while RF01, RF09, RF10, and RF11 use 320-level grids.

### References

- Pfister, L., et al. (2022). *JGR Atmospheres*, 127. [doi:10.1029/2019JD031915](https://doi.org/10.1029/2019JD031915)
- Atlas, R. (2020). *JAMES*, 12. [doi:10.1029/2020MS002205](https://doi.org/10.1029/2020MS002205)

See the [documentation](https://jbphyswx.github.io/SOCRATESSingleColumnForcings.jl/) for conservative regridding options, storage specs, and artifact layout.
