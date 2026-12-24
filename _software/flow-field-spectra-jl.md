---
title: "FlowFieldSpectra.jl"
category: "Turbulence & Spectra"
tagline: "Multi-dimensional spectral transforms, energy spectra, and reductions on Cartesian, spherical, structured, and scattered grids."
excerpt: "Spectral coefficients, synthesis, isotropic and anisotropic energy spectra, cross-spectra, and Lomb-Scargle estimation across Cartesian, spherical, and scattered grids."
collection: software
repo: "https://github.com/jbphyswx/FlowFieldSpectra.jl"
docs: "https://jbphyswx.github.io/FlowFieldSpectra.jl/dev/"
install: 'Pkg.add("FlowFieldSpectra")'
hero_stacked: true
hero_image: /images/software/flow-field-spectra-jl/hero.png
hero_alt: "Synthetic 2D velocity component, 2D log10 spectral energy density, and isotropic energy spectrum E(k) with a k^-5/3 reference slope"
hero_caption: "Synthetic 2D turbulent velocity component (A), 2D spectral energy density (B), and isotropic energy spectrum E(k) against a k⁻⁵ᐟ³ slope (C)."
stats:
  - { value: "Cartesian & S²", label: "N-D Cartesian and spherical transforms" }
  - { value: "4", label: "fast paths: FFT, NUFFT, FSHT, NUFSHT" }
  - { value: "2 axes", label: "orthogonal transform and execution backends" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "FlowFieldSpectra.jl computes spectral coefficients, physical wavenumbers, synthesis, and spectral reductions through a single `calculate_spectrum` interface dispatched on `FlowGeometries.jl` grid types. A dependency-free direct-sum backend handles every grid; loading FFTW, NonuniformFFTs, FINUFFT, FastSphericalHarmonics, or NUFSHT activates fast transforms."
highlights:
  - icon: fa-wave-square
    title: Grid-typed spectral transforms
    text: "One `calculate_spectrum` (and in-place `calculate_spectrum!`) covers 1-D, 2-D, 3-D, and N-D Cartesian grids as well as spherical harmonic transforms for scalars and multi-component vector fields. Dispatch follows the grid's architecture and geometry."
  - icon: fa-sliders-h
    title: Orthogonal transform and execution axes
    text: "Select spectral math via `transform=` (`DirectSumSpectralBackend`, `FFTSpectralBackend`, NUFFT backends, `FSHTSpectralBackend`, `NUFSHTSpectralBackend`) independently of `execution=` (`SerialBackend`, `ThreadedBackend`, `GPUBackend`, `DistributedBackend`, `MPIBackend`)."
  - icon: fa-chart-area
    title: Reductions and derived spectra
    text: "Computes isotropic `E(k)`, dimension transects, anisotropy-resolved `E(k, θ)`, wavenumber-frequency `E(k, ω)`, spherical degree spectra `E(ℓ)`, compensated `kᵖE(k)`, band-integrated energy, and spectral vorticity/divergence/enstrophy."
  - icon: fa-exchange-alt
    title: Cross-analysis and irregular series
    text: "Includes cross-, co-, and quadrature spectra, magnitude-squared coherence and phase, Welch and DPSS multitaper variance reduction, and Lomb-Scargle periodograms for unevenly sampled time series."
  - icon: fa-sync-alt
    title: Synthesis, filtering, and scattered fits
    text: "`synthesize` and `plan_synthesis` invert transforms on uniform periodic grids and apply the quadrature adjoint on other grids. On scattered spheres, `NUFSHT` supports both `Quadrature()` projection and iterative `LeastSquares()` fitting."
  - icon: fa-cubes
    title: Reusable plans and batching
    text: "`plan_spectrum` precomputes plans over trailing batch dimensions (components, levels, time, ensemble members) with `rfft` support for real fields, held spherical Legendre tables, `Float32` support, and configurable `batch_chunk` sizing."
why_intro: "Key design choices documented in the repository."
why:
  - title: Direct-sum baseline for verification
    text: "Every grid has a library-free `O(N·M)` `DirectSumSpectralBackend` reference. Fast FFT, NUFFT, and spherical-harmonic backends are tested for numerical parity against it."
  - title: Result-invariant execution axis
    text: "Switching `execution=` between `SerialBackend`, `ThreadedBackend` (`OhMyThreads`), and `GPUBackend` (`KernelAbstractions`) changes where loops run without changing the spectral coefficients beyond floating-point precision."
  - title: Real-field packed storage and batching
    text: "Real Cartesian inputs use `rfft`, avoiding redundant conjugate modes and copies. Trailing array dimensions beyond the grid's spatial axes are preserved as batch axes through both transforms and reductions."
  - title: Optional fast-path and plotting extensions
    text: "Fast transforms (`FFTW`, `AbstractFFTs`, `FastSphericalHarmonics`, `NUFSHT`), parallelism (`OhMyThreads`, `Distributed`, `KernelAbstractions`, `MPI`), and visualization (`CairoMakie`) load via Julia package extensions."
related:
  - flow-geometries-jl
  - flow-invariant-transfer-jl
  - nufsht-jl
gallery:
  - src: /images/software/flow-field-spectra-jl/nufft_coastline.png
    title: "Scattered points with coastline mask (NUFFT)"
    caption: "Jittered ocean samples with land cut out (A) and the NUFFT-recovered spectrum compared against the full-grid FFT reference and a k⁻⁵ᐟ³ line (B)."
  - src: /images/software/flow-field-spectra-jl/anisotropy.png
    title: "Anisotropy-resolved spectrum E(k, θ)"
    caption: "An elongated directional field (A) and its polar-binned spectrum `E(k, θ)` concentrating energy near a preferred angle (B)."
  - src: /images/software/flow-field-spectra-jl/derived_quantities.png
    title: "Derived enstrophy spectrum via spectral curl"
    caption: "Energy `E(k)` and enstrophy `Z(k)` from `spectral_vorticity`, plotted with `k²E(k)` to check the 2-D incompressible identity."
  - src: /images/software/flow-field-spectra-jl/spherical_spectra.png
    title: "Spherical harmonic degree spectrum"
    caption: "Scalar field on a Fejer first-rule grid (A) and its energy per spherical harmonic degree `ℓ` (B)."
  - src: /images/software/flow-field-spectra-jl/backend_parity.png
    title: "Transform backend parity"
    caption: "DirectSum and FFTW coefficient magnitudes and their absolute difference (log10 scale, near machine epsilon)."
    wide: true
  - src: /images/software/flow-field-spectra-jl/execution_parity.png
    title: "Execution backend parity"
    caption: "Isotropic `E(k)` computed with the same FFT transform under `SerialBackend`, `ThreadedBackend`, and `GPUBackend(KA.CPU())`; max coefficient difference is 0.0."
    wide: true
  - src: /images/software/flow-field-spectra-jl/cross_coherence.png
    title: "Welch power, coherence, and phase"
    caption: "Welch-averaged power spectrum (A) with magnitude-squared coherence and recovered phase between two fields (B)."
    wide: true
  - src: /images/software/flow-field-spectra-jl/irregular_estimation.png
    title: "Lomb-Scargle and multitaper estimation"
    caption: "Lomb-Scargle periodogram recovering a tone at `f₀ = 1.3` from irregular samples (A) and DPSS multitaper variance reduction with `K = 6` tapers (B)."
    wide: true
---

Compute the 2-D FFT spectral coefficients and 1-D isotropic kinetic energy spectrum of a two-component velocity field on a periodic Cartesian grid (from the README):

```julia
using FlowFieldSpectra: FlowFieldSpectra as FFS
using FFTW: FFTW                                 # activates the FFT extension
using CairoMakie: CairoMakie as Mke              # activates plotting
using SpectralBackends: SpectralBackends as SB   # transform tags
using FlowGeometries: FlowGeometries as FG       # grid and geometry types

L = 10.0; N = 64
xs = FG.Axes.PeriodicUniformAxis(0.0, L, N)
ys = FG.Axes.PeriodicUniformAxis(0.0, L, N)
grid = FG.Grids.StructuredGrid(FG.Geometry.CartesianGeometry{Float64}(), xs, ys)

u = [cos(2π * 2 * x / L) + 0.5 * sin(2π * 5 * y / L) for x in xs, y in ys]
v = [sin(2π * 2 * x / L) for x in xs, y in ys]

# (u, v) stacks on a trailing component axis -> coeffs has shape (N, N, 2)
coeffs, ks = FFS.calculate_spectrum(grid, (u, v), (N, N); transform = SB.FFTSpectralBackend())

# Fold component dim 3 into kinetic energy
k_bins, E_k = FFS.isotropic_spectrum(ks, coeffs; num_bins = 32, dims = 3)
```

For repeated transforms on a fixed grid (such as levels or timesteps), build a plan once with `plan_spectrum` and call `calculate_spectrum!(coeffs, plan, field)`.

> Note: the README states Julia 1.11+ is required because `Project.toml` uses `[sources]`/`[workspace]` to pull `NUFSHT.jl` and sibling packages that are not in the General registry.

### Transform backends by grid

| Grid | Coordinates | Package to load | Backend tag |
|---|---|---|---|
| Structured | Cartesian (N-D) | `AbstractFFTs` provider (e.g. `FFTW`) | `FFTSpectralBackend()` |
| Scattered / stretched | Cartesian (N-D) | `NonuniformFFTs` or `FINUFFT` | `FlowTransformBindings.NonuniformFFTsBackend()` / `FINUFFTBackend()` |
| Structured | Spherical (2-D) | `FastSphericalHarmonics` | `FSHTSpectralBackend()` |
| Scattered | Spherical (2-D) | `NUFSHT` | `NUFSHTSpectralBackend()` |
| Any | Any | none (core baseline) | `DirectSumSpectralBackend()` |

See the [documentation](https://jbphyswx.github.io/FlowFieldSpectra.jl/dev/) for cross-analysis, synthesis, spherical fits, and backend matrices.
