---
title: "MOSAiC_AYiL"
category: "Atmosphere & Climate"
tagline: "Pipeline scripts, DALES source fork, Python Zarr converter, and the MOSAiCAYiL.jl Julia package for working with and regenerating the Schnierstein et al. (2024) MOSAiC A Year in LES ensemble."
excerpt: "Reproduces 3D DALES runs for the 190-day MOSAiC AYiL Arctic LES archive and provides MOSAiCAYiL.jl for reading profiles, forcings, and MPI-tiled fielddumps."
collection: software
repo: "https://github.com/jbphyswx/MOSAiC_AYiL"
doi: "https://doi.org/10.1029/2024MS004296"
hero_image: /images/software/mosaic-ayil/catalog.png
hero_alt: "Inversion height, cloud top, and scm_in vertical level count across the 190-day MOSAiC AYiL catalog"
hero_caption: "Inversion height, cloud top (top), and scm_in full-level count (bottom) across all 190 AYiL days from committed lookup tables, with no archive file opened."
stats:
  - { value: "190 days", label: "Arctic DALES runs, Oct 2019 to Sep 2020" }
  - { value: "287 faces", label: "10 m below 1220 m, 11.95 km top" }
  - { value: "4 extensions", label: "Zarr, ClimaAtmos, Distributed, OhMyThreads" }
  - { value: "v0.1.0", label: "Julia 1.11+ (MOSAiCAYiL.jl)" }
summary: "Zenodo record 10.5281/zenodo.10491362 publishes profile-averaged DALES outputs for 190 days along the MOSAiC drift; obtaining full 3D horizontal fields requires rerunning DALES with the archived inputs. This repository contains the build, local, and Slurm reproduction scripts, a Python Zarr v3 converter, and the `MOSAiCAYiL.jl` Julia package (in `lib/julia/MOSAiCAYiL.jl`) for reading the archive and 3D `fielddump` tiles."
highlights:
  - icon: fa-table
    title: Zero-I/O per-day facts
    text: "Committed tables in `MOSAiCAYiL.jl` provide latitude, longitude, skin temperatures, sea-ice fraction, CCN, `scm_in` level count (3037 to 3042), inversion height, and cloud top by date without downloading the archive."
  - icon: fa-file-archive
    title: Unified archive reader
    text: "`read_variable` reads variables across `scm_in`, `profiles.001.nc`, `tmser.001.nc`, `mphysprofiles.001.nc`, and `samptend.001.nc`, mapping SB3 names (such as `sv008` to `q_cloud_ice`) and correcting mislabelled units and record offsets."
  - icon: fa-cubes
    title: Lazy 3D MPI-tile access
    text: "`open_fielddump` reads metadata only and stitches `fielddump.III.JJJ.NNN.nc` tiles on demand while keeping Arakawa-C staggering (`u` on `xm`, `v` on `ym`, `w` on `zm`). Tile handles stay open for repeated slicing."
  - icon: fa-database
    title: Zarr v3 conversion in Julia or Python
    text: "Both `lib/python/` (`mosaic_ayil.convert`) and the `Zarr` extension of `MOSAiCAYiL.jl` (`write_zarr`, `open_zarr`) write Zarr v3 stores with Blosc zstd compression and explicit chunk shapes."
  - icon: fa-thermometer-half
    title: DALES thermodynamics and surface layer
    text: "`DefaultThermodynamicsBackend` transcribes `modglobal.f90` constants and keeps Murphy-Koop (interior) separate from Tetens/Murray (surface) saturation. Also reproduces the Grachev et al. (2007) arctic surface-layer solve."
  - icon: fa-sliders-h
    title: Local, Slurm, and ClimaAtmos workflows
    text: "Shell scripts handle Zenodo input fetching, DALES compilation, local runs, and chunked Slurm job arrays. Loading `ClimaAtmos` adds `ClimaAtmosMOSAiCAYiLForcing`, `ClimaAtmosMOSAiCAYiLSetup`, and grid helpers."
why_intro: "Key design decisions documented in the repository and `MOSAiCAYiL.jl/docs/src/archive.md`."
why:
  - title: Fortran source as authority, discrepancies recorded
    text: "Where Schnierstein et al. (2024), the Zenodo namelists, and the AYiL DALES Fortran source disagree (such as 10800 s paper runtime vs 7200 s published Zenodo output, 55 μm vs 60 μm initial ice diameter, and inversion definitions), the package implements the Fortran that wrote the archive and stores both values."
  - title: Archive unit and attribute corrections
    text: "Under `translate_units = true`, `read_variable` multiplies SB3 number scalars by air density (`kg^-1` to `m^-3`), fixes `precep_*` (`kg/m2` label vs mixing ratio times fall speed) and `dth*` (`K/kg/s` vs `K/s`) units, and aligns the 23 `modbulkmicrostat3` variables written one record late."
  - title: Lazy artifact download with fallback
    text: "Archive day directories are configured as a lazy Julia artifact defaulting to the GitHub data release tarball, with verified fallback to the original Zenodo ZIP."
  - title: On-demand tile stitching without transposing
    text: "A 3D day is 320 x 320 x 200 x 4 in Float32 (6.2 GB across 19 variables). `open_fielddump` reads only the MPI tiles intersecting each index request, and Zarr v3 stores preserve axis names and staggering."
related:
  - socrates-single-column-forcings-jl
  - morrison-milbrandt-2015-jl
gallery:
  - src: /images/software/mosaic-ayil/vertical_grid.png
    title: "The DALES vertical grid"
    caption: "The 287 stored faces shared by all 190 days: uniform 10 m spacing below 1220 m, a geometric stretch, and uniform ~185 m spacing above 7139 m to 11949.301 m."
  - src: /images/software/mosaic-ayil/saturation.png
    title: "Saturation vapor pressure formulations"
    caption: "Murphy-Koop (used in the DALES interior) and Tetens/Murray (used in modsurface.f90), which agree within ~0.1% near 273 K and diverge by 4.3% at 220 K."
---

### Reading the archive with `MOSAiCAYiL.jl`

The Julia package lives in `lib/julia/MOSAiCAYiL.jl` (Julia 1.11+):

```bash
cd lib/julia/MOSAiCAYiL.jl
julia --project=. -e 'using Pkg; Pkg.instantiate(); using MOSAiCAYiL'
```

```julia
using MOSAiCAYiL: MOSAiCAYiL as MA

c = MA.case("20200503")
MA.latitude(c), MA.inversion_height(c), MA.scm_in_levels(c)  # table lookups, no I/O
MA.read_variable("sv008", "20200503")                        # q_cloud_ice, corrected units
MA.testbed_forcing(c)                                        # ascending ERA5 forcing

# Lazy slice over 3D MPI-tiled fielddump output
MA.open_fielddump("path/to/run") do fd
    fd.dims["v"]                       # ("xt", "ym", "zt", "time")
    level = fd.vars["thl"][:, :, 100, 1]
end
```

### Reproducing DALES runs and converting to Zarr

```bash
./scripts/reproduce.sh                 # check deps, build dales4, smoke test
./scripts/run_local.sh 20200720        # run one day locally (trestart = -1)
./scripts/slurm_submit.sh --pending    # submit chunked Slurm job arrays
./scripts/convert_to_zarr.sh runs/20200720
```

### Repository layout

| Path | Role |
|---|---|
| `scripts/` | Build, input fetch, local run, Slurm chunked submission, Zarr conversion |
| `MOSAiC_AYiL/` | AYiL DALES source and CMake bootstrap files |
| `ayil_config_input_results/YYYYMMDD/` | Tracked `namoptions`; Zenodo artifacts downloaded on first run |
| `lib/python/` | Python `xarray`/`zarr` converter (`mosaic_ayil.convert`) |
| `lib/julia/MOSAiCAYiL.jl/` | Julia package for archive reading, 3D fielddumps, Zarr v3, thermodynamics, and ClimaAtmos extension |

### References

- Schnierstein, N., et al. (2024). *JAMES*. [doi:10.1029/2024MS004296](https://doi.org/10.1029/2024MS004296)
- Published dataset (profile-averaged outputs and inputs): [doi:10.5281/zenodo.10491362](https://doi.org/10.5281/zenodo.10491362)
