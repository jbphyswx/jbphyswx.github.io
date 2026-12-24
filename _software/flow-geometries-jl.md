---
title: "FlowGeometries.jl"
category: "Grids & Geometry"
tagline: "Coordinate metrics, spherical samplings, and grid layouts chosen independently in any number of dimensions."
excerpt: "Coordinate metrics, fourteen spherical samplings, and nine grid layouts with closed-form cell measures, quadrature, stencils, and staggered operators."
collection: software
repo: "https://github.com/jbphyswx/FlowGeometries.jl"
docs: "https://jbphyswx.github.io/FlowGeometries.jl/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/FlowGeometries.jl")'
hero_image: /images/software/flow-geometries-jl/hero.png
hero_alt: "Eight spherical sampling patterns: Gauss-Legendre, Fejer first rule, octahedral Gaussian, HEALPix, cubed sphere, icosahedral, Fibonacci lattice, and Yin-Yang"
hero_caption: "Eight of the spherical samplings: pole-crowded tensor-product, ring-reduced, quasi-uniform, and overset panel grids."
stats:
  - { value: "14", label: "spherical samplings" }
  - { value: "9", label: "grid layouts in N dimensions" }
  - { value: "3", label: "metrics: Cartesian, sphere, spheroid" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "FlowGeometries.jl separates geometry (the metric), sampling (point placement), and grid layout (storage and connectivity). Every built-in grid provides exact cell measures with no optional dependencies, and extra capabilities such as k-d tree search, Voronoi areas, sparse matrices, GPU kernels, and MPI splitting load through package extensions."
highlights:
  - icon: fa-ruler-combined
    title: Metrics and frames
    text: "Supports `CartesianGeometry`, `SphericalGeometry`, and WGS 84 `SpheroidGeometry` (with Karney 2013 geodesics). Provides `distance`, `scale_factors`, `local_tangent_basis`, and conversions between polar and Cartesian coordinates."
  - icon: fa-globe
    title: Exact cell areas and quadrature
    text: "Closed-form cell measures cover rectilinear latitude bands, cubed-sphere gnomonic rectangles, icosahedral dual cells, reduced-Gaussian rings, and Yin-Yang panels adjusted for their 6.07% overlap. Gauss-Legendre quadrature is exact to degree `2N-1` in `O(n)` time."
  - icon: fa-th
    title: Type-encoded uniformity and topology
    text: "Each axis carries whether it is uniform and periodic in its type. Uniform axes store three numbers and select `O(1)` point location and constant cell widths at compile time; `AllActive` masks store only the grid shape."
  - icon: fa-project-diagram
    title: Stencils and connectivity
    text: "Index stencils (`Axial`, `VonNeumann`, `Moore`, `Diagonal`, `Anisotropic`, `Custom`), `MetricBall` physical-distance neighborhoods, closed-form adjacency on HEALPix, cubed-sphere, icosahedral, Yin-Yang, and ring grids, plus mask-hole and boundary queries."
  - icon: fa-calculator
    title: Discretization and staggered operators
    text: "Fornberg (1988) finite-difference weights for arbitrary order and node spacing, collocated `strain_rate`, `curl`, and `divergence` with spherical curvature terms, and Arakawa-C staggered `gradient!`, `divergence!`, `curl!`, Laplacian, and Galerkin multigrid coarsening."
  - icon: fa-microchip
    title: Extensions and execution backends
    text: "Bulk routines accept `ComputationalBackends` tags (`SerialBackend`, `ThreadedBackend`, `AutoBackend`) by default. Package extensions add `NearestNeighbors`, `Quickhull`, `DelaunayTriangulation`, `SparseArrays`, `StaticArrays`, `Adapt`, `KernelAbstractions`, `Distributed`, `MPI`, and `PencilArrays`."
why_intro: "Key design choices documented in the repository."
why:
  - title: Small core dependency graph
    text: "The core depends only on `ComputationalBackends` and `FlowTransformBindings`. Spatial search, tessellation, sparse output, static vectors, device transfer, and multi-process execution are optional package extensions."
  - title: Exact structural metadata in the type
    text: "Uniformity and `Periodic`/`Bounded` topology live in the axis and grid types rather than being inferred with tolerances from coordinate values. A 2000 x 2000 uniform grid stores only a few hundred bytes, and per-axis measure factors keep a 4000 x 2000 structured grid's measures at 0.046 MiB instead of 61 MiB."
  - title: Discrete vector-calculus identities
    text: "On staggered grids, divergence is defined as the negative adjoint of the gradient and the Laplacian as their composition, giving symmetric `L`, `curl(grad χ) = 0`, and `div(rot R) = 0` on rectilinear N-D and 2-D curvilinear grids. Masks and boundary conditions are represented as zero-area faces."
  - title: Area-exact spherical defaults
    text: "Built-in spherical layouts compute exact cell solid angles without optional packages, including the Yin-Yang overlap correction so cell measures sum to `4πR²` instead of 1.06066 times the sphere area."
related:
  - structure-functions-jl
  - coarse-graining-energy-fluxes-jl
  - flow-field-spectra-jl
gallery:
  - src: /images/software/flow-geometries-jl/cartesian.png
    title: "Cartesian grids and mask topology"
    caption: "Per-direction uniformity (`isuniform = (true, true)` vs `(true, false)`) and mask topology classification showing interior cells, boundary cells, and enclosed holes."
  - src: /images/software/flow-geometries-jl/cell_areas.png
    title: "Relative cell area across spherical layouts"
    caption: "Cell area divided by the mean for HEALPix (min/max 1.00), cubed sphere (0.73), and icosahedral geodesic (0.52), where the 12 pentagons are the smallest cells."
  - src: /images/software/flow-geometries-jl/yinyang.png
    title: "Yin-Yang overlap correction"
    caption: "The two Yin-Yang panels overlap on 6.07% of the sphere (`3√2/4 = 1.06066`). Subtracting half the overlap gives measures summing to `4πR²` at every resolution."
  - src: /images/software/flow-geometries-jl/quadrature.png
    title: "Spherical quadrature exactness and scaling"
    caption: "Relative error by polynomial degree at `nlat = 32` (Gauss-Legendre exact to `2N-1`; Driscoll-Healy and Fejer first rule depart after `N-1`) and runtime scaling with an FFT backend loaded."
  - src: /images/software/flow-geometries-jl/connectivity.png
    title: "Closed-form spherical connectivity"
    caption: "HEALPix RING adjacency (`nside = 8`) and icosahedral geodesic triangulation (`ν = 8`, 1280 triangles). Connectivity reads extent, wrapping, and activity without inspecting coordinates."
---

The API uses qualified submodule calls with no top-level exports (`using FlowGeometries: FlowGeometries as FG`). Build a spherical Gauss-Legendre grid and inspect its coordinates and area measure:

```julia
using FlowGeometries: FlowGeometries as FG

geo  = FG.Geometry.SphericalGeometry()
grid = FG.Connectivity.structured_grid(FG.SphericalSampling.GaussLegendreSampling(), 64)   # 127 × 64

FG.Grids.coords(grid, 3, 5)                                    # (λ = …, φ = …)
FG.Grids.measure(grid, 3, 5)                                   # that cell's area
sum(FG.Grids.measure(grid)) / (4π * geo.R^2)                   # ≈ 1
```

On a Cartesian domain with two periodic uniform horizontal axes and a stretched vertical axis:

```julia
geo  = FG.Geometry.CartesianGeometry()
x    = FG.Axes.PeriodicUniformAxis(0.0, 1e5, 200)              # 200 cells around 100 km
z    = cumsum([0.0; fill(10.0, 4); fill(40.0, 4)])
grid = FG.Grids.StructuredGrid(geo, x, x, z)

FG.Grids.isuniform(grid, 1), FG.Grids.isuniform(grid, 3)       # (true, false)
FG.Grids.spacing(grid, 1)                                      # 500.0, from the type
FG.Grids.measure(grid, 3, 4, 2)                                # cell volume
FG.Discretization.locate(FG.Grids.coordinates(grid, 3), 75.0)  # z-cell containing 75 m
```

### Default concrete types

| Abstract type | Default concrete type |
|---|---|
| `AbstractCartesianGeometry` | `CartesianGeometry` |
| `AbstractSphericalGeometry` | `SphericalGeometry` |
| `AbstractEllipsoidalGeometry` | `SpheroidGeometry` (WGS 84) |
| `AbstractGaussLegendreSampling` | `GaussLegendreSampling` |
| `AbstractReducedGaussianSampling` | `OctahedralGaussianSampling` |
| `AbstractDriscollHealySampling` | `DriscollHealySampling` / `DriscollHealyEqualSampling` |
| `AbstractFejer1Sampling` | `Fejer1Sampling` |
| `AbstractHEALPixSampling` / `AbstractCubedSphereSampling` / `AbstractIcosahedralSampling` | `HEALPixSampling` / `CubedSphereSampling` / `IcosahedralSampling` |
| `AbstractStructuredGrid` / `AbstractCurvilinearGrid` / `AbstractUnstructuredGrid` | `StructuredGrid` / `CurvilinearGrid` / `UnstructuredGrid` |

See the [documentation](https://jbphyswx.github.io/FlowGeometries.jl/dev/) for the full list of 14 samplings, staggered operators, and extension packages.
