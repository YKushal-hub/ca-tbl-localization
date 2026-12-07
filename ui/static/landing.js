/* Page shell: view routing, the console's tabs and panel toggle, the measured reach figures, and the flashlight over the
   overview's schematic. It reads /api/ranges and writes nothing else. The console's own script (inline in index.html) is
   not touched; the tabs only show and hide existing panes, and every element it looks up by id is still there. */
(function () {
  "use strict";
  const $ = id => document.getElementById(id);
  const reduced = window.matchMedia && matchMedia("(prefers-reduced-motion: reduce)").matches;
  const finePointer = window.matchMedia && matchMedia("(hover: hover) and (pointer: fine)").matches;
  const store = {
    get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* private window: the choice just isn't remembered */ } }
  };

  // ---------- view routing: #/console shows the console, anything else the overview ----------
  function route() {
    const inConsole = location.hash === "#/console";
    document.body.classList.toggle("in-console", inConsole);
    $("landing").inert = inConsole; $("app").inert = !inConsole;
    document.title = inConsole ? "CA-TBL search console" : "CA-TBL: covariance-aware tier-based logic";
    if (!inConsole) $("landing").scrollTo({ top: 0 });
  }
  window.addEventListener("hashchange", route);
  document.querySelectorAll("[data-go]").forEach(b => b.addEventListener("click", e => {
    const t = b.getAttribute("data-go");
    if (t === "console") { location.hash = "#/console"; }
    else if (t === "home") { e.preventDefault(); location.hash = "#/"; }
    else { e.preventDefault(); const el = $(t); if (el) $("landing").scrollTo({ top: el.offsetTop - 56, behavior: reduced ? "auto" : "smooth" }); }
  }));
  route();

  // ---------- console tabs: one pane at a time ----------
  const tabs = Array.from(document.querySelectorAll("#side [role=tab]"));
  function selectTab(name, focus) {
    tabs.forEach(t => {
      const on = t.dataset.tab === name;
      t.setAttribute("aria-selected", on ? "true" : "false"); t.tabIndex = on ? 0 : -1;
      const pane = $("pane-" + t.dataset.tab); if (pane) pane.hidden = !on;
      if (on && focus) t.focus();
    });
    store.set("catbl-tab", name);
  }
  tabs.forEach((t, i) => {
    t.addEventListener("click", () => selectTab(t.dataset.tab, false));
    t.addEventListener("keydown", e => {
      const k = e.key; let j = -1;
      if (k === "ArrowRight") j = (i + 1) % tabs.length; else if (k === "ArrowLeft") j = (i + tabs.length - 1) % tabs.length;
      else if (k === "Home") j = 0; else if (k === "End") j = tabs.length - 1;
      if (j >= 0) { e.preventDefault(); selectTab(tabs[j].dataset.tab, true); }
    });
  });
  const saved = store.get("catbl-tab");
  selectTab(tabs.some(t => t.dataset.tab === saved) ? saved : "place", false);

  // ---------- side panel: hide it to give the map the whole width (the map's own observer re-fits the canvas) ----------
  const panelBtn = $("panelBtn");
  panelBtn.addEventListener("click", () => {
    const off = document.body.classList.toggle("panel-off");
    panelBtn.setAttribute("aria-expanded", off ? "false" : "true");
  });

  // ---------- status line: three lines by default; click it to read all of it ----------
  const st = $("status");
  if (st) { st.title = "Click to show or hide the full message"; st.addEventListener("click", () => st.classList.toggle("open")); }

  // ---------- measured reach: the table, and a log-scale bar for each radio (1 m to 10 km) ----------
  const fmt = m => m >= 1000 ? (m / 1000).toFixed(2) + " km" : (m >= 100 ? Math.round(m) : m.toFixed(1)) + " m";
  const bar = (id, m) => { const el = $(id); if (el && m > 0) el.firstElementChild.style.setProperty("--s", Math.max(0, Math.min(1, Math.log10(m) / 4))); };
  const setAll = txt => ["r868", "r24", "rUwb"].forEach(id => { const el = $(id); if (el) el.textContent = txt; });
  function reach(tries) {
    fetch("/api/ranges").then(r => r.json()).then(d => {
      // r80 can be 0 when even the shortest test distance delivers under 80 %; then the 50 % distance is the honest figure
      if (d.state === "ok") {
        [["r868", "b868", "868"], ["r24", "b24", "2p4"], ["rUwb", "bUwb", "uwb"]].forEach(([id, bid, k]) => {
          const el = $(id), t = d.tiers[k]; if (!el || !t) return;
          const m = t.r80 > 0 ? t.r80 : t.r50;
          el.textContent = t.r80 > 0 ? fmt(t.r80) : fmt(t.r50) + " at 50 %"; bar(bid, m);
        });
      }
      else if (tries > 0 && d.state !== "error") setTimeout(() => reach(tries - 1), 4000);
      else setAll("n/a");
    }).catch(() => setAll("n/a"));
  }
  reach(20);

  // ---------- flashlight ----------
  // At rest the schematic is fully lit and fully readable. While a fine pointer is over it the lights go down and the pointer
  // is the lamp; when the pointer leaves, the shade fades out and the whole picture is back. Everything is in the DOM at all
  // times. Touch and reduced motion get no effect. The button turns the effect off for good.
  const scope = $("scope"), frame = $("scopeFrame"), btn = $("lightsBtn");
  if (scope && frame && finePointer && !reduced) {
    scope.classList.add("armed");
    let off = false, pend = null, raf = 0;
    const aim = e => { const b = frame.getBoundingClientRect(); frame.style.setProperty("--x", (e.clientX - b.left) + "px"); frame.style.setProperty("--y", (e.clientY - b.top) + "px"); };
    frame.addEventListener("pointerenter", e => { if (off) return; aim(e); frame.classList.add("hunting"); });
    frame.addEventListener("pointermove", e => { if (off) return; pend = e; if (!raf) raf = requestAnimationFrame(() => { raf = 0; if (pend) aim(pend); pend = null; }); }, { passive: true });
    frame.addEventListener("pointerleave", () => { frame.classList.remove("hunting"); pend = null; });
    btn.addEventListener("click", () => {
      off = !off; btn.setAttribute("aria-pressed", off ? "true" : "false");
      btn.textContent = off ? "Turn the lamp on" : "Turn the lamp off";
      if (off) frame.classList.remove("hunting");
    });
  }
})();
