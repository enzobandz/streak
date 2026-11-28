// Tuckaway house style: soft "vinyl toy" 2.5D objects.
// Every shape gets a top-left-lit gradient, a darker same-hue outline (never black),
// and a glossy highlight. Shadows are added in-engine so objects can be lifted.
// Canvas: 256 x 256, objects roughly centred, touching ~85% of the box at most.

let uid = 0, prefix = 'x';
/** Gradient ids are namespaced per drawing so many drawings can share one page. */
export function resetIds(ns = 'x') { uid = 0; prefix = ns.replace(/[^a-zA-Z0-9]/g, ''); }
const nid = (p) => `${prefix}_${p}${++uid}`;

// ---------- colour ----------
export function hexToRgb(h) {
  h = h.replace('#', '');
  if (h.length === 3) h = h.split('').map((c) => c + c).join('');
  const n = parseInt(h, 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
export function rgbToHex([r, g, b]) {
  return '#' + [r, g, b].map((v) => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, '0')).join('');
}
function rgbToHsl([r, g, b]) {
  r /= 255; g /= 255; b /= 255;
  const max = Math.max(r, g, b), min = Math.min(r, g, b);
  let h = 0, s = 0; const l = (max + min) / 2;
  if (max !== min) {
    const d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    h = max === r ? (g - b) / d + (g < b ? 6 : 0) : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
    h /= 6;
  }
  return [h, s, l];
}
function hslToRgb([h, s, l]) {
  if (s === 0) return [l * 255, l * 255, l * 255];
  const q = l < 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q;
  const f = (t) => { t = (t + 1) % 1; return t < 1 / 6 ? p + (q - p) * 6 * t : t < 1 / 2 ? q : t < 2 / 3 ? p + (q - p) * (2 / 3 - t) * 6 : p; };
  return [f(h + 1 / 3) * 255, f(h) * 255, f(h - 1 / 3) * 255];
}
/** amt in -1..1: negative darkens (and saturates slightly), positive lightens. */
export function shade(hex, amt) {
  const [h, s, l] = rgbToHsl(hexToRgb(hex));
  const nl = amt < 0 ? l * (1 + amt) : l + (1 - l) * amt;
  const ns = amt < 0 ? Math.min(1, s * (1 - amt * 0.25)) : s * (1 - amt * 0.2);
  return rgbToHex(hslToRgb([h, ns, Math.max(0, Math.min(1, nl))]));
}
export const outline = (c) => shade(c, -0.42);

// ---------- paint primitives ----------
// Each returns an SVG string; gradient defs are emitted inline (valid in SVG).
function linear(c, { angle = 135, light = 0.28, dark = -0.18 } = {}) {
  const id = nid('g');
  const a = (angle * Math.PI) / 180;
  const x1 = 50 - Math.cos(a) * 50, y1 = 50 - Math.sin(a) * 50, x2 = 50 + Math.cos(a) * 50, y2 = 50 + Math.sin(a) * 50;
  const defs = `<defs><linearGradient id="${id}" x1="${x1}%" y1="${y1}%" x2="${x2}%" y2="${y2}%">` +
    `<stop offset="0" stop-color="${shade(c, light)}"/><stop offset="0.55" stop-color="${c}"/>` +
    `<stop offset="1" stop-color="${shade(c, dark)}"/></linearGradient></defs>`;
  return { defs, url: `url(#${id})` };
}
function radial(c, { light = 0.35, dark = -0.2, cx = 35, cy = 30 } = {}) {
  const id = nid('r');
  const defs = `<defs><radialGradient id="${id}" cx="${cx}%" cy="${cy}%" r="75%">` +
    `<stop offset="0" stop-color="${shade(c, light)}"/><stop offset="0.6" stop-color="${c}"/>` +
    `<stop offset="1" stop-color="${shade(c, dark)}"/></radialGradient></defs>`;
  return { defs, url: `url(#${id})` };
}
const sw = (o) => (o && o.sw !== undefined ? o.sw : 5);
function strokeAttr(c, o = {}) {
  if (o.stroke === false) return '';
  return ` stroke="${o.stroke || outline(c)}" stroke-width="${sw(o)}" stroke-linejoin="round" stroke-linecap="round"`;
}
function fillOf(c, o = {}) {
  if (o.flat) return { defs: '', url: c };
  return o.radial ? radial(c, o) : linear(c, o);
}

export function path(d, c, o = {}) {
  const f = fillOf(c, o);
  return `${f.defs}<path d="${d}" fill="${f.url}"${strokeAttr(c, o)}${o.opacity !== undefined ? ` opacity="${o.opacity}"` : ''}/>`;
}
export function rect(x, y, w, h, r, c, o = {}) {
  const f = fillOf(c, o);
  return `${f.defs}<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${f.url}"${strokeAttr(c, o)}/>`;
}
export function ell(cx, cy, rx, ry, c, o = {}) {
  const f = fillOf(c, { radial: true, ...o });
  return `${f.defs}<ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" fill="${f.url}"${strokeAttr(c, o)}/>`;
}
export function circle(cx, cy, r, c, o = {}) { return ell(cx, cy, r, r, c, o); }
export function poly(points, c, o = {}) {
  const d = 'M' + points.map((p) => p.join(',')).join(' L') + ' Z';
  return path(d, c, o);
}
export function line(x1, y1, x2, y2, c, w = 5, o = {}) {
  return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${c}" stroke-width="${w}" stroke-linecap="${o.cap || 'round'}"${o.opacity ? ` opacity="${o.opacity}"` : ''}/>`;
}
export function stroke(d, c, w = 5, o = {}) {
  return `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"${o.opacity ? ` opacity="${o.opacity}"` : ''}${o.dash ? ` stroke-dasharray="${o.dash}"` : ''}/>`;
}
/** Glossy highlight. */
export function gloss(d, opacity = 0.42) {
  return `<path d="${d}" fill="#ffffff" opacity="${opacity}"/>`;
}
export function glossEll(cx, cy, rx, ry, opacity = 0.42, rot = -25) {
  return `<ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" fill="#ffffff" opacity="${opacity}" transform="rotate(${rot} ${cx} ${cy})"/>`;
}
export function group(content, transform) { return `<g${transform ? ` transform="${transform}"` : ''}>${content}</g>`; }

// ---------- composite helpers ----------
/** Upright cylinder seen slightly from above. */
export function cylinder(cx, top, w, h, c, o = {}) {
  const rx = w / 2, ry = o.ry ?? Math.max(6, w * 0.16);
  const bodyD = `M${cx - rx},${top} L${cx - rx},${top + h} A${rx},${ry} 0 0 0 ${cx + rx},${top + h} L${cx + rx},${top} Z`;
  let s = path(bodyD, c, { angle: 0, light: 0.3, dark: -0.25, ...o });
  if (o.lid !== false) s += ell(cx, top, rx, ry, o.top || shade(c, 0.18), { stroke: o.stroke || outline(c), sw: sw(o) });
  if (o.gloss !== false) s += gloss(`M${cx - rx * 0.62},${top + ry + 4} L${cx - rx * 0.62},${top + h - 6} L${cx - rx * 0.4},${top + h - 2} L${cx - rx * 0.4},${top + ry + 6} Z`, 0.32);
  return s;
}
/** A band around a cylinder (label, ring). */
export function band(cx, y, w, h, ry, c, o = {}) {
  const rx = w / 2;
  const d = `M${cx - rx},${y} A${rx},${ry} 0 0 0 ${cx + rx},${y} L${cx + rx},${y + h} A${rx},${ry} 0 0 1 ${cx - rx},${y + h} Z`;
  return path(d, c, { angle: 0, light: 0.25, dark: -0.2, sw: 3, ...o });
}
/** Box in 3/4 view: front face plus a top face. */
export function box3d(x, y, w, h, depth, c, o = {}) {
  const top = `M${x},${y} L${x + depth},${y - depth * 0.7} L${x + w + depth},${y - depth * 0.7} L${x + w},${y} Z`;
  const side = `M${x + w},${y} L${x + w + depth},${y - depth * 0.7} L${x + w + depth},${y + h - depth * 0.7} L${x + w},${y + h} Z`;
  return path(side, shade(c, -0.22), { flat: true, stroke: outline(c), sw: sw(o) }) +
    path(top, shade(c, 0.22), { flat: true, stroke: outline(c), sw: sw(o) }) +
    rect(x, y, w, h, o.r ?? 4, c, { ...o });
}

/** Wrap object content in a full SVG document. */
export function svgDoc(content, size = 256) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="${size}" height="${size}">${content}</svg>`;
}
