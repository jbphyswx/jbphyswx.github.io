---
title: "HelmholtzDecomposition.jl"
category: "Turbulence & Spectra"
tagline: "Helmholtz-Hodge decomposition of velocity fields into rotational, divergent, and harmonic parts in 1D to N-D on Cartesian and spherical grids."
excerpt: "Spatial Helmholtz-Hodge decomposition (u = u_div + u_rot + u_harm) on Cartesian, masked, scattered, and spherical grids."
collection: software
repo: "https://github.com/jbphyswx/HelmholtzDecomposition.jl"
docs: "https://jbphyswx.github.io/HelmholtzDecomposition.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/HelmholtzDecomposition.jl")'
hero_image: /images/software/helmholtz-decomposition-jl/hero.png
hero_alt: "Helmholtz decomposition of a 2D Taylor-Green vortex showing original velocity, rotational component, divergent residual around 1e-15, vorticity, stream function, and velocity potential"
hero_caption: "Taylor-Green vortex decomposition: the rotational part recovers the field and the divergent residual is at rounding level (~1e-15)."
stats:
  - { value: "1D–N-D", label: "scalar χ and antisymmetric rotation potential R" }
  - { value: "7 solvers", label: "CG/multigrid, FFT, real transforms, NUFFT, FSH, NUFSHT" }
  - { value: "CPU · GPU · MPI", label: "serial, threaded, KernelAbstractions, Distributed, MPI" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "HelmholtzDecomposition.jl splits a velocity field u into a curl-free divergent part u_div = ∇χ, a divergence-free rotational part u_rot = rot R, and a harmonic remainder u_harm that is nonzero on bounded or multiply-connected domains. It supports Cartesian, spherical, masked, and unstructured point-cloud grids in 1D, 2D, 3D, and arbitrary dimension N."
highlights:
  - icon: fa-project-diagram
    title: Rotational, divergent, and harmonic split
    text: "Solves Δχ = ∇·u for the scalar velocity potential χ and ΔR_ab = ∂_a u_b − ∂_b u_a for the rotation potential (streamfunction ψ in 2D, Hodge dual of vector potential A in 3D, N(N−1)/2 components in N-D). Under Neumann boundary conditions, u_div carries the normal boundary flux."
  - icon: fa-draw-polygon
    title: Masked and multiply-connected domains
    text: "Pass a Bool mask on a FlowGeometries grid to represent islands or holes. Pure circulation around a hole lands in u_harm, with count_holes(grid) reporting the number of active holes and harmonic_fraction measuring ‖u_harm‖ / ‖u‖."
  - icon: fa-globe
    title: Spherical grids and node sets
    text: "Supports Clenshaw-Curtis grids via FastSphericalHarmonics and any node set covering S² via NUFSHT spin-1 transforms, including lat-lon, UnstructuredGrid, HEALPixGrid, RingGrid, CubedSphereGrid, IcosahedralGrid, and YinYangGrid."
  - icon: fa-braille
    title: Scattered Cartesian data
    text: "Decomposes UnstructuredGrid point clouds via measure-weighted least-squares Fourier fitting (FlowTransformBindings over NonuniformFFTs or FINUFFT), Leray projection, and synthesis back to the observation locations."
  - icon: fa-bolt
    title: Automatic transform selection
    text: "The base package solves any grid, mask, and boundary condition with multigrid-preconditioned conjugate gradients. Loading FFTW, AbstractFFTs/CUFFT, NonuniformFFTs, FINUFFT, FastSphericalHarmonics, or NUFSHT enables O(N log N) solvers automatically through AutoSolver()."
  - icon: fa-microchip
    title: Devices and batch execution
    text: "Single decompositions run serial, threaded, or via KernelAbstractions kernels on a GPUBackend (tested on CPU, JLArrays, and CUDA hardware tests in gpu/runtests.jl). Batches of snapshots reuse a single plan across threads, Distributed workers, or MPI ranks."
why_intro: "Key design choices from the package documentation."
why:
  - title: Orthogonal solver and execution axes
    text: "The mathematical Poisson/spectral solver (AutoSolver, CGSolver, CartesianSpectralSolver, SphericalNUSHTSolver, and others) is configured independently from where loops run (SerialBackend, ThreadedBackend, GPUBackend) and how batches are distributed (DistributedBackend, MPIBackend)."
  - title: Mask- and backend-aware AutoSolver
    text: "AutoSolver checks axis-type uniformity (ranges and PeriodicUniformAxis), mask presence, and whether solver state can live on the selected device. Masked grids never select an unmasked transform; stretched or curvilinear meshes switch to line smoothing in multigrid."
  - title: Discrete consistency on staggered grids
    text: "Continuous spherical transforms run directly in helmholtz_decompose_spectral. On the staggered helmholtz_decompose path, a named spherical transform preconditions CGSolver on the grid's own discrete Laplacian so u_div carries the discrete divergence to the solver tolerance."
  - title: Thin core with optional extensions
    text: "FFTW, AbstractFFTs, Adapt, FastSphericalHarmonics, NUFSHT, KernelAbstractions, OhMyThreads, Distributed, MPI, and CairoMakie are weak dependencies loaded only when used. Failed fits or unconverged solves are returned flagged with converged == false."
related:
  - coarse-graining-energy-fluxes-jl
  - flow-geometries-jl
  - nufsht-jl
gallery:
  - src: /images/software/helmholtz-decomposition-jl/mixed_field_decomposition.png
    title: "Mixed 2D field (vortex + source)"
    caption: "Separation of a combined rotational and divergent velocity field into u_rot, u_div, streamfunction ψ, and velocity potential χ."
  - src: /images/software/helmholtz-decomposition-jl/point_source_decomposition.png
    title: "Purely divergent 2D field"
    caption: "Point-source test field where the divergent part recovers the input and the rotational residual is at ~1e-15."
  - src: /images/software/helmholtz-decomposition-jl/harmonic_annulus_decomposition.png
    title: "Harmonic circulation on an annulus"
    caption: "Circulation around a masked hole (b₁ = 1). The interior circulation lands in u_harm with harmonic_fraction = 1.0, while u_rot and u_div vanish."
    wide: true
  - src: /images/software/helmholtz-decomposition-jl/three_dimensional_decomposition.png
    title: "3D ABC (Beltrami) flow"
    caption: "Mid-z slice of uₓ for a solenoidal 3D flow: u_rot,ₓ matches the original field and u_div,ₓ is near zero."
    wide: true
  - src: /images/software/helmholtz-decomposition-jl/three_dimensional_mixed_decomposition.png
    title: "3D mixed field (ABC + gradient)"
    caption: "Mid-z slice of uₓ for a 3D field combining a solenoidal ABC flow with a gradient, separated into nonzero rotational and divergent components."
    wide: true
  - src: /images/software/helmholtz-decomposition-jl/spherical_decomposition.png
    title: "Spherical mixed flow (NUFSHT)"
    caption: "Kelvin-Ekman velocity field on a longitude-latitude grid decomposed into zonal and meridional rotational and divergent parts via NUFSHT."
---

Build axes from ranges (or `FG.Axes.PeriodicUniformAxis` for periodic directions) so uniformity is encoded in the axis type, then call `helmholtz_decompose` or `helmholtz_decompose_spectral`:

```julia
using HelmholtzDecomposition: HelmholtzDecomposition as HD
using FlowGeometries: FlowGeometries as FG
using FFTW: FFTW  # optional: enables Cartesian FFT solvers

xs = range(0.0, 99_000.0; length = 100)
grid = FG.Grids.StructuredGrid(FG.Geometry.CartesianGeometry{Float64}(), xs, xs)

# Physical-space decomposition (mask- and boundary-aware; uses a transform when applicable)
result = HD.helmholtz_decompose(u, v, grid)

# On a periodic grid (PeriodicUniformAxis on each axis), the spectral path is also available
# result = HD.helmholtz_decompose_spectral(u, v, grid)

result.u_rot                # rotational (divergence-free) velocity, (Nx, Ny, 2)
result.u_div                # divergent (curl-free) velocity
result.u_harm               # harmonic remainder
result.χ                    # scalar velocity potential
HD.streamfunction(result)   # ψ in 2D; HD.vector_potential(result) in 3D
result.harmonic_fraction    # ‖u_harm‖ / ‖u‖ on faces
result.residual_fraction    # share of u not carried by the staggered representation
```

For multiple snapshots on one grid, construct a plan once with `plan = HD.plan_helmholtz(grid)` and call `HD.helmholtz_decompose_batch(plan, fields; execution = CB.ThreadedBackend())` after loading `OhMyThreads` (or `Distributed`/`MPI` for multi-process batches).

### Poisson and spectral solvers

| Solver | Applicable grids and backends |
|---|---|
| `HD.CGSolver(; preconditioner)` | Any grid, mask, boundary condition, or geometry (`MultigridCycle()`, `DiagonalScaling()`, or a spherical transform preconditioner) |
| `HD.CartesianSpectralSolver()` | Uniform periodic Cartesian, any dimension, host or device (`AbstractFFTs`: FFTW, CUFFT) |
| `HD.CartesianBoundedSolver()` | Uniform Cartesian with bounded and/or periodic axes on the host (`FFTW`) |
| `HD.CartesianRealTransformSolver()` | Same as `CartesianBoundedSolver`, via the array package's `AbstractFFTs` implementation |
| `HD.CartesianNUFFTSolver(nufft; nk)` | Scattered Cartesian point clouds (`NonuniformFFTs` or `FINUFFT`) |
| `HD.SphericalSpectralSolver()` | Clenshaw-Curtis lat-lon grids with `Nlon = 2·Nlat − 1` (`FastSphericalHarmonics`) |
| `HD.SphericalNUSHTSolver()` | Any spherical node set covering `S²` (`NUFSHT`) |

This package performs spatial Helmholtz decomposition via Poisson/spectral solves, which is separate from the Lindborg (2015) integral structure-function decomposition in `StructureFunctions.jl`. See the [documentation](https://jbphyswx.github.io/HelmholtzDecomposition.jl/dev/) for the spherical coarse-graining workflow, theory, and API reference.
