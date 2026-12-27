# Exact 2D top-hat CellCentre vs CellOverlap demo compiled to WasmGC.
# Disk-box overlap math matches CoarseGrainingEnergyFluxes.jl/src/Geometry.jl.

# ---------------------------------------------------------------------------
# Exact analytic circle ∩ rectangle fraction (from CGEF Geometry.jl)
# ---------------------------------------------------------------------------
@inline sector_area2(px::Float64, py::Float64, qx::Float64, qy::Float64, r2::Float64) =
    r2 * atan(px * qy - py * qx, px * qx + py * qy)

@inline function edge_disk_area2(ax::Float64, ay::Float64, bx::Float64, by::Float64,
                                 cross_ab::Float64, r2::Float64)::Float64
    ca = muladd(ax, ax, ay * ay) - r2
    cb = muladd(bx, bx, by * by) - r2
    if (ca <= 0.0) & (cb <= 0.0)
        return cross_ab
    end
    dx = bx - ax
    dy = by - ay
    a = muladd(dx, dx, dy * dy)
    iszero(a) && return 0.0
    h = muladd(ax, dx, ay * dy)
    d4 = muladd(h, h, -a * ca)
    if d4 <= 0.0 || (ca > 0.0 && cb > 0.0 && (h >= 0.0 || -h >= a))
        return sector_area2(ax, ay, bx, by, r2)
    end
    s = sqrt(d4)
    inv_a = inv(a)
    t1 = (-h - s) * inv_a
    t2 = (-h + s) * inv_a
    t_lo = clamp(t1, 0.0, 1.0)
    t_hi = clamp(t2, 0.0, 1.0)
    area2 = (t_hi - t_lo) * cross_ab
    if t1 > 0.0
        p1x = muladd(t_lo, dx, ax)
        p1y = muladd(t_lo, dy, ay)
        area2 += sector_area2(ax, ay, p1x, p1y, r2)
    end
    if t2 < 1.0
        p2x = muladd(t_hi, dx, ax)
        p2y = muladd(t_hi, dy, ay)
        area2 += sector_area2(p2x, p2y, bx, by, r2)
    end
    return area2
end

@inline function cell_disk_fraction(ix::Int, iy::Int, r::Float64)::Float64
    r <= 0.0 && return 0.0
    x1 = Float64(ix) - 0.5
    x2 = Float64(ix) + 0.5
    y1 = Float64(iy) - 0.5
    y2 = Float64(iy) + 0.5
    r2 = r * r
    max_r2 = max(x1 * x1, x2 * x2) + max(y1 * y1, y2 * y2)
    max_r2 <= r2 && return 1.0
    min_x = clamp(0.0, x1, x2)
    min_y = clamp(0.0, y1, y2)
    (min_x * min_x + min_y * min_y >= r2) && return 0.0
    # 4 CCW vertices of unit cell centered at (ix, iy)
    a2 = edge_disk_area2(x1, y1, x2, y1, x1 * y1 - y1 * x2, r2) +
         edge_disk_area2(x2, y1, x2, y2, x2 * y2 - y1 * x2, r2) +
         edge_disk_area2(x2, y2, x1, y2, x2 * y2 - y2 * x1, r2) +
         edge_disk_area2(x1, y2, x1, y1, x1 * y1 - y2 * x1, r2)
    return clamp(abs(a2) * 0.5, 0.0, 1.0)
end

@inline function cell_centre_weight(ix::Int, iy::Int, r::Float64)::Float64
    return (Float64(ix * ix + iy * iy) <= r * r) ? 1.0 : 0.0
end

# ---------------------------------------------------------------------------
# Pure-Julia J₁(x) for continuous disk transfer function Ĝ(|k|) = 2 J₁(|k|ℓ/2)/(|k|ℓ/2)
# ---------------------------------------------------------------------------
function besselj1_pure(x::Float64)::Float64
    ax = abs(x)
    if ax < 8.0
        # Convergent power series (exact to Float64 precision for |x| < 8)
        half = 0.5 * ax
        h2 = half * half
        term = half
        s = term
        for k in 1:40
            term *= -h2 / (Float64(k) * Float64(k + 1))
            s += term
            abs(term) <= 1e-16 * abs(s) && break
        end
        return x < 0.0 ? -s : s
    else
        # Standard Hankel asymptotic expansion (error < 1e-10 for |x| >= 8)
        z = 8.0 / ax
        y = z * z
        xx = ax - 2.356194491
        p = 1.0 + y * (0.183105e-2 + y * (-0.3516396496e-4 + y * (0.2457520174e-5 - 0.240337019e-6 * y)))
        q = 0.04687499995 + y * (-0.2002690873e-3 + y * (0.8449199096e-5 + y * (-0.88228987e-6 + 0.105787412e-6 * y)))
        ans = sqrt(0.636619772 / ax) * (cos(xx) * p - z * sin(xx) * q)
        return x < 0.0 ? -ans : ans
    end
end

@inline jinc(x::Float64)::Float64 = x == 0.0 ? 1.0 : 2.0 * besselj1_pure(x) / x

# ---------------------------------------------------------------------------
# Precomputed isotropic power-law spectrum (equivalent to N = 128 periodic field)
# ---------------------------------------------------------------------------
const N_GRID = 128
const HALF_M = 32          # modes -32..32 cover 2 <= n <= 32 cleanly
const WIN_R = 8            # 17×17 window covers up to ℓ = 15Δ cleanly
const WIN_S = 2 * WIN_R + 1
const NSCALES = 81         # ℓ/Δ = 2.0 .. 12.0 in steps of 0.125
const S_MIN = 2.0
const S_MAX = 12.0

# State arrays serialized into the Wasm module
const W_CENTRE  = zeros(Float64, WIN_S * WIN_S)
const W_OVERLAP = zeros(Float64, WIN_S * WIN_S)

# Precomputed unique radial mode pairs (kx, ky, power_norm) for fast Parseval sum
# Using 4-fold symmetry (kx >= 0, ky >= 0): weight 1 if (0,0), 2 on axis, 4 off axis.
function build_modes(p_exp::Float64)
    # 1D energy spectrum E(k) ∝ k^(p_exp) corresponds to 2D modal power ∝ k^(p_exp - 1)
    # Default slope = -5/3 => 2D power ∝ k^(-8/3); matches CGEF's powerlaw_flow(-7/3 => k^(-4/3))
    kxs = Float64[]
    kys = Float64[]
    pw  = Float64[]
    tot = 0.0
    for j in 0:HALF_M, i in 0:HALF_M
        n = hypot(Float64(i), Float64(j))
        (n < 2.0 || n > Float64(HALF_M)) && continue
        mult = (i == 0 ? 1.0 : 2.0) * (j == 0 ? 1.0 : 2.0)
        p = mult * (n ^ (p_exp - 1.0))
        push!(kxs, 2.0 * pi * Float64(i) / Float64(N_GRID))
        push!(kys, 2.0 * pi * Float64(j) / Float64(N_GRID))
        push!(pw, p)
        tot += p
    end
    # Normalize total field energy ½⟨|u|²⟩ = 1.0
    inv_t = 1.0 / tot
    for m in eachindex(pw)
        pw[m] *= inv_t
    end
    return kxs, kys, pw
end

const KXS_INIT, KYS_INIT, PW_INIT = build_modes(-5.0 / 3.0)
const N_MODES = length(KXS_INIT)
const KXS = copy(KXS_INIT)
const KYS = copy(KYS_INIT)
const PW  = copy(PW_INIT)

# Buffers for the scale sweep (pre-allocated at compile time)
const SCALES = [S_MIN + (S_MAX - S_MIN) * Float64(i - 1) / Float64(NSCALES - 1) for i in 1:NSCALES]
const E_CENTRE  = zeros(Float64, NSCALES)
const E_OVERLAP = zeros(Float64, NSCALES)
const E_DISK    = zeros(Float64, NSCALES)
const D_CENTRE  = zeros(Float64, NSCALES)
const D_OVERLAP = zeros(Float64, NSCALES)
const D_DISK    = zeros(Float64, NSCALES)

# Scratch buffers for separable cosine-table DFT of symmetric 2D weights
const COSX = zeros(Float64, WIN_R + 1)
const COSY = zeros(Float64, WIN_R + 1)
const Q_CENTRE  = zeros(Float64, (WIN_R + 1) * (WIN_R + 1))
const Q_OVERLAP = zeros(Float64, (WIN_R + 1) * (WIN_R + 1))

@inline qidx(i::Int, j::Int) = j * (WIN_R + 1) + i + 1

function fill_weights(ell::Float64)
    r = 0.5 * ell
    sc = 0.0
    so = 0.0
    for iy in -WIN_R:WIN_R, ix in -WIN_R:WIN_R
        idx = (iy + WIN_R) * WIN_S + (ix + WIN_R) + 1
        wc = cell_centre_weight(ix, iy, r)
        wo = cell_disk_fraction(ix, iy, r)
        W_CENTRE[idx] = wc
        W_OVERLAP[idx] = wo
        sc += wc
        so += wo
    end
    # Store normalized quadrant weights with axis multiplicity for exact symmetric cosine sum
    invc = sc > 0.0 ? 1.0 / sc : 0.0
    invo = so > 0.0 ? 1.0 / so : 0.0
    for j in 0:WIN_R, i in 0:WIN_R
        idx = (j + WIN_R) * WIN_S + (i + WIN_R) + 1
        mult = (i == 0 ? 1.0 : 2.0) * (j == 0 ? 1.0 : 2.0)
        Q_CENTRE[qidx(i, j)]  = mult * W_CENTRE[idx]  * invc
        Q_OVERLAP[qidx(i, j)] = mult * W_OVERLAP[idx] * invo
    end
    return sc, so
end

# Exact Parseval energy of filtered periodic field for current quadrant weights
function parseval_energies(ell::Float64)
    r = 0.5 * ell
    ec = 0.0
    eo = 0.0
    ed = 0.0
    @inbounds for m in 1:N_MODES
        kx = KXS[m]
        ky = KYS[m]
        p  = PW[m]
        # Build cos(i*kx), cos(j*ky) once per mode
        for i in 0:WIN_R
            COSX[i + 1] = cos(Float64(i) * kx)
            COSY[i + 1] = cos(Float64(i) * ky)
        end
        gc = 0.0
        go = 0.0
        for j in 0:WIN_R
            cy = COSY[j + 1]
            base = j * (WIN_R + 1)
            for i in 0:WIN_R
                cxy = COSX[i + 1] * cy
                gc += Q_CENTRE[base + i + 1]  * cxy
                go += Q_OVERLAP[base + i + 1] * cxy
            end
        end
        gd = jinc(hypot(kx, ky) * r)
        ec += p * gc * gc
        eo += p * go * go
        ed += p * gd * gd
    end
    return ec, eo, ed
end

# Finite-difference spectral density dE/dkℓ (matching CGEF's spectral_density, kℓ = N_GRID / ℓ)
function fill_density!(dst::Vector{Float64}, E::Vector{Float64})
    n = length(E)
    @inbounds for i in 1:n
        if i == 1
            kl0 = Float64(N_GRID) / SCALES[1]
            kl1 = Float64(N_GRID) / SCALES[2]
            dst[i] = (E[2] - E[1]) / (kl1 - kl0)
        elseif i == n
            kl0 = Float64(N_GRID) / SCALES[n - 1]
            kl1 = Float64(N_GRID) / SCALES[n]
            dst[i] = (E[n] - E[n - 1]) / (kl1 - kl0)
        else
            kl0 = Float64(N_GRID) / SCALES[i - 1]
            kl1 = Float64(N_GRID) / SCALES[i + 1]
            dst[i] = (E[i + 1] - E[i - 1]) / (kl1 - kl0)
        end
    end
    return nothing
end

# ---------------------------------------------------------------------------
# Exported Wasm entry points
# ---------------------------------------------------------------------------
const LAST_AREA_C = Ref(0.0)
const LAST_AREA_O = Ref(0.0)
const LAST_EC = Ref(0.0)
const LAST_EO = Ref(0.0)
const LAST_ED = Ref(0.0)

function set_slope(p_exp::Float64)::Int32
    tot = 0.0
    @inbounds for m in 1:N_MODES
        i = round(Int, KXS[m] * Float64(N_GRID) / (2.0 * pi))
        j = round(Int, KYS[m] * Float64(N_GRID) / (2.0 * pi))
        n = hypot(Float64(i), Float64(j))
        mult = (i == 0 ? 1.0 : 2.0) * (j == 0 ? 1.0 : 2.0)
        p = mult * (n ^ (p_exp - 1.0))
        PW[m] = p
        tot += p
    end
    inv_t = 1.0 / tot
    @inbounds for m in 1:N_MODES
        PW[m] *= inv_t
    end
    return Int32(N_MODES)
end

function run_sweep()::Int32
    @inbounds for s in 1:NSCALES
        ell = SCALES[s]
        fill_weights(ell)
        ec, eo, ed = parseval_energies(ell)
        E_CENTRE[s]  = ec
        E_OVERLAP[s] = eo
        E_DISK[s]    = ed
    end
    fill_density!(D_CENTRE, E_CENTRE)
    fill_density!(D_OVERLAP, E_OVERLAP)
    fill_density!(D_DISK, E_DISK)
    return Int32(NSCALES)
end

function set_scale(ell::Float64)::Int32
    sc, so = fill_weights(ell)
    ec, eo, ed = parseval_energies(ell)
    LAST_AREA_C[] = sc
    LAST_AREA_O[] = so
    LAST_EC[] = ec
    LAST_EO[] = eo
    LAST_ED[] = ed
    return Int32(WIN_S)
end

weight_centre(i::Int32, j::Int32)::Float64  = W_CENTRE[(Int(j) - 1) * WIN_S + Int(i)]
weight_overlap(i::Int32, j::Int32)::Float64 = W_OVERLAP[(Int(j) - 1) * WIN_S + Int(i)]
get_last_area_c()::Float64 = LAST_AREA_C[]
get_last_area_o()::Float64 = LAST_AREA_O[]
get_last_ec()::Float64 = LAST_EC[]
get_last_eo()::Float64 = LAST_EO[]
get_last_ed()::Float64 = LAST_ED[]

get_n_scales()::Int32 = Int32(NSCALES)
get_scale(i::Int32)::Float64 = SCALES[Int(i)]
get_e_centre(i::Int32)::Float64  = E_CENTRE[Int(i)]
get_e_overlap(i::Int32)::Float64 = E_OVERLAP[Int(i)]
get_e_disk(i::Int32)::Float64    = E_DISK[Int(i)]
get_d_centre(i::Int32)::Float64  = D_CENTRE[Int(i)]
get_d_overlap(i::Int32)::Float64 = D_OVERLAP[Int(i)]
get_d_disk(i::Int32)::Float64    = D_DISK[Int(i)]

const ENTRIES = [
    (set_slope, (Float64,)),
    (run_sweep, ()),
    (set_scale, (Float64,)),
    (weight_centre, (Int32, Int32)),
    (weight_overlap, (Int32, Int32)),
    (get_last_area_c, ()),
    (get_last_area_o, ()),
    (get_last_ec, ()),
    (get_last_eo, ()),
    (get_last_ed, ()),
    (get_n_scales, ()),
    (get_scale, (Int32,)),
    (get_e_centre, (Int32,)),
    (get_e_overlap, (Int32,)),
    (get_e_disk, (Int32,)),
    (get_d_centre, (Int32,)),
    (get_d_overlap, (Int32,)),
    (get_d_disk, (Int32,)),
]
