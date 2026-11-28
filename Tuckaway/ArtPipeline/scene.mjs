// Scene art: room backdrops, containers, furniture, stains, decor, UI marks, app icon.
//   node render.mjs scene [--only backdrops|containers|furniture|fx|decor|icon|ui] [--sheet]
import fs from 'node:fs';
import path from 'node:path';
import { path as p, rect, ell, circle, poly, line, stroke, gloss, glossEll, cylinder, band, box3d, shade, outline, resetIds } from './lib/svg.mjs';
import * as objects from './objects/home.mjs';
import * as kitchen from './objects/kitchen.mjs';
import * as things from './objects/things.mjs';
import * as food from './objects/food.mjs';

const doc = (w, h, content, bg = '') => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">${bg}${content}</svg>`;

// ---------------------------------------------------------------- backdrops
// Layout contract with the game scene (GameScene.swift):
//   wall: 0 .. 40% height, floor: 40% .. 100%. The play field is centred on the floor,
//   containers sit on the wall shelf band at ~22-36% height.
function backdrop(env, W, H) {
  const { wall, floor, accent, light } = env.palette;
  const tags = env.tags;
  const night = tags.includes('night');
  const horizon = Math.round(H * 0.40);
  const idx = env.order;
  let s = '';
  // wall
  s += `<defs><linearGradient id="wallg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${shade(wall, night ? -0.1 : 0.12)}"/><stop offset="1" stop-color="${shade(wall, -0.08)}"/></linearGradient>
    <radialGradient id="lightg" cx="${idx % 2 ? 0.25 : 0.75}" cy="0.18" r="0.7"><stop offset="0" stop-color="${light}" stop-opacity="${night ? 0.35 : 0.55}"/><stop offset="1" stop-color="${light}" stop-opacity="0"/></radialGradient>
    <linearGradient id="floorg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${shade(floor, -0.12)}"/><stop offset="1" stop-color="${shade(floor, 0.08)}"/></linearGradient>
    <radialGradient id="vign" cx="0.5" cy="0.55" r="0.75"><stop offset="0.6" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="${night ? 0.45 : 0.22}"/></radialGradient></defs>`;
  s += `<rect width="${W}" height="${horizon}" fill="url(#wallg)"/>`;
  const pattern = tags.includes('kitchen') || env.id.includes('bath') ? 'tiles' : tags.includes('work') && env.id === 'garage' ? 'brick'
    : tags.includes('outdoor') || env.id === 'library' ? 'panels' : ['stripes', 'dots', 'wainscot', 'plain', 'diamonds'][idx % 5];
  const pc = shade(wall, -0.07);
  if (pattern === 'stripes') for (let x = 0; x < W; x += W / 14) s += `<rect x="${x}" y="0" width="${W / 28}" height="${horizon}" fill="${pc}" opacity="0.55"/>`;
  if (pattern === 'dots') for (let y = 30; y < horizon; y += 70) for (let x = (y / 70) % 2 ? 35 : 0; x < W; x += 70) s += `<circle cx="${x}" cy="${y}" r="7" fill="${pc}"/>`;
  if (pattern === 'diamonds') for (let y = 0; y < horizon; y += 80) for (let x = (y / 80) % 2 ? 40 : 0; x < W; x += 80) s += `<path d="M${x},${y - 18} L${x + 14},${y} L${x},${y + 18} L${x - 14},${y} Z" fill="${pc}"/>`;
  if (pattern === 'tiles') for (let y = 0; y < horizon; y += 64) for (let x = 0; x < W; x += 64) s += `<rect x="${x + 2}" y="${y + 2}" width="60" height="60" rx="6" fill="${shade(wall, (x + y) % 128 ? 0.05 : -0.03)}" stroke="${shade(wall, -0.12)}" stroke-width="2"/>`;
  if (pattern === 'brick') for (let y = 0, r = 0; y < horizon; y += 46, r++) for (let x = r % 2 ? -50 : 0; x < W; x += 100) s += `<rect x="${x + 3}" y="${y + 3}" width="94" height="40" rx="4" fill="${shade(wall, ((x * 7 + y) % 3) * 0.04 - 0.04)}"/>`;
  if (pattern === 'panels') for (let x = 0; x < W; x += 90) s += `<rect x="${x}" y="0" width="88" height="${horizon}" fill="${shade(wall, (x / 90) % 2 ? 0.03 : -0.03)}"/><line x1="${x}" y1="0" x2="${x}" y2="${horizon}" stroke="${shade(wall, -0.2)}" stroke-width="3"/>`;
  if (pattern === 'wainscot') s += `<rect x="0" y="${horizon * 0.62}" width="${W}" height="${horizon * 0.38}" fill="${shade(wall, -0.08)}"/><rect x="0" y="${horizon * 0.62 - 8}" width="${W}" height="10" fill="${shade(wall, -0.18)}"/>`;
  // window (left or right alternating)
  const wx = idx % 2 ? W * 0.08 : W * 0.62, ww = W * 0.30, wy = H * 0.05, wh = H * 0.16;
  const sky = night ? ['#1E2347', '#3B3F78'] : env.tags.includes('vacation') ? ['#7FD3F2', '#D8F3FB'] : ['#A8D8F0', '#EAF7FC'];
  s += `<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${sky[0]}"/><stop offset="1" stop-color="${sky[1]}"/></linearGradient></defs>`;
  s += `<rect x="${wx - 14}" y="${wy - 14}" width="${ww + 28}" height="${wh + 28}" rx="22" fill="${shade(wall, 0.35)}" stroke="${shade(wall, -0.25)}" stroke-width="5"/>`;
  s += `<rect x="${wx}" y="${wy}" width="${ww}" height="${wh}" rx="12" fill="url(#sky)"/>`;
  if (night) { s += `<circle cx="${wx + ww * 0.72}" cy="${wy + wh * 0.3}" r="${wh * 0.12}" fill="#FFF4C8"/>`; for (let i = 0; i < 9; i++) s += `<circle cx="${wx + ((i * 97) % ww)}" cy="${wy + ((i * 53) % (wh * 0.8)) + 8}" r="3" fill="#FFFFFF" opacity="0.8"/>`; }
  else { s += `<ellipse cx="${wx + ww * 0.3}" cy="${wy + wh * 0.35}" rx="${ww * 0.18}" ry="${wh * 0.08}" fill="#FFFFFF" opacity="0.9"/><ellipse cx="${wx + ww * 0.42}" cy="${wy + wh * 0.3}" rx="${ww * 0.12}" ry="${wh * 0.08}" fill="#FFFFFF" opacity="0.9"/>`;
    s += `<path d="M${wx},${wy + wh} L${wx + ww * 0.25},${wy + wh * 0.68} L${wx + ww * 0.5},${wy + wh * 0.85} L${wx + ww * 0.78},${wy + wh * 0.6} L${wx + ww},${wy + wh * 0.8} L${wx + ww},${wy + wh} Z" fill="${env.tags.includes('vacation') ? '#5FB8C9' : '#8CC97A'}" opacity="0.85"/>`; }
  s += `<line x1="${wx + ww / 2}" y1="${wy}" x2="${wx + ww / 2}" y2="${wy + wh}" stroke="${shade(wall, 0.35)}" stroke-width="10"/><line x1="${wx}" y1="${wy + wh / 2}" x2="${wx + ww}" y2="${wy + wh / 2}" stroke="${shade(wall, 0.35)}" stroke-width="10"/>`;
  // curtains
  s += `<path d="M${wx - 30},${wy - 24} C${wx - 10},${wy + wh * 0.5} ${wx - 40},${wy + wh} ${wx - 20},${wy + wh + 40} L${wx + 20},${wy + wh + 40} C${wx + 10},${wy + wh * 0.6} ${wx + 30},${wy + wh * 0.2} ${wx + 26},${wy - 24} Z" fill="${accent}" opacity="0.85"/>`;
  s += `<path d="M${wx + ww + 30},${wy - 24} C${wx + ww + 10},${wy + wh * 0.5} ${wx + ww + 40},${wy + wh} ${wx + ww + 20},${wy + wh + 40} L${wx + ww - 20},${wy + wh + 40} C${wx + ww - 10},${wy + wh * 0.6} ${wx + ww - 30},${wy + wh * 0.2} ${wx + ww - 26},${wy - 24} Z" fill="${accent}" opacity="0.85"/>`;
  s += `<rect x="${wx - 50}" y="${wy - 32}" width="${ww + 100}" height="12" rx="6" fill="${shade(accent, -0.3)}"/>`;
  // container shelf (where baskets sit) - a long floating wooden shelf
  const shelfY = Math.round(H * 0.335);
  s += `<rect x="${W * 0.04}" y="${shelfY}" width="${W * 0.92}" height="${H * 0.016}" rx="8" fill="${shade('#B9824E', -0.05)}"/>`;
  s += `<rect x="${W * 0.04}" y="${shelfY + H * 0.014}" width="${W * 0.92}" height="${H * 0.008}" rx="4" fill="${shade('#B9824E', -0.35)}"/>`;
  s += `<rect width="${W}" height="${horizon}" fill="url(#lightg)"/>`;
  // floor
  s += `<rect x="0" y="${horizon}" width="${W}" height="${H - horizon}" fill="url(#floorg)"/>`;
  const floorType = tags.includes('kitchen') || tags.includes('shop') || env.id.includes('bath') ? 'checker' : env.id === 'garage' ? 'concrete' : tags.includes('vacation') || tags.includes('outdoor') ? 'deck' : 'planks';
  if (floorType === 'planks' || floorType === 'deck') {
    const n = floorType === 'deck' ? 9 : 7;
    for (let i = 0; i <= n * 2; i++) {
      const x0 = (i / (n * 2)) * W, x1 = W / 2 + (x0 - W / 2) * 2.4;
      s += `<line x1="${x0}" y1="${horizon}" x2="${x1}" y2="${H}" stroke="${shade(floor, -0.18)}" stroke-width="3" opacity="0.7"/>`;
    }
    for (let r = 1; r < 9; r++) { const y = horizon + (H - horizon) * Math.pow(r / 9, 1.35); s += `<line x1="0" y1="${y}" x2="${W}" y2="${y}" stroke="${shade(floor, -0.12)}" stroke-width="2" opacity="0.35"/>`; }
  } else if (floorType === 'checker') {
    const rows = 10;
    for (let r = 0; r < rows; r++) {
      const y0 = horizon + (H - horizon) * Math.pow(r / rows, 1.3), y1 = horizon + (H - horizon) * Math.pow((r + 1) / rows, 1.3);
      const cols = 8;
      for (let c = -4; c < cols + 4; c++) {
        if ((r + c) % 2) continue;
        const f0 = 1 + (r / rows) * 1.4, f1 = 1 + ((r + 1) / rows) * 1.4;
        const xa = W / 2 + ((c / cols) * W - W / 2) * f0, xb = W / 2 + (((c + 1) / cols) * W - W / 2) * f0;
        const xc = W / 2 + (((c + 1) / cols) * W - W / 2) * f1, xd = W / 2 + ((c / cols) * W - W / 2) * f1;
        s += `<path d="M${xa},${y0} L${xb},${y0} L${xc},${y1} L${xd},${y1} Z" fill="${shade(floor, 0.16)}" opacity="0.8"/>`;
      }
    }
  } else {
    for (let i = 0; i < 40; i++) s += `<circle cx="${(i * 131) % W}" cy="${horizon + ((i * 89) % (H - horizon))}" r="${3 + (i % 4)}" fill="${shade(floor, (i % 2) ? 0.08 : -0.08)}" opacity="0.6"/>`;
  }
  // baseboard
  s += `<rect x="0" y="${horizon - 18}" width="${W}" height="24" fill="${shade(wall, -0.3)}"/>`;
  // window light pool on the floor
  s += `<defs><radialGradient id="pool" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="${light}" stop-opacity="${night ? 0.18 : 0.45}"/><stop offset="1" stop-color="${light}" stop-opacity="0"/></radialGradient></defs>`;
  s += `<ellipse cx="${wx + ww / 2}" cy="${horizon + H * 0.12}" rx="${ww * 1.1}" ry="${H * 0.09}" fill="url(#pool)"/>`;
  // rug framing the play field (field centre ~ 68% height)
  const rc = tags.includes('shop') ? shade(floor, -0.18) : accent;
  const ry0 = H * 0.68, rrx = W * 0.47, rry = H * 0.22;
  s += `<ellipse cx="${W / 2}" cy="${ry0 + 10}" rx="${rrx}" ry="${rry}" fill="#000" opacity="0.10"/>`;
  s += `<ellipse cx="${W / 2}" cy="${ry0}" rx="${rrx}" ry="${rry}" fill="${shade(rc, 0.4)}" opacity="0.32"/>`;
  s += `<ellipse cx="${W / 2}" cy="${ry0}" rx="${rrx * 0.9}" ry="${rry * 0.9}" fill="none" stroke="${shade(rc, 0.1)}" stroke-width="${W * 0.01}" opacity="0.35"/>`;
  s += `<ellipse cx="${W / 2}" cy="${ry0}" rx="${rrx * 0.78}" ry="${rry * 0.78}" fill="none" stroke="${shade(rc, 0.5)}" stroke-width="${W * 0.004}" stroke-dasharray="${W * 0.02} ${W * 0.014}" opacity="0.6"/>`;
  // pendant lamp
  const lx = idx % 2 ? W * 0.72 : W * 0.28;
  s += `<line x1="${lx}" y1="0" x2="${lx}" y2="${H * 0.05}" stroke="${shade(wall, -0.45)}" stroke-width="4"/>`;
  s += `<path d="M${lx - W * 0.06},${H * 0.085} C${lx - W * 0.05},${H * 0.05} ${lx + W * 0.05},${H * 0.05} ${lx + W * 0.06},${H * 0.085} Z" fill="${shade(accent, -0.1)}"/>`;
  s += `<ellipse cx="${lx}" cy="${H * 0.088}" rx="${W * 0.05}" ry="${H * 0.006}" fill="${light}" opacity="0.9"/>`;
  // soft shadow band on the floor near the wall
  s += `<rect x="0" y="${horizon}" width="${W}" height="${H * 0.04}" fill="#000" opacity="0.08"/>`;
  s += `<rect width="${W}" height="${H}" fill="url(#vign)"/>`;
  return s;
}

// ---------------------------------------------------------------- containers
// Each style: a back layer (drawn behind the items) and a front layer (in front).
// Canvas 360 x 300; the opening spans x 40..320, items rest around y 170.
const STYLE = {
  basket: { c: '#C9934F', kind: 'woven' }, crate: { c: '#C88A4E', kind: 'slats' }, box: { c: '#E3C49A', kind: 'card' },
  jar: { c: '#CFE9F4', kind: 'glass' }, tray: { c: '#B97A45', kind: 'tray' }, rack: { c: '#9AA4AF', kind: 'wire' },
  bin: { c: '#5F8FB8', kind: 'plastic' }, hamper: { c: '#D9C7A8', kind: 'fabric' }, caddy: { c: '#7FC6B5', kind: 'plastic' },
  giftbox: { c: '#D9433A', kind: 'gift' },
};
function containerBack(style) {
  const { c, kind } = STYLE[style];
  if (kind === 'tray') return p('M20,200 L340,200 L326,250 L34,250 Z', shade(c, -0.25), { sw: 6 });
  return p('M40,90 L320,90 L304,270 C304,280 296,286 286,286 L74,286 C64,286 56,280 56,270 Z', shade(c, -0.35), { flat: true, stroke: outline(c), sw: 6, opacity: kind === 'glass' ? 0.35 : 1 }) +
    ell(180, 92, 140, 22, shade(c, -0.45), { flat: true, stroke: outline(c), sw: 6, opacity: kind === 'glass' ? 0.3 : 1 });
}
function containerFront(style) {
  const { c, kind } = STYLE[style];
  if (kind === 'tray') {
    return p('M10,210 L350,210 L334,272 C332,280 326,284 318,284 L42,284 C34,284 28,280 26,272 Z', c, { sw: 6 }) +
      stroke('M30,230 L330,230', shade(c, 0.25), 5) + rect(150, 248, 60, 14, 7, shade(c, -0.25), { stroke: false });
  }
  const body = 'M36,176 L324,176 L304,270 C304,280 296,286 286,286 L74,286 C64,286 56,280 56,270 Z';
  let s = p(body, c, { sw: 6, opacity: kind === 'glass' ? 0.55 : 1 });
  if (kind === 'woven') for (let y = 190; y < 280; y += 18) s += stroke(`M${48 + (y - 176) * 0.2},${y} L${312 - (y - 176) * 0.2},${y}`, shade(c, -0.22), 5, { dash: '18 10' });
  if (kind === 'slats') for (let y = 196; y < 280; y += 30) s += rect(44 + (y - 176) * 0.2, y, 272 - (y - 176) * 0.4, 18, 4, shade(c, 0.08), { sw: 3 });
  if (kind === 'card') s += stroke('M36,176 L324,176', shade(c, -0.3), 4) + rect(150, 176, 60, 26, 3, shade(c, 0.15), { sw: 3 });
  if (kind === 'glass') s += gloss('M60,186 L80,186 L86,272 L70,272 Z', 0.55) + ell(180, 176, 144, 14, '#E8F6FB', { stroke: '#8FB4C4', sw: 5, opacity: 0.8 });
  if (kind === 'wire') for (let x = 56; x < 310; x += 26) s += line(x, 180, x + (180 - x) * 0.07, 282, shade(c, -0.25), 4);
  if (kind === 'plastic') s += stroke('M50,200 L310,200', shade(c, 0.3), 6) + gloss('M56,210 L70,210 L76,270 L64,270 Z', 0.35);
  if (kind === 'fabric') s += stroke('M44,186 C120,200 240,200 316,186', shade(c, -0.25), 5, { dash: '6 8' }) + rect(26, 166, 308, 26, 12, shade(c, 0.1), { sw: 5 });
  if (kind === 'gift') s += rect(160, 176, 40, 110, 0, '#F9C846', { sw: 4 }) + stroke('M40,226 L320,226', '#F9C846', 18);
  if (kind !== 'glass' && kind !== 'fabric') s += rect(28, 164, 304, 22, 10, shade(c, 0.12), { sw: 5 });
  // label plate where the app draws the requested-object picture
  s += rect(130, 214, 100, 56, 14, '#FFFBF2', { stroke: shade(c, -0.4), sw: 4 });
  return s;
}

// ---------------------------------------------------------------- furniture (compartments)
// 600 x 380, closed and open states.
function furniture(style, open) {
  const wood = { drawer: '#C88A4E', cabinet: '#9C6B48', chest: '#A0643B', lidbox: '#D9B98A' }[style];
  let s = '';
  if (style === 'drawer') {
    s += rect(20, 20, 560, 340, 22, wood) + rect(40, 40, 520, 300, 12, shade(wood, -0.15), { sw: 4 });
    if (open) {
      s += p('M10,120 L590,120 L570,360 L30,360 Z', shade(wood, -0.5), { flat: true, sw: 6, stroke: outline(wood) }) +
        p('M0,300 L600,300 L590,372 L10,372 Z', wood, { sw: 6 }) + rect(260, 320, 80, 20, 10, '#E5B84A', { sw: 4 });
    } else s += rect(50, 70, 500, 250, 10, wood, { sw: 5 }) + rect(260, 180, 80, 24, 12, '#E5B84A', { sw: 4 });
  } else if (style === 'cabinet') {
    s += rect(20, 20, 560, 340, 18, wood);
    if (open) {
      s += rect(44, 44, 512, 292, 8, shade(wood, -0.55), { sw: 4 }) + rect(44, 190, 512, 14, 4, shade(wood, -0.2), { sw: 3 }) +
        p('M44,44 L-10,70 L-10,330 L44,336 Z', wood, { sw: 5 }) + p('M556,44 L610,70 L610,330 L556,336 Z', wood, { sw: 5 });
    } else {
      s += rect(44, 44, 250, 292, 8, shade(wood, 0.08), { sw: 4 }) + rect(306, 44, 250, 292, 8, shade(wood, 0.08), { sw: 4 }) +
        rect(70, 70, 198, 240, 6, shade(wood, -0.05), { sw: 3 }) + rect(332, 70, 198, 240, 6, shade(wood, -0.05), { sw: 3 }) +
        circle(276, 190, 12, '#E5B84A', { sw: 3 }) + circle(324, 190, 12, '#E5B84A', { sw: 3 });
    }
  } else if (style === 'chest') {
    s += rect(30, 150, 540, 210, 18, wood) + rect(30, 210, 540, 22, 0, '#5A4A3A', { sw: 3 }) + rect(80, 150, 30, 210, 0, '#5A4A3A', { sw: 3 }) + rect(490, 150, 30, 210, 0, '#5A4A3A', { sw: 3 });
    if (open) s += p('M30,150 L80,20 L520,20 L570,150 Z', shade(wood, -0.5), { flat: true, sw: 5, stroke: outline(wood) }) + p('M40,150 C60,30 540,30 560,150', shade(wood, -0.55), { flat: true, stroke: false });
    else s += p('M30,160 C30,60 570,60 570,160 Z', shade(wood, 0.05)) + rect(270, 170, 60, 50, 8, '#E5B84A', { sw: 4 });
  } else {
    s += box3d(40, 130, 470, 230, 60, wood, { sw: 5 });
    if (open) s += p('M40,130 L0,40 L430,40 L510,130 Z', shade(wood, -0.1), { sw: 5 }) + p('M60,130 L510,130 L560,88 L110,88 Z', shade(wood, -0.6), { flat: true, stroke: false });
    else s += p('M30,140 L520,140 L590,88 L100,88 Z', shade(wood, 0.15), { sw: 5 }) + stroke('M180,140 L250,88', shade(wood, -0.3), 5) + rect(230, 230, 120, 34, 4, shade(wood, 0.2), { sw: 3 });
  }
  return s;
}

// ---------------------------------------------------------------- fx
const stain = (seed) => {
  const pts = [...Array(12).keys()].map((i) => { const a = (i / 12) * Math.PI * 2; const r = 80 + ((seed * 37 + i * 53) % 34); return [128 + Math.cos(a) * r, 128 + Math.sin(a) * r * 0.8]; });
  const d = 'M' + pts.map((q, i) => { const n = pts[(i + 1) % pts.length]; return `${q[0]},${q[1]} Q${(q[0] + n[0]) / 2 + ((seed + i) % 3 - 1) * 14},${(q[1] + n[1]) / 2 + ((seed * i) % 3 - 1) * 14}`; }).join(' ') + ` ${pts[0][0]},${pts[0][1]} Z`;
  return `<path d="${d}" fill="#6B4A2A" opacity="0.38"/><ellipse cx="${100 + seed * 9}" cy="${110 + seed * 5}" rx="30" ry="18" fill="#5A3A20" opacity="0.25"/>`;
};
const grime = () => [...Array(40).keys()].map((i) => `<circle cx="${30 + ((i * 97) % 200)}" cy="${30 + ((i * 61) % 200)}" r="${4 + (i % 6) * 2}" fill="${i % 3 ? '#7A5A3A' : '#5A4A3A'}" opacity="${0.18 + (i % 4) * 0.08}"/>`).join('');
const sparkle = () => `<path d="M128,20 C136,100 156,120 236,128 C156,136 136,156 128,236 C120,156 100,136 20,128 C100,120 120,100 128,20 Z" fill="#FFFFFF"/>`;

// ---------------------------------------------------------------- decor (5 spots x 11 styles), 300x300
const DECOR = {
  classic: ['#C9A27A', '#7A5A3A', '#E8D9C0', '#9AB3A0'], cottage: ['#F2B5C4', '#9CC8A8', '#FFF4E6', '#D99A6A'],
  modern: ['#2B2B30', '#F4F4F2', '#E8524A', '#9AA4AF'], scandi: ['#E8DCC8', '#FFFFFF', '#8FA8B8', '#C9B08A'],
  botanical: ['#4FA35A', '#2E6B3A', '#F4F0E0', '#C9934F'], festive: ['#C21E3A', '#2F8F4A', '#F9C846', '#FFFFFF'],
  coastal: ['#3F8FCB', '#FFFFFF', '#E8D5B0', '#7FD3E8'], gilded: ['#C9A23B', '#1E2A4A', '#F4EAD0', '#8A6A2A'],
  midcentury: ['#2F8F8A', '#E8823A', '#7A4E2D', '#F2D07A'], japandi: ['#D8CCB8', '#2B2B2B', '#A89880', '#F4F0E8'],
  royal: ['#5B2C83', '#C9A23B', '#F4E8F8', '#9A3A5A'],
};
function decor(spot, style) {
  const [a, b, c, d] = DECOR[style];
  switch (spot) {
    case 'wall_art': return rect(40, 40, 220, 180, 10, b) + rect(60, 60, 180, 140, 4, c, { sw: 3 }) +
      (['modern', 'midcentury', 'japandi'].includes(style) ? circle(120, 120, 34, a) + rect(140, 100, 70, 70, 4, d) :
        p('M60,180 L110,120 L150,160 L180,130 L240,190 L240,200 L60,200 Z', a, { sw: 3 }) + circle(190, 96, 18, d, { sw: 3 }));
    case 'rug': return ell(150, 160, 140, 80, a) + ell(150, 160, 110, 60, c, { sw: 4 }) + ell(150, 160, 70, 36, b, { sw: 4 }) +
      [...Array(16).keys()].map((i) => { const t = (i / 16) * Math.PI * 2; return circle(150 + Math.cos(t) * 92, 160 + Math.sin(t) * 50, 5, d, { stroke: false, flat: true }); }).join('');
    case 'lamp': return ell(150, 280, 60, 14, b) + rect(142, 110, 16, 170, 6, b) +
      p(style === 'modern' || style === 'japandi' ? 'M80,120 C80,40 220,40 220,120 Z' : 'M90,120 L120,30 L180,30 L210,120 Z', a) +
      `<ellipse cx="150" cy="140" rx="80" ry="22" fill="${c}" opacity="0.35"/>`;
    case 'plant': return p('M100,200 L200,200 L188,286 L112,286 Z', b) + rect(92, 190, 116, 20, 6, shade(b, 0.1)) +
      [-50, -25, 0, 25, 50].map((ang) => `<g transform="rotate(${ang} 150 200)">${p('M150,200 C120,150 130,80 150,40 C170,80 180,150 150,200 Z', ang % 50 ? a : shade(a, -0.15), { sw: 3 })}</g>`).join('');
    case 'shelf': return rect(30, 200, 240, 16, 4, b) + rect(50, 214, 10, 30, 2, shade(b, -0.2)) + rect(240, 214, 10, 30, 2, shade(b, -0.2)) +
      rect(54, 110, 26, 90, 4, a) + rect(82, 120, 22, 80, 4, d) + rect(106, 104, 24, 96, 4, c, { stroke: shade(c, -0.4) }) +
      p('M170,200 C160,170 170,140 190,140 C210,140 220,170 210,200 Z', d) + circle(240, 180, 20, a);
  }
  return '';
}

// ---------------------------------------------------------------- icon & ui
function appIcon() {
  const W = 1024;
  let s = `<defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFD9A8"/><stop offset="0.55" stop-color="#F7B78A"/><stop offset="1" stop-color="#E8907A"/></linearGradient>
  <radialGradient id="glow" cx="0.5" cy="0.38" r="0.55"><stop offset="0" stop-color="#FFF6E6" stop-opacity="0.95"/><stop offset="1" stop-color="#FFF6E6" stop-opacity="0"/></radialGradient></defs>
  <rect width="${W}" height="${W}" fill="url(#bg)"/><rect width="${W}" height="${W}" fill="url(#glow)"/>`;
  // sparkles
  for (const [x, y, r] of [[190, 210, 34], [840, 260, 26], [880, 610, 20], [150, 640, 18]]) s += `<g transform="translate(${x - r} ${y - r}) scale(${r / 128})">${sparkle()}</g>`;
  // objects peeking out of the basket
  const obj = (fn, x, y, sc, rot) => { resetIds('ic' + x); return `<g transform="translate(${x} ${y}) rotate(${rot}) scale(${sc}) translate(-128 -128)">${fn()}</g>`; };
  resetIds('icb');
  s += `<g transform="translate(152 300) scale(2)">${containerBack('basket')}</g>`;
  s += obj(kitchen.mug, 380, 500, 1.55, -14) + obj(things.teddy_bear, 650, 440, 1.75, 10) + obj(food.apple, 500, 560, 1.25, 0);
  resetIds('icf');
  s += `<g transform="translate(152 300) scale(2)">${containerFront('basket').replace(/<rect x="130" y="214"[^>]*\/>/, '')}</g>`;
  return s;
}

function coin() { return circle(128, 128, 110, '#F2C14E') + circle(128, 128, 84, '#F7D57A', { sw: 6 }) + `<path d="M98,128 L128,92 L158,128 L128,164 Z" fill="${shade('#F2C14E', -0.3)}"/>` + glossEll(84, 82, 18, 34, 0.45, -40); }
function star() { return p('M128,18 L160,92 L240,98 L178,150 L198,230 L128,186 L58,230 L78,150 L16,98 L96,92 Z', '#F9C846', { sw: 8 }) + glossEll(100, 96, 14, 26, 0.45, -20); }
function starEmpty() { return p('M128,18 L160,92 L240,98 L178,150 L198,230 L128,186 L58,230 L78,150 L16,98 L96,92 Z', '#E8DCCB', { sw: 8, flat: true }); }
function material(m) {
  const col = { glass: '#CFE9F4', metal: '#B8C2CC', plastic: '#5FB8E8', fabric: '#E86A8A', paper: '#F4EEE0', wood: '#C88A4E', ceramic: '#F2EFE8', leather: '#8A5A3A', rubber: '#F9C846' }[m] || '#CCCCCC';
  let s = rect(28, 28, 200, 200, 48, col, { sw: 8 });
  if (m === 'glass') s += gloss('M60,60 L110,60 L60,170 Z', 0.7);
  if (m === 'metal') s += stroke('M60,90 L196,90 M60,128 L196,128 M60,166 L196,166', shade(col, 0.4), 10);
  if (m === 'wood') s += stroke('M60,80 C120,100 140,60 196,80 M60,130 C120,150 140,110 196,130 M60,180 C120,200 140,160 196,180', shade(col, -0.3), 7);
  if (m === 'fabric') s += stroke('M28,128 L228,128 M128,28 L128,228', '#FFFFFF', 6, { dash: '12 12' });
  if (m === 'paper') s += stroke('M70,90 L186,90 M70,128 L186,128 M70,166 L150,166', '#B8A88A', 8);
  if (m === 'ceramic') s += circle(128, 128, 54, '#7BAFD4', { sw: 6 });
  if (m === 'plastic') s += glossEll(90, 90, 24, 40, 0.5, -40);
  if (m === 'leather') s += stroke('M48,48 L208,48 L208,208 L48,208 Z', '#E8C49A', 5, { dash: '10 8' });
  if (m === 'rubber') s += circle(128, 128, 50, shade(col, -0.2), { sw: 6 });
  return s;
}

export async function run({ page, root, assets, catalog, writeImageSet, sheet, args }) {
  const only = (() => { const i = args.indexOf('--only'); return i >= 0 ? args[i + 1] : null; })();
  const want = (k) => !only || only === k;
  async function shot(svg, w, h, opts = {}) {
    await page.setViewportSize({ width: w, height: h });
    await page.setContent(`<html><body style="margin:0;background:transparent">${svg}</body></html>`);
    return page.locator('svg').screenshot({ omitBackground: !opts.opaque, type: opts.jpeg ? 'jpeg' : 'png', quality: opts.jpeg ? 84 : undefined });
  }
  const scene = path.join(assets, 'Scene');
  fs.mkdirSync(scene, { recursive: true });
  fs.writeFileSync(path.join(scene, 'Contents.json'), JSON.stringify({ info: { author: 'xcode', version: 1 }, properties: { 'provides-namespace': false } }, null, 2));
  const review = [];

  if (want('backdrops')) {
    const dir = path.join(assets, 'Backdrops');
    fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(path.join(dir, 'Contents.json'), JSON.stringify({ info: { author: 'xcode', version: 1 } }, null, 2));
    for (const env of catalog.environments) {
      const name = `room_${env.id}`;
      const set = path.join(dir, `${name}.imageset`);
      fs.mkdirSync(set, { recursive: true });
      resetIds(env.id);
      const phone = await shot(doc(1179, 2556, backdrop(env, 1179, 2556)), 1179, 2556, { opaque: true, jpeg: true });
      const pad = await shot(doc(1640, 2360, backdrop(env, 1640, 2360)), 1640, 2360, { opaque: true, jpeg: true });
      fs.writeFileSync(path.join(set, `${name}.jpg`), phone);
      fs.writeFileSync(path.join(set, `${name}~ipad.jpg`), pad);
      fs.writeFileSync(path.join(set, 'Contents.json'), JSON.stringify({ images: [
        { idiom: 'universal', filename: `${name}.jpg` }, { idiom: 'ipad', filename: `${name}~ipad.jpg` }], info: { author: 'xcode', version: 1 } }, null, 2));
      review.push({ label: env.names.en, svg: doc(1179, 2556, backdrop(env, 1179, 2556)).replace('width="1179" height="2556"', 'width="1179" height="2556"') });
    }
    console.log(`backdrops: ${catalog.environments.length} rooms x 2 idioms`);
  }
  if (want('containers')) {
    for (const st of Object.keys(STYLE)) {
      resetIds('cb' + st); writeImageSet(scene, `container_${st}_back`, await shot(doc(360, 300, containerBack(st)), 360, 300));
      resetIds('cf' + st); writeImageSet(scene, `container_${st}_front`, await shot(doc(360, 300, containerFront(st)), 360, 300));
    }
    console.log(`containers: ${Object.keys(STYLE).length} styles`);
  }
  if (want('furniture')) {
    for (const st of ['drawer', 'cabinet', 'chest', 'lidbox']) for (const open of [false, true]) {
      resetIds(st + open); writeImageSet(scene, `furniture_${st}_${open ? 'open' : 'closed'}`, await shot(doc(600, 380, furniture(st, open)), 600, 380));
    }
    console.log('furniture: 4 styles x 2 states');
  }
  if (want('fx')) {
    for (let i = 1; i <= 3; i++) writeImageSet(scene, `stain_${i}`, await shot(doc(256, 256, stain(i)), 256, 256));
    writeImageSet(scene, 'grime_overlay', await shot(doc(256, 256, grime()), 256, 256));
    writeImageSet(scene, 'sparkle', await shot(doc(256, 256, sparkle()), 256, 256));
    console.log('fx: stains, grime, sparkle');
  }
  if (want('decor')) {
    const dir = path.join(assets, 'Decor');
    fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(path.join(dir, 'Contents.json'), JSON.stringify({ info: { author: 'xcode', version: 1 } }, null, 2));
    for (const style of Object.keys(DECOR)) for (const spot of ['wall_art', 'rug', 'lamp', 'plant', 'shelf']) {
      resetIds(style + spot);
      writeImageSet(dir, `decor_${spot}_${style}`, await shot(doc(300, 300, decor(spot, style)), 300, 300));
      review.push({ label: `${style} ${spot}`, svg: doc(300, 300, decor(spot, style)) });
    }
    console.log(`decor: ${Object.keys(DECOR).length} styles x 5 spots`);
  }
  if (want('ui')) {
    writeImageSet(scene, 'ui_coin', await shot(doc(256, 256, coin()), 256, 256));
    writeImageSet(scene, 'ui_star', await shot(doc(256, 256, star()), 256, 256));
    writeImageSet(scene, 'ui_star_empty', await shot(doc(256, 256, starEmpty()), 256, 256));
    for (const m of ['glass', 'metal', 'plastic', 'fabric', 'paper', 'wood', 'ceramic', 'leather', 'rubber']) {
      resetIds('m' + m); writeImageSet(scene, `material_${m}`, await shot(doc(256, 256, material(m)), 256, 256));
    }
    console.log('ui: coin, stars, material badges');
  }
  if (want('icon')) {
    resetIds('icon');
    const svg = doc(1024, 1024, appIcon());
    const png = await shot(svg, 1024, 1024, { opaque: true });
    const set = path.join(assets, 'AppIcon.appiconset');
    fs.mkdirSync(set, { recursive: true });
    fs.writeFileSync(path.join(set, 'AppIcon-1024.png'), png);
    fs.writeFileSync(path.join(set, 'Contents.json'), JSON.stringify({ images: [{ filename: 'AppIcon-1024.png', idiom: 'universal', platform: 'ios', size: '1024x1024' }], info: { author: 'xcode', version: 1 } }, null, 2));
    fs.mkdirSync(path.join(root, 'Marketing'), { recursive: true });
    fs.writeFileSync(path.join(root, 'Marketing/AppIcon-1024.png'), png);
    const logoSet = path.join(scene, 'logo_mark.imageset');
    fs.mkdirSync(logoSet, { recursive: true });
    fs.writeFileSync(path.join(logoSet, 'logo_mark.png'), png);
    fs.writeFileSync(path.join(logoSet, 'Contents.json'), JSON.stringify({ images: [{ idiom: 'universal', filename: 'logo_mark.png' }], info: { author: 'xcode', version: 1 } }, null, 2));
    console.log('icon: 1024x1024');
  }
  if (args.includes('--sheet') && review.length) {
    const small = review.map((r) => ({ ...r, svg: r.svg.replace(/width="\d+" height="\d+"/, 'width="300" height="300"') }));
    await sheet(page, small, path.join(root, 'Docs/art-review/scene.png'), 8, 150);
  }
}
