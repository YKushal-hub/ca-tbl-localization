/* The console's 3-D view of a collapse (rubble) run, and the side view beside it. Display only, and read-only: it draws
   what the console script already holds (deployment, cycles, world, cursor) and what the simulator wrote to
   deployment.json ("collapse": the pile and each buried worker's true place), and changes none of it.

   Ground truth and the system's belief are kept visibly apart, as in the simulator: the solid markers are where the
   workers REALLY are (the World), the hollow rings are where the devices' filters think they are, joined by a thin line.
   The filters are two-dimensional, so a ring is drawn on the pile's surface: depth is not estimated.

   No library: a small perspective camera, quads and lines on a 2-D canvas. The camera looks down at the pile from above,
   so layers are drawn bottom to top and the painter's order is right without a depth buffer.

   Rubble loss per metre is the World's own number, computed the way ca-tbl-rubble-world.cc computes it (constants and
   row ids copied from there; keep them in step): sub-3 GHz  A2 * (f / 2 GHz)^k  with A2 = 20 / 31 / 80 dB/m and
   k = log2(20/8) (low) or log2(31/14) (central, high); UWB  eta * ITU-R P.2040-4 concrete, with eta = A2 / A_solid(2 GHz)
   (rows OES-LAYER-*, OES-MEAS-80, ITU2040-T3-CONC, ETA-*; the high bracket's UWB uses NIST 6.5 GHz scaled, row UWB8-HIGH). */
(function () {
  "use strict";
  const $ = id => document.getElementById(id);
  const reduced = window.matchMedia && matchMedia("(prefers-reduced-motion: reduce)").matches;
  const cv = $("map3d"), g = cv.getContext("2d"), secCv = $("secCv"), sg = secCv.getContext("2d");
  const TIERC = ["#8ea2c8", "#38bdf8", "#f472b6"], TIERN = ["868 MHz", "2.4 GHz", "UWB"];
  const A2 = { low: 20, central: 31, high: 80 };
  const view = { want3d: true, yaw: -0.82, pitch: 0.55, dist: 150, exag: 3, band: 2440, hover: null };
  const HOME = { yaw: -0.82, pitch: 0.55, dist: 150 };

  // ---------- rubble loss, dB per metre of pile, for the bracket and the band (MHz) ----------
  const ituConc = fGHz => { const sigma = 0.0462 * Math.pow(fGHz, 0.7822); return 1636 * sigma / Math.sqrt(5.24); };   // eq. (27a)
  function lossPerM(bracket, fMHz) {
    const f = fMHz / 1000;
    const k = bracket === "low" ? Math.log2(20 / 8) : Math.log2(31 / 14);
    if (f <= 2.5) return A2[bracket] * Math.pow(f / 2, k);
    const eta = A2[bracket] / (bracket === "high" ? 103.82 : ituConc(2));
    const solid = bracket === "high" ? 242.34 * ituConc(f) / ituConc(6.5) : ituConc(f);
    return eta * solid;
  }

  // ---------- the scene the page currently holds ----------
  function scene() {
    let geom = null, workers = [], phase = "none";
    if (typeof mode !== "undefined" && mode === "sim" && deployment && deployment.collapse) {
      geom = deployment.collapse; workers = geom.workers; phase = "run";
    } else if (typeof collapseCfg !== "undefined" && collapseCfg && collapseGeom) {
      geom = Object.assign({ mastH: 15, carryH: 1.5, bracket: collapseCfg.bracket, workers: [] }, collapseGeom); phase = "edit";
    }
    return geom ? { geom, workers, phase } : null;
  }
  const standZ = (G, x, y) => (Math.abs(x) <= G.footX / 2 && Math.abs(y) <= G.footY / 2) ? G.pileH + G.carryH : G.carryH;

  // ---------- camera ----------
  let W = 0, H = 0, dpr = 1;
  function size() {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    const wrap = $("mapWrap"); W = wrap.clientWidth; H = wrap.clientHeight;
    cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr);
    cv.style.width = W + "px"; cv.style.height = H + "px";
    g.setTransform(dpr, 0, 0, dpr, 0, 0);
    const sb = $("secCv"); sb.width = Math.round(340 * dpr); sb.height = Math.round(150 * dpr);
    sb.style.width = "340px"; sb.style.height = "150px"; sg.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  new ResizeObserver(size).observe($("mapWrap")); size();

  let cam = null;
  function setCam(G) {
    const e = view.exag, tz = G.pileH * e * 0.45;
    const cp = Math.cos(view.pitch), sp = Math.sin(view.pitch), sy = Math.sin(view.yaw), cy = Math.cos(view.yaw);
    const C = [view.dist * cp * sy, -view.dist * cp * cy, tz + view.dist * sp];   // camera, looking at (0, 0, tz)
    let f = [-C[0], -C[1], tz - C[2]]; const fl = Math.hypot(...f); f = f.map(v => v / fl);
    let r = [f[1] * 1 - f[2] * 0, f[2] * 0 - f[0] * 1, 0]; const rl = Math.hypot(...r); r = r.map(v => v / rl);   // f x up(0,0,1)
    const u = [r[1] * f[2] - r[2] * f[1], r[2] * f[0] - r[0] * f[2], r[0] * f[1] - r[1] * f[0]];
    // the scene is centred in the part of the map the cards on the right leave free
    const free = W - ($("section").hidden ? 0 : 420);
    cam = { C, f, r, u, k: (Math.min(free, H) * 0.5) / Math.tan(0.38), e, cx: free / 2 };
  }
  function P(x, y, z) {   // world metres -> [sx, sy, depth] or null
    const v = [x - cam.C[0], y - cam.C[1], z * cam.e - cam.C[2]];
    const d = v[0] * cam.f[0] + v[1] * cam.f[1] + v[2] * cam.f[2];
    if (d < 1) return null;
    const px = v[0] * cam.r[0] + v[1] * cam.r[1] + v[2] * cam.r[2], py = v[0] * cam.u[0] + v[1] * cam.u[1] + v[2] * cam.u[2];
    return [cam.cx + cam.k * px / d, H / 2 - cam.k * py / d, d];
  }

  // ---------- colours ----------
  // cumulative rubble loss -> colour: pale sand where there is little, dark rust where the signal is gone
  function layerColour(frac, a) {
    const t = Math.max(0, Math.min(1, frac));
    const h = 42 - 36 * t, s = 48 + 22 * t, l = 72 - 40 * t;
    return `hsla(${h.toFixed(0)}, ${s.toFixed(0)}%, ${l.toFixed(0)}%, ${a})`;
  }
  const pathQuad = (pts) => { g.beginPath(); pts.forEach((p, i) => i ? g.lineTo(p[0], p[1]) : g.moveTo(p[0], p[1])); g.closePath(); };

  // ---------- drawing ----------
  let hits = [];   // screen-space targets for hover: {x, y, r, id, kind}
  function render(S) {
    const G = S.geom, bracket = G.bracket || "central";
    setCam(G); hits = [];
    g.clearRect(0, 0, W, H);
    const A = lossPerM(bracket, view.band), Lmax = A * G.pileH, hx = G.footX / 2, hy = G.footY / 2, e = view.exag;

    // ground: a square grid out to the box, and a soft shadow of the pile
    g.lineWidth = 1; g.strokeStyle = "rgba(214,226,238,0.08)"; g.beginPath();
    for (let v = -50; v <= 50; v += 10) {
      const a = P(v, -50, 0), b = P(v, 50, 0), c = P(-50, v, 0), d = P(50, v, 0);
      if (a && b) { g.moveTo(a[0], a[1]); g.lineTo(b[0], b[1]); }
      if (c && d) { g.moveTo(c[0], c[1]); g.lineTo(d[0], d[1]); }
    }
    g.stroke();
    const sh = [P(-hx - 2, -hy - 2, 0), P(hx + 2, -hy - 2, 0), P(hx + 2, hy + 2, 0), P(-hx - 2, hy + 2, 0)];
    if (sh.every(Boolean)) { pathQuad(sh); g.fillStyle = "rgba(0,0,0,0.35)"; g.fill(); }

    // stations: those behind the pile first
    const pc = P(0, 0, G.pileH / 2);
    const stations = stationList();
    const drawStation = s => {
      const b = P(s.x, s.y, 0), t = P(s.x, s.y, G.mastH);
      if (!b || !t) return;
      g.strokeStyle = "rgba(96,165,250,0.85)"; g.lineWidth = 2; g.beginPath(); g.moveTo(b[0], b[1]); g.lineTo(t[0], t[1]); g.stroke();
      g.fillStyle = "#60a5fa"; g.fillRect(t[0] - 4, t[1] - 4, 8, 8);
      g.fillStyle = "rgba(190,215,250,0.95)"; g.font = "600 11px ui-monospace, monospace"; g.fillText("S" + (s.id - 100), t[0] + 7, t[1] + 4);
      hits.push({ x: t[0], y: t[1], r: 10, id: s.id, kind: "station", info: `Station ${s.id - 100} (id ${s.id}): surveyed mast ${G.mastH} m` });
    };
    stations.filter(s => (P(s.x, s.y, 0) || [0, 0, 0])[2] > (pc ? pc[2] : 0)).forEach(drawStation);

    // the pile, bottom layer to top: each band's four sides (far ones first), then the plane it ends in
    const step = 0.5, nb = Math.ceil(G.pileH / step);
    const corners = [[-hx, -hy], [hx, -hy], [hx, hy], [-hx, hy]];
    for (let b = 0; b < nb; b++) {
      const z0 = b * step, z1 = Math.min(G.pileH, (b + 1) * step);
      const depthMid = G.pileH - (z0 + z1) / 2, col = layerColour(A * depthMid / Lmax, 0.34);
      const faces = [];
      for (let i = 0; i < 4; i++) {
        const c0 = corners[i], c1 = corners[(i + 1) % 4];
        const q = [P(c0[0], c0[1], z0), P(c1[0], c1[1], z0), P(c1[0], c1[1], z1), P(c0[0], c0[1], z1)];
        if (q.every(Boolean)) faces.push({ q, d: (q[0][2] + q[1][2]) / 2 });
      }
      faces.sort((p, q) => q.d - p.d).forEach(f => { pathQuad(f.q); g.fillStyle = col; g.fill(); g.strokeStyle = "rgba(230,205,160,0.16)"; g.lineWidth = 1; g.stroke(); });
      const plane = corners.map(c => P(c[0], c[1], z1));
      if (plane.every(Boolean) && b < nb - 1) { pathQuad(plane); g.fillStyle = layerColour(A * (G.pileH - z1) / Lmax, 0.10); g.fill(); g.strokeStyle = "rgba(230,205,160,0.22)"; g.stroke(); }
      // the buried workers whose layer this is, over the plane that is below them
      S.workers.forEach(w => { if (w.z >= z0 && (w.z < z1 || (b === nb - 1 && w.z <= z1))) drawWorker(S, w); });
    }
    const top = corners.map(c => P(c[0], c[1], G.pileH));
    if (top.every(Boolean)) {
      pathQuad(top); g.fillStyle = "rgba(205,178,135,0.22)"; g.fill(); g.strokeStyle = "rgba(235,210,165,0.75)"; g.lineWidth = 1.6; g.stroke();
    }
    // estimates, surface points and error lines on the top, then searchers
    S.workers.forEach(w => drawEstimate(S, w));
    drawLinks(S);
    drawFinders(S);
    stations.filter(s => !((P(s.x, s.y, 0) || [0, 0, 0])[2] > (pc ? pc[2] : 0))).forEach(drawStation);
    drawHud(S, A, Lmax);
    drawSection(S, A, Lmax);
  }

  function stationList() {
    const out = [];
    if (typeof mode !== "undefined" && mode === "sim" && deployment && deployment.anchors) {
      for (const a of deployment.anchors["0"]) out.push({ id: a.id, x: a.x, y: a.y });
    } else if (typeof gateways !== "undefined") {
      gateways.forEach((q, i) => out.push({ id: 101 + i, x: q.x, y: q.y }));
    }
    return out;
  }

  const cyc = () => (typeof curCycle === "function" ? curCycle() : null);
  function workerTier(w) { const e = cyc() && cyc().est && cyc().est[w.id]; return e ? e[3] : -1; }
  function drawWorker(S, w) {
    const G = S.geom, p = P(w.x, w.y, w.z), s = P(w.x, w.y, G.pileH);
    if (!p || !s) return;
    const A = lossPerM(G.bracket || "central", view.band), tier = workerTier(w), col = tier >= 0 ? TIERC[tier] : "#e8e0cc";
    // the way up: a line to the surface point above, in the colour of the loss accumulated on the way
    const grad = g.createLinearGradient(p[0], p[1], s[0], s[1]);
    grad.addColorStop(0, "rgba(239,68,68,0.9)"); grad.addColorStop(1, "rgba(239,68,68,0.15)");
    g.strokeStyle = grad; g.lineWidth = 1.4; g.setLineDash([3, 3]); g.beginPath(); g.moveTo(p[0], p[1]); g.lineTo(s[0], s[1]); g.stroke(); g.setLineDash([]);
    g.strokeStyle = "rgba(239,68,68,0.5)"; g.beginPath(); g.ellipse(s[0], s[1], 4, 2, 0, 0, 7); g.stroke();
    const r = Math.max(3.5, Math.min(9, 520 / p[2]));
    const rg = g.createRadialGradient(p[0] - r * 0.3, p[1] - r * 0.3, 1, p[0], p[1], r);
    rg.addColorStop(0, "#fff"); rg.addColorStop(0.35, col); rg.addColorStop(1, "rgba(20,24,28,0.9)");
    g.fillStyle = rg; g.beginPath(); g.arc(p[0], p[1], r, 0, 7); g.fill();
    g.strokeStyle = "rgba(10,14,18,0.7)"; g.lineWidth = 1; g.stroke();
    const sel = view.hover && view.hover.id === w.id;
    if (sel) { g.strokeStyle = "#facc15"; g.lineWidth = 2; g.beginPath(); g.arc(p[0], p[1], r + 4, 0, 7); g.stroke(); }
    g.fillStyle = sel ? "#fff" : "rgba(230,225,210,0.8)"; g.font = "600 10px ui-monospace, monospace"; g.fillText(w.id, p[0] + r + 3, p[1] - r - 1);
    hits.push({ x: p[0], y: p[1], r: r + 5, id: w.id, kind: "worker", w, A });
  }
  function drawEstimate(S, w) {
    const e = cyc() && cyc().est && cyc().est[w.id]; if (!e) return;
    const G = S.geom, a = P(w.x, w.y, G.pileH), b = P(e[0], e[1], G.pileH);
    if (!a || !b) return;
    const ok = e[2] <= 25;
    g.strokeStyle = ok ? "rgba(34,197,94,0.7)" : "rgba(250,204,21,0.55)"; g.lineWidth = 1; g.beginPath(); g.moveTo(a[0], a[1]); g.lineTo(b[0], b[1]); g.stroke();
    g.strokeStyle = ok ? "#22c55e" : "#facc15"; g.lineWidth = 1.6; g.beginPath(); g.arc(b[0], b[1], 4.5, 0, 7); g.stroke();
  }
  function drawLinks(S) {
    const c = cyc(), el = $("showPk"); if (!c || !c.pk || (el && !el.checked)) return;
    const G = S.geom, pos = (typeof world !== "undefined" && world && world.pos) || {}, wz = {};
    S.workers.forEach(w => { wz[w.id] = w; });
    const at = id => {
      if (wz[id]) return P(wz[id].x, wz[id].y, wz[id].z);
      const q = pos[id]; if (!q) return null;
      return P(q[0], q[1], id >= 101 && id <= 199 ? G.mastH : standZ(G, q[0], q[1]));
    };
    g.lineWidth = 1;
    for (const k of c.pk.slice(0, 160)) {
      const a = at(k.tx), b = at(k.rx); if (!a || !b) continue;
      g.strokeStyle = k.ok ? TIERC[k.tier] || "#aaa" : "rgba(244,63,94,0.55)";
      g.globalAlpha = k.ok ? 0.26 : 0.30; g.beginPath(); g.moveTo(a[0], a[1]); g.lineTo(b[0], b[1]); g.stroke();
    }
    g.globalAlpha = 1;
  }
  function drawFinders(S) {
    const G = S.geom, pos = (typeof world !== "undefined" && world && world.pos) || {};
    for (const id in pos) {
      if (+id < 501) continue;
      const q = pos[id], p = P(q[0], q[1], standZ(G, q[0], q[1])); if (!p) continue;
      const tr = world.trail && world.trail[id];
      if (tr && tr.length > 1) {
        g.strokeStyle = "rgba(34,197,94,0.45)"; g.lineWidth = 1.2; g.beginPath(); let started = false;
        for (let i = Math.max(0, tr.length - 160); i < tr.length; i++) { const t = P(tr[i][0], tr[i][1], standZ(G, tr[i][0], tr[i][1])); if (!t) continue; if (!started) { g.moveTo(t[0], t[1]); started = true; } else g.lineTo(t[0], t[1]); }
        g.stroke();
      }
      g.fillStyle = "#22c55e"; g.fillRect(p[0] - 5, p[1] - 5, 10, 10); g.strokeStyle = "rgba(8,30,16,0.8)"; g.lineWidth = 1; g.strokeRect(p[0] - 5, p[1] - 5, 10, 10);
      hits.push({ x: p[0], y: p[1], r: 10, id: +id, kind: "finder", info: `Search node ${id}: walking on the pile, device 1.5 m above its top` });
    }
  }

  function drawHud(S, A, Lmax) {
    const G = S.geom;
    g.font = "12px system-ui, sans-serif"; g.fillStyle = "rgba(230,225,210,0.75)";
    const band = view.band === 7990 ? "UWB 7.99 GHz" : (view.band / 1000).toFixed(view.band === 868 ? 3 : 2) + " GHz";
    const lines = [
      `Rubble loss at ${band}: ${A.toFixed(1)} dB per metre of pile`,
      `${G.bracket} bracket; ${Lmax.toFixed(0)} dB through the whole pile`,
      `Heights ×${view.exag}${view.exag === 1 ? " (true scale)" : ""}: the pile is ${G.pileH} m high on ${G.footX} × ${G.footY} m`
    ];
    lines.forEach((t, i) => g.fillText(t, 16, H - 172 - (lines.length - 1 - i) * 17));
  }

  // ---------- the side view: looking along y, depth to scale, stretched vertically ----------
  function drawSection(S, A, Lmax) {
    const G = S.geom, w = 340, h = 150, padL = 30, padR = 10, padT = 10, padB = 26;
    sg.clearRect(0, 0, w, h);
    const xr = G.footX / 2 + 3, zr0 = -0.5, zr1 = G.pileH + 2.4;
    const X = x => padL + (x + xr) / (2 * xr) * (w - padL - padR), Z = z => h - padB - (z - zr0) / (zr1 - zr0) * (h - padT - padB);
    sg.fillStyle = "rgba(0,0,0,0.25)"; sg.fillRect(padL, Z(0), w - padL - padR, h - padB - Z(0) + 0);
    // layers: one band per 0.25 m, coloured by the loss accumulated down from the top
    const n = Math.round(G.pileH / 0.25);
    for (let b = 0; b < n; b++) {
      const z0 = b * 0.25, z1 = (b + 1) * 0.25, dmid = G.pileH - (z0 + z1) / 2;
      sg.fillStyle = layerColour(A * dmid / Lmax, 0.75); sg.fillRect(X(-G.footX / 2), Z(z1), X(G.footX / 2) - X(-G.footX / 2), Z(z0) - Z(z1) + 0.6);
    }
    sg.strokeStyle = "rgba(235,210,165,0.8)"; sg.lineWidth = 1.2; sg.strokeRect(X(-G.footX / 2), Z(G.pileH), X(G.footX / 2) - X(-G.footX / 2), Z(0) - Z(G.pileH));
    sg.strokeStyle = "rgba(214,226,238,0.35)"; sg.beginPath(); sg.moveTo(padL, Z(0)); sg.lineTo(w - padR, Z(0)); sg.stroke();
    // depth ticks (below the top), to scale
    sg.fillStyle = "rgba(230,225,210,0.7)"; sg.font = "10px ui-monospace, monospace"; sg.textAlign = "right";
    for (let d = 0; d <= 3; d++) { const z = G.pileH - d; if (z < 0) break; sg.fillText(d + " m", padL - 4, Z(z) + 3); sg.strokeStyle = "rgba(214,226,238,0.18)"; sg.beginPath(); sg.moveTo(padL - 2, Z(z)); sg.lineTo(padL + 3, Z(z)); sg.stroke(); }
    sg.textAlign = "left";
    // workers, searchers
    S.workers.forEach(wk => {
      const e = cyc() && cyc().est && cyc().est[wk.id], tier = e ? e[3] : -1;
      sg.fillStyle = tier >= 0 ? TIERC[tier] : "#e8e0cc"; sg.beginPath(); sg.arc(X(wk.x), Z(wk.z), 3.3, 0, 7); sg.fill(); sg.strokeStyle = "rgba(10,14,18,0.8)"; sg.lineWidth = 1; sg.stroke();
      if (view.hover && view.hover.id === wk.id) { sg.strokeStyle = "#facc15"; sg.lineWidth = 1.6; sg.beginPath(); sg.arc(X(wk.x), Z(wk.z), 6, 0, 7); sg.stroke(); }
    });
    const pos = (typeof world !== "undefined" && world && world.pos) || {};
    for (const id in pos) { if (+id < 501) continue; const q = pos[id]; if (Math.abs(q[0]) > xr) continue; sg.fillStyle = "#22c55e"; sg.fillRect(X(q[0]) - 3, Z(standZ(G, q[0], q[1])) - 3, 6, 6); }
    // the scale: how much the signal loses on the way up, from the top (0 dB) to the bottom
    const sx0 = padL, sy = h - 11, sw = 120;
    const gr = sg.createLinearGradient(sx0, 0, sx0 + sw, 0);
    for (let i = 0; i <= 8; i++) gr.addColorStop(i / 8, layerColour(i / 8, 0.9));
    sg.fillStyle = gr; sg.fillRect(sx0, sy, sw, 5);
    sg.fillStyle = "rgba(230,225,210,0.8)"; sg.fillText("0 dB", sx0, sy - 3); sg.textAlign = "right"; sg.fillText(Lmax.toFixed(0) + " dB", sx0 + sw, sy - 3); sg.textAlign = "left";
    $("secFoot").textContent = `Depth to scale, stretched ×${((h - padT - padB) / (zr1 - zr0) / ((w - padL - padR) / (2 * xr))).toFixed(1)} against width. Colour: rubble loss from the top at ${view.band === 7990 ? "UWB" : (view.band / 1000).toFixed(2) + " GHz"}.`;
  }

  // ---------- controls ----------
  function active() { const S = scene(); return !!S && view.want3d; }
  function sync() {
    const S = scene(), has = !!S;
    $("viewSwitch").hidden = !has;
    const on = has && view.want3d;
    cv.hidden = !on; $("section").hidden = !on;
    $("v3tools").style.display = on ? "" : "none";
    $("map").style.visibility = on ? "hidden" : "";
    $("v2d").setAttribute("aria-pressed", on ? "false" : "true"); $("v3d").setAttribute("aria-pressed", on ? "true" : "false");
    document.querySelectorAll("#v3tools [data-band]").forEach(b => b.setAttribute("aria-pressed", String(+b.dataset.band === view.band)));
    return on ? S : null;
  }
  $("v2d").onclick = () => { view.want3d = false; };
  $("v3d").onclick = () => { view.want3d = true; };
  $("exag").onchange = e => { view.exag = +e.target.value; };
  $("v3reset").onclick = () => { Object.assign(view, HOME); };
  document.querySelectorAll("#v3tools [data-band]").forEach(b => b.onclick = () => { view.band = +b.dataset.band; });

  let drag = null;
  cv.addEventListener("pointerdown", e => { drag = { x: e.clientX, y: e.clientY }; cv.setPointerCapture(e.pointerId); cv.style.cursor = "grabbing"; });
  cv.addEventListener("pointerup", () => { drag = null; cv.style.cursor = ""; });
  cv.addEventListener("pointermove", e => {
    if (drag) {
      view.yaw += (e.clientX - drag.x) * 0.008; view.pitch = Math.max(0.12, Math.min(1.45, view.pitch + (e.clientY - drag.y) * 0.006));
      drag = { x: e.clientX, y: e.clientY }; return;
    }
    const b = cv.getBoundingClientRect(), mx = e.clientX - b.left, my = e.clientY - b.top;
    let best = null, bd = 1e9;
    for (const h of hits) { const d = Math.hypot(h.x - mx, h.y - my); if (d < h.r && d < bd) { best = h; bd = d; } }
    view.hover = best; const tip = $("tip");
    if (best) {
      const c = cyc(), est = best.kind === "worker" && c && c.est && c.est[best.id];
      tip.style.display = "block"; tip.style.left = Math.min(b.width - 270, mx + 16) + "px"; tip.style.top = (my + 14) + "px";
      tip.textContent = best.kind === "worker"
        ? `Worker ${best.id}: ${(G0().pileH - best.w.z).toFixed(2)} m under the top, at (${best.w.x.toFixed(1)}, ${best.w.y.toFixed(1)})` +
          (est ? `\nradio ${est[3] >= 0 ? TIERN[est[3]] : "none"} · estimate ${est[2].toFixed(1)} m off · ${est[4] ? "fix this cycle" : "no fix this cycle"}` : "") +
          `\nrubble above it: ${(best.A * (G0().pileH - best.w.z)).toFixed(0)} dB at ${view.band === 7990 ? "UWB" : (view.band / 1000).toFixed(2) + " GHz"}`
        : best.info;
      tip.style.whiteSpace = "pre";
    } else { tip.style.display = "none"; }
  });
  cv.addEventListener("pointerleave", () => { view.hover = null; $("tip").style.display = "none"; });
  cv.addEventListener("wheel", e => { e.preventDefault(); view.dist = Math.max(22, Math.min(260, view.dist * Math.pow(1.0012, e.deltaY))); }, { passive: false });
  function G0() { const S = scene(); return S ? S.geom : { pileH: 0 }; }

  // ---------- hook: draw after the console draws, every frame it draws ----------
  const base = window.draw;
  window.draw = function () {
    base();
    const S = sync();
    if (S) render(S);
  };
})();
