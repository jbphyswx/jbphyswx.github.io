---
title: "NUFSHT.jl"
category: "Spherical Harmonics"
tagline: "Non-uniform spherical harmonic transforms at arbitrary (colatitude, longitude) points in Julia, using the Double Fourier Sphere and NUFFT algorithm."
excerpt: "Non-uniform fast spherical harmonic transforms: synthesis, analysis, filtering, and inversion on scattered (colatitude, longitude) points."
collection: software
repo: "https://github.com/jbphyswx/NUFSHT.jl"
docs: "https://jbphyswx.github.io/NUFSHT.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/NUFSHT.jl")'
hero_image: /images/software/nufsht-jl/synthesis_and_accuracy.png
hero_alt: "Synthesis of a field at scattered points on the sphere and the round-trip accuracy"
hero_caption: "Left: synthesis of Y₂⁰ + Y₃¹ + Y₅⁻² + Y₄³ at 2000 scattered points. Right: CC-grid round-trip relative RMS error by degree ℓ for lmax = 20 (total RMS 9.7e-11)."
stats:
  - { value: "~1e-13", label: "synthesis error (scattered ~3e-13)" }
  - { value: "~1e-15", label: "adjoint identity error" }
  - { value: "Spin-s", label: "scalar, vector, and spin-weighted fields" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "NUFSHT evaluates, analyzes, filters, and inverts spherical harmonic expansions at arbitrary scattered (colatitude, longitude) points on the sphere without requiring a regular grid. It converts harmonic coefficients to a Double Fourier Sphere bivariate Fourier series and evaluates the series with a NUFFT via FlowTransformBindings."
highlights:
  - icon: fa-map-marker-alt
    title: Scattered synthesis and adjoint
    text: "Evaluates bandlimited expansions at arbitrary (θ, φ) points (nusht_type2!) and applies the exact Euclidean adjoint A† (nusht_type1!)."
  - icon: fa-sync-alt
    title: Analysis and LSMR inversion
    text: "Recovers coefficients with quadrature weights (nusht_analyze!) or solves the least-squares problem iteratively with LSMR on the Golub-Kahan bidiagonalization (nusht_solve!)."
  - icon: fa-compass
    title: Spin-weighted and vector fields
    text: "Supports spin-s transforms including spin-1 tangent vectors (U = u_θ + i u_φ) for Helmholtz/Hodge decomposition on scattered spherical data, with scalar_to_spin0! and spin0_to_scalar! conversions."
  - icon: fa-filter
    title: Tensor-product grids and filtering
    text: "Pass TensorProduct() for separable colatitude-longitude grids using degree sums and longitude FFTs. Also provides Gaussian and sharp-cutoff harmonic filters and land/ocean mask renormalization."
  - icon: fa-memory
    title: Pre-allocated persistent plans
    text: "Plans build NUFFT transforms once and pre-allocate buffers, so warmed-up transforms and solver iterations do not allocate in NUFSHT code. plan_memory reports per-field byte counts; upsampfac trades grid memory against spreading cost."
  - icon: fa-microchip
    title: Batching, precision, and backends
    text: "Supports ntrans batching, real and complex fields, Float32/Float64, and SynthesisOnly() plans. OhMyThreads, Distributed, MPI, and KernelAbstractions/CUDA extensions load only when requested."
why_intro: "Algorithm and implementation details:"
why:
  - title: Double Fourier Sphere without explicit doubling
    text: "plan_sph2fourier produces the DFS bivariate Fourier series directly (cos/sin parity encoding the glide reflection), avoiding an equiangular doubled grid that cannot represent an exact π longitude shift when Nφ = 2 lmax + 1 is odd. Spin plans and device scalar plans use a ring S-step recurrence with longitude FFTs."
  - title: Accuracy and conditioning
    text: "README validation reports scalar synthesis errors around 1e-13 on sph_points and 3e-13 on scattered points (lmax 4 to 20), adjoint identity error around 1e-15, and spin synthesis around 1e-12. Scattered inversion fits only l ≤ lmax (the SO(3)-invariant subspace); convergence depends on the point distribution's condition number."
  - title: Real-data fast path
    text: "Real field element types (Float64, Float32) store only the kθ ≥ 0 half of the Hermitian mode array and pass real strengths to the NUFFT, with a factor-of-2 weighting on kθ > 0 rows in the transpose."
  - title: Extension-based dependencies
    text: "NUFFT backends (FINUFFT or NonuniformFFTs, plus direct summation fallback) come through FlowTransformBindings. MPI, Distributed, OhMyThreads, KernelAbstractions, and CairoMakie are weak dependencies loaded only as extensions."
related:
  - flow-field-spectra-jl
  - helmholtz-decomposition-jl
  - coarse-graining-energy-fluxes-jl
gallery:
  - src: /images/software/nufsht-jl/cg_inversion.png
    title: "Inversion at arbitrary scattered points"
    caption: "Iterative recovery of spherical harmonic coefficients from values at scattered points."
  - src: /images/software/nufsht-jl/spectral_filtering.png
    title: "Spectral filtering"
    caption: "Gaussian and sharp-cutoff low-pass filters applied in harmonic space at scattered points."
  - src: /images/software/nufsht-jl/mask_renorm.png
    title: "Ocean mask and renormalization"
    caption: "Filtering a land/ocean masked field and dividing by the filtered mask to reduce boundary bias."
  - src: /images/software/nufsht-jl/spin_synthesis.png
    title: "Spin-weighted synthesis and spin-1 Hodge decomposition"
    caption: "Spin-weighted synthesis and spin-1 Helmholtz/Hodge decomposition of a tangent vector field on the sphere."
    wide: true
---

Synthesize a field at 5000 random points on the sphere and invert it with LSMR:

```julia
using NUFSHT, FastSphericalHarmonics

lmax = 30
θ = rand(5000) .* π       # colatitudes ∈ (0, π)
φ = rand(5000) .* 2π      # longitudes  ∈ [0, 2π)
plan = make_plan(θ, φ, lmax; tol = 1e-8)

# Synthesise at scattered points
C = zeros(lmax + 1, 2lmax + 1)
C[sph_mode(2, 0)] = 1.0
f = zeros(length(θ))
nusht_type2!(f, C, plan)

# Exact inversion at the scattered points
C_rec = allocate_coefficients(plan)
C_rec, iters, rel_res, converged = nusht_solve!(C_rec, f, plan; rtol = 1e-6)
```

### Core functions

| Scenario | Function |
|---|---|
| Evaluate an SH expansion at scattered points | `nusht_type2!` |
| Apply the adjoint `A†` | `nusht_type1!` |
| Coefficients from points with quadrature weights | `nusht_analyze!(C, f, plan; weights)` |
| Invert at arbitrary scattered points | `nusht_solve!` |
| Apply a spectral filter at scattered points | `nusht_filter!` |
| Filter with a land/ocean mask | `nusht_filter!` + `nusht_filter_renorm!` |
