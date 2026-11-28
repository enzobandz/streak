{
// Tuckaway web preview. Rules and solver are a direct port of TuckawayCore (Swift).
const $ = (id) => document.getElementById(id);
let D = null;            // data.json
let K = {};              // kinds
const save = (() => { try { return JSON.parse(localStorage.getItem('tuckaway-demo') || '{}'); } catch { return {}; } })();
save.stars = save.stars || {};
save.hints = save.hints ?? 3;
const persist = () => { try { localStorage.setItem('tuckaway-demo', JSON.stringify(save)); } catch {} };

// ---------------------------------------------------------------- engine
const PRI = { k: 0, s: 1, c: 2, m: 3 };
function compile(L) {
  const P = L.pieces.map((p) => ({ kind: p[0], x: p[1], y: p[2], rot: p[3], layer: p[4], comp: p[5], grime: p[6], blk: p[7] }));
  const deps = P.map(() => []);
  P.forEach((p, i) => p.blk.forEach((b) => deps[b].push(i)));
  const specs = L.containers.map((c) => { const t = c.rule[0], v = c.rule.slice(2); return { t, v: t === 's' ? v.split(',') : v, cap: c.capacity, style: c.style, pri: PRI[t] }; });
  const comps = L.compartments || [], stains = L.stains || [];
  const compBlockedBy = P.map(() => []);
  comps.forEach((c, ci) => c.blockers.forEach((b) => compBlockedBy[b].push(ci)));
  return { L, P, deps, specs, comps, stains, n: P.length, compBlockedBy };
}
const clone = (s) => JSON.parse(JSON.stringify(s));
function initial(R) {
  const s = { removed: Array(R.n).fill(0), wiped: Array(R.n).fill(0), opened: R.comps.map(() => 0), scrubbed: R.stains.map(() => 0),
    tray: [], slots: Array(R.L.activeSlots).fill(null), next: 0, completed: 0, outcome: 'playing', moves: 0, peak: 0, bonus: 0 };
  settle(R, s, []);
  return s;
}
const isFree = (R, s, p) => !s.removed[p] && (R.P[p].comp < 0 || s.opened[R.P[p].comp]) && R.P[p].blk.every((b) => s.removed[b]);
const canOpen = (R, s, c) => !s.opened[c] && R.comps[c].blockers.every((b) => s.removed[b]);
const canScrub = (R, s, i) => !s.scrubbed[i] && R.stains[i].blockers.every((b) => s.removed[b]);
const cap = (R, s) => R.L.trayCapacity + s.bonus;
function accepts(R, slot, p) {
  const sp = R.specs[slot.spec];
  if (slot.filled.length >= sp.cap) return false;
  const k = K[R.P[p].kind];
  if (sp.t === 'k') return R.P[p].kind === sp.v;
  if (sp.t === 'c') return k.cat === sp.v;
  if (sp.t === 'm') return k.mat === sp.v && k.bin;
  return sp.v.some((c, i) => c === k.cat && !(slot.mask & (1 << i)));
}
function bestSlot(R, s, p) {
  let best = -1, pri = 99;
  s.slots.forEach((sl, i) => { if (sl && accepts(R, sl, p) && R.specs[sl.spec].pri < pri) { pri = R.specs[sl.spec].pri; best = i; } });
  return best;
}
function acceptingSlots(R, s, p) {
  return s.slots.map((sl, i) => [sl, i]).filter(([sl]) => sl && accepts(R, sl, p)).sort((a, b) => R.specs[a[0].spec].pri - R.specs[b[0].spec].pri).map((x) => x[1]);
}
function place(R, slot, p) {
  const sp = R.specs[slot.spec];
  if (sp.t === 's') { const k = K[R.P[p].kind]; const i = sp.v.findIndex((c, j) => c === k.cat && !(slot.mask & (1 << j))); if (i >= 0) slot.mask |= 1 << i; }
  slot.filled.push(p);
}
function hasSafe(R, s) {
  if (s.outcome !== 'playing') return false;
  if (s.completed === R.specs.length) return true;
  if (R.comps.some((_, c) => canOpen(R, s, c))) return true;
  const space = s.tray.length < cap(R, s);
  for (let p = 0; p < R.n; p++) if (isFree(R, s, p) && (space || bestSlot(R, s, p) >= 0)) return true;
  return false;
}
function settle(R, s, ev) {
  let changed = true;
  while (changed) {
    changed = false;
    s.slots.forEach((sl, i) => { if (sl && sl.filled.length >= R.specs[sl.spec].cap) { ev.push({ e: 'done', slot: i, spec: sl.spec }); s.slots[i] = null; s.completed++; changed = true; } });
    for (let i = 0; i < s.slots.length; i++) if (!s.slots[i] && s.next < R.specs.length) { s.slots[i] = { spec: s.next, filled: [], mask: 0 }; ev.push({ e: 'arrive', slot: i, spec: s.next }); s.next++; changed = true; }
    if (!changed) for (let ti = 0; ti < s.tray.length; ti++) {
      const p = s.tray[ti], d = bestSlot(R, s, p);
      if (d >= 0) { s.tray.splice(ti, 1); place(R, s.slots[d], p); ev.push({ e: 'trayIn', p, slot: d }); changed = true; break; }
    }
  }
  const clean = s.scrubbed.every(Boolean);
  if (s.completed === R.specs.length && clean) { s.outcome = 'won'; ev.push({ e: 'won' }); }
  else if (!hasSafe(R, s)) { s.outcome = 'lost'; ev.push({ e: 'lost' }); }
}
// move: {t:'c',p,to:'auto'|'tray'|slot} | {t:'o',c} | {t:'w',p} | {t:'s',i}
function apply(R, s, m, shield) {
  if (s.outcome !== 'playing') return { err: 'over' };
  const ev = [];
  if (m.t === 'o') { if (!canOpen(R, s, m.c)) return { err: 'blocked' }; s.opened[m.c] = 1; ev.push({ e: 'open', c: m.c }); }
  else if (m.t === 's') {
    if (!canScrub(R, s, m.i)) return { err: 'covered' };
    s.scrubbed[m.i] = 1; s.moves++; ev.push({ e: 'scrub', i: m.i });
    if (s.completed === R.specs.length && s.scrubbed.every(Boolean)) { s.outcome = 'won'; ev.push({ e: 'won' }); }
    return { ev };
  } else if (m.t === 'w') { if (!isFree(R, s, m.p) || !R.P[m.p].grime || s.wiped[m.p]) return { err: 'clean' }; s.wiped[m.p] = 1; s.moves++; return { ev: [{ e: 'wipe', p: m.p }] }; }
  else {
    const p = m.p;
    if (!isFree(R, s, p)) return { err: 'notFree' };
    if (R.P[p].grime && !s.wiped[p]) { s.wiped[p] = 1; ev.push({ e: 'wipe', p }); }
    let d;
    if (m.to === 'auto') d = bestSlot(R, s, p);
    else if (m.to === 'tray') { if (bestSlot(R, s, p) >= 0) return { err: 'fits' }; d = -1; }
    else { const sl = s.slots[m.to]; if (!sl || !accepts(R, sl, p)) return { err: 'wrongBasket' }; d = m.to; }
    if (d >= 0) { place(R, s.slots[d], p); s.removed[p] = 1; ev.push({ e: 'placed', p, slot: d }); }
    else {
      if (s.tray.length >= cap(R, s)) {
        if (shield) return { err: 'shield' };
        s.removed[p] = 1; s.moves++; s.outcome = 'lost'; ev.push({ e: 'lost' }); return { ev };
      }
      s.removed[p] = 1; s.tray.push(p); s.peak = Math.max(s.peak, s.tray.length); ev.push({ e: 'tray', p, index: s.tray.length - 1 });
    }
  }
  s.moves++;
  settle(R, s, ev);
  return { ev };
}

// ---------------------------------------------------------------- solver (port of Solver.swift)
function solve(R, start, budget) {
  const seen = new Set(); let nodes = 0, hit = false; const path = [];
  const key = (s) => s.removed.join('') + s.opened.join('') + s.scrubbed.join('') + '|' + s.tray.map((p) => R.P[p].kind).sort().join(',') + '|' +
    s.slots.map((x) => (x ? x.spec + ':' + x.filled.length + ':' + x.mask : '-')).join(',') + '|' + s.next;
  const neededSoon = (s, p) => {
    for (const sl of s.slots) if (sl && staticAcc(sl.spec, p)) return 0;
    for (let i = s.next; i < R.specs.length; i++) if (staticAcc(i, p)) return 1 + i - s.next;
    return 50;
  };
  const staticAcc = (si, p) => { const sp = R.specs[si], k = K[R.P[p].kind]; return sp.t === 'k' ? R.P[p].kind === sp.v : sp.t === 'c' ? k.cat === sp.v : sp.t === 'm' ? k.mat === sp.v && k.bin : sp.v.includes(k.cat); };
  const unlock = (s, p) => { let v = 0; for (const d of R.deps[p]) if (!s.removed[d]) v += R.P[d].blk.every((b) => b === p || s.removed[b]) ? 3 : 1; for (const c of R.compBlockedBy[p]) if (!s.opened[c]) v += 2 * R.comps[c].contents.length; return v; };
  function forced(s) {
    let prog = true;
    while (prog && s.outcome === 'playing') {
      prog = false;
      for (let i = 0; i < R.stains.length; i++) if (canScrub(R, s, i)) { apply(R, s, { t: 's', i }); path.push({ t: 's', i }); prog = true; if (s.outcome !== 'playing') return; }
      for (let c = 0; c < R.comps.length; c++) if (canOpen(R, s, c)) { apply(R, s, { t: 'o', c }); path.push({ t: 'o', c }); prog = true; if (s.outcome !== 'playing') return; }
      for (let p = 0; p < R.n; p++) if (isFree(R, s, p)) {
        const b = bestSlot(R, s, p);
        if (b >= 0 && R.specs[s.slots[b].spec].t === 'k') { apply(R, s, { t: 'c', p, to: b }); path.push({ t: 'c', p, to: b }); prog = true; if (s.outcome !== 'playing') return; }
      }
    }
  }
  function branch(s) {
    const pl = [], tr = [], leaf = new Set(), space = s.tray.length < cap(R, s);
    for (let p = 0; p < R.n; p++) if (isFree(R, s, p)) {
      const sl = acceptingSlots(R, s, p);
      if (sl.length) sl.forEach((i) => pl.push([R.specs[s.slots[i].spec].pri * 10 - unlock(s, p), { t: 'c', p, to: i }]));
      else if (space) { const u = unlock(s, p); if (!u) { if (leaf.has(R.P[p].kind)) continue; leaf.add(R.P[p].kind); } tr.push([Math.min(neededSoon(s, p), 50) * 4 - u * 3, { t: 'c', p, to: 'tray' }]); }
    }
    pl.sort((a, b) => a[0] - b[0]); tr.sort((a, b) => a[0] - b[0]);
    return pl.concat(tr).map((x) => x[1]);
  }
  function dfs(s0) {
    const s = clone(s0), mark = path.length;
    forced(s);
    if (s.outcome === 'won') return true;
    if (s.outcome !== 'playing' || ++nodes > budget) { if (nodes > budget) hit = true; path.length = mark; return false; }
    const k = key(s); if (seen.has(k)) { path.length = mark; return false; } seen.add(k);
    for (const m of branch(s)) {
      const t = clone(s); if (apply(R, t, m).err) continue;
      path.push(m); if (dfs(t)) return true; path.pop(); if (hit) break;
    }
    path.length = mark; return false;
  }
  if (start.outcome === 'won') return { ok: true, path: [] };
  const ok = dfs(start);
  return { ok, path: ok ? path : [], hit };
}

// ---------------------------------------------------------------- audio
const audio = { ctx: null, buf: {}, on: save.sound !== false, music: null };
async function initAudio() {
  if (audio.ctx) return;
  try {
    audio.ctx = new (window.AudioContext || window.webkitAudioContext)();
    await Promise.all(D.sounds.map(async (n) => { try { const r = await fetch(`snd/${n}.mp3`); audio.buf[n] = await audio.ctx.decodeAudioData(await r.arrayBuffer()); } catch {} }));
    const r = await fetch('snd/music.mp3'); audio.musicBuf = await audio.ctx.decodeAudioData(await r.arrayBuffer());
    startMusic();
  } catch {}
}
function play(n, vol = 0.8) {
  if (!audio.on || !audio.ctx || !audio.buf[n]) return;
  const src = audio.ctx.createBufferSource(), g = audio.ctx.createGain();
  src.buffer = audio.buf[n]; g.gain.value = vol; src.connect(g).connect(audio.ctx.destination); src.start();
}
function startMusic() {
  if (!audio.on || !audio.musicBuf || audio.music) return;
  const src = audio.ctx.createBufferSource(), g = audio.ctx.createGain();
  src.buffer = audio.musicBuf; src.loop = true; g.gain.value = 0.28; src.connect(g).connect(audio.ctx.destination); src.start(); audio.music = src;
}
function toggleSound() {
  audio.on = !audio.on; save.sound = audio.on; persist();
  $('waves').style.opacity = audio.on ? 1 : 0.15;
  if (!audio.on && audio.music) { audio.music.stop(); audio.music = null; } else startMusic();
}
const pickSound = (kind) => play(`pick_${K[kind].snd}_1`, 0.7);
const buzz = (ms) => { try { navigator.vibrate && navigator.vibrate(ms); } catch {} };

// ---------------------------------------------------------------- game state & UI
let R = null, st = null, hist = [], level = 0, hintsUsed = 0, gen = 0, lay = null, pressTimer = null;
const field = $('field'), shelf = $('shelf'), tray = $('tray');
const img = (src, cls, style) => `<img src="img/${src}.webp" class="${cls || ''}" style="${style || ''}" alt="" draggable="false">`;
const TUT = {
  tapToTuck: ['Tap to tuck', 'Tap an item and it flies into the basket that wants it.'],
  tray: ['The holding tray', 'Items with no basket yet wait in the tray and hop in as soon as their basket arrives. If the tray is full and nothing fits, the room can’t be finished.'],
  layers: ['Piles', 'Shaded items are underneath something. Clear what’s on top first. Hold the room to peek underneath.'],
  nextUp: ['Next up', 'The small pictures on the right show which baskets come next. Plan ahead!'],
  drawers: ['Drawers and cabinets', 'Tap furniture to open it. It’s free, but anything resting on it has to go first.'],
  categoryBins: ['Any-item baskets', '“Any” baskets take any item of that kind. Drag an item onto a basket to choose exactly where it goes.'],
  grime: ['Deep clean', 'Dusty items need a quick wipe: tap once to clean, again to tuck.'],
  materialBins: ['Material bins', 'A bin with a material badge takes anything clearly made of that material.'],
  capacities: ['Different sizes', 'Baskets can hold 2, 3 or 4 items. The dots show how many.'],
  outfitSets: ['One of each', 'Set boxes want exactly one item from each group shown.'],
  peek: ['Peek', 'Touch and hold the room to see what’s hidden underneath.'],
};

function layout() {
  const g = $('game'), W = g.clientWidth, H = g.clientHeight;
  const slots = R.L.activeSlots, showNext = R.specs.length > slots;
  const avail = W - 24 - (showNext ? 66 : 0);
  const cw = Math.min(avail / slots - 8, 160), ch = cw * 300 / 360;
  shelf.style.height = ch + 6 + 'px';
  const wrap = $('fieldWrap');
  const side = Math.max(160, Math.min(W - 12, wrap.clientHeight - 6));
  field.style.width = field.style.height = side + 'px';
  // backdrop: cover, then slide so the painted shelf sits under the containers
  const shelfBottom = shelf.offsetTop + shelf.offsetHeight - 4;
  let bw = W, bh = W * 1278 / 590; if (bh < H) { bh = H; bw = H * 590 / 1278; }
  const off = Math.min(0, Math.max(H - bh, shelfBottom - 0.335 * bh));
  g.style.backgroundSize = `${bw}px ${bh}px`; g.style.backgroundPosition = `${(W - bw) / 2}px ${off}px`;
  lay = { cw, ch, side, u: side / 1000 };
}

function contHTML(slotIdx, sl) {
  const sp = R.specs[sl.spec], { cw, ch } = lay;
  const items = sl.filled.map((p, i) => itemImg(sp, i, R.P[p].kind, p)).join('');
  let plate = '';
  const ps = `left:${cw * 130 / 360}px;top:${ch * 214 / 300}px;width:${cw * 100 / 360}px;height:${ch * 56 / 300}px`;
  if (sp.t === 'k') plate = img('obj_' + sp.v, '', '');
  else if (sp.t === 'm') plate = img('material_' + sp.v, '', '');
  else if (sp.t === 'c') plate = img('obj_' + exampleOf(sp.v), '', '') + 'Any';
  else plate = sp.v.map((c) => img('obj_' + exampleOf(c), '', 'height:70%')).join('');
  const dots = Array.from({ length: sp.cap }, (_, i) => `<i class="${i < sl.filled.length ? 'on' : ''}"></i>`).join('');
  return `<div class="cont" data-slot="${slotIdx}" style="width:${cw}px;height:${ch}px">${img(`container_${sp.style}_back`)}<div class="items">${items}</div>${img(`container_${sp.style}_front`)}<div class="plate" style="${ps}">${plate}</div><div class="dots" style="top:${ch * 0.93}px">${dots}</div></div>`;
}
function itemPos(sp, i) {
  const { cw, ch } = lay, c = Math.max(1, sp.cap), spread = cw * 0.56, size = cw * 0.4;
  const x = cw / 2 + (c === 1 ? 0 : -spread / 2 + spread * i / (c - 1)) - size / 2;
  const y = ch / 2 - (ch * 0.02 + (i % 2) * ch * 0.05) - size / 2;
  return { x, y, size };
}
const itemImg = (sp, i, kind, p) => { const q = itemPos(sp, i); return img('obj_' + kind, '', `left:${q.x}px;top:${q.y}px;width:${q.size}px;height:${q.size}px`).replace('<img', `<img data-p="${p}"`); };
function exampleOf(cat) {
  const env = R.L.pieces.find((p) => K[p[0]] && K[p[0]].cat === cat);
  return env ? env[0] : Object.keys(K).find((k) => K[k].cat === cat);
}

function renderShelf() {
  const slotsHTML = st.slots.map((sl, i) => (sl ? contHTML(i, sl) : `<div class="cont" data-slot="${i}" style="width:${lay.cw}px;height:${lay.ch}px"></div>`)).join('');
  let next = '';
  if (R.specs.length > R.L.activeSlots) {
    const up = R.specs.slice(st.next, st.next + 2).map((sp) => (sp.t === 'k' ? 'obj_' + sp.v : sp.t === 'm' ? 'material_' + sp.v : 'obj_' + exampleOf(sp.t === 's' ? sp.v[0] : sp.v)));
    next = `<div class="next">Next${up.map((s) => img(s)).join('') || '<div style="font-size:20px;color:#5ca46b">✓</div>'}</div>`;
  }
  shelf.innerHTML = `<div class="slots">${slotsHTML}</div>${next}`;
}
function renderTray() {
  const n = Math.min(cap(R, st), 8);
  let h = '';
  for (let i = 0; i < n; i++) { const p = st.tray[i]; h += `<div class="cell">${p !== undefined ? img('obj_' + R.P[p].kind).replace('<img', `<img data-p="${p}"`) : ''}</div>`; }
  tray.innerHTML = h + `<span class="count">${st.tray.length}/${cap(R, st)}</span>`;
  tray.classList.toggle('warn', st.tray.length >= cap(R, st) - 1);
}
function renderField() {
  const u = lay.u;
  let h = '';
  R.stains.forEach((s, i) => { if (!st.scrubbed[i]) { const d = s.r * 2.6 * u; h += img(`stain_${1 + (i % 3)}`, 'stain', `left:${s.x * u - d / 2}px;top:${s.y * u - d / 2}px;width:${d}px;height:${d}px;z-index:0`).replace('<img', `<img data-s="${i}"`); } });
  R.comps.forEach((c, i) => { h += img(`furniture_${c.style}_${st.opened[i] ? 'open' : 'closed'}`, 'furn', `left:${(c.x - c.w * 0.54) * u}px;top:${(c.y - c.h * 0.575) * u}px;width:${c.w * u * 1.08}px;height:${c.h * u * 1.15}px;z-index:1`).replace('<img', `<img data-c="${i}"`); });
  R.P.forEach((p, i) => {
    if (st.removed[i]) return;
    const d = [0, 46, 58, 70][K[p.kind].size] * 2.5 * u;
    const hidden = p.comp >= 0 && !st.opened[p.comp];
    const cls = ['pc', isFree(R, st, i) ? 'free' : 'blk', p.grime && !st.wiped[i] ? 'grime' : '', hidden ? 'ghost' : ''].join(' ');
    h += img('obj_' + p.kind, cls, `left:${p.x * u - d / 2}px;top:${p.y * u - d / 2}px;width:${d}px;height:${d}px;transform:rotate(${p.rot}deg);z-index:${p.comp >= 0 ? 2 : 10 + p.layer}`).replace('<img', `<img data-p="${i}"`);
  });
  field.innerHTML = h;
  const total = R.n + R.stains.length + R.comps.length;
  const done = st.removed.filter(Boolean).length - st.tray.length + st.scrubbed.filter(Boolean).length + st.opened.filter(Boolean).length;
  $('progBar').style.width = Math.round(100 * done / total) + '%';
}
function renderAll() { renderShelf(); renderField(); renderTray(); $('undoBtn').disabled = !hist.length; $('hintCount').textContent = save.hints; }

// ---------------------------------------------------------------- animation helpers
function fly(src, from, to, dur = 300) {
  const el = document.createElement('img');
  el.src = src; el.className = 'fly';
  Object.assign(el.style, { left: from.left + 'px', top: from.top + 'px', width: from.width + 'px', height: from.height + 'px' });
  document.body.appendChild(el);
  const dx = to.left - from.left, dy = to.top - from.top, sc = to.width / from.width;
  const a = el.animate([{ transform: 'translate(0,0) scale(1)' }, { transform: `translate(${dx / 2}px,${dy / 2 - 50}px) scale(${(1 + sc) / 2 * 1.08})`, offset: 0.5 }, { transform: `translate(${dx}px,${dy}px) scale(${sc})` }],
    { duration: dur, easing: 'cubic-bezier(.4,.1,.3,1)', fill: 'forwards' });
  return a.finished.catch(() => {}).then(() => el.remove());
}
function sparkle(rect, n = 6) {
  for (let i = 0; i < n; i++) {
    const s = document.createElement('img'); s.src = 'img/sparkle.webp'; s.className = 'spark';
    s.style.left = rect.left + rect.width / 2 + (Math.random() - 0.5) * rect.width + 'px'; s.style.top = rect.top + rect.height / 2 + (Math.random() - 0.5) * rect.height + 'px';
    document.body.appendChild(s);
    s.animate([{ opacity: 0, transform: 'scale(.4)' }, { opacity: 1, transform: 'scale(1) rotate(45deg)', offset: 0.3 }, { opacity: 0, transform: 'translateY(-24px) scale(.6) rotate(90deg)' }], { duration: 650, easing: 'ease-out' }).finished.then(() => s.remove());
  }
}
const contEl = (slot) => shelf.querySelector(`.cont[data-slot="${slot}"]`);
function itemTarget(slot, index) {
  const c = contEl(slot); if (!c) return null;
  const r = c.getBoundingClientRect(), sl = st.slots[slot];
  const spec = sl ? R.specs[sl.spec] : null;
  const q = itemPos(spec || { cap: 3 }, index);
  return { left: r.left + q.x, top: r.top + q.y, width: q.size, height: q.size };
}
function finishAnimations() { gen++; document.querySelectorAll('.fly,.spark').forEach((e) => e.remove()); }

// ---------------------------------------------------------------- moves
async function doMove(m) {
  finishAnimations();
  const my = gen;
  const srcEl = m.p !== undefined ? field.querySelector(`img[data-p="${m.p}"]`) : null;
  const from = srcEl ? srcEl.getBoundingClientRect() : null;
  const prev = clone(st), s = clone(st);
  const res = apply(R, s, m, true);
  if (res.err) { refuse(res.err, srcEl); return; }
  hist.push(prev); st = s; clearHint();
  const ev = res.ev;
  // tray rects before re-render (for items flowing out of the tray)
  const trayRects = {}; tray.querySelectorAll('img[data-p]').forEach((e) => (trayRects[e.dataset.p] = e.getBoundingClientRect()));
  const placedCount = {};
  const flights = [];
  // phase A: field updates now, items fly to the *current* shelf/tray
  const oldShelfState = prev.slots;
  renderField();
  for (const e of ev) {
    if (e.e === 'wipe') { play('wipe'); if (from) sparkle(from, 5); buzz(10); }
    if (e.e === 'open') { play(R.comps[e.c].style === 'drawer' ? 'drawer_open' : R.comps[e.c].style === 'lidbox' ? 'box_open' : 'cabinet_open'); buzz(15); }
    if (e.e === 'scrub') { play('scrub'); const el = field.querySelector(`img[data-s="${e.i}"]`); buzz(10); if (el) sparkle(el.getBoundingClientRect(), 6); }
    if (e.e === 'placed' && from) {
      const base = oldShelfState[e.slot] ? oldShelfState[e.slot].filled.length : 0;
      placedCount[e.slot] = (placedCount[e.slot] || 0) + 1;
      const sp = R.specs[oldShelfState[e.slot].spec], c = contEl(e.slot);
      if (c) { const r = c.getBoundingClientRect(), q = itemPos(sp, base + placedCount[e.slot] - 1); pickSound(R.P[e.p].kind); buzz(12); flights.push(fly(`img/obj_${R.P[e.p].kind}.webp`, from, { left: r.left + q.x, top: r.top + q.y, width: q.size, height: q.size })); }
    }
    if (e.e === 'tray' && from) {
      const cell = tray.querySelectorAll('.cell')[e.index];
      if (cell) { const r = cell.getBoundingClientRect(); pickSound(R.P[e.p].kind); buzz(8); flights.push(fly(`img/obj_${R.P[e.p].kind}.webp`, from, { left: r.left + r.width * 0.06, top: r.top + r.height * 0.06, width: r.width * 0.88, height: r.height * 0.88 })); }
    }
  }
  await Promise.all(flights);
  if (my !== gen) return;
  const completed = ev.filter((e) => e.e === 'done');
  if (ev.some((e) => e.e === 'tray')) play('tray_in', 0.6);
  if (completed.length) {
    // show the finished item inside the old container, then lift it away
    for (const e of ev.filter((x) => x.e === 'placed')) {
      const c = contEl(e.slot); if (!c) continue;
      const sp = R.specs[e.slot !== undefined && oldShelfState[e.slot] ? oldShelfState[e.slot].spec : 0];
      c.querySelector('.items').insertAdjacentHTML('beforeend', itemImg(sp, c.querySelectorAll('.items img').length, R.P[e.p].kind, e.p));
      c.querySelectorAll('.dots i').forEach((d, i) => d.classList.toggle('on', i < c.querySelectorAll('.items img').length));
    }
    play('container_complete'); buzz([10, 30, 10]);
    const anims = completed.map((e) => { const c = contEl(e.slot); if (!c) return Promise.resolve(); sparkle(c.getBoundingClientRect(), 10); return c.animate([{ transform: 'none', opacity: 1 }, { transform: 'scale(1.1)', opacity: 1, offset: 0.3 }, { transform: 'translateY(-30px) scale(.7)', opacity: 0 }], { duration: 380, easing: 'ease-in', fill: 'forwards' }).finished.catch(() => {}); });
    await Promise.all(anims);
    if (my !== gen) return;
  } else if (ev.some((e) => e.e === 'placed')) play(`pick_${K[R.P[ev.find((e) => e.e === 'placed').p].kind].snd}_1`, 0.35);
  // phase C: final shelf & tray; new containers slide in; tray items flow into them
  renderShelf(); renderTray(); $('undoBtn').disabled = !hist.length;
  for (const e of ev.filter((x) => x.e === 'arrive')) { const c = contEl(e.slot); if (c) c.animate([{ transform: 'translateX(120%)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 320, easing: 'cubic-bezier(.2,.8,.3,1)' }); play('container_arrive', 0.4); }
  const outs = [];
  for (const e of ev.filter((x) => x.e === 'trayIn')) {
    const dest = shelf.querySelector(`.cont img[data-p="${e.p}"]`), r0 = trayRects[e.p];
    if (dest && r0) { dest.style.visibility = 'hidden'; outs.push(fly(`img/obj_${R.P[e.p].kind}.webp`, r0, dest.getBoundingClientRect(), 320).then(() => (dest.style.visibility = ''))); }
  }
  await Promise.all(outs);
  if (my !== gen) return;
  if (st.outcome === 'won') setTimeout(() => my === gen && win(), 250);
  if (st.outcome === 'lost') setTimeout(() => my === gen && lose(), 250);
}

function refuse(err, el) {
  play('refuse', 0.5); buzz(30);
  if (el) el.animate([{ translate: '0' }, { translate: '-6px' }, { translate: '6px' }, { translate: '0' }], { duration: 220 });
  const msg = { shield: 'The tray is full and nothing fits that item yet. Try another one, or undo.', blocked: 'Move what’s resting on it first.', wrongBasket: 'That basket wants something else.' }[err];
  if (msg) toast(msg);
}
let toastT = 0;
function toast(t) { const el = $('toast'); el.textContent = t; el.classList.add('show'); clearTimeout(toastT); toastT = setTimeout(() => el.classList.remove('show'), 2600); }

// ---------------------------------------------------------------- input: tap, drag, peek
let drag = null;
field.addEventListener('pointerdown', (ev) => {
  if (!st || st.outcome !== 'playing') return;
  initAudio();
  const fr = field.getBoundingClientRect(), x = (ev.clientX - fr.left) / lay.u, y = (ev.clientY - fr.top) / lay.u;
  // topmost free piece within reach (generous touch target)
  let best = -1, bz = -1;
  R.P.forEach((p, i) => {
    if (!isFree(R, st, i)) return;
    const r = Math.max([0, 46, 58, 70][K[p.kind].size] * 1.05, 24 / lay.u);
    if (Math.hypot(p.x - x, p.y - y) <= r) { const z = p.comp >= 0 ? 2 : 10 + p.layer; if (z > bz) { bz = z; best = i; } }
  });
  if (best >= 0) {
    const el = field.querySelector(`img[data-p="${best}"]`);
    drag = { p: best, el, x0: ev.clientX, y0: ev.clientY, moved: false };
    field.setPointerCapture(ev.pointerId);
    if (el) el.style.scale = '1.12';
    return;
  }
  const fi = R.comps.findIndex((c, i) => !st.opened[i] && Math.abs(x - c.x) <= c.w * 0.54 && Math.abs(y - c.y) <= c.h * 0.575);
  if (fi >= 0) { if (canOpen(R, st, fi)) doMove({ t: 'o', c: fi }); else refuse('blocked', null); return; }
  const si = R.stains.findIndex((t, i) => !st.scrubbed[i] && Math.hypot(t.x - x, t.y - y) <= t.r * 1.3);
  if (si >= 0 && canScrub(R, st, si)) { doMove({ t: 's', i: si }); return; }
  pressTimer = setTimeout(() => { field.classList.add('peek'); buzz(8); }, 420);
});
field.addEventListener('pointermove', (ev) => {
  if (!drag) { return; }
  const dx = ev.clientX - drag.x0, dy = ev.clientY - drag.y0;
  if (!drag.moved && Math.hypot(dx, dy) > 9) {
    drag.moved = true;
    acceptingSlots(R, st, drag.p).forEach((s) => contEl(s) && contEl(s).classList.add('hl'));
  }
  if (drag.moved && drag.el) { drag.el.style.translate = `${dx}px ${dy - 24}px`; drag.el.style.zIndex = 999; }
});
const endPress = () => { clearTimeout(pressTimer); field.classList.remove('peek'); };
field.addEventListener('pointerup', (ev) => {
  endPress();
  if (!drag) return;
  const d = drag; drag = null;
  shelf.querySelectorAll('.hl').forEach((e) => e.classList.remove('hl'));
  if (d.el) { d.el.style.scale = ''; }
  if (!d.moved) { if (R.P[d.p].grime && !st.wiped[d.p]) doMove({ t: 'w', p: d.p }); else doMove({ t: 'c', p: d.p, to: 'auto' }); return; }
  const x = ev.clientX, y = ev.clientY - 24;
  const c = [...shelf.querySelectorAll('.cont')].find((e) => { const r = e.getBoundingClientRect(); return x > r.left - 10 && x < r.right + 10 && y > r.top - 20 && y < r.bottom + 20; });
  const tr = tray.getBoundingClientRect();
  const snapBack = () => { if (d.el) { d.el.style.translate = ''; d.el.style.zIndex = ''; } };
  if (c && st.slots[+c.dataset.slot]) { snapBack(); doMove({ t: 'c', p: d.p, to: +c.dataset.slot }); }
  else if (y > tr.top - 30 && y < tr.bottom + 10) { snapBack(); doMove({ t: 'c', p: d.p, to: bestSlot(R, st, d.p) >= 0 ? 'auto' : 'tray' }); }
  else if (d.el) { d.el.animate([{ translate: d.el.style.translate }, { translate: '0 0' }], { duration: 180, easing: 'ease-out' }); snapBack(); }
});
field.addEventListener('pointercancel', () => { endPress(); if (drag && drag.el) { drag.el.style.translate = ''; drag.el.style.scale = ''; } drag = null; shelf.querySelectorAll('.hl').forEach((e) => e.classList.remove('hl')); });

// ---------------------------------------------------------------- hints, undo, restart
function clearHint() { field.querySelectorAll('.ring').forEach((e) => e.remove()); shelf.querySelectorAll('.hl').forEach((e) => e.classList.remove('hl')); }
function hint() {
  if (!st || st.outcome !== 'playing') return;
  if (save.hints <= 0) { toast('Out of hints for this preview. Undo is always free.'); return; }
  const r = solve(R, st, 20000);
  if (r.ok && r.path.length) {
    save.hints--; hintsUsed++; persist(); $('hintCount').textContent = save.hints; play('hint', 0.6);
    const m = r.path[0];
    if (m.p !== undefined) {
      const p = R.P[m.p], d = [0, 46, 58, 70][K[p.kind].size] * 2.7 * lay.u;
      field.insertAdjacentHTML('beforeend', `<div class="ring" style="left:${p.x * lay.u - d / 2}px;top:${p.y * lay.u - d / 2}px;width:${d}px;height:${d}px"></div>`);
      if (typeof m.to === 'number' && contEl(m.to)) contEl(m.to).classList.add('hl');
    } else if (m.t === 'o') toast('Open the furniture next.');
    else if (m.t === 's') toast('Scrub the stain next.');
    setTimeout(clearHint, 3500);
    return;
  }
  for (let i = hist.length - 1, n = 1; i >= 0 && n <= 30; i--, n++) {
    if (solve(R, hist[i], 3000).ok) { toast(`This room can’t be finished from here. Undo ${n} move${n > 1 ? 's' : ''} to get back on track.`); return; }
  }
  toast('Take your time. There’s no rush.');
}
function undo() { if (!hist.length) return; finishAnimations(); st = hist.pop(); closeOverlay(); play('undo', 0.6); renderAll(); }
function restart() { finishAnimations(); st = initial(R); hist = []; hintsUsed = 0; closeOverlay(); renderAll(); }

// ---------------------------------------------------------------- results
function starsFor() { let s = 1; if (st.peak * 2 <= R.L.trayCapacity) s++; if (!hintsUsed) s++; return s; }
function win() {
  const stars = starsFor();
  save.stars[level] = Math.max(save.stars[level] || 0, stars); save.cleared = Math.max(save.cleared || 0, level + 1); persist();
  play('win'); buzz([20, 40, 20, 40, 60]);
  sparkle(field.getBoundingClientRect(), 18);
  const half = st.peak * 2 <= R.L.trayCapacity;
  overlay(`<div class="card"><h2>Room tidied!</h2>
    <div class="stars">${[0, 1, 2].map((i) => img(i < stars ? 'ui_star' : 'ui_star_empty', '', `transform:scale(${i < stars ? 1 : 0.85})`)).join('')}</div>
    <ul class="why"><li class="ok">✓ Room finished</li><li class="${half ? 'ok' : ''}">${half ? '✓' : '○'} Tray never more than half full</li><li class="${hintsUsed ? '' : 'ok'}">${hintsUsed ? '○' : '✓'} No hints used</li></ul>
    ${level + 1 < D.levels.length ? '<button class="big" id="nextBtn">Next room</button>' : '<p>That’s the end of the preview. The full game has 1,470 levels.</p>'}
    <div class="row"><button class="btn2" id="replayBtn">Replay</button><button class="btn2" id="homeBtn2">Home</button></div></div>`);
  $('nextBtn') && ($('nextBtn').onclick = () => startLevel(level + 1));
  $('replayBtn').onclick = () => startLevel(level);
  $('homeBtn2').onclick = goHome;
  $('overlay').querySelectorAll('.stars img').forEach((e, i) => e.animate([{ transform: 'scale(0)' }, { transform: 'scale(1.25)', offset: 0.6 }, { transform: e.style.transform || 'scale(1)' }], { duration: 420, delay: 200 + i * 220, fill: 'backwards' }));
}
function lose() {
  play('lose', 0.6); buzz(60);
  overlay(`<div class="card"><h2>The tray is full</h2><p>Nothing left fits an open basket and the tray has no space. Every room can be finished with the starting tray, so a different order will work.</p>
    <button class="big" id="undoLoss" style="background:#5ca46b;box-shadow:0 6px 0 #3f7d4d">Undo last move (free)</button>
    <div class="row"><button class="btn2" id="retryBtn">Try again</button><button class="btn2" id="homeBtn3">Home</button></div></div>`);
  $('undoLoss').onclick = undo; $('retryBtn').onclick = restart; $('homeBtn3').onclick = goHome;
}
function tutorial(m, then) {
  const t = TUT[m]; if (!t) return then();
  overlay(`<div class="card"><h2 style="font-size:26px">${t[0]}</h2><p>${t[1]}</p><button class="big" id="gotIt">Got it</button></div>`);
  $('gotIt').onclick = () => { closeOverlay(); then(); };
}
function overlay(html) { const o = $('overlay'); o.innerHTML = html; o.hidden = false; }
function closeOverlay() { $('overlay').hidden = true; $('overlay').innerHTML = ''; }

// ---------------------------------------------------------------- screens
function roomOf(i) { return D.levels[i].environment; }
function renderHome() {
  const cleared = save.cleared || 0, next = Math.min(cleared, D.levels.length - 1);
  $('hero').style.backgroundImage = `url(img/room_${roomOf(next)}.webp)`;
  $('playBtn').textContent = `Play level ${next + 1}`;
  let h = '', lastRoom = '';
  D.levels.forEach((l, i) => {
    if (l.environment !== lastRoom) { if (lastRoom) h += '</div>'; lastRoom = l.environment; h += `<div class="room">${D.rooms[l.environment]}</div><div class="grid">`; }
    const s = save.stars[i] || 0;
    h += `<button class="lv ${i === next ? 'cur' : ''}" data-l="${i}" ${i > cleared ? 'disabled' : ''}>${i + 1}<small>${'★'.repeat(s)}</small></button>`;
  });
  $('levels').innerHTML = h + '</div>';
}
function goHome() { finishAnimations(); closeOverlay(); $('game').hidden = true; $('home').hidden = false; renderHome(); }
function startLevel(i) {
  finishAnimations(); closeOverlay();
  level = i; R = compile(D.levels[i]); st = initial(R); hist = []; hintsUsed = 0;
  $('home').hidden = true; $('game').hidden = false;
  $('game').style.backgroundImage = `url(img/room_${R.L.environment}.webp)`;
  $('lvlName').textContent = `Level ${i + 1} · ${D.rooms[R.L.environment]}`;
  layout(); renderAll();
  // gentle drop-in of the clutter
  field.querySelectorAll('img.pc').forEach((e) => e.animate([{ transform: e.style.transform + ' translateY(-30px)', opacity: 0 }, { transform: e.style.transform, opacity: 1 }], { duration: 380, delay: Math.random() * 250, easing: 'ease-out', fill: 'backwards' }));
  const intro = R.L.introduces;
  if (intro && !(save.seen || []).includes(intro)) tutorial(intro, () => { save.seen = [...(save.seen || []), intro]; persist(); });
}

$('playBtn').onclick = () => { initAudio(); startLevel(Math.min(save.cleared || 0, D.levels.length - 1)); };
$('levels').onclick = (e) => { const b = e.target.closest('[data-l]'); if (b && !b.disabled) { initAudio(); startLevel(+b.dataset.l); } };
$('homeBtn').onclick = goHome;
$('undoBtn').onclick = undo;
$('hintBtn').onclick = hint;
$('restartBtn').onclick = restart;
$('soundBtn').onclick = () => { initAudio(); toggleSound(); };
addEventListener('resize', () => { if (R && !$('game').hidden) { layout(); renderAll(); } });

fetch('data.json').then((r) => r.json()).then((d) => {
  D = d; K = d.kinds;
  if (save.hints < 3 && save.hintDay !== new Date().toDateString()) { save.hints = 3; save.hintDay = new Date().toDateString(); persist(); }
  $('waves').style.opacity = audio.on ? 1 : 0.15;
  renderHome();
}).catch(() => { document.body.insertAdjacentHTML('beforeend', '<p style="padding:20px">The game data could not be loaded. Please reload.</p>'); });
}
