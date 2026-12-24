---
title: "CoarseGrainingEnergyFluxes.jl"
category: "Turbulence & Spectra"
tagline: "Spatial coarse-graining for cross-scale energy flux Π(x, ℓ) and filtering spectra on Cartesian, spherical, curvilinear, and unstructured grids in 1D, 2D, and 3D."
excerpt: "Spatial coarse-graining for cross-scale kinetic-energy flux Π, filtering spectra, and related diagnostics on structured, curvilinear, unstructured, and spherical grids."
collection: software
repo: "https://github.com/jbphyswx/CoarseGrainingEnergyFluxes.jl"
docs: "https://jbphyswx.github.io/CoarseGrainingEnergyFluxes.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/CoarseGrainingEnergyFluxes.jl")'
hero_stacked: true
hero_image: /images/software/coarse-graining-energy-fluxes-jl/hero.png
hero_alt: "Vorticity and filtered vorticity, speed, and cross-scale energy flux at three filter scales"
hero_caption: "Top: vorticity ω and filtered ω̄ at ℓ = 6, 18, and 40 km. Bottom: speed &#124;u&#124; and cross-scale energy flux Π(x, ℓ) at the same scales."
stats:
  - { value: "1D, 2D, 3D", label: "transects, surfaces, volumetric" }
  - { value: "4 grid families", label: "structured, curvilinear, unstructured, spherical" }
  - { value: "6 kernels", label: "top-hat, Gaussian, sharp-spectral, and 3 more" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "Given a filtered velocity ū_ℓ and sub-scale stress τ_ℓ = (u⊗u)̄_ℓ − ū_ℓ⊗ū_ℓ, spatial coarse-graining computes the pointwise cross-scale kinetic-energy flux Π(x, ℓ) = −τ_ℓ : S̄_ℓ (in m² s⁻³; Π > 0 forward cascade, Π < 0 inverse cascade) along with filtering spectra and related budgets."
highlights:
  - icon: fa-exchange-alt
    title: Cross-scale flux Π(x, ℓ)
    text: "Computes pointwise Π(x, ℓ), cumulative coarse kinetic energy, and filtering spectra (Sadek and Aluie 2018) across scales, with in-place workspaces and reusable FilterPlanFamily objects."
  - icon: fa-project-diagram
    title: Flux decompositions and budgets
    text: "Supports strain/convergence splits, rotational-divergent (Helmholtz) three-way splits including the interaction channel, Leonard/Cross/Reynolds stresses, enstrophy flux, tracer-variance flux, band energies, and variable-density (Favre) budgets."
  - icon: fa-globe-americas
    title: Spherical generalized convolution
    text: "Filters vectors and tensors on the sphere using the generalized convolution of Aluie (2019), implemented via spin-weighted spherical harmonic transforms with tan(φ)/R frame curvature terms. WGS84 spheroids are supported."
  - icon: fa-th
    title: Grid families
    text: "Runs the same diagnostic calls on StructuredGrid (1D, 2D, 2.5D profiles, true 3D), CurvilinearGrid (weighted-least-squares gradients, exact quadrilateral areas), UnstructuredGrid (k-d tree adjacency, Voronoi areas), and sphere pixelizations (RingGrid, CubedSphereGrid, HEALPixGrid, IcosahedralGrid, YinYangGrid)."
  - icon: fa-mask
    title: Masking strategies
    text: "ZeroFill (default) treats land and exterior cells as fluid at rest so filtering commutes with spatial derivatives. Deformable renormalizes over active cells and zeroes masked cells. check_setup reports mask reach before planning."
  - icon: fa-bolt
    title: Allocation-free sweeps
    text: "Every diagnostic provides an in-place form taking a workspace sized to the active configuration (for example, no vertical-component buffers in 2D, and two buffers in EnergyWorkspace)."
why_intro: "Core design choices and trade-offs:"
why:
  - title: Uniform interface across grid types
    text: "Curvilinear meshes, scattered point clouds, and spherical pixelizations share the same diagnostic pipeline as structured grids through FlowGeometries stencil and weighted-least-squares gradient operators."
  - title: Identity and precision checks
    text: "The test suite checks each decomposition's sum against compute_Π! on both Cartesian and spherical metrics, and checks that rigid-body rotation yields Π = 0 to machine precision."
  - title: Pre-flight configuration checks
    text: "check_setup(grid, kernel, ℓ) reports the selected filter engine, execution backend, whether the kernel supports Π or a monotone filtering spectrum, scale resolvability, and mask-dependence distance without building a plan."
  - title: Multiple filter engines and backends
    text: "Real-space evaluation selects prefix-sum top-hat sweeps, separable passes, banded footprints, or transform-based evaluation (padded FFT or zonal FFT) where cheaper, alongside spectral filtering (FFTW, NonuniformFFTs/FINUFFT, FastSphericalHarmonics, NUFSHT). Serial, threaded, GPU, Distributed, and MPI backends load as extensions."
related:
  - flow-geometries-jl
  - nufsht-jl
  - helmholtz-decomposition-jl
  - structure-functions-jl
gallery:
  - src: /images/software/coarse-graining-energy-fluxes-jl/filtering_spectrum.png
    title: "Filtering spectrum and Fourier slope"
    caption: "Cumulative coarse KE E(ℓ) and spectral density Ẽ(k_ℓ). The sharp-spectral kernel recovers the k⁻³ slope; the Gaussian kernel smooths it."
    wide: true
  - src: /images/software/coarse-graining-energy-fluxes-jl/helmholtz_decomposition.png
    title: "Rotational / divergent decomposition of Π"
    caption: "Exact decomposition of Π into rotational-to-rotational, divergent-to-divergent, and interaction (stimulated cascade) channels."
  - src: /images/software/coarse-graining-energy-fluxes-jl/kernels.png
    title: "Filter kernels and transfer functions"
    caption: "Top-hat vs Gaussian (α = 6 Pope, α = 4 FlowSieve) real-space shapes, and sharp-spectral vs Gaussian transfer functions."
  - src: /images/software/coarse-graining-energy-fluxes-jl/curvilinear.png
    title: "Curvilinear grids"
    caption: "Sheared, rotated curvilinear mesh filtered using weighted-least-squares gradients."
  - src: /images/software/coarse-graining-energy-fluxes-jl/unstructured.png
    title: "Scattered point clouds"
    caption: "Cross-scale flux map on scattered observations using k-d tree neighbor search, Voronoi cell areas, and non-uniform FFT filtering."
  - src: /images/software/coarse-graining-energy-fluxes-jl/masking.png
    title: "Masking: ZeroFill vs Deformable"
    caption: "ZeroFill vs Deformable masking; the two strategies differ only within the kernel reach of a coast or bounded edge."
  - src: /images/software/coarse-graining-energy-fluxes-jl/spherical_filtering.png
    title: "Spectral filtering on the sphere"
    caption: "Global spherical-harmonic filtering. FFTW, nonuniform FFT, FastSphericalHarmonics, and NUFSHT cover Cartesian and spherical, uniform and scattered grids."
  - src: /images/software/coarse-graining-energy-fluxes-jl/rigid_rotation_validation.png
    title: "Validation: rigid rotation"
    caption: "Rigid-body rotation has no deformation and produces Π = 0 to machine precision."
---

Coarse-grain a velocity field on a spherical grid across a range of filter scales:

```julia
using CoarseGrainingEnergyFluxes: CoarseGrainingEnergyFluxes as CGEF
using FlowGeometries: FlowGeometries as FG   # geometries and grid types live here

geom = FG.Geometry.SphericalGeometry(6.371e6)            # Earth radius in metres
grid = FG.Grids.StructuredGrid(geom, lon_rad, lat_rad, mask)

scales = collect(10e3:10e3:300e3)                        # 10 km to 300 km
result = CGEF.coarse_grain(u, v, grid; scales = scales,
                           kernel   = CGEF.TopHatKernel(),
                           spectrum = CGEF.Diagnostics.NoSpectrum())

result.Π                  # (Nlon, Nlat, Nscales) flux, in m² s⁻³
result.cumulative_energy  # ½⟨|ū_ℓ|²⟩ per scale
```

Because the top-hat transfer function &#124;Ĝ&#124;² is not monotone, `coarse_grain` rejects filtering spectrum requests with `TopHatKernel()`. Pass a kernel with a monotone transfer function, such as `GaussianKernel()` or `SharpSpectralKernel()`:

```julia
spec = CGEF.coarse_grain(u, v, grid; scales = scales, kernel = CGEF.GaussianKernel())
spec.filtering_spectrum   # Ẽ(k_ℓ), Sadek & Aluie (2018)
```

Call `CGEF.check_setup(grid, kernel, ℓ)` to inspect the selected engine, execution backend, spectrum eligibility, scale resolvability, and mask reach without building a plan.

### Diagnostics

| Diagnostic | Function |
|---|---|
| Filtering spectrum and cumulative coarse energy | `filtering_spectrum`, `cumulative_energy` |
| Strain/convergence split of Π | `compute_Π_strain_convergence` |
| Rotational/divergent three-way split | `compute_Π_decomposed` |
| Leonard / Cross / Reynolds stresses | `tau_decomposition` |
| Tracer / buoyancy-variance flux | `tracer_variance_flux` |
| Enstrophy flux | `enstrophy_flux` |
| Energy per scale band (Germano identity) | `band_energies` |
| Variable-density (Favre) budget | `compressible_flux` |
