---
title: "FlowInvariantTransfer.jl"
category: "Turbulence & Spectra"
tagline: "Spectral flux, shell-to-shell, mode-to-mode, band-to-band, and partial transfer diagnostics for quadratic invariants in turbulent flows."
excerpt: "Domain-agnostic cross-scale transfer diagnostics (flux, shell-to-shell, mode-to-mode, band-to-band, partial fluxes, and TOD) from the nonlinear term (u·∇)f."
collection: software
repo: "https://github.com/jbphyswx/FlowInvariantTransfer.jl"
docs: "https://jbphyswx.github.io/FlowInvariantTransfer.jl/dev/"
install: 'Pkg.add("FlowInvariantTransfer")'
hero_stacked: true
hero_image: /images/software/flow-invariant-transfer-jl/hero.png
hero_alt: "3D Taylor-Green vortex kinetic energy slice, shell-to-shell transfer matrix T(n,m), and net transfer per shell"
hero_caption: "3D Taylor-Green vortex at t = 5.0: kinetic energy slice (left), shell-to-shell transfer `T(n, m)` (center), and net transfer `Σₘ T(n, m) = −dEₙ/dt` (right)."
stats:
  - { value: "1D · 2D · 3D+", label: "spatial dim decoupled from velocity dim" }
  - { value: "4", label: "invariants: KE, helicity, enstrophy, scalar" }
  - { value: "3", label: "dealiasing: 2/3, none, exact 3/2" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "FlowInvariantTransfer.jl computes how quadratic inviscid invariants move across scales from the pseudospectral nonlinear term `(u·∇)f`. It supports 1-D, 2-D, 3-D, and N-D arrays with velocity-component count decoupled from spatial dimension (for example 2-D 3-component flows), reusable zero-allocation workspaces, and optional extensions for FFTW, threading, GPUs, MPI pencil decompositions, spherical grids, and Helmholtz or coarse-graining splits."
highlights:
  - icon: fa-sitemap
    title: Exact reduction hierarchy
    text: "Computes resolved mode-to-mode transfer S(k&#124;p), shell-to-shell matrix `T(n, m)`, transfer spectrum `T(k)`, cumulative flux `Π(K)`, smooth Eyink-Aluie band-to-band transfer `T(K, Q)`, and Triadic Orthogonal Decomposition (`triadic_orthogonal_decomposition`)."
  - icon: fa-layer-group
    title: Multiple quadratic invariants
    text: "Switch invariants with `invariant=`: `KineticEnergy()` (default), `Helicity()` (3-D), `Enstrophy()`, and `PassiveScalar()` (variance `½⟨θ²⟩`, also usable for buoyancy/APE variance or QG potential enstrophy)."
  - icon: fa-filter
    title: Decompositions and partial fluxes
    text: "Splits flux by `HelmholtzDecomposition()` (via `HelmholtzDecomposition.jl`), `HelicalDecomposition()` (Waleffe/Alexakis `±` basis), or `ToroidalPoloidalDecomposition()` (Craya-Herring). `calculate_partial_fluxes` computes the `n³` triad channels `Π^{s_k s_p s_q}(K)`."
  - icon: fa-compass
    title: Shell geometry and dealiasing
    text: "Supports `IsotropicShells()`, `PerpendicularShells()` (`k⊥`), and `ParallelShells()` (`k∥`), with linear, logarithmic, dyadic, custom, and `SmoothBands` binning. Dealiasing modes are `OrszagTwoThirds()` (default), `NoDealiasing()`, and `PaddedThreeHalves()`."
  - icon: fa-bolt
    title: In-place workspaces
    text: "Provides allocating convenience functions alongside `!` variants and preallocated workspaces (such as `ShellToShellWorkspace`) for zero-allocation calls in time-stepping or snapshot loops."
  - icon: fa-microchip
    title: Composable backends and MPI pencils
    text: "Pairs `transform=` (DirectSum, FFTW, NUFFT via `FlowTransformBindings`, FSHT, NUFSHT) with `execution=` (`SerialBackend`, `ThreadedBackend`, `DistributedBackend`, `GPUBackend`), plus `MPI` batch and `PencilFFTs` pencil paths."
why_intro: "Key design choices documented in the repository."
why:
  - title: Domain-agnostic nonlinear core
    text: "Diagnostics operate on the generic advection term `(u·∇)f` rather than equations for one physical system. Domain models such as MHD (shown in `examples/mhd_on_top.jl`) assemble total, kinetic, and magnetic fluxes using the public API."
  - title: Consistent triad identities and dealiasing
    text: "The README documents exact conservation checks: `T(n, m) = −T(m, n)` and `Σ T_θ = 0` to round-off for divergence-free fields, w(k)S(k&#124;p) = −w(p)S(p&#124;k), and shell sums matching direct `T(n, m)`. `PaddedThreeHalves()` retains modes up to Nyquist without 2/3 truncation."
  - title: Half-spectrum storage for real fields
    text: "Takes normalized Fourier arrays `fft(u)/Nᴰ` and accepts `rfft` half-spectra directly, using mode weights `w(k) = 2` inside the halved axis to preserve antisymmetry and shell sums."
  - title: Minimal core with targeted extensions
    text: "The core runs pure Julia via `DirectSumSpectralBackend`. `FFTW`, `OhMyThreads`, `Distributed`, `KernelAbstractions`, `GPUArraysCore`, `MPI`/`PencilFFTs`, `HelmholtzDecomposition`, `CoarseGrainingEnergyFluxes`, `FlowFieldSpectra`, `FlowGeometries`, spherical transforms, and `CairoMakie` load on demand."
related:
  - flow-field-spectra-jl
  - coarse-graining-energy-fluxes-jl
  - helmholtz-decomposition-jl
gallery:
  - src: /images/software/flow-invariant-transfer-jl/spectral_flux.png
    title: "Spectral transfer and cumulative flux (3D TGV)"
    caption: "Transfer spectrum `T(k) = −dE(k)/dt` (left) and cumulative flux `Π(K)` (right) for an evolved 3D Taylor-Green vortex; `Π(K) > 0` indicates forward energy transfer."
  - src: /images/software/flow-invariant-transfer-jl/mode_to_mode.png
    title: "Mode-to-mode reduction check (2D turbulence)"
    caption: "Resolved S(k&#124;p) summed over shells (left) compared with directly computed shell-to-shell `T(n, m)` (right)."
  - src: /images/software/flow-invariant-transfer-jl/helical_flux.png
    title: "Helicity-resolved energy flux (3D TGV)"
    caption: "Positive- and negative-helicity flux components `Π⁺` and `Π⁻` and their sum matching total `Π` for the non-helical Taylor-Green vortex."
  - src: /images/software/flow-invariant-transfer-jl/anisotropic_flux.png
    title: "Isotropic vs anisotropic flux (3D TGV)"
    caption: "Isotropic Π(&#124;k&#124;) alongside perpendicular `Π(k⊥)` and parallel `Π(k∥)` fluxes from the directional shell geometries."
  - src: /images/software/flow-invariant-transfer-jl/passive_scalar.png
    title: "Passive-scalar variance transfer (3D TGV)"
    caption: "Variance transfer `T_θ(k)`, cumulative flux `Π_θ(K)`, and shell-to-shell matrix `T_θ(n, m)` for a scalar advected by a 3D Taylor-Green vortex."
    wide: true
  - src: /images/software/flow-invariant-transfer-jl/triadic_orthogonal_decomposition.png
    title: "Triadic Orthogonal Decomposition"
    caption: "Mode bispectrum detecting an imposed `{f_l, f_n}` quadratic triad with the uncoupled control dark (left), and recovered vs imposed recipient mode shape (right)."
  - src: /images/software/flow-invariant-transfer-jl/mhd_on_top.png
    title: "MHD diagnostics built on the public API"
    caption: "2D Orszag-Tang vortex current density (left) and total, kinetic, and magnetic energy fluxes assembled outside the core package (right), with `total = kinetic + magnetic`."
---

Compute spectral flux, shell-to-shell transfer, and mode-to-mode transfer for a real divergence-free 2-D velocity field stored as its `rfft` half-spectrum (from the README):

```julia
using FlowInvariantTransfer, FFTW
using FlowInvariantTransfer.Types: LinearBinning, PerpendicularShells, PaddedThreeHalves
using FlowInvariantTransfer.SpectralBackends: FFTSpectralBackend
using FlowInvariantTransfer.Workspaces: ShellToShellWorkspace

N = 32; L = 2π
ks = FlowInvariantTransfer.Utils.wavenumber_grid(Float64, (N, N), (L, L))
kx = [k for k in ks[1], _ in ks[2]]; ky = [k for _ in ks[1], k in ks[2]]
ψ̂  = FFTW.rfft(randn(N, N)) ./ N^2
û  = cat(im .* ky .* ψ̂, -im .* kx .* ψ̂; dims = 3)   # (u, v) = (∂ψ/∂y, −∂ψ/∂x)

# Spectral transfer T(k) and cumulative flux Π(K)
result = calculate_spectral_flux(û, ks; binning = LinearBinning(2π / L))
result.shell_edges        # shell n spans [shell_edges[n], shell_edges[n+1])
result.transfer_spectrum  # T(k_n) = −dE_n/dt from the nonlinear term
result.flux               # Π[n] = Σ_{m≤n} T(k_m)

# Zero-allocation shell-to-shell reuse
r  = calculate_shell_to_shell_transfer(û, ks; binning = LinearBinning(2π / L))
ws = ShellToShellWorkspace(û, ks, LinearBinning(2π / L))
calculate_shell_to_shell_transfer!(r, ws, û, ks; transform = FFTSpectralBackend())
```

Physical-space fields on uniform or `FlowGeometries` grids can be converted via `to_spectral((u, v), (x, y))` after loading `FlowFieldSpectra`.

### Diagnostics summary

| Diagnostic | Function | Output |
|---|---|---|
| Spectral flux | `calculate_spectral_flux` | `T(k)`, `Π(K)` |
| Shell-to-shell | `calculate_shell_to_shell_transfer` | `T(n, m)` matrix |
| Mode-to-mode | `calculate_mode_to_mode_transfer` | resolved S(k&#124;p) |
| Smooth band-to-band | `calculate_band_to_band_transfer` | `T(K, Q)` over `SmoothBands` |
| Partial fluxes | `calculate_partial_fluxes` | per-component channels `Π^{s_k s_p s_q}(K)` |
| Coarse-graining flux | `calculate_coarse_graining_flux` | pointwise `Π_ℓ(x)` (via `CoarseGrainingEnergyFluxes`) |
| Triadic Orthogonal Decomposition | `triadic_orthogonal_decomposition` | mode bispectrum and coherent triad modes |

See the [documentation](https://jbphyswx.github.io/FlowInvariantTransfer.jl/dev/) for sign conventions, normalizations, backend matrices, and references.
