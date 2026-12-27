---
title: "Smooth Top-Hat Weights in Coarse-Graining"
date: 2026-12-24
excerpt: "Why binary cell-centre top-hat filters introduce ringing in filtering spectra, and how exact disk-cell overlap fixes it."
header:
  teaser: blog/cell-overlap-wasm/cell_overlap.png
tags:
  - turbulence
  - coarse-graining
  - julia
---

Coarse-graining decomposes a turbulent flow by convolving velocity with a spatial kernel of width $$\ell$$ instead of slicing in Fourier space. People use it in oceanography and atmospheric physics because it works locally in physical space (giving a map of cross-scale energy flux $$\Pi(\mathbf{x}, \ell)$$, not just a domain average) and handles coastlines, masks, curvilinear grids, and spherical geometry without requiring periodicity.

One catch shows up immediately with the standard top-hat disk kernel on a discrete grid. If you include a cell only when its centre lies inside radius $$r = \ell/2$$ (`CellCentre()`), the discrete filter jumps abruptly whenever $$\ell$$ sweeps past a ring of cell centres. Cumulative coarse kinetic energy $$E(\ell) = \tfrac{1}{2}\langle \lVert\bar{\mathbf{u}}_\ell\rVert^2 \rangle$$ develops small steps, and differentiating $$E(\ell)$$ to get the filtering spectrum $$\tilde{E}(k_\ell)$$ turns those steps into large oscillations and negative dips.

In [`CoarseGrainingEnergyFluxes.jl`](/software/coarse-graining-energy-fluxes-jl/) ([GitHub](https://github.com/jbphyswx/CoarseGrainingEnergyFluxes.jl)), the default `CellOverlap()` rule weights each grid cell by the exact fraction of its area inside the disk of radius $$\ell/2$$ (computed analytically per cell edge via `edge_disk_area2` in `src/Geometry.jl`). That adds half a cell of stencil reach and a one-time setup pass to compute edge weights for each scale, but removes the step-function ringing almost completely.

## Interactive Demo

Drag the filter scale $$\ell/\Delta$$ to see how the discrete weights change as the circle sweeps across cell centres, and switch the input spectrum slope $$E(k)$$ to compare the resulting error curves and filtering spectra over an isotropic $$128\times 128$$ periodic mode spectrum.

<div id="wasm-co-app" class="wasm-demo">
  <div class="wasm-demo__bar">
    <div class="wasm-demo__ctrl">
      <label for="wasm-ell">Filter scale <strong>&ell;/&Delta;</strong> = <span id="wasm-ell-val">9.3</span></label>
      <input id="wasm-ell" type="range" min="2.0" max="12.0" step="0.1" value="9.3">
    </div>
    <div class="wasm-demo__ctrl">
      <label for="wasm-slope">Input slope E(k) &prop;</label>
      <select id="wasm-slope">
        <option value="-1.6666666667" selected>k^(-5/3)</option>
        <option value="-3">k^(-3)</option>
        <option value="-1">k^(-1)</option>
      </select>
    </div>
    <span id="wasm-status" class="wasm-demo__status">Loading&hellip;</span>
  </div>

  <div class="wasm-demo__metrics" id="wasm-metrics">
    <div><span class="wasm-demo__ml">CellCentre area</span><strong id="m-ac">&mdash;</strong></div>
    <div><span class="wasm-demo__ml">CellOverlap area</span><strong id="m-ao">&mdash;</strong></div>
    <div><span class="wasm-demo__ml">Exact disk &pi;(&ell;/2)&sup2;</span><strong id="m-ad">&mdash;</strong></div>
    <div><span class="wasm-demo__ml">E(&ell;) err (Centre / Overlap)</span><strong id="m-err">&mdash;</strong></div>
  </div>

  <div class="wasm-demo__grid">
    <figure class="wasm-demo__panel">
      <figcaption>CellCentre(): binary weight</figcaption>
      <canvas id="cv-centre" width="320" height="320"></canvas>
    </figure>
    <figure class="wasm-demo__panel">
      <figcaption>CellOverlap(): exact fraction</figcaption>
      <canvas id="cv-overlap" width="320" height="320"></canvas>
    </figure>
    <figure class="wasm-demo__panel">
      <figcaption>E(&ell;) / E<sub>disk</sub>(&ell;) &minus; 1</figcaption>
      <canvas id="cv-err" width="380" height="280"></canvas>
    </figure>
    <figure class="wasm-demo__panel">
      <figcaption>Filtering spectrum E&#771;(k<sub>&ell;</sub>)</figcaption>
      <canvas id="cv-spec" width="380" height="280"></canvas>
    </figure>
  </div>

  <div class="wasm-demo__legend">
    <span><i style="background:#e8912d"></i> CellCentre()</span>
    <span><i style="background:#3b82f6"></i> CellOverlap()</span>
    <span><i style="background:currentColor"></i> Continuous disk (2J<sub>1</sub>(x)/x)</span>
  </div>
</div>

<style>
.wasm-demo {
  margin: 1.5rem 0 2rem;
  padding: 1.15rem 1.25rem;
  border-radius: 0.9rem;
  border: 1px solid rgba(128,128,128,0.24);
  background: rgba(128,128,128,0.06);
  backdrop-filter: blur(8px);
}
.wasm-demo__bar {
  display: flex; flex-wrap: wrap; align-items: center; gap: 1rem 1.4rem;
  margin-bottom: 0.9rem; font-size: 0.88rem;
}
.wasm-demo__ctrl { display: flex; align-items: center; gap: 0.55rem; }
.wasm-demo__ctrl input[type="range"] { width: 10.5rem; accent-color: #2fafa3; cursor: pointer; }
.wasm-demo__ctrl select {
  padding: 0.25rem 0.5rem; border-radius: 0.4rem;
  border: 1px solid rgba(128,128,128,0.32); background: rgba(128,128,128,0.12); color: inherit;
  font-size: 0.84rem;
}
.wasm-demo__status {
  margin-left: auto; font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
  font-size: 0.76rem; opacity: 0.78;
}
.wasm-demo__metrics {
  display: grid; grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 0.6rem; margin-bottom: 1rem;
}
@media (max-width: 720px) { .wasm-demo__metrics { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
.wasm-demo__metrics > div {
  padding: 0.5rem 0.7rem; border-radius: 0.55rem;
  border: 1px solid rgba(128,128,128,0.2); background: rgba(128,128,128,0.06);
}
.wasm-demo__ml { display: block; font-size: 0.7rem; opacity: 0.72; text-transform: uppercase; letter-spacing: 0.04em; }
.wasm-demo__metrics strong { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 0.86rem; }
.wasm-demo__grid {
  display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 0.9rem;
}
@media (max-width: 720px) { .wasm-demo__grid { grid-template-columns: 1fr; } }
.wasm-demo__panel {
  margin: 0; padding: 0.6rem 0.65rem 0.65rem; border-radius: 0.65rem;
  border: 1px solid rgba(128,128,128,0.2); background: rgba(128,128,128,0.05);
}
.wasm-demo__panel figcaption { font-size: 0.78rem; font-weight: 600; margin-bottom: 0.35rem; text-align: center; }
.wasm-demo__panel canvas { width: 100%; height: auto; display: block; border-radius: 0.35rem; }
.wasm-demo__legend {
  display: flex; flex-wrap: wrap; gap: 1rem; justify-content: center;
  margin-top: 0.75rem; font-size: 0.78rem; opacity: 0.85;
}
.wasm-demo__legend i { display: inline-block; width: 0.85rem; height: 2.5px; vertical-align: middle; margin-right: 0.3rem; border-radius: 2px; }
</style>

<script type="module">
import { instantiate } from '/assets/wasm/cell-overlap/julia.mjs';

const statusEl = document.getElementById('wasm-status');
const ellSlider = document.getElementById('wasm-ell');
const ellVal = document.getElementById('wasm-ell-val');
const slopeSel = document.getElementById('wasm-slope');

function palette() {
  const themeNode = document.getElementById('theme_source_2');
  const dark = themeNode && themeNode.getAttribute('rel') === 'stylesheet';
  return dark
    ? { bg: '#0c0e11', fg: '#e5e7eb', muted: '#9ca3af', grid: 'rgba(255,255,255,0.09)', axis: 'rgba(255,255,255,0.25)',
        disk: '#f3f4f6', centre: '#f59e0b', overlap: '#3b82f6', ring: '#ef4444', cell0: '#161b22', cell1: '#38bdf8' }
    : { bg: '#ffffff', fg: '#1f2933', muted: '#52606d', grid: 'rgba(15,23,42,0.08)', axis: 'rgba(15,23,42,0.28)',
        disk: '#111827', centre: '#d97706', overlap: '#2563eb', ring: '#b91c1c', cell0: '#f3f4f6', cell1: '#1e3a8a' };
}

function mixHex(a, b, t) {
  const pa = parseInt(a.slice(1), 16), pb = parseInt(b.slice(1), 16);
  const r = Math.round(((pa >> 16) & 255) + (((pb >> 16) & 255) - ((pa >> 16) & 255)) * t);
  const g = Math.round(((pa >> 8) & 255) + (((pb >> 8) & 255) - ((pa >> 8) & 255)) * t);
  const bl = Math.round((pa & 255) + ((pb & 255) - (pa & 255)) * t);
  return `rgb(${r},${g},${bl})`;
}

function drawHeatmap(canvas, winS, readFn, ell, pal) {
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  ctx.fillStyle = pal.bg;
  ctx.fillRect(0, 0, W, H);
  const pad = 24;
  const side = Math.min(W, H) - pad * 2;
  const cell = side / winS;
  const ox = (W - side) / 2, oy = (H - side) / 2;

  for (let j = 1; j <= winS; j++) {
    for (let i = 1; i <= winS; i++) {
      const w = readFn(i, j);
      ctx.fillStyle = mixHex(pal.cell0, pal.cell1, w);
      ctx.fillRect(ox + (i - 1) * cell, oy + (winS - j) * cell, cell + 0.4, cell + 0.4);
    }
  }
  // Faint cell borders
  ctx.strokeStyle = pal.grid;
  ctx.lineWidth = 0.7;
  for (let k = 0; k <= winS; k++) {
    ctx.beginPath(); ctx.moveTo(ox + k * cell, oy); ctx.lineTo(ox + k * cell, oy + side); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(ox, oy + k * cell); ctx.lineTo(ox + side, oy + k * cell); ctx.stroke();
  }
  // Exact disk circle r = ell / 2
  ctx.strokeStyle = pal.ring;
  ctx.lineWidth = 2.0;
  ctx.beginPath();
  ctx.arc(ox + side / 2, oy + side / 2, (ell / 2) * cell, 0, Math.PI * 2);
  ctx.stroke();

  ctx.fillStyle = pal.muted;
  ctx.font = '11px ui-monospace, monospace';
  ctx.textAlign = 'center';
  ctx.fillText(`cells  (r = ${(ell / 2).toFixed(2)}Δ)`, W / 2, H - 6);
}

function drawErrorChart(canvas, scales, ec, eo, ed, curEll, pal) {
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  ctx.fillStyle = pal.bg;
  ctx.fillRect(0, 0, W, H);
  const ml = 46, mr = 14, mt = 14, mb = 36;
  const pw = W - ml - mr, ph = H - mt - mb;

  const rc = scales.map((_, i) => ec[i] / ed[i] - 1);
  const ro = scales.map((_, i) => eo[i] / ed[i] - 1);
  let yMax = 0.01;
  for (let i = 0; i < scales.length; i++) yMax = Math.max(yMax, Math.abs(rc[i]), Math.abs(ro[i]));
  yMax *= 1.15;
  const xMin = scales[0], xMax = scales[scales.length - 1];
  const X = (v) => ml + ((v - xMin) / (xMax - xMin)) * pw;
  const Y = (v) => mt + ph / 2 - (v / yMax) * (ph / 2);

  // Grid & axes
  ctx.strokeStyle = pal.grid; ctx.lineWidth = 1;
  for (const frac of [-1, -0.5, 0, 0.5, 1]) {
    const yy = Y(frac * yMax);
    ctx.beginPath(); ctx.moveTo(ml, yy); ctx.lineTo(ml + pw, yy); ctx.stroke();
  }
  ctx.strokeStyle = pal.axis; ctx.setLineDash([4, 4]);
  ctx.beginPath(); ctx.moveTo(ml, Y(0)); ctx.lineTo(ml + pw, Y(0)); ctx.stroke();
  ctx.setLineDash([]);

  // Current scale vertical marker
  ctx.strokeStyle = '#2fafa3'; ctx.lineWidth = 1.4; ctx.globalAlpha = 0.6;
  ctx.beginPath(); ctx.moveTo(X(curEll), mt); ctx.lineTo(X(curEll), mt + ph); ctx.stroke();
  ctx.globalAlpha = 1;

  const plotLine = (arr, col, lw) => {
    ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.beginPath();
    arr.forEach((v, i) => (i === 0 ? ctx.moveTo(X(scales[i]), Y(v)) : ctx.lineTo(X(scales[i]), Y(v))));
    ctx.stroke();
  };
  plotLine(rc, pal.centre, 1.8);
  plotLine(ro, pal.overlap, 2.2);

  ctx.fillStyle = pal.muted; ctx.font = '10px ui-monospace, monospace'; ctx.textAlign = 'right';
  ctx.fillText(`+${(yMax * 100).toFixed(1)}%`, ml - 5, mt + 8);
  ctx.fillText('0%', ml - 5, Y(0) + 3);
  ctx.fillText(`-${(yMax * 100).toFixed(1)}%`, ml - 5, mt + ph);
  ctx.textAlign = 'center';
  for (const xv of [2, 4, 6, 8, 10, 12]) ctx.fillText(String(xv), X(xv), H - 18);
  ctx.fillText('ℓ / Δ', ml + pw / 2, H - 4);
}

function drawSpectrum(canvas, scales, dc, do_, dd, curEll, pal) {
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  ctx.fillStyle = pal.bg;
  ctx.fillRect(0, 0, W, H);
  const ml = 46, mr = 14, mt = 14, mb = 36;
  const pw = W - ml - mr, ph = H - mt - mb;

  const N = 128;
  const ks = scales.map((l) => Math.log10(N / l));
  const xMin = Math.min(...ks), xMax = Math.max(...ks);
  const posDd = dd.filter((v) => v > 0);
  const yMin = Math.log10(Math.min(...posDd) / 15);
  const yMax = Math.log10(Math.max(...posDd) * 15);
  const X = (lx) => ml + ((lx - xMin) / (xMax - xMin)) * pw;
  const Y = (ly) => mt + ph - ((ly - yMin) / (yMax - yMin)) * ph;

  ctx.strokeStyle = pal.grid; ctx.lineWidth = 1;
  for (let i = 0; i <= 4; i++) {
    const yy = mt + (i / 4) * ph;
    ctx.beginPath(); ctx.moveTo(ml, yy); ctx.lineTo(ml + pw, yy); ctx.stroke();
  }

  // Current kℓ marker
  const curK = Math.log10(N / curEll);
  ctx.strokeStyle = '#2fafa3'; ctx.lineWidth = 1.4; ctx.globalAlpha = 0.6;
  ctx.beginPath(); ctx.moveTo(X(curK), mt); ctx.lineTo(X(curK), mt + ph); ctx.stroke();
  ctx.globalAlpha = 1;

  const plotPos = (arr, col, lw) => {
    ctx.strokeStyle = col; ctx.lineWidth = lw; ctx.beginPath();
    let started = false;
    for (let i = 0; i < arr.length; i++) {
      if (arr[i] > 0) {
        const px = X(ks[i]), py = Math.max(mt, Math.min(mt + ph, Y(Math.log10(arr[i]))));
        if (!started) { ctx.moveTo(px, py); started = true; } else ctx.lineTo(px, py);
      } else {
        started = false;
      }
    }
    ctx.stroke();
  };
  plotPos(dd, pal.disk, 1.8);
  plotPos(dc, pal.centre, 1.6);
  plotPos(do_, pal.overlap, 2.2);

  ctx.fillStyle = pal.muted; ctx.font = '10px ui-monospace, monospace'; ctx.textAlign = 'right';
  ctx.fillText(`1e${yMax.toFixed(1)}`, ml - 5, mt + 9);
  ctx.fillText(`1e${yMin.toFixed(1)}`, ml - 5, mt + ph);
  ctx.textAlign = 'center';
  for (const lx of [1.1, 1.3, 1.5, 1.7]) {
    if (lx >= xMin && lx <= xMax) ctx.fillText(`10^${lx.toFixed(1)}`, X(lx), H - 18);
  }
  ctx.fillText('k_ℓ = L / ℓ', ml + pw / 2, H - 4);
}

try {
  const t0 = performance.now();
  const resp = await fetch('/assets/wasm/cell-overlap/cell_overlap.wasm');
  const { instance } = await instantiate(resp);
  const ex = instance.exports;
  const loadMs = (performance.now() - t0).toFixed(0);

  let cache = {};
  function refreshSweep() {
    const t = performance.now();
    ex.run_sweep();
    const n = ex.get_n_scales();
    const scales = [], ec = [], eo = [], ed = [], dc = [], do_ = [], dd = [];
    for (let i = 1; i <= n; i++) {
      scales.push(ex.get_scale(i));
      ec.push(ex.get_e_centre(i)); eo.push(ex.get_e_overlap(i)); ed.push(ex.get_e_disk(i));
      dc.push(ex.get_d_centre(i)); do_.push(ex.get_d_overlap(i)); dd.push(ex.get_d_disk(i));
    }
    cache = { scales, ec, eo, ed, dc, do_, dd, sweepMs: (performance.now() - t).toFixed(1) };
  }

  function update() {
    const ell = parseFloat(ellSlider.value);
    ellVal.textContent = ell.toFixed(1);
    const t = performance.now();
    const winS = ex.set_scale(ell);
    const calcMs = (performance.now() - t).toFixed(2);
    const ac = ex.get_last_area_c();
    const ao = ex.get_last_area_o();
    const ad = Math.PI * (ell / 2) ** 2;
    const errC = (ex.get_last_ec() / ex.get_last_ed() - 1) * 100;
    const errO = (ex.get_last_eo() / ex.get_last_ed() - 1) * 100;

    document.getElementById('m-ac').textContent = ac.toFixed(1);
    document.getElementById('m-ao').textContent = ao.toFixed(4);
    document.getElementById('m-ad').textContent = ad.toFixed(4);
    document.getElementById('m-err').textContent =
      `${errC >= 0 ? '+' : ''}${errC.toFixed(2)}% / ${errO >= 0 ? '+' : ''}${errO.toFixed(2)}%`;

    const pal = palette();
    drawHeatmap(document.getElementById('cv-centre'), winS, (i, j) => ex.weight_centre(i, j), ell, pal);
    drawHeatmap(document.getElementById('cv-overlap'), winS, (i, j) => ex.weight_overlap(i, j), ell, pal);
    drawErrorChart(document.getElementById('cv-err'), cache.scales, cache.ec, cache.eo, cache.ed, ell, pal);
    drawSpectrum(document.getElementById('cv-spec'), cache.scales, cache.dc, cache.do_, cache.dd, ell, pal);
    statusEl.textContent = `${cache.sweepMs} ms sweep · ${calcMs} ms step`;
  }

  refreshSweep();
  update();

  ellSlider.addEventListener('input', update);
  slopeSel.addEventListener('change', () => {
    ex.set_slope(parseFloat(slopeSel.value));
    refreshSweep();
    update();
  });
  // Re-render canvas colors if light/dark theme is toggled
  document.querySelectorAll('.sidebar-theme__button, .masthead-theme').forEach((btn) =>
    btn.addEventListener('click', () => setTimeout(update, 30))
  );
} catch (err) {
  statusEl.textContent = `Interactive demo unavailable: ${err.message}`;
}
</script>

## What to Look For

- **Discrete jumps in `CellCentre()`:** Near values of $$\ell/\Delta$$ where the circle crosses a ring of grid-cell centres, the binary cell count jumps by 4 or 8 cells at once. Those steps produce the sawtooth oscillations in $$E(\ell)/E_{\text{disk}}(\ell) - 1$$ and cause the finite-difference filtering spectrum $$\tilde{E}(k_\ell)$$ to spike and drop below zero.
- **Smooth response in `CellOverlap()`:** Weighting boundary cells by their exact area inside the disk keeps the discrete filter area equal to $$\pi(\ell/2)^2$$ at every scale, removes the staircase in $$E(\ell)$$, and tracks the continuous-disk spectrum closely across the full range of $$\ell/\Delta$$.
- **Cost:** Compared with `CellCentre()`, `CellOverlap()` extends the kernel's reach by half a cell and adds a one-time setup step per scale to compute the partial-area weights along the disk boundary.

*Static figure from the `CoarseGrainingEnergyFluxes.jl` documentation:*

![Static comparison of CellCentre and CellOverlap top-hat cell weights and filtering spectra](/images/blog/cell-overlap-wasm/cell_overlap.png)
