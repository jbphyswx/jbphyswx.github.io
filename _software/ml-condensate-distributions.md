---
title: "MLCondensateDistributions"
category: "Machine Learning"
tagline: "Julia and Python monorepo for learning subgrid condensate distributions from high-resolution data and comparing them against parameterizations."
excerpt: "Source-agnostic Julia reduction/storage pipeline and PyTorch pointwise condensate-closure trainer for subgrid cloud distributions."
collection: software
repo: "https://github.com/jbphyswx/MLCondensateDistributions"
stats:
  - { value: "Julia + Python", label: "monorepo (core packages v0.1.0)" }
  - { value: "1 / 4", label: "data-source adapters implemented" }
  - { value: "Julia 1.11+", label: "Python >=3.11 (PyTorch)" }
  - { value: "In progress", label: "SwirlLM POC runs end to end" }
summary: "MLCondensateDistributions separates dataset reading, blockwise moment reduction, Parquet storage, and neural-network closure training. The core Julia package defines the moment vocabulary, schema, reduction interface, Parquet store, and reference closures with no data-source dependencies. The core Python package trains bounded pointwise PyTorch MLPs on those tables. Current status: the core pipeline and `experiments/SwirlLMCloudBench/proof_of_concept` run against a local mirror; `SwirlLMCloudBench` has an adapter, while `MOSAiCAYiL`, `SOCRATES`, and `EarthCARE` have directories and READMEs only."
highlights:
  - icon: fa-sitemap
    title: Source-agnostic core
    text: "Data sources live under `data/sources/<Source>/` and translate native names, units, and axis orders into the core vocabulary. Quantities a source cannot supply remain absent rather than being substituted."
  - icon: fa-cubes
    title: Single-pass blockwise reductions
    text: "Delegates statistical reductions to `BlockwiseStatisticalReductions.jl`, which produces mergeable statistics over multiple window sizes in one planned pass."
  - icon: fa-database
    title: Stamped Parquet store
    text: "`Store` writes `<root>/processed/<source>/<product>/<partition>/{data.parquet,manifest.toml}` and stamps schema version, moment convention, sample-set definitions, and reduction request in Parquet metadata. Unstamped or unrecognized files are refused on read."
  - icon: fa-brain
    title: Pointwise PyTorch training
    text: "The Python package (`lib/python/`) provides `CondensateMLP` and `MaskedCondensateMLP` with outputs bounded by target kind (`fraction`, `spread`, or `correlation`), `fit`, `evaluate`, and `split_by_case`."
  - icon: fa-balance-scale
    title: Sample-count-aware likelihoods
    text: "`objective.py` uses an exact binomial likelihood for `fraction` targets and a Gaussian likelihood whose observation variance is read from the observation for `spread` and `correlation` targets. Missing entries (`valid[i, j] == False`) are skipped instead of imputed."
  - icon: fa-layer-group
    title: Optional Julia extensions
    text: "Weak dependencies load `Lux` for Julia-side networks and training, `CairoMakie` for diagnostic plots, `OhMyThreads` for threaded fan-out, and `Distributed` for multi-process fan-out."
why_intro: "Structural choices documented in the repository:"
why:
  - title: No default data root
    text: "`Depot` requires an explicit root, the `MLCD_DATA_ROOT` environment variable, or a config file's `data_root` key, and errors otherwise so repository checkouts remain decoupled from generated data."
  - title: Hard schema validation on read
    text: "Parquet metadata stamps identify the producing schema version and moment convention; files without a recognized stamp are rejected rather than read silently (legacy 36-column tables in `data/sources/SwirlLMCloudBench/data/tabular/` are flagged accordingly)."
  - title: One statistical reduction path
    text: "All block moments go through `BlockwiseStatisticalReductions.jl` with no duplicate reduction implementation."
  - title: Field vs table source interfaces
    text: "Field sources (SwirlLM CloudBench, MOSAiC-AYiL, EarthCARE) serve resolved arrays through `load_slab!` for reduction at requested window sizes; table sources (SOCRATES) serve pre-reduced rows through `read_table` at their native averaging scale."
related:
  - blockwise-statistical-reductions
  - swirllm-cloud-bench-jl
  - mosaic-ayil
---

This is a monorepo with core Julia (`lib/julia/MLCondensateDistributions.jl/`) and Python (`lib/python/`) packages, plus per-source adapter directories under `data/sources/` and experiment scripts under `experiments/`. There is no single top-level package registry install command.

### Python training quick start

From `lib/python/`:

```python
from MLCondensateDistributions import fit, evaluate

result = fit(X, Y, valid, kinds, counts, hidden=(32, 32), epochs=150, batchsize=2048)
scores = evaluate(result["model"], result["plan"], X_test, Y_test, valid_test, counts_test)
```

`X` has shape `(features, rows)` and `Y` has shape `(targets, rows)`. Each entry of `kinds` is `"fraction"`, `"spread"`, or `"correlation"`. `valid[i, j]` marks whether row `j` provides target `i`, and `counts[j]` supplies the sample count weighting that row's likelihood.

### Data sources

| Source | Data | Rank | Kind | Adapter |
|---|---|---|---|---|
| `SwirlLMCloudBench` | SwirlLM CloudBench LES, remote Zarr on GCS | 4-D `(t, x, y, z)` | field | yes |
| `MOSAiCAYiL` | MOSAiC-AYiL DALES fielddumps (NetCDF, Zarr v3) | 4-D `(time, z, y, x)` | field | no |
| `SOCRATES` | SAM LES `stat` profiles | 2-D `(time, z)` | table | no |
| `EarthCARE` | EarthCARE ACM-CLP / ACM-CAP retrievals | 2-D `(along_track, vertical)` | field | no |
