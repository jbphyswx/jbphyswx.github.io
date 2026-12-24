---
title: "ScatteringTransforms.jl"
category: "Turbulence & Spectra"
tagline: "Wavelet scattering transforms in 1D, 2D, 3D, and on the sphere, with averaged coefficients, localized fields, monogenic variants, and reconstruction."
excerpt: "Wavelet scattering transforms for gridded and scattered Cartesian and spherical fields, with dependency-free defaults and optional FFT/NUFFT/SHT backends."
collection: software
repo: "https://github.com/jbphyswx/ScatteringTransforms.jl"
docs: "https://jbphyswx.github.io/ScatteringTransforms.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/ScatteringTransforms.jl")'
hero_image: /images/software/scattering-transforms-jl/hero.png
hero_alt: "First-order 2D scattering energy S1 over scale and orientation for isotropic, anisotropic, and eddy fields"
hero_caption: "First-order 2D scattering energy S₁(scale, orientation) for isotropic (1/f²), anisotropic (oriented), and eddy fields."
stats:
  - { value: "1D · 2D · 3D · S²", label: "gridded and scattered domains" }
  - { value: "Morlet + Riesz", label: "oriented and monogenic wavelets" }
  - { value: "CPU · GPU · MPI", label: "serial, threads, Distributed, MPI, KernelAbstractions" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "ScatteringTransforms.jl computes wavelet scattering coefficients S₀, S₁, and S₂ (and localized Mallat scattering fields) for 1D signals, 2D images, 3D volumes, and scalar fields on the sphere S². It captures cross-scale coupling that power spectra omit, and includes reduced descriptors, exact linear wavelet inversion, phase retrieval, and gradient-descent synthesis."
highlights:
  - icon: fa-wave-square
    title: Averaged and localized outputs
    text: "Calling st(x) returns globally averaged coefficients over a precomputed ScatteringTree of strictly coarser second-order scale pairs and all orientation pairs. scattering_field(st, x) returns localized maps (|U_p x| ⋆ φ_J)↓ whose spatial means match the averaged coefficients."
  - icon: fa-layer-group
    title: Reduced descriptors
    text: "Provides normalized coefficients (S₁/S₀, S₂/S₁), log coefficients, and 2D shape descriptors s₂₁ (sparsity) and s₂₂ (anisotropy) via compute_shape_sparsity."
  - icon: fa-compass
    title: Monogenic (Riesz) scattering
    text: "MonogenicScatteringTransform (1D/2D/3D) replaces the oriented modulus with the rotation-covariant monogenic amplitude, and monogenic_components returns local amplitude and continuous orientation/phase. Spherical equivalents compute amplitude from surface-gradient energy and pointwise orientation/phase from the spin-1 Riesz vector."
  - icon: fa-globe
    title: Gridded and scattered domains
    text: "Supports uniform Cartesian grids (ScatteringTransform{D}), scattered planar points (scattered_planar_scattering), structured equiangular spherical grids (structured_spherical_scattering), and scattered points on S² (spherical_scattering). Spherical coefficients use ScatteringCoefficients1D with scale 1 finest and j₂ > j₁."
  - icon: fa-undo
    title: Inversion and synthesis
    text: "Provides exact linear inversion of the complex pre-modulus wavelet layer (wavelet_transform and iwavelet), phase retrieval (reconstruct_phase), and gradient-descent synthesis from scattering coefficients via the DifferentiationInterface extension (any ADTypes backend)."
  - icon: fa-microchip
    title: Batching, threading, and GPU
    text: "scattering_batch reuses plans and workspaces across stacks of inputs (including batched scattered transforms via ntrans). OhMyThreads, Distributed, MPI, and KernelAbstractions/AbstractFFTs extensions enable parallel and device execution. Array paths are tested on JLArrays with scalar indexing disabled; FastSphericalHarmonics runs on the host."
why_intro: "Key design choices from the package documentation."
why:
  - title: Dependency-free defaults for every domain
    text: "Every grid and geometry has an in-core default using direct-sum Fourier, NUDFT, or SHT transforms. Loading FFTW enables O(N log N) FFTs automatically; NonuniformFFTs, FINUFFT, FastSphericalHarmonics, and NUFSHT provide optional fast paths selected with the transform keyword."
  - title: Periodized cascade with configurable oversampling
    text: "Each convolution is computed directly on the decimated grid its frequency band requires. Setting oversampling >= J reproduces the undecimated cascade bit for bit; lower values reduce cost at the expense of accuracy."
  - title: Littlewood-Paley normalized filter bank
    text: "For real fields, the Littlewood-Paley sum A(ω) = |φ̂|² + ½Σ(|ψ̂ⱼ(ω)|² + |ψ̂ⱼ(−ω)|²) lies in (0, 1], keeping the wavelet layer non-expansive and invertible."
  - title: Generic types and in-place streaming
    text: "Hot paths support Float32 and Float64, non-mutating scattering(st, x) for reverse-mode autodiff, and in-place scattering_transform!(coeffs, st, x) methods over pre-allocated buffers."
related:
  - flow-geometries-jl
  - nufsht-jl
gallery:
  - src: /images/software/scattering-transforms-jl/discriminability.png
    title: "Identical power spectra, different scattering"
    caption: "An intermittent burst signal (A) and its phase-randomized surrogate (B) share the same power spectrum E(k), while A shows stronger cross-scale coupling S₂/S₁ (reported as 2.4× in the figure)."
  - src: /images/software/scattering-transforms-jl/filter_bank.png
    title: "1D Morlet filter bank and Littlewood-Paley sum"
    caption: "Frequency tiling of the low-pass filter φ and Morlet wavelets ψⱼ (left), and the Littlewood-Paley sum A(ω) bounded in (0, 1] (right)."
    wide: true
  - src: /images/software/scattering-transforms-jl/1d_scattering_example.png
    title: "1D scattering example"
    caption: "Input 1/f-like signal with its first-order coefficients S₁(j) and second-order cross-scale coupling S₂(j₁, j₂) populated only for strictly coarser j₂ > j₁."
  - src: /images/software/scattering-transforms-jl/localized_field.png
    title: "Localized (Mallat) scattering field"
    caption: "Signal containing bursts at two scales and the corresponding localized first-order field S₁(x), isolating each burst in both scale j and subsampled position."
  - src: /images/software/scattering-transforms-jl/monogenic.png
    title: "Monogenic (Riesz) wavelet analysis"
    caption: "Concentric-rings test field, band-pass response, monogenic amplitude envelope, and continuous local orientation recovering a radial pinwheel."
  - src: /images/software/scattering-transforms-jl/reconstruction_2d.png
    title: "2D exact inverse and synthesis"
    caption: "Target oriented texture, exact linear inverse from complex wavelet coefficients (relative error 5.1e-16), field synthesized from noise using Adam, and normalized synthesis loss."
  - src: /images/software/scattering-transforms-jl/scattered_planar.png
    title: "Scattered planar scattering (NUFFT)"
    caption: "Band-limited 2D field sampled at 6,000 scattered points and first-order S₁ coefficients compared against the gridded FFT transform."
    wide: true
  - src: /images/software/scattering-transforms-jl/spherical_scattering.png
    title: "Spherical scattering on S² (NUFSHT)"
    caption: "Band-limited field on scattered spherical points and first-order analytic vs. monogenic coefficients S₁ across four scale bands."
---

Symbols live in submodules and are accessed via qualified paths (aliasing the package as `ST` keeps calls brief):

```julia
using ScatteringTransforms: ScatteringTransforms as ST
using ComputationalBackends: ComputationalBackends as CB
using FFTW: FFTW                # optional: automatic O(N log N) FFT path
using OhMyThreads: OhMyThreads  # optional: ThreadedBackend for batches

# 1D scattering
N = 1024
signal = randn(N)
st = ST.ScatteringCore.ScatteringTransform(N, 8; Q = 1, max_order = 2)
coeffs = st(signal)

ST.Coefficients.zeroth_order(coeffs)   # S0 (mean)
ST.Coefficients.first_order(coeffs)    # S1 (scale amplitudes)
ST.Coefficients.second_order(coeffs)   # S2 (strictly coarser scale pairs)

# 2D and 3D scattering
coeffs_2d = ST.ScatteringCore.ScatteringTransform((256, 256), 4; L = 8, max_order = 2)(randn(256, 256))
coeffs_3d = ST.ScatteringCore.ScatteringTransform((32, 32, 32), 3; n_orient = 6, max_order = 2)(randn(32, 32, 32))

# Localized field, normalized descriptors, and batch execution
field = ST.ScatteringFields.scattering_field(st, signal)
norm  = ST.Reductions.normalized_coefficients(coeffs)    # S1/S0, S2/S1
batch = ST.scattering_batch(st, randn(N, 100))           # reuses one plan
ST.scattering_batch(st, randn(N, 100); execution = CB.ThreadedBackend())
```

### Domains and optional fast backends

| Domain | Constructor / function | Default (no extra deps) | Optional fast path |
|---|---|---|---|
| Gridded 1D / 2D / 3D | `ScatteringTransform` | Direct-sum DFT | `FFTW` (or device `AbstractFFTs`) |
| Scattered planar | `scattered_planar_scattering` | Direct-sum NUDFT | `NonuniformFFTs` or `FINUFFT` |
| Structured sphere | `structured_spherical_scattering` | Direct-sum SHT | `FastSphericalHarmonics` |
| Scattered sphere | `spherical_scattering` | Direct-sum SHT | `NUFSHT` |

For repeated streaming calls with zero allocations in the hot loop, pre-allocate `coeffs = ST.Coefficients.ScatteringCoefficients1D(length(st.filter_bank.wavelets), Float64)` and call `ST.Scattering1D.scattering_transform!(coeffs, st, slice)`. See the [documentation](https://jbphyswx.github.io/ScatteringTransforms.jl/dev/) for theory, spherical conventions, and the API reference.
