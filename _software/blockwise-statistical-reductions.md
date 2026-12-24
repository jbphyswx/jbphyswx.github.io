---
title: "BlockwiseStatisticalReductions"
category: "Turbulence & Spectra"
tagline: "N-dimensional blockwise and rolling-window statistical reductions across multiple window sizes at once, with independent Julia and Python implementations."
excerpt: "Multi-scale blockwise and rolling-window statistics using planned merge trees in Julia and Numba/Dask/Xarray kernels in Python."
collection: software
repo: "https://github.com/jbphyswx/BlockwiseStatisticalReductions"
docs: "https://jbphyswx.github.io/BlockwiseStatisticalReductions/dev/"
install: 'Pkg.add(url="https://github.com/jbphyswx/BlockwiseStatisticalReductions", subdir="julia/BlockwiseStatisticalReductions.jl")'
hero_stacked: true
hero_image: /images/software/blockwise-statistical-reductions/scales.png
hero_alt: "Tile means of a 256 by 256 field at window sizes 1x1, 4x4, 16x16, and 64x64 computed from a single pass"
hero_caption: "Tile means of a 256×256 field at 1×1, 4×4, 16×16, and 64×64 windows produced from one pass over the input."
stats:
  - { value: "Julia + Python", label: "two independent packages in one repo" }
  - { value: "1 pass + merges", label: "planned reduction trees across scales" }
  - { value: "CPU · GPU · MPI", label: "Julia: threads, CUDA, MPI, Distributed" }
  - { value: "v0.1.0", label: "Julia 1.11+ · Python 3.10+ (alpha)" }
summary: "This repository contains two independent implementations of N-dimensional blockwise and rolling-window reductions. The Julia package (julia/BlockwiseStatisticalReductions.jl/) models statistics as mergeable monoids and searches for a shared reduction tree across all requested window sizes. The Python package (python/, classified 3 - Alpha in pyproject.toml) provides Numba-compiled kernels with Dask and Xarray integration."
highlights:
  - icon: fa-sitemap
    title: Planned multi-scale trees (Julia)
    text: "Given target window sizes, the planner searches divisor coarsening, doubling chains, and composition over mergeable accumulators, inserting shared intermediate sizes when they reduce total roofline cost. Call explain(prepare(...)) to inspect passes, bytes, merges, and peak workspace memory."
  - icon: fa-th
    title: Unified window geometry
    text: "Tiles, overlapping strided windows, dense sliding windows, and explicit anchor lists share one AxisWindow/Window representation in arbitrary dimension with independent sizes per axis. Edge policies are Truncate, Partial, Centered, and Strict (no padding)."
  - icon: fa-calculator
    title: Fused multi-field statistics
    text: "Computes count, sum, mean, variance, std, min/max/extrema, raw and central moments (up to order 4), skewness, kurtosis, covariance, correlation, product mean, and higher-order CoMoment. Statistics across multiple fields (e.g. Var(:u), Var(:w), Cov(:u, :w)) fuse into one composite accumulator and one pass."
  - icon: fa-check-double
    title: Numerical stability
    text: "Uses Welford lifts, Chan-Golub-LeVeque and Pébay merges, two-pass second moments inside cache-resident tiles, and optional global per-field shifting (shift = :auto by default) so Float32 inputs with large offsets can accumulate in Float32 without catastrophic cancellation."
  - icon: fa-tags
    title: Weights, gaps, and labeled I/O
    text: "Supports per-element or separable per-axis weights (with frequency and reliability corrections) and skips non-finite observations per statistic, returning NaN for empty means/variances. Optional extensions read DimensionalData, NetCDF (NCDatasets), and Zarr arrays directly."
  - icon: fa-code
    title: Python package (Numba, Dask, Xarray)
    text: "Lives in python/ with blockwise_stats, rolling_stats, tiled_stats, merge_stats, and tree_reduce over Numba parallel kernels, plus lazy Dask task graphs, coordinate-preserving Xarray wrappers, Flox groupby reductions, Bottleneck NaN ops, and optional JAX/CuPy extras."
why_intro: "Concrete technical design choices documented in the Julia package."
why:
  - title: Shared reduction trees instead of repeated passes
    text: "A variance accumulator (n, mean, M2) merges without revisiting the input. Coarse tiles coarsen from finer ones, and arbitrary sizes compose from power-of-two doubling chains, using a greedy Steiner search scored against backend kernel_limits(backend, N)."
  - title: No summed-area tables in plans
    text: "Although unmerge is defined on invertible accumulators for callers, the planner never emits prefix-difference subtraction because subtracting accumulators causes cancellation in means, variances, and covariances."
  - title: Edge handling without fabricated padding
    text: "Four explicit edge policies (Truncate, Partial, Centered, Strict) govern remainders along each axis. Under Partial, clipped boundary windows keep their true observation counts and merge cleanly with full windows."
  - title: Allocation-free steady state and optional extensions
    text: "prepare builds a topological schedule with buffer reuse for peak-liveness memory; blockstats! runs with zero allocations per call after setup. OhMyThreads, KernelAbstractions, CUDA, DimensionalData, NCDatasets, Zarr, MPI, and Distributed are weak dependencies."
related:
  - structure-functions-jl
  - coarse-graining-energy-fluxes-jl
gallery:
  - src: /images/software/blockwise-statistical-reductions/plan.png
    title: "Shared reduction plan vs. separate passes"
    caption: "Computing mean/variance of u and covariance with w at tile sizes 6, 8, 12, 20, and 24: five passes over the fields (left) versus one shared plan with two passes and merges after inserting intermediate size 4 (right)."
    wide: true
  - src: /images/software/blockwise-statistical-reductions/cost.png
    title: "Runtime scaling with number of scales"
    caption: "Runtime normalized by a single streaming sum(x) for mean and variance on a 2048×2048 Float64 array across 1 to 6 requested scales (2, 4, 8, ...)."
  - src: /images/software/blockwise-statistical-reductions/windows.png
    title: "Unified window geometry"
    caption: "Tiles (6×6), strided overlapping windows (6×6, stride 3), explicit anchor positions (8×8), and anisotropic windows (12×4) represented by one Window type."
    wide: true
  - src: /images/software/blockwise-statistical-reductions/shift.png
    title: "Shifted Float32 accumulation"
    caption: "Relative error of 8×8 tile variances accumulated in Float32 versus offset/spread, comparing unshifted accumulation against global per-field shifting before accumulation."
---

### Julia (`julia/BlockwiseStatisticalReductions.jl/`)

```julia
using BlockwiseStatisticalReductions: BlockwiseStatisticalReductions as BSR

x = randn(4096, 4096)
r = BSR.blockstats(x, [2, 4, 8, 16, 32, 64]; stats = (BSR.Mean(), BSR.Var()))

r[(8, 8)].mean    # 512×512 array of tile means
r[(64, 64)].var   # 64×64 array of tile variances

# Fuse statistics across multiple fields in one pass
r_uv = BSR.blockstats((u = u, w = w), [8];
                      stats = (var_u = BSR.Var(:u), var_w = BSR.Var(:w), flux = BSR.Cov(:u, :w)))

# Strided overlapping windows and partial edge windows
r_s = BSR.blockstats(x, BSR.ScaleSet(BSR.Sizes([16]); placement = BSR.Stride(4));
                     stats = (BSR.Mean(), BSR.Var()), edge = BSR.Partial())
```

### Python (`python/`)

Install from the `python/` subdirectory with `pip install -e .` (or `pip install -e ".[dev]"`; optional extras `jax` and `gpu`).

```python
import numpy as np
import xarray as xr
from blockwise_statistical_reductions import blockwise_stats, xr_blockwise_stats

data = np.random.randn(100, 100)
res = blockwise_stats(data, block_size=(10, 10), stat="mean", strict=True)

da = xr.DataArray(data, dims=["x", "y"])
xr_res = xr_blockwise_stats(da, {"x": 10, "y": 10}, "mean", strict=True)
```

### Edge policies (Julia)

| Policy | Behavior on axis remainder |
|---|---|
| `Truncate()` | Keep only full windows; drop the remainder (default) |
| `Partial()` | Keep the clipped trailing window with its true observation count |
| `Centered()` | Keep only full windows, splitting the remainder evenly at both ends |
| `Strict()` | Error unless windows cover the axis exactly |

See the [documentation](https://jbphyswx.github.io/BlockwiseStatisticalReductions/dev/) for the Julia planner, numerics, accumulator extension interface, and partitioned MPI/Distributed execution.
