---
title: "SwirlLMCloudBench.jl"
category: "Atmosphere & Climate"
tagline: "Julia bindings, catalog, thermodynamics, and ClimaAtmos forcing helpers for the Swirl-LM CloudBench LES ensemble."
excerpt: "Catalog, download cache, lazy remote Zarr access, LES water thermodynamics, and optional ClimaAtmos single-column forcing for Swirl-LM CloudBench."
collection: software
repo: "https://github.com/jbphyswx/SwirlLMCloudBench.jl"
install: 'Pkg.add(url="https://github.com/jbphyswx/SwirlLMCloudBench.jl")'
stats:
  - { value: "10,000", label: "cases (500 sites, 4 months, 5 experiments)" }
  - { value: "204 TB", label: "remote Zarr output streamed lazily" }
  - { value: "4 extensions", label: "ClimaAtmos, Thermodynamics, OhMyThreads, Distributed" }
  - { value: "v0.1.0", label: "Julia 1.11+" }
summary: "SwirlLMCloudBench.jl wraps the public Swirl-LM CloudBench large-eddy simulation archive (associated with doi:10.1126/sciadv.aec8488). It handles case indexing, bucket URL construction, local Scratch-backed downloads for soundings and parameter JSON files, lazy HTTPS access to remote Zarr stores, the LES water thermodynamics, and optional extensions for ClimaAtmos single-column runs."
highlights:
  - icon: fa-list
    title: Catalog and selection
    text: "Indexes 500 sites (`0:499`), 4 months (`1, 4, 7, 10`), and 5 experiments with `CloudBenchInstance` keys and lazy `CloudBenchSelection` iterators. No network call occurs until a case is opened or downloaded."
  - icon: fa-download
    title: Raw downloads and offline artifact
    text: "Downloads `sounding.csv` and `parameters.json` into `[root]/[site_id]/[month]/[experiment]/` under a Scratch.jl cache or `SWIRL_LM_CLOUDBENCH_RAW_ROOT`. Soundings and parameters for all 10,000 cases are also packaged as a lazy artifact (`Simulation.bundled_sounding`)."
  - icon: fa-cloud
    title: Lazy remote and local Zarr
    text: "Opens `data.zarr` over HTTPS via Zarr.jl (`open_zarr`) so metadata loads immediately and array reads happen on indexing. `open_zarr_local` opens an existing bucket-structured local mirror. Full Zarr mirroring via `download_cloudbench_raw!` is not implemented."
  - icon: fa-thermometer-half
    title: Swirl-LM water thermodynamics
    text: "Ships `SWIRL_LM_CONSTANTS`, `SWIRL_LM_CLOUDBENCH_WATER_PARAMETERS`, and `DefaultThermodynamicsBackend` implementing Swirl-LM's `water.py` (saturation vapor pressure, density-based `q_vap_saturation`, 233 K to 273.15 K liquid-fraction ramp, `liquid_ice_pottemp`, `saturation_adjust_pθq`), plus `split_q_c`."
  - icon: fa-cogs
    title: ClimaAtmos forcing extension
    text: "When `ClimaAtmos` is loaded, builds `ClimaAtmosSwirlLMCloudBenchForcing` and `ClimaAtmosSwirlLMCloudBenchSetup` using ClimaAtmos's GCM-driven (Shen et al. 2022) advection, subsidence, and nudging kernels, with NetCDF read/write and parameter override helpers."
  - icon: fa-microchip
    title: Optional parallelism and backend extensions
    text: "Loads `Thermodynamics` to accept `ThermodynamicsParameters` as a thermodynamics backend, `OhMyThreads` for `cloudbench_tmap`, and `Distributed` for `cloudbench_pmap_download_raw!`."
why_intro: "Design choices documented in the repository:"
why:
  - title: Streaming instead of bulk mirroring
    text: "All 10,000 `data.zarr` stores total 204 TB, so `CloudBenchSimulation` defaults to `RemoteCloudBenchZarrOutput()` and streams arrays on demand via Zarr.jl while caching only small sounding and parameter files locally."
  - title: Explicit cache precedence
    text: "An explicit `root=` keyword overrides `SWIRL_LM_CLOUDBENCH_RAW_ROOT`, which overrides the Scratch.jl depot directory (`Config.raw_download_root()`)."
  - title: Concrete metadata and output types
    text: "`CloudBenchInstance` stores an `isbitstype` `UInt8` enum for the experiment key. `CloudBenchSimulation` parameterizes metadata (`CloudBenchMetadata{P,S}`) and output backend separately (remote Zarr vs local mirror)."
  - title: Optional dependencies via package extensions
    text: "Core dependencies cover HTTP, CSV/JSON/NetCDF/Zarr I/O, and Scratch. Heavy packages (`ClimaAtmos`, `Thermodynamics`, `OhMyThreads`, `Distributed`) are weak dependencies loaded only when requested."
related:
  - ml-condensate-distributions
  - socrates-single-column-forcings-jl
  - morrison-milbrandt-2015-jl
  - mosaic-ayil
---

Pick a case, inspect its URLs, download the sounding and parameters, and open the remote Zarr store lazily:

```julia
using SwirlLMCloudBench: SwirlLMCloudBench, Catalog, Simulation as S

sim = S.CloudBenchSimulation(0, 1, :amip)   # site 0, January, amip (remote Zarr default)
S.cloudbench_zarr_url(sim)

# Download sounding.csv and parameters.json to Scratch (or SWIRL_LM_CLOUDBENCH_RAW_ROOT)
dir = S.download_cloudbench_raw!(sim)
loaded = S.load_cloudbench_simulation(S.CloudBenchInstance(0, 1, :amip); download=true)

# Stream data.zarr lazily over HTTPS
zg = S.open_zarr(sim)
```

Evaluate Swirl-LM's water thermodynamics and split condensed water `q_c` using the LES liquid-fraction ramp:

```julia
b = SwirlLMCloudBench.DefaultThermodynamicsBackend()
es = SwirlLMCloudBench.saturation_vapor_pressure_liq(b, 288.0)       # Pa
qs = SwirlLMCloudBench.q_vap_saturation(b, 288.0, 1.2)               # T [K], ρ [kg/m³]
q_liq, q_ice = SwirlLMCloudBench.split_q_c(q_c, T)
```

### Submodules

| Submodule | Role |
|---|---|
| `Catalog` | Case range `0:499`, months `(1, 4, 7, 10)`, `CloudBenchExperiment` enum, GCS path segments |
| `Paths` | `package_root`, `default_data_root`, `default_cache_root` |
| `Config` | `ENV`-backed `data_root()`, `cache_root()`, `raw_download_root()` |
| `CaseDirs` | `resolved_case_dir` for the bucket directory layout |
| `Simulation` | Instances, simulations, URLs, raw downloads, Zarr, soundings, NetCDF helpers, `CloudBenchSelection` |

The main module exports only those five submodules; import simulation functions with `using SwirlLMCloudBench: Simulation as S` or qualified names.
