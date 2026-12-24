---
title: "ParameterEfficientFineTuning.jl"
category: "Machine Learning"
tagline: "Parameter-efficient fine-tuning adapters as plain Julia array maps, decoupled from models and optimizers."
excerpt: "Twelve PEFT adapters (four core plus eight low-rank adapters in the standalone LowRankAdaptation subpackage) mapping a flat parameter vector θ to additive updates on selected arrays."
collection: software
repo: "https://github.com/jbphyswx/ParameterEfficientFineTuning.jl"
docs: "https://jbphyswx.github.io/ParameterEfficientFineTuning.jl/"
install: 'Pkg.add(url="https://github.com/jbphyswx/ParameterEfficientFineTuning.jl")'
stats:
  - { value: "12", label: "adapters (4 core, 8 low-rank)" }
  - { value: "2 packages", label: "umbrella + standalone LowRankAdaptation" }
  - { value: "Array-only", label: "no model or optimizer coupling" }
  - { value: "v0.1.0", label: "stdlib deps: LinearAlgebra, Random" }
summary: "An adapter maps a flat trainable vector `θ` to additive updates for a caller-selected tuple or vector of model arrays. It stores no reference to the model and assumes no specific optimizer. Four adapters live in `ParameterEfficientFineTuning`; eight low-rank adapters live in the standalone `LowRankAdaptation/` subpackage, accessible through `PEFT.LowRankAdaptation`."
highlights:
  - icon: fa-layer-group
    title: Four core adapters
    text: "`Full` (free update to every entry, with optional segment names), `BitFit` (bias arrays only), `RandomSubspace` (frozen Gaussian projection `Pθ` with unit-norm columns), and `FourierFT` (sparse 2D Fourier spectrum inverted to weight space)."
  - icon: fa-compress-arrows-alt
    title: Eight low-rank adapters
    text: "In `LowRankAdaptation`: `LoRA`, `LoRAFA` (frozen `A`), `LoRAXS` (`r × r` matrix inside a frozen SVD basis), `PiSSA` (principal singular-direction init), `DoRA` (row-wise magnitude and direction), `VeRA` (shared frozen factors with per-matrix scaling vectors), `TiedLoRA` (shared factors with configurable `TiedLoRAComponents`), and `TinyLoRA` (group-shared vector over random `r × r` projections)."
  - icon: fa-sliders-h
    title: Scaling and initialization
    text: "`LowRankAdaptation` provides `StandardScaling()` (`α / r`) and `RankStabilizedScaling()` (`α / √r`), plus `KaimingUniformInit(a)` (PyTorch `fan_in` uniform rule, with `a = √5` for LoRA and `a = 0` for VeRA) and `GaussianInit(std)`."
  - icon: fa-crosshairs
    title: Explicit reference points
    text: "`reference_point(adapter, like)` returns `θ₀` where `apply!` reproduces `base` exactly. This point is nonzero for `LoRA` (random `A₀`, zero `B`), `DoRA` (base row norms), `PiSSA` (principal SVD factors), and `VeRA` (`d = d_init`)."
  - icon: fa-tags
    title: Named parameter segments
    text: "`segments(adapter)` returns `name => range` pairs covering `1:nparams(adapter)` in order (such as `:A` and `:B`, or `:m`, `:A`, `:B`), enabling per-segment learning rates or priors."
  - icon: fa-memory
    title: Workspaces and task sharing
    text: "`workspace(adapter, θ)` allocates scratch buffers once (or returns `nothing`). Because adapters hold only frozen factors and shapes, one adapter can be shared across concurrent tasks with separate output arrays and workspaces."
why:
  - title: Model- and optimizer-agnostic contract
    text: "Every adapter exposes `nparams`, `reference_point`, `segments`, `workspace`, `add_delta!`, and `apply!`. Passing a tuple generates unrolled per-element calls with concrete types; vectors iterate by index."
  - title: Standalone LowRankAdaptation subpackage
    text: "`LowRankAdaptation/` has its own `Project.toml` depending only on `LinearAlgebra` and `Random`. Its `Adapter` abstract type is distinct from `ParameterEfficientFineTuning.Adapter`, but the top-level `PEFT.*` interface functions forward low-rank adapters to it."
  - title: Strict shape checks and frozen randomness
    text: "Every call validates one-based indexing, array counts, array shapes, and `length(θ)` (throwing `DimensionMismatch` on mismatch). Random factors are drawn once at construction from `rng` (or `location_seed` for `FourierFT`) and remain fixed."
  - title: Non-aliasing apply! vs. additive add_delta!
    text: "`apply!` copies `base` into non-aliasing `out` before calling `add_delta!`, making repeated evaluations idempotent. `add_delta!` adds directly into an already-populated `out`. For `DoRA`, `PiSSA`, `LoRAXS`, and `TinyLoRA`, `base` must match the weights used at construction."
---

Select the frozen weight arrays to adapt, construct an adapter, obtain its reference point, and apply updates into caller-owned output buffers:

```julia
using ParameterEfficientFineTuning: ParameterEfficientFineTuning as PEFT
using Random: Random

rng  = Random.Xoshiro(1)
base = [randn(rng, 64, 32), randn(rng, 10, 64)]     # the frozen weights

# The low-rank adapters live in the LowRankAdaptation module, reachable through PEFT
LRA = PEFT.LowRankAdaptation
adapter = LRA.LoRA(base; rank = 4, alpha = 8,
                   scaling = LRA.StandardScaling(),
                   init = LRA.KaimingUniformInit(sqrt(5)), rng)

PEFT.nparams(adapter)                  # 680 trainable parameters, against 2688 weights
θ = PEFT.reference_point(adapter)      # the θ at which the adapter changes nothing

adapted = map(similar, base)               # buffers you own
ws = PEFT.workspace(adapter, θ)            # scratch buffers, created once
PEFT.apply!(adapted, adapter, base, θ, ws) # adapted == base at the reference point
```

Wrap `apply!` inside an objective function and optimize `θ` starting from `reference_point(adapter)`:

```julia
function loss(θ)
    PEFT.apply!(adapted, adapter, base, θ, ws)
    return my_model_loss(adapted)      # your code: run the model with the adapted arrays
end
```

### Adapters

Parameter counts are per `n_out × n_in` matrix with rank `r` unless noted. All matrices are stored column-major inside `θ`.

| Package | Adapter | What is trained | Parameters | `θ₀` (reference point) |
|---|---|---|---|---|
| Core | `Full` | every entry of every array | `n_out·n_in` | `0` |
| Core | `BitFit` | bias arrays only | length of each bias | `0` |
| Core | `RandomSubspace` | coefficients in frozen random subspace | `dim` total | `0` |
| Core | `FourierFT` | sparse 2D Fourier coefficients | `n_frequency` | `0` |
| `LowRankAdaptation` | `LoRA` | low-rank factors `A`, `B` | `r(n_out + n_in)` | `A = A₀`, `B = 0` |
| `LowRankAdaptation` | `LoRAFA` | `B` only, `A` frozen | `r·n_out` | `0` |
| `LowRankAdaptation` | `LoRAXS` | `r × r` matrix `R` in frozen SVD basis | `r²` | `0` |
| `LowRankAdaptation` | `PiSSA` | `A`, `B` initialized from principal SVD | `r(n_out + n_in)` | `(A₀, B₀)` |
| `LowRankAdaptation` | `DoRA` | row magnitudes `m` plus `A`, `B` | `n_out + r(n_out + n_in)` | `m = ‖W₀‖_row`, `A = A₀`, `B = 0` |
| `LowRankAdaptation` | `VeRA` | scaling vectors `b`, `d` over shared frozen factors | `n_out + r` | `b = 0`, `d = d_init` |
| `LowRankAdaptation` | `TiedLoRA` | subset of shared `(A, B)` and per-matrix `(u, v)` | depends on `trainable` | `v = 0` or `B = 0` per config |
| `LowRankAdaptation` | `TinyLoRA` | vector `v` shared per group of matrices | `u` per group | `0` |

Notes on specific adapters:

- `DoRA` computes row norms over each output row of `W₀` and requires every row of every base matrix to have nonzero norm.
- `TiedLoRA` requires all matrices to share the same shape, and rejects `TiedLoRAComponents` settings that train neither `B` nor `v` (where `ΔW ≠ 0` at initialization) or that train nothing.
- `TinyLoRA` takes a `groups` partition of weight indices; every weight must appear in exactly one group.
- `LowRankAdaptation` defines its own `Adapter` abstract type, so `LoRA(...) isa PEFT.Adapter` is `false`, though `PEFT.nparams`, `PEFT.reference_point`, `PEFT.segments`, `PEFT.workspace`, `PEFT.add_delta!`, and `PEFT.apply!` work on both.

Public names in both modules are declared `public` and not exported. See the package repository's `docs/src/guide.md` and `docs/src/adapters.md` for full parameterizations, `θ` layouts, and paper references.
