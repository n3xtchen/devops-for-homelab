<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<title>Homebrew 依赖图 · __GENERATED_AT__</title>
<style>
  :root {
    --bg: #0b1020; --panel: #131a2e; --line: #24304d;
    --text: #e6ecff; --dim: #8b98b8;
    --a1: #38bdf8; --a2: #fbbf24; --b1: #4ade80; --b2: #f87171;
  }
  * { box-sizing: border-box; }
  html, body { height: 100%; margin: 0; }
  body {
    background: var(--bg); color: var(--text); display: flex; overflow: hidden;
    font: 13px/1.5 -apple-system, BlinkMacSystemFont, "SF Pro Text", "PingFang SC", sans-serif;
  }
  #side {
    width: 330px; flex: 0 0 330px; height: 100%; overflow-y: auto;
    background: var(--panel); border-right: 1px solid var(--line); padding: 16px;
  }
  #side h1 { font-size: 15px; margin: 0 0 4px; font-weight: 600; letter-spacing: .3px; }
  #side .meta { color: var(--dim); font-size: 11px; margin-bottom: 14px; }
  .stats { display: grid; grid-template-columns: 1fr 1fr; gap: 6px; margin-bottom: 14px; }
  .stat { background: #0e1526; border: 1px solid var(--line); border-radius: 8px; padding: 7px 9px; }
  .stat b { display: block; font-size: 17px; font-variant-numeric: tabular-nums; }
  .stat span { color: var(--dim); font-size: 11px; }
  input[type=search] {
    width: 100%; background: #0e1526; color: var(--text); border: 1px solid var(--line);
    border-radius: 8px; padding: 8px 10px; font-size: 13px; outline: none;
  }
  input[type=search]:focus { border-color: #3b82f6; }
  .legend { margin: 14px 0 6px; }
  .legend div {
    display: flex; align-items: center; gap: 8px; padding: 5px 7px; border-radius: 7px;
    cursor: pointer; user-select: none;
  }
  .legend div:hover { background: #1a2338; }
  .legend div.off { opacity: .32; }
  .dot { width: 10px; height: 10px; border-radius: 50%; flex: 0 0 10px; }
  .legend b { margin-left: auto; font-variant-numeric: tabular-nums; color: var(--dim); }
  .btns { display: flex; flex-wrap: wrap; gap: 6px; margin: 12px 0; }
  button {
    background: #1b2740; color: var(--text); border: 1px solid var(--line);
    border-radius: 7px; padding: 6px 10px; font-size: 12px; cursor: pointer;
  }
  button:hover { background: #24345a; }
  #detail { border-top: 1px solid var(--line); margin-top: 8px; padding-top: 12px; }
  #detail .name { font-size: 14px; font-weight: 600; margin-bottom: 2px; word-break: break-all; }
  #detail .tag {
    display: inline-block; font-size: 10px; padding: 1px 7px; border-radius: 99px;
    margin: 4px 4px 6px 0; border: 1px solid currentColor;
  }
  #detail .desc { color: var(--dim); font-size: 12px; margin-bottom: 10px; }
  #detail h4 { font-size: 11px; color: var(--dim); margin: 10px 0 5px; font-weight: 600; letter-spacing: .5px; }
  #detail .chips { display: flex; flex-wrap: wrap; gap: 4px; }
  #detail .chip {
    background: #0e1526; border: 1px solid var(--line); border-radius: 6px;
    padding: 2px 7px; font-size: 11px; cursor: pointer;
  }
  #detail .chip:hover { border-color: #60a5fa; color: #93c5fd; }
  .hint { color: #5b6884; font-size: 11px; margin-top: 14px; line-height: 1.7; }
  #stage { position: relative; flex: 1 1 auto; height: 100%; overflow: hidden; }

  /* ---- 表格视图 ---- */
  #tableview { position: absolute; inset: 0; overflow: auto; padding: 16px 20px 48px; display: none; }
  body.table #tableview { display: block; }
  body.table #cv, body.table #tip, body.table #badge { display: none; }
  #tableview h2 {
    font-size: 13px; font-weight: 600; color: #cbd5e1; margin: 20px 0 8px;
    display: flex; align-items: center; gap: 8px;
  }
  #tableview h2:first-child { margin-top: 0; }
  #tableview h2 .cn { font-size: 11px; color: #64748b; font-weight: 400; }
  #tableview h2 i { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
  table.tv { width: 100%; border-collapse: collapse; font-size: 12px; }
  .tv th {
    position: sticky; top: 0; z-index: 1; background: #0a1020; text-align: left; color: #93a4c4;
    font-weight: 500; padding: 6px 8px; border-bottom: 1px solid #23304d;
    cursor: pointer; user-select: none; white-space: nowrap;
  }
  .tv th:hover { color: #cfe0ff; }
  .tv th.on { color: #fff; }
  .tv th.num, .tv td.num { text-align: right; font-variant-numeric: tabular-nums; }
  .tv td { padding: 5px 8px; border-bottom: 1px solid #121a2b; color: #c3d4f5; }
  .tv td.nm { font-weight: 600; color: #e7f0ff; white-space: nowrap; }
  .tv td.dim { color: #5f6f8e; }
  .tv tbody tr:hover td { background: #131d33; cursor: pointer; }
  canvas { display: block; width: 100%; height: 100%; cursor: grab; }
  canvas.dragging { cursor: grabbing; }
  #tip {
    position: absolute; pointer-events: none; background: #0e1526ee; border: 1px solid var(--line);
    border-radius: 7px; padding: 5px 9px; font-size: 12px; opacity: 0; transition: opacity .1s;
    white-space: nowrap; max-width: 320px; overflow: hidden; text-overflow: ellipsis;
  }
  #badge {
    position: absolute; left: 14px; bottom: 12px; color: #5b6884; font-size: 11px;
  }
</style>
</head>
<body>
<div id="side">
  <h1>Homebrew 依赖图</h1>
  <div class="meta">__SUBTITLE__</div>

  <div class="stats">
    <div class="stat"><b id="s-nodes">0</b><span>formula</span></div>
    <div class="stat"><b id="s-links">0</b><span>直接依赖边</span></div>
    <div class="stat"><b id="s-a1">0</b><span>顶层工具</span></div>
    <div class="stat"><b id="s-b1">0</b><span>纯底座</span></div>
  </div>

  <input id="q" type="search" placeholder="搜索包名（回车定位）" autocomplete="off">

  <div class="legend" id="legend"></div>

  <div class="btns">
    <button id="btn-reset">重置视图</button>
    <button id="btn-top">只看顶层</button>
    <button id="btn-iso">显示孤立点</button>
    <button id="btn-lbl">标签：自动</button>
    <button id="btn-view">表格视图</button>
  </div>

  <div id="detail"><span class="hint">点击任意节点查看它的上下游。</span></div>

  <div class="hint">
    滚轮缩放 · 拖拽平移 · 拖动节点可手动摆位<br>
  
    双击节点＝隔离它的子图 · 点击空白处取消选中
  </div>
</div>
<div id="stage">
  <canvas id="cv"></canvas>
  <div id="tip"></div>
  <div id="badge">节点大小 = 被多少个包直接依赖</div>
  <div id="tableview"><div id="tv-body"></div></div>
</div>

<script>
const DATA = __DATA__;

const NODES = DATA.nodes;
const byId = new Map();
NODES.forEach((n, i) => { n.i = i; n.x = 0; n.y = 0; n.vx = 0; n.vy = 0; n.fx = null; n.fy = null; byId.set(n.id, n); });
const LINKS = DATA.links.map(([s, t]) => ({ s: byId.get(s), t: byId.get(t) })).filter(l => l.s && l.t);

const OUT = new Map(NODES.map(n => [n.i, []]));
const IN = new Map(NODES.map(n => [n.i, []]));
LINKS.forEach(l => { OUT.get(l.s.i).push(l.t.i); IN.get(l.t.i).push(l.s.i); });

const CAT = {
  A1: { label: '顶层工具（你主动装 · 无人依赖）', color: '#38bdf8' },
  A2: { label: '主动装 · 同时是别人的底座', color: '#fbbf24' },
  B1: { label: '纯底座（依赖身份 · 仍被需要）', color: '#4ade80' },
  B2: { label: '无人需要（历史残留）', color: '#f87171' },
  C: { label: 'cask（应用包 · 依赖 formula）', color: '#a78bfa' }
};

// ---------- state ----------
let cam = { x: 0, y: 0, k: 1 };
let sel = null;          // selected node
let hover = null;
let hoverNb = new Set();  // hover 节点的直接邻居（上下游各一层），名字要一起显示
let upSet = new Set();   // deps closure of sel
let downSet = new Set(); // dependents closure of sel
let catOff = new Set();
let inTable = false;   // 表格视图时暂停画布绘制
let showOrphans = true;
let labelMode = 0;       // 0 auto, 1 all, 2 off
let matchSet = null;
let isolated = null;     // Set of node indices when isolated
let alpha = 1;

// ---------- canvas ----------
const cv = document.getElementById('cv');
const ctx = cv.getContext('2d');
const stage = document.getElementById('stage');
const tip = document.getElementById('tip');
let W = 0, H = 0, DPR = 1;

function resize() {
  DPR = window.devicePixelRatio || 1;
  W = stage.clientWidth; H = stage.clientHeight;
  cv.width = Math.round(W * DPR); cv.height = Math.round(H * DPR);
}
window.addEventListener('resize', resize);
resize();

function applyCam() {
  ctx.setTransform(DPR * cam.k, 0, 0, DPR * cam.k,
    DPR * (W / 2 - cam.x * cam.k), DPR * (H / 2 - cam.y * cam.k));
}
function toWorld(px, py) {
  return { x: (px - W / 2) / cam.k + cam.x, y: (py - H / 2) / cam.k + cam.y };
}

// ---------- init layout ----------
function initPositions() {
  const cx = 0, cy = 0;
  // 高连接度靠中心，其余按角度铺开，减少初始乱窜
  const sorted = NODES.slice().sort((a, b) => (b.rdep + b.dep) - (a.rdep + a.dep));
  sorted.forEach((n, i) => {
    const t = i / Math.max(1, sorted.length - 1);
    const r = 60 + Math.pow(t, 0.7) * 620;
    const a = i * 2.399963229728653; // golden angle
    n.x = cx + Math.cos(a) * r * (0.75 + Math.random() * 0.5);
    n.y = cy + Math.sin(a) * r * (0.75 + Math.random() * 0.5);
    n.vx = 0; n.vy = 0;
  });
  cam = { x: 0, y: 0, k: 1 };
  alpha = 1;
}

// ---------- simulation ----------
function isVisible(n) {
  if (!showOrphans && n.dep === 0 && n.rdep === 0) return false;
  if (catOff.has(n.cat)) return false;
  if (isolated && !isolated.has(n.i)) return false;
  return true;
}

function tick(steps) {
  steps = steps || 1;
  for (let step = 0; step < steps; step++) {
  if (alpha > 0.004) {
    const rep = 420, spring = 0.022, grav = 0.0045, damp = 0.86;
    for (let i = 0; i < NODES.length; i++) {
      const a = NODES[i];
      if (!isVisible(a)) continue;
      a.vx += (-a.x) * grav; a.vy += (-a.y) * grav;
      for (let j = i + 1; j < NODES.length; j++) {
        const b = NODES[j];
        if (!isVisible(b)) continue;
        let dx = a.x - b.x, dy = a.y - b.y;
        let d2 = dx * dx + dy * dy;
        if (d2 > 400000) continue;
        if (d2 < 1) { d2 = 1; dx = Math.random() - 0.5; dy = Math.random() - 0.5; }
        const f = rep * (1 + 0.25 * Math.min(14, a.rdep) + 0.25 * Math.min(14, b.rdep)) / d2;
        const d = Math.sqrt(d2);
        a.vx += (dx / d) * f; a.vy += (dy / d) * f;
        b.vx -= (dx / d) * f; b.vy -= (dy / d) * f;
      }
    }
    for (const l of LINKS) {
      if (!isVisible(l.s) || !isVisible(l.t)) continue;
      const dx = l.t.x - l.s.x, dy = l.t.y - l.s.y;
      const d = Math.max(1, Math.hypot(dx, dy));
      const rest = 26 + l.s.r + l.t.r;
      const f = (d - rest) * spring;
      const ux = dx / d * f, uy = dy / d * f;
      l.s.vx += ux; l.s.vy += uy; l.t.vx -= ux; l.t.vy -= uy;
    }
    for (const n of NODES) {
      if (!isVisible(n)) continue;
      if (n.fx !== null) { n.x = n.fx; n.y = n.fy; n.vx = 0; n.vy = 0; continue; }
      n.vx *= damp; n.vy *= damp;
      const sp = Math.hypot(n.vx, n.vy), max = 26;
      if (sp > max) { n.vx = n.vx / sp * max; n.vy = n.vy / sp * max; }
      n.x += n.vx; n.y += n.vy;
    }
    alpha *= 0.993;
  }
  }
}

// ---------- draw ----------
function draw() {
  ctx.setTransform(DPR, 0, 0, DPR, 0, 0);
  ctx.clearRect(0, 0, W, H);
  applyCam();

  const hiOn = sel !== null;
  const lw = 1 / cam.k;

  // links
  ctx.lineCap = 'round';
  for (const l of LINKS) {
    const vis = isVisible(l.s) && isVisible(l.t);
    if (!vis) continue;
    let stroke = 'rgba(120,140,190,0.13)', width = lw;
    if (hiOn) {
      if (sel === l.t && upSet.has(l.s.i)) { stroke = 'rgba(56,189,248,0.75)'; width = 1.9 * lw; }
      else if (sel === l.s && downSet.has(l.t.i)) { stroke = 'rgba(251,191,36,0.7)'; width = 1.7 * lw; }
      else if (upSet.has(l.s.i) && upSet.has(l.t.i)) stroke = 'rgba(56,189,248,0.2)';
      else if (downSet.has(l.s.i) && downSet.has(l.t.i)) stroke = 'rgba(251,191,36,0.18)';
      else stroke = 'rgba(120,140,190,0.045)';
    } else if (hover) {
      if (l.t === hover || l.s === hover) { stroke = 'rgba(190,210,255,0.55)'; width = 1.5 * lw; }
    }
    ctx.strokeStyle = stroke; ctx.lineWidth = width;
    ctx.beginPath(); ctx.moveTo(l.s.x, l.s.y); ctx.lineTo(l.t.x, l.t.y); ctx.stroke();
  }

  // nodes
  for (const n of NODES) {
    if (!isVisible(n)) continue;
    const c = CAT[n.cat].color;
    let a = 1;
    if (hiOn && n !== sel) {
      if (upSet.has(n.i)) a = 0.95;
      else if (downSet.has(n.i)) a = 0.9;
      else a = 0.13;
    } else if (!hiOn && hover && n !== hover) {
      a = (IN.get(hover.i).includes(n.i) || OUT.get(hover.i).includes(n.i)) ? 0.95 : 0.35;
    }
    ctx.globalAlpha = a;
    ctx.beginPath();
    ctx.arc(n.x, n.y, n.r, 0, 6.283185307);
    ctx.fillStyle = c;
    ctx.fill();
    if (n === sel || n === hover) {
      ctx.lineWidth = 2 / cam.k; ctx.strokeStyle = '#fff'; ctx.stroke();
    } else if (hover && hoverNb.has(n.i)) {
      ctx.lineWidth = 1.5 / cam.k; ctx.strokeStyle = 'rgba(226,232,240,0.7)'; ctx.stroke();
    } else if (matchSet && matchSet.has(n.i)) {
      ctx.lineWidth = 2 / cam.k; ctx.strokeStyle = '#a78bfa'; ctx.stroke();
    }
    ctx.globalAlpha = 1;
  }

  // labels
  const zoomed = cam.k > 2.4;
  const fs = Math.min(13, 10.5 / cam.k * Math.max(1, Math.min(1.5, cam.k)));
  ctx.font = `500 ${fs}px -apple-system, "PingFang SC", sans-serif`;
  ctx.lineJoin = 'round';
  for (const n of NODES) {
    if (!isVisible(n)) continue;
    let show = false;
    if (labelMode === 1) show = true;
    else if (labelMode === 0) {
      // 悬停/选中时按"当前关注的子图"决定标谁，其余标签收起，免得整屏糊成一片
      if (hover && !hiOn) show = n === hover || hoverNb.has(n.i) || n.cat === 'C' || (matchSet && matchSet.has(n.i));
      else if (hiOn) show = true;   // 选中：全部名称都亮出来，无关节点已被压暗，不会被误读
      else show = n.cat === 'C' || n.rdep >= 8 || zoomed || (matchSet && matchSet.has(n.i));
    }
    if (!show) continue;
    let a = 0.9;
    if (hiOn && n !== sel) a = (upSet.has(n.i) || downSet.has(n.i)) ? 0.9 : 0.06;
    else if (hover && n !== hover && hoverNb.has(n.i)) a = 0.85;
    if (a < 0.1) continue;   // 压暗到看不清的节点不必再画字
    ctx.globalAlpha = a;
    // 默认排在节点下方；悬停/选中时沿"远离焦点节点"的方向排，避免挤成一团
    let lx = n.x, ly = n.y + n.r + 2.5 / cam.k, align = 'center', base = 'top';
    const focus = (hover && !hiOn && hoverNb.has(n.i)) ? hover : (hiOn && n !== sel ? sel : null);
    if (focus) {
      const dx = n.x - focus.x, dy = n.y - focus.y;
      const R = n.r + 5 / cam.k;
      if (Math.abs(dx) >= Math.abs(dy)) {
        lx = n.x + (dx >= 0 ? R : -R); ly = n.y;
        align = dx >= 0 ? 'left' : 'right'; base = 'middle';
      } else {
        ly = n.y + (dy >= 0 ? R : -R);
        base = dy >= 0 ? 'top' : 'bottom';
      }
    }
    ctx.textAlign = align; ctx.textBaseline = base;
    ctx.strokeStyle = 'rgba(6,10,20,0.92)';
    ctx.lineWidth = 3 / cam.k;
    ctx.strokeText(n.id, lx, ly);
    let fc = '#c3d4f5';
    if (n === sel || n === hover) fc = '#ffffff';
    else if (hover && hoverNb.has(n.i)) fc = '#a9bde3';
    else if (hiOn && n !== sel) fc = upSet.has(n.i) ? '#9ecbff' : (downSet.has(n.i) ? '#f5cf8a' : '#7b8aa6');
    ctx.fillStyle = fc;
    ctx.fillText(n.id, lx, ly);
    ctx.globalAlpha = 1;
  }
}

function frame() {
  tick();
  if (!inTable) draw();
  requestAnimationFrame(frame);
}

// ---------- interaction ----------
function pick(px, py) {
  const p = toWorld(px, py);
  let best = null, bestD = Infinity;
  for (const n of NODES) {
    if (!isVisible(n)) continue;
    const d = Math.hypot(p.x - n.x, p.y - n.y);
    if (d < n.r + 5 / cam.k && d < bestD) { best = n; bestD = d; }
  }
  return best;
}

function closure(node, dir) {
  const g = dir === 'up' ? OUT : IN;
  const seen = new Set(); const st = [...g.get(node.i)];
  while (st.length) {
    const m = st.pop();
    if (seen.has(m)) continue;
    seen.add(m); st.push(...g.get(m));
  }
  return seen;
}

function select(n) {
  sel = n;
  if (n) { upSet = closure(n, 'up'); downSet = closure(n, 'down'); }
  else { upSet = new Set(); downSet = new Set(); }
  renderDetail();
  alpha = Math.max(alpha, 0.06);
}

let dragging = null, panning = null, moved = false;

cv.addEventListener('pointerdown', e => {
  const rect = cv.getBoundingClientRect();
  const px = e.clientX - rect.left, py = e.clientY - rect.top;
  const n = pick(px, py);
  moved = false;
  if (n) {
    dragging = n; n.fx = n.x; n.fy = n.y;
    cv.classList.add('dragging');
  } else {
    panning = { px, py, cx: cam.x, cy: cam.y };
  }
  cv.setPointerCapture(e.pointerId);
});

cv.addEventListener('pointermove', e => {
  const rect = cv.getBoundingClientRect();
  const px = e.clientX - rect.left, py = e.clientY - rect.top;
  if (dragging) {
    moved = true;
    const p = toWorld(px, py);
    dragging.fx = p.x; dragging.fy = p.y;
    alpha = Math.max(alpha, 0.08);
    return;
  }
  if (panning) {
    moved = true;
    cam.x = panning.cx - (px - panning.px) / cam.k;
    cam.y = panning.cy - (py - panning.py) / cam.k;
    return;
  }
  const n = pick(px, py);
  if (n !== hover) {
    hover = n;
    hoverNb = n ? new Set([...(IN.get(n.i) || []), ...(OUT.get(n.i) || [])]) : new Set();
  }
  if (n) {
    tip.style.opacity = 1;
    tip.style.left = Math.min(px + 14, W - 240) + 'px';
    tip.style.top = (py + 16) + 'px';
    tip.textContent = `${n.id} · 被 ${n.rdep} 个直接依赖 / ${n.tdep} 个传递依赖`;
  } else tip.style.opacity = 0;
});

cv.addEventListener('pointerup', e => {
  if (dragging) {
    const n = dragging;
    if (!moved) { select(n === sel ? null : n); }
    else { setTimeout(() => { n.fx = null; n.fy = null; }, 0); }
    dragging = null;
    cv.classList.remove('dragging');
  } else if (panning && !moved) {
    select(null);
  }
  panning = null;
  cv.releasePointerCapture(e.pointerId);
});

cv.addEventListener('dblclick', e => {
  const rect = cv.getBoundingClientRect();
  const n = pick(e.clientX - rect.left, e.clientY - rect.top);
  if (!n) return;
  isolated = new Set([n.i, ...closure(n, 'up'), ...closure(n, 'down')]);
  select(n);
  fitTo(isolated);
});

cv.addEventListener('wheel', e => {
  e.preventDefault();
  const rect = cv.getBoundingClientRect();
  const px = e.clientX - rect.left, py = e.clientY - rect.top;
  const before = toWorld(px, py);
  const f = Math.exp(-e.deltaY * 0.0015);
  cam.k = Math.max(0.15, Math.min(6, cam.k * f));
  const after = toWorld(px, py);
  cam.x += before.x - after.x;
  cam.y += before.y - after.y;
}, { passive: false });

// ---------- UI ----------
function renderDetail() {
  const el = document.getElementById('detail');
  if (!sel) { el.innerHTML = '<span class="hint">点击任意节点查看它的上下游。</span>'; return; }
  const n = sel;
  const chips = (arr, empty) => arr.length
    ? arr.slice().sort((a, b) => b.rdep - a.rdep || a.id.localeCompare(b.id))
      .map(x => `<span class="chip" data-id="${x.id}">${x.id}</span>`).join('')
    : `<span class="hint">${empty}</span>`;
  el.innerHTML = `
    <div class="name">${n.id}</div>
    <span class="tag" style="color:${CAT[n.cat].color}">${CAT[n.cat].label}</span>
    ${n.onreq || n.cat === 'C' ? '' : '<span class="tag" style="color:#64748b">作为依赖装进来</span>'}
    <div class="desc">${n.desc || ''}</div>
    <h4>直接依赖 ${OUT.get(n.i).length}（它需要谁）</h4>
    <div class="chips">${chips(OUT.get(n.i).map(i => NODES[i]), '无，是个源头包')}</div>
    <h4>${n.cat === 'C' ? '声明的 formula 依赖' : '直接被依赖 ' + IN.get(n.i).length + '（谁需要它）'}</h4>
    <div class="chips">${chips(IN.get(n.i).map(i => NODES[i]), '无，没有任何已装包依赖它')}</div>
    <h4>传递影响面</h4>
    <div class="hint">上游共 ${upSet.size} 个包 · 下游共 ${downSet.size} 个包</div>`;
  el.querySelectorAll('.chip').forEach(c => {
    c.onclick = () => { const t = byId.get(c.dataset.id); if (t) { select(t); centerOn(t); } };
  });
}

function centerOn(n) {
  cam.x = n.x; cam.y = n.y;
  cam.k = Math.max(cam.k, 1.2);
  alpha = Math.max(alpha, 0.05);
}

function fitTo(set) {
  let minx = 1e9, miny = 1e9, maxx = -1e9, maxy = -1e9;
  for (const i of set) {
    const n = NODES[i];
    minx = Math.min(minx, n.x); maxx = Math.max(maxx, n.x);
    miny = Math.min(miny, n.y); maxy = Math.max(maxy, n.y);
  }
  if (minx > maxx) return;
  cam.x = (minx + maxx) / 2; cam.y = (miny + maxy) / 2;
  const k = Math.min(W / (maxx - minx + 160), H / (maxy - miny + 160));
  cam.k = Math.max(0.2, Math.min(2.2, k));
}

function fitAll() {
  const s = new Set();
  NODES.forEach(n => { if (isVisible(n)) s.add(n.i); });
  fitTo(s);
}

const legendEl = document.getElementById('legend');
function renderLegend() {
  legendEl.innerHTML = Object.entries(CAT).map(([k, v]) => {
    const c = NODES.filter(n => n.cat === k).length;
    return `<div data-cat="${k}" class="${catOff.has(k) ? 'off' : ''}">
      <span class="dot" style="background:${v.color}"></span>
      <span>${v.label}</span><b>${c}</b></div>`;
  }).join('');
  legendEl.querySelectorAll('div[data-cat]').forEach(d => {
    d.onclick = () => {
      const k = d.dataset.cat;
      catOff.has(k) ? catOff.delete(k) : catOff.add(k);
      renderLegend(); renderTable(); alpha = Math.max(alpha, 0.25);
    };
  });
}

const ST = DATA.stats || {};
document.getElementById('s-nodes').textContent = ST.formula ?? NODES.filter(n => n.cat !== 'C').length;
document.getElementById('s-links').textContent = ST.links ?? LINKS.length;
document.getElementById('s-a1').textContent = NODES.filter(n => n.cat === 'A1').length;
document.getElementById('s-b1').textContent = NODES.filter(n => n.cat === 'B1').length;

const q = document.getElementById('q');
q.addEventListener('input', () => {
  const v = q.value.trim().toLowerCase();
  if (!v) { matchSet = null; return; }
  matchSet = new Set(NODES.filter(n => n.id.toLowerCase().includes(v)).map(n => n.i));
  renderTable();
});
q.addEventListener('keydown', e => {
  if (e.key !== 'Enter') return;
  const v = q.value.trim().toLowerCase();
  if (!v) return;
  const hit = NODES.filter(n => n.id.toLowerCase() === v)[0]
    || NODES.filter(n => n.id.toLowerCase().includes(v))[0];
  if (hit) { select(hit); centerOn(hit); }
});

document.getElementById('btn-reset').onclick = () => {
  isolated = null; select(null); q.value = ''; matchSet = null;
  catOff = new Set(); renderLegend(); initPositions();
  tick(420); fitAll();
};
document.getElementById('btn-top').onclick = () => {
  const keep = new Set();
  NODES.forEach(n => {
    if (n.cat === 'A1' || n.cat === 'A2') { keep.add(n.i); OUT.get(n.i).forEach(i => keep.add(i)); }
  });
  NODES.forEach(n => {
    if (n.cat === 'C' && OUT.get(n.i).some(i => keep.has(i))) keep.add(n.i);
  });
  isolated = keep; select(null); fitTo(keep);
};
document.getElementById('btn-iso').onclick = () => {
  showOrphans = !showOrphans;
  document.getElementById('btn-iso').textContent = showOrphans ? '隐藏孤立点' : '显示孤立点';
  alpha = Math.max(alpha, 0.3);
};
document.getElementById('btn-lbl').onclick = () => {
  labelMode = (labelMode + 1) % 3;
  document.getElementById('btn-lbl').textContent = ['标签：自动', '标签：全部', '标签：关闭'][labelMode];
};
document.getElementById('btn-iso').textContent = '隐藏孤立点';

// ---------- 表格视图 ----------
const tvBody = document.getElementById('tv-body');
const btnView = document.getElementById('btn-view');
const CAT_ORDER = ['A1', 'A2', 'B1', 'B2', 'C'];
const TV_COLS = [
  { k: 'id', t: '名称', cls: 'nm' },
  { k: 'rdep', t: '直接被依赖', cls: 'num' },
  { k: 'tdep', t: '传递被依赖', cls: 'num' },
  { k: 'dep', t: '直接依赖', cls: 'num' },
  { k: 'ncask', t: 'cask', cls: 'dim' },
  { k: 'desc', t: '说明', cls: 'dim' },
];
let sortKey = 'rdep', sortDir = -1;

const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const tvVal = (n, k) => (k === 'ncask' ? (n.casks || []).length : n[k]);

function renderTable() {
  if (!inTable) return;
  const qv = (q.value || '').trim().toLowerCase();
  let html = '';
  for (const cat of CAT_ORDER) {
    if (catOff.has(cat)) continue;
    const rows = NODES.filter(n => n.cat === cat && (!qv || n.id.toLowerCase().includes(qv)));
    if (!rows.length && qv) continue;   // 搜索时不留空段落；没搜索时空分类也占位说明
    rows.sort((a, b) => {
      const x = tvVal(a, sortKey), y = tvVal(b, sortKey);
      if (typeof x === 'string' || typeof y === 'string') return String(x).localeCompare(String(y)) * sortDir;
      return ((x || 0) - (y || 0)) * sortDir;
    });
    html += `<h2><i style="background:${CAT[cat].color}"></i>${cat} ${CAT[cat].label}`
          + `<span class="cn">${rows.length} 个</span></h2>`;
    if (!rows.length) { html += '<div class="hint">没有。</div>'; continue; }
    html += '<table class="tv"><thead><tr>';
    for (const c of TV_COLS) {
      const on = c.k === sortKey;
      const cls = [c.cls, on ? 'on' : ''].filter(Boolean).join(' ');
      const arrow = on ? (sortDir < 0 ? ' ↓' : ' ↑') : '';
      html += `<th data-k="${c.k}"${cls ? ` class="${cls}"` : ''}>${c.t}${arrow}</th>`;
    }
    html += '</tr></thead><tbody>';
    for (const n of rows) {
      const cs = (n.casks || []).join(', ');
      html += `<tr data-i="${n.i}"><td class="nm">${esc(n.id)}</td>`
            + `<td class="num">${n.rdep}</td><td class="num">${n.tdep}</td><td class="num">${n.dep}</td>`
            + `<td class="dim">${cs ? esc(cs) : '—'}</td><td class="dim">${esc(n.desc || '')}</td></tr>`;
    }
    html += '</tbody></table>';
  }
  tvBody.innerHTML = html || '<div class="hint">没有匹配的包。</div>';
}

function setView(v) {
  inTable = v === 'table';
  document.body.classList.toggle('table', inTable);
  btnView.textContent = inTable ? '依赖图' : '表格视图';
  if (inTable) { tip.style.opacity = 0; renderTable(); }
  else { draw(); }
}
btnView.onclick = () => setView(inTable ? 'graph' : 'table');

tvBody.addEventListener('click', e => {
  const th = e.target.closest('th');
  if (th) {
    const k = th.dataset.k;
    if (k === sortKey) sortDir = -sortDir;
    else { sortKey = k; sortDir = (k === 'id' || k === 'desc') ? 1 : -1; }
    renderTable();
    return;
  }
  const tr = e.target.closest('tr[data-i]');
  if (!tr) return;
  const n = NODES[+tr.dataset.i];
  if (!n) return;
  setView('graph'); select(n); centerOn(n);
});

initPositions();
renderLegend();
// 预热布局，打开就是稳定形态而不是炸开的星云
tick(420);
fitAll();
frame();
</script>
</body>
</html>
