---
title: "StructureFunctions.jl"
category: "Turbulence & Spectra"
tagline: "Increment statistics, spectra, fluxes, and exact laws for scattered points, structured grids, and spherical domains in Julia."
excerpt: "Structure functions of arbitrary order for scattered points, structured grids, and the sphere, with derived spectra, fluxes, and exact laws."
collection: software
repo: "https://github.com/jbphyswx/StructureFunctions.jl"
docs: "https://jbphyswx.github.io/StructureFunctions.jl/dev/"
doi: "https://doi.org/10.5281/zenodo.14945669"
install: 'Pkg.add(url="https://github.com/jbphyswx/StructureFunctions.jl")'
hero_image: /images/software/structure-functions-jl/kolmogorov.png
hero_alt: "Second-order structure function of a synthetic 2-D field with the K41 r^(2/3) slope"
hero_caption: "Second-order structure function of a synthetic two-dimensional field with the K41 r^(2/3) slope."
stats:
  - { value: "Any order", label: "moments, projections, and tensors" }
  - { value: "5 backends", label: "serial, threads, Distributed, MPI, GPU" }
  - { value: "Points, grids, sphere", label: "supported geometries" }
  - { value: "v0.4.0", label: "Julia 1.12+" }
summary: "StructureFunctions computes binned statistics of field increments δu = u(x + r) − u(x) over pairs of positions: structure functions of any order, longitudinal and transverse projections, scalar, mixed and cross-field moments, and moment tensors. It accepts point lists, snapshot batches, structured grids, and spherical coordinates, and derives spectra, fluxes, covariances, fits, and third-order exact laws."
highlights:
  - icon: fa-braille
    title: Scattered points without gridding
    text: "Takes point lists directly in column-per-point layout. Cell culling, sorted-line prefix sums for 1-D lines, and optional non-uniform FFT schedules accelerate pair evaluation without interpolating onto a grid."
  - icon: fa-layer-group
    title: Single-pass invariants
    text: "Computes six isotropic second- and third-order invariants and the Helmholtz split in one pass sharing pair geometry. Joint histograms resolve separation alongside operator value or separation angle."
  - icon: fa-globe
    title: Grids and spherical frames
    text: "Structured grids use FFT correlations or direct lag sweeps and support masks and invalid cells. Spherical calculations use transported pair frames and optional cell-measure area weights."
  - icon: fa-wave-square
    title: Spectra, fluxes, and exact laws
    text: "Derives energy and Helmholtz spectra, covariances with positive-semidefiniteness checks, advective flux Π(K), segmented power-law fits, and third-order exact laws including the four-fifths law and Yaglom's mixed moment."
  - icon: fa-microchip
    title: Execution backends
    text: "Selects serial, threaded (OhMyThreads), Distributed, MPI, or CUDA (KernelAbstractions) execution through ComputationalBackends. Optional extensions load only when requested."
  - icon: fa-cubes
    title: Batches and workspaces
    text: "Fields of shape (D, N, snapshots...) compute a separate histogram per snapshot while reusing pair geometry. Raw sums and counts accumulate across calls, and reusable workspaces retain scratch storage."
why_intro: "Implementation choices and trade-offs:"
why:
  - title: Direct support for unstructured points
    text: "Unstructured point sets do not require interpolation onto a regular grid; structured grids additionally use FFT correlations and direct lag sweeps where applicable."
  - title: Validated fast routes
    text: "Cell culling, sorted-line prefix sums, gridded transform routes, threaded execution, and KernelAbstractions device kernels are compared against the reference pair loop and serial backend."
  - title: Raw accumulation and shared geometry
    text: "Outputs can be returned as raw sums and counts (StructureFunctionSumsAndCounts) for combining snapshots before averaging. Snapshot batches compute pair geometry once across all slices."
  - title: Modular dependencies via extensions
    text: "Core dependencies are ComputationalBackends, Distances, LinearAlgebra, PrecompileTools, SpectralBackends, and StaticArrays. FlowGeometries, FFTW, FINUFFT, NonuniformFFTs, NUFSHT, LsqFit, OhMyThreads, Distributed, MPI, and CUDA load as package extensions."
related:
  - flow-geometries-jl
  - flow-field-spectra-jl
  - helmholtz-decomposition-jl
  - flow-invariant-transfer-jl
gallery:
  - src: /images/software/structure-functions-jl/single-pass.png
    title: "Six invariants in one pass"
    caption: "The six isotropic invariants and the Helmholtz split, computed in one pass over pairs."
  - src: /images/software/structure-functions-jl/joint-histograms.png
    title: "Joint histograms"
    caption: "Conditional distributions P(value &#124; r) of the six invariants for a symmetric field (top) and a forward-cascade field (bottom); signed third-order panels skew negative for the cascade."
  - src: /images/software/structure-functions-jl/spherical.png
    title: "On the sphere"
    caption: "Solid-body rotation has no longitudinal increment in the geodesic frame, whereas a plane frame on longitude and latitude places most of its increment into δu_L. Right: zonal lag schedule and pair loop on a lat-lon grid."
  - src: /images/software/structure-functions-jl/spectra.png
    title: "Spectra from S₂"
    caption: "A k^(−5/3) spectrum recovered from S₂ on a grid, and the isotropic transform compared against closed forms in one, two, and three dimensions."
  - src: /images/software/structure-functions-jl/missing-data.png
    title: "Handling missing data"
    caption: "Spectrum with missing cells compared against the complete field and a zero-filled FFT."
  - src: /images/software/structure-functions-jl/exact-laws.png
    title: "Exact laws"
    caption: "Each exact law recovers its prescribed constant; the four-fifths law on S3SF gives 5/3 times the dissipation. Right: normalized third-order moment for random-phase and ramp-cliff fields."
  - src: /images/software/structure-functions-jl/strong-scaling.png
    title: "Strong scaling"
    caption: "Threaded point kernel scaling on one physical core per thread for a fixed problem size."
---

Columns hold points and rows hold vector components. This example computes the mean squared **longitudinal** velocity increment in each separation bin.

```julia
using Random: Random
using StructureFunctions: Calculations as SFC, StructureFunctionTypes as SFT
using ComputationalBackends: SerialBackend

rng  = Random.MersenneTwister(42)
x    = Random.rand(rng, 2, 32)       # 32 points in 2-D
u    = Random.randn(rng, 2, 32)      # a 2-component velocity at each point
bins = range(0.0, 1.5; length = 9)   # separation bins

sf = SFC.calculate_structure_function(SFT.L2SFType(), x, u, bins;
                                      backend = SerialBackend())
sf.values     # mean δu_L² per separation bin (NaN where a bin is empty)
```

Replace `SerialBackend()` with a threaded, Distributed, MPI, or GPU backend (after loading `OhMyThreads`, `Distributed`, `MPI`, or `KernelAbstractions` and `CUDA`). `sf.distance` holds the bin edges, and `sf.values` holds one mean per `(left, right]` interval (`NaN` for empty bins).

### Quantities

| Quantity | Pair value |
|---|---|
| `S2SFType()` | `‖δu‖²` |
| `L2SFType()` | `δu_L²` |
| `T2SFType()` | `‖δu_T‖²`, summed over transverse components |
| `S3SFType()` | `δu_L ‖δu‖²` |
| `L3SFType()` | `δu_L³` |
| Scalar and mixed operators | scalar increments and velocity–scalar products |

See the [documentation](https://jbphyswx.github.io/StructureFunctions.jl/dev/) for execution backends, the scientific analysis guide and the exact-law derivations.
