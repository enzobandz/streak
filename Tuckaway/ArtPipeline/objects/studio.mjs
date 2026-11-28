// Cosmetics, toiletries, plants, garden, music, pet, sewing, art.
import { path, rect, ell, circle, poly, line, stroke, gloss, glossEll, cylinder, band, box3d, shade, outline, group } from '../lib/svg.mjs';

const GLASS = '#CFE9F4';

// ---- cosmetics ----
export const lipstick = () =>
  group(rect(98, 130, 60, 100, 8, '#E5B84A') + rect(104, 96, 48, 40, 4, '#D8D8DE') +
  path('M106,96 L106,52 C106,40 150,30 150,44 L150,96 Z', '#C2185B') + gloss('M110,60 L118,56 L118,92 L110,92 Z', 0.4) +
  stroke('M98,160 L158,160', shade('#E5B84A', -0.3), 3), 'rotate(-15 128 128)');

export const nail_polish = () =>
  rect(108, 22, 40, 86, 10, '#2B2B30') + path('M76,108 C76,100 180,100 180,108 L184,206 C184,220 172,230 158,230 L98,230 C84,230 72,220 72,206 Z', '#E5397A', { opacity: 0.95 }) +
  gloss('M84,118 L96,116 L94,214 L84,212 Z', 0.5) + gloss('M162,124 L168,124 L166,200 L162,200 Z', 0.3);

export const makeup_brush = () =>
  group(rect(116, 120, 24, 116, 10, '#2B2B30') + rect(112, 104, 32, 26, 4, '#E5B84A') +
  path('M112,106 C90,80 96,30 128,20 C160,30 166,80 144,106 Z', '#F2C6A8') + path('M118,60 C116,44 120,32 128,26 C136,32 140,44 138,60 C134,52 122,52 118,60 Z', '#E8A0A8', { stroke: false }), 'rotate(-25 128 128)');

export const compact_mirror = () =>
  ell(128, 164, 86, 46, '#E8A0B4') + ell(128, 160, 70, 34, '#F4C6D2', { sw: 3 }) + circle(128, 160, 22, '#E07A98', { sw: 3 }) +
  path('M42,150 C42,70 214,70 214,150 C200,132 56,132 42,150 Z', '#E8A0B4') + ell(128, 118, 70, 26, '#DDF1F7', { stroke: '#BFD7E0', sw: 3 }) +
  glossEll(100, 110, 20, 6, 0.6, -10);

export const perfume_bottle = () =>
  circle(170, 70, 22, '#E06A8A') + stroke('M150,78 L132,84', '#C9A23B', 5) + rect(112, 62, 32, 34, 6, '#E5B84A') +
  path('M70,110 C70,98 186,98 186,110 L200,200 C200,218 188,228 170,228 L86,228 C68,228 56,218 56,200 Z', '#F6B6C8', { opacity: 0.9 }) +
  path('M84,124 L172,124 L182,206 L74,206 Z', '#FADCE5', { sw: 3, opacity: 0.8 }) + gloss('M80,116 L94,116 L84,210 L72,210 Z', 0.5);

export const mascara = () =>
  group(rect(108, 26, 40, 110, 18, '#2B2B30') + rect(108, 126, 40, 104, 14, '#7B4FB3') + rect(104, 124, 48, 12, 4, '#E5B84A') +
  gloss('M116,36 L124,36 L124,120 L116,120 Z', 0.4), 'rotate(20 128 128)');

export const eyeshadow_palette = () =>
  rect(32, 64, 192, 128, 16, '#2F2F3A') + [...Array(2).keys()].map((r) => [...Array(4).keys()].map((c) =>
    rect(48 + c * 42, 80 + r * 50, 34, 40, 8, ['#F4C6A8', '#D98E73', '#9C5A6A', '#C9A0D8', '#E8C46A', '#8FB8A0', '#6B4A5A', '#F2A0B0'][r * 4 + c], { sw: 2 })).join('')).join('') +
  glossEll(70, 90, 10, 4, 0.5, -10);

export const hair_clip = () =>
  path('M60,120 C60,80 196,80 196,120 L180,130 C170,110 86,110 76,130 Z', '#3FB8A6') +
  [...Array(6).keys()].map((i) => path(`M${70 + i * 22},128 C${68 + i * 22},160 ${74 + i * 22},196 ${84 + i * 22},208 C${90 + i * 22},196 ${92 + i * 22},160 ${88 + i * 22},128 Z`, '#3FB8A6', { sw: 3 })).join('') +
  stroke('M70,104 C100,92 156,92 186,104', '#FFFFFF', 5, { opacity: 0.5 });

export const hairbrush = () =>
  group(rect(112, 140, 32, 100, 14, '#C88A4E') + ell(128, 92, 58, 74, '#C88A4E') + ell(128, 92, 44, 60, '#2F2F3A', { sw: 3 }) +
  [...Array(5).keys()].map((r) => [...Array(4).keys()].map((c) => circle(104 + c * 16, 54 + r * 18, 4, '#F4F0E8', { stroke: false, flat: true })).join('')).join(''), 'rotate(-20 128 128)');

// ---- toiletries ----
export const toothbrush = () =>
  group(rect(40, 118, 170, 22, 11, '#3FB8C9') + rect(170, 96, 52, 26, 6, '#FFFFFF', { stroke: '#9AB', sw: 3 }) +
  [...Array(6).keys()].map((i) => rect(174 + i * 8, 84, 5, 18, 2, i % 2 ? '#3FB8C9' : '#FFFFFF', { stroke: false })).join('') +
  gloss('M52,122 L160,122 L160,128 L52,128 Z', 0.45), 'rotate(-30 128 128)');

export const toothpaste = () =>
  group(path('M30,96 L194,108 L194,148 L30,160 C22,160 18,154 18,148 L18,108 C18,102 22,96 30,96 Z', '#F4F4F2') +
  path('M70,100 L150,105 L150,151 L70,156 Z', '#3F8FCB', { sw: 3 }) + rect(194, 112, 22, 32, 4, '#3F8FCB') + rect(214, 116, 20, 24, 6, '#E8524A') +
  stroke('M88,128 L132,128', '#FFFFFF', 6), 'rotate(-25 128 128)');

export const soap_bar = () =>
  path('M44,140 C44,104 72,90 128,90 C184,90 212,104 212,140 C212,176 184,190 128,190 C72,190 44,176 44,140 Z', '#B9E0D2') +
  path('M64,130 C64,112 84,104 128,104 C172,104 192,112 192,130 C192,148 172,156 128,156 C84,156 64,148 64,130 Z', '#CFEBE0', { sw: 3 }) +
  [[170, 76, 12], [192, 58, 8], [76, 70, 9]].map(([x, y, r]) => circle(x, y, r, '#E8F6FB', { stroke: '#9FC6D6', sw: 2, opacity: 0.85 })).join('');

export const shampoo = () =>
  rect(102, 28, 52, 22, 6, '#2F8FB0') + path('M110,50 L146,50 L150,64 L106,64 Z', '#2F8FB0') +
  path('M84,64 L172,64 C186,64 192,76 192,90 L188,214 C188,224 180,230 170,230 L86,230 C76,230 68,224 68,214 L64,90 C64,76 70,64 84,64 Z', '#7FD0E0') +
  rect(80, 120, 96, 66, 8, '#FFFFFF', { sw: 3 }) + path('M108,166 C108,146 128,132 128,132 C128,132 148,146 148,166 C148,178 108,178 108,166 Z', '#3FB8C9', { sw: 3 }) +
  gloss('M76,80 L88,80 L86,214 L76,214 Z', 0.4);

export const rolled_towel = () =>
  path('M60,92 L196,92 C222,92 232,128 230,150 C228,174 214,196 196,196 L60,196 Z', '#F2A6A0') +
  ell(60, 144, 32, 52, '#F2A6A0') + stroke('M60,104 m0,40 a10,16 0 1,1 0,-1 M60,144 m-20,0 a20,32 0 1,1 40,0', shade('#F2A6A0', -0.3), 4) +
  stroke('M100,110 L210,110 M100,180 L210,180', '#FFFFFF', 6);

export const bath_sponge = () =>
  rect(48, 76, 160, 112, 30, '#F7D86A') + [[80, 104, 7], [120, 96, 5], [160, 110, 8], [100, 140, 6], [146, 150, 5], [180, 150, 6], [70, 160, 5], [124, 170, 7]]
    .map(([x, y, r]) => circle(x, y, r, shade('#F7D86A', -0.18), { stroke: false, flat: true })).join('') +
  path('M48,150 L208,150 L208,158 C208,176 194,188 178,188 L78,188 C62,188 48,176 48,158 Z', '#6AB86A', { sw: 4 });

export const comb = () =>
  group(rect(24, 96, 208, 34, 10, '#2F8FB0') + [...Array(19).keys()].map((i) => rect(32 + i * 10.5, 126, 6, i < 9 ? 56 : 40, 3, '#2F8FB0', { sw: 2 })).join(''), 'rotate(-18 128 128)');

export const hand_mirror = () =>
  group(rect(114, 140, 28, 100, 12, '#C99A6A') + ell(128, 86, 62, 74, '#E5B84A') + ell(128, 86, 48, 60, '#DDF1F7', { stroke: '#BFD7E0', sw: 3 }) +
  gloss('M104,52 C112,42 124,38 134,40 C118,52 110,70 106,90 Z', 0.65), 'rotate(-18 128 128)');

export const bath_bomb = () =>
  circle(128, 132, 82, '#B9A2E0') + path('M48,118 C80,100 170,96 208,120 C200,140 60,146 48,118 Z', '#F4B6CC', { sw: 3 }) +
  [[90, 160], [140, 176], [170, 150], [110, 190], [76, 140], [150, 90], [104, 90]].map(([x, y]) => circle(x, y, 4, '#FFFFFF', { stroke: false, flat: true })).join('') +
  glossEll(92, 90, 16, 10, 0.4, -30);

export const soap_pump = () =>
  path('M120,40 L172,40 L172,52 L136,52 L136,70 L120,70 Z', '#C9CED6') + rect(108, 68, 40, 22, 6, '#C9CED6') +
  path('M84,92 C84,86 172,86 172,92 L182,206 C182,220 170,230 156,230 L100,230 C86,230 74,220 74,206 Z', '#F2EFE8') +
  stroke('M92,150 L164,150', '#C9A88A', 5) + glossEll(96, 130, 6, 30, 0.5, 0);

// ---- plants ----
const pot = (c = '#D9774E') => path('M78,160 L178,160 L166,228 C166,232 162,236 156,236 L100,236 C94,236 90,232 90,228 Z', c) + rect(70, 150, 116, 20, 6, shade(c, 0.1));
const flowerHead = (cx, cy, petals, c, r = 22, center = '#F9C846') =>
  [...Array(petals).keys()].map((i) => {
    const a = (i / petals) * Math.PI * 2; return ell(cx + Math.cos(a) * r, cy + Math.sin(a) * r, r * 0.7, r * 0.45, c, { sw: 3 }).replace('<ellipse', `<ellipse transform="rotate(${(a * 180) / Math.PI} ${cx + Math.cos(a) * r} ${cy + Math.sin(a) * r})"`);
  }).join('') + circle(cx, cy, r * 0.6, center, { sw: 3 });
const stemLine = (d) => stroke(d, '#3E7F34', 9) + stroke(d, '#5DB246', 5);
const leafShape = (d) => path(d, '#5DB246', { sw: 4 });

export const rose = () =>
  stemLine('M128,232 C124,180 132,140 128,108') + leafShape('M126,190 C100,176 84,180 76,190 C92,204 112,204 126,190 Z') +
  leafShape('M130,160 C154,146 170,150 178,160 C162,174 144,174 130,160 Z') +
  path('M84,74 C84,40 172,40 172,74 C172,104 152,120 128,120 C104,120 84,104 84,74 Z', '#D9304E') +
  stroke('M104,64 C110,50 146,50 150,66 C146,86 116,86 112,72 C116,62 138,62 136,74', shade('#D9304E', -0.35), 4) +
  path('M84,74 C96,96 112,104 128,104 C144,104 160,96 172,74 C170,100 152,120 128,120 C104,120 86,100 84,74 Z', '#B8203E', { stroke: false });

export const tulip = () =>
  stemLine('M128,232 C128,190 126,150 128,116') + leafShape('M124,232 C92,204 84,160 92,140 C112,170 122,200 124,232 Z') +
  path('M88,60 L108,86 L128,52 L148,86 L168,60 C176,96 160,124 128,124 C96,124 80,96 88,60 Z', '#F28A2E') +
  path('M108,86 L128,52 L148,86 C144,108 112,108 108,86 Z', '#F7A84E', { sw: 3 });

export const sunflower = () =>
  stemLine('M128,232 L128,150') + leafShape('M128,200 C104,180 86,186 78,196 C96,212 114,212 128,200 Z') +
  flowerHead(128, 100, 14, '#F9C846', 44, '#7A4B2A') + [[118, 92], [136, 96], [128, 110], [114, 106], [140, 108]].map(([x, y]) => circle(x, y, 3, '#4A2C17', { stroke: false, flat: true })).join('');

export const daisy = () =>
  stemLine('M128,232 C130,200 126,170 128,140') + leafShape('M128,206 C150,190 168,194 176,204 C158,218 142,218 128,206 Z') + flowerHead(128, 104, 12, '#FFFFFF', 40);

export const cactus = () =>
  path('M104,160 L104,64 C104,40 152,40 152,64 L152,160 Z', '#4FA35A') + path('M104,120 L80,120 C68,120 64,110 64,100 L64,80 C64,68 82,68 82,80 L82,104 L104,104 Z', '#4FA35A') +
  path('M152,110 L176,110 C188,110 192,100 192,90 L192,74 C192,62 174,62 174,74 L174,94 L152,94 Z', '#4FA35A') +
  stroke('M128,50 L128,156 M116,56 L116,156 M140,56 L140,156', shade('#4FA35A', -0.25), 2.5) + circle(128, 44, 9, '#F28CA8', { sw: 3 }) + pot('#E9B04A');

export const succulent = () =>
  path('M80,160 L176,160 L168,220 C166,228 160,232 152,232 L104,232 C96,232 90,228 88,220 Z', '#E8E2D8') + rect(72, 150, 112, 18, 6, '#F2EEE6') +
  [[-60, 40], [-30, 46], [0, 50], [30, 46], [60, 40]].map(([a, l]) => path(`M128,150 C${128 - 14},${150 - l * 0.6} ${128 - 8},${150 - l} 128,${150 - l} C${128 + 8},${150 - l} ${128 + 14},${150 - l * 0.6} 128,150 Z`, '#7FB98A', { sw: 3 }).replace('<path', `<path transform="rotate(${a} 128 150)"`)).join('') +
  [[-40, 30], [0, 34], [40, 30]].map(([a, l]) => path(`M128,150 C${128 - 10},${150 - l * 0.6} ${128 - 6},${150 - l} 128,${150 - l} C${128 + 6},${150 - l} ${128 + 10},${150 - l * 0.6} 128,150 Z`, '#9CD1A3', { sw: 3 }).replace('<path', `<path transform="rotate(${a} 128 150)"`)).join('');

export const potted_fern = () =>
  [-70, -45, -20, 5, 30, 55, 75].map((a) => {
    const leaflets = [...Array(6).keys()].map((i) => ell(128 + 8, 150 - 18 - i * 16, 12 - i, 5, '#4FA35A', { sw: 2 })).join('');
    return `<g transform="rotate(${a} 128 150)">${stroke('M128,150 L128,40', '#3E7F34', 4)}${leaflets}${leaflets.replace(/cx="136"/g, 'cx="120"')}</g>`;
  }).join('') + pot('#4F8FCB');

// ---- garden ----
export const watering_can = () =>
  path('M176,128 L230,74 L240,84 L196,150 Z', '#5FB3A0') + ell(234, 76, 10, 6, '#5FB3A0') +
  stroke('M70,96 C70,50 150,50 150,96', '#4E9686', 12) +
  path('M44,110 L178,110 L184,206 C184,216 176,224 166,224 L58,224 C48,224 40,216 40,206 Z', '#5FB3A0') +
  band(112, 140, 140, 16, 6, '#F4F0E8', { sw: 2 }) + gloss('M52,120 L64,120 L62,210 L50,210 Z', 0.35);

export const flower_pot = () =>
  path('M64,96 L192,96 L174,222 C174,228 168,232 162,232 L94,232 C88,232 82,228 82,222 Z', '#D9774E') +
  rect(52, 74, 152, 30, 8, '#E58A5E') + ell(128, 82, 66, 10, '#6B4A3A', { flat: true, stroke: false }) + gloss('M76,108 L88,108 L96,220 L86,220 Z', 0.3);

export const seed_packet = () =>
  rect(60, 36, 136, 188, 8, '#F4E9D2') + path('M60,36 L196,36 L196,64 L60,64 Z', '#E8B04A', { sw: 4 }) +
  rect(76, 80, 104, 92, 8, '#B8E0C8', { sw: 3 }) + flowerHead(128, 120, 8, '#F28CA8', 16) +
  stroke('M80,190 L176,190 M80,206 L150,206', '#B8A07A', 4);

export const trowel = () =>
  group(rect(114, 140, 28, 96, 12, '#4FA35A') + rect(120, 116, 16, 30, 4, '#C9CED6') +
  path('M128,20 C170,40 176,90 160,118 L96,118 C80,90 86,40 128,20 Z', '#B8C2CC') + stroke('M128,32 L128,110', '#8E949C', 3), 'rotate(30 128 128)');

export const pruning_shears = () =>
  group(stroke('M128,124 L86,236 M128,124 L170,236', outline('#E8524A'), 30) + stroke('M128,124 L86,236 M128,124 L170,236', '#E8524A', 22) +
  path('M128,124 C100,90 104,40 132,20 C134,60 132,96 128,124 Z', '#C9CED6') + path('M128,124 C150,96 160,60 150,30 C140,60 130,96 128,124 Z', '#8E949C') +
  circle(128, 124, 11, '#5A6470'), 'translate(128 120) scale(0.86) translate(-128 -128) rotate(25 128 128)');

export const twine_spool = () =>
  cylinder(128, 74, 120, 120, '#D9B98A', { ry: 16, top: '#C9A57A' }) +
  [...Array(9).keys()].map((i) => stroke(`M68,${92 + i * 12} C100,${100 + i * 12} 156,${100 + i * 12} 188,${92 + i * 12}`, shade('#D9B98A', -0.3), 2.5)).join('') +
  ell(128, 74, 18, 6, '#6B4A3A', { stroke: false, flat: true }) + stroke('M188,170 C210,180 222,200 214,226', '#C9A57A', 5);

export const garden_gnome = () =>
  path('M128,18 L176,118 L80,118 Z', '#D9433A') + ell(128, 152, 54, 44, '#F2C6A8') +
  path('M84,150 C84,200 104,226 128,232 C152,226 172,200 172,150 C150,170 106,170 84,150 Z', '#F4F0E8') + ell(128, 138, 12, 10, '#E8A08A') +
  circle(108, 126, 5, '#2B2B30', { stroke: false, flat: true }) + circle(148, 126, 5, '#2B2B30', { stroke: false, flat: true }) +
  rect(70, 112, 116, 16, 8, '#C93A2E') + path('M72,200 L52,236 L204,236 L184,200 Z', '#3F8FCB', { sw: 4 });

export const plant_label = () =>
  path('M108,236 L108,120 L148,120 L148,236 L128,250 Z', '#E8C99A') + rect(58, 40, 140, 92, 12, '#F4E2C2') +
  flowerHead(98, 86, 6, '#F28CA8', 12) + stroke('M124,72 L182,72 M124,90 L172,90 M124,108 L160,108', '#8A6A4A', 4);

// ---- music ----
export const headphones_studio = () =>
  stroke('M44,160 C44,46 212,46 212,160', '#2B2B30', 26) + stroke('M44,160 C44,46 212,46 212,160', '#8A6A4A', 14) +
  rect(18, 132, 60, 96, 26, '#2B2B30') + rect(178, 132, 60, 96, 26, '#2B2B30') + rect(30, 144, 36, 72, 18, '#C9A23B', { sw: 3 }) + rect(190, 144, 36, 72, 18, '#C9A23B', { sw: 3 });

export const microphone = () =>
  rect(116, 146, 24, 76, 8, '#2B2B30') + ell(128, 226, 46, 12, '#3A3A40') +
  rect(88, 30, 80, 120, 40, '#B8C2CC') + [...Array(6).keys()].map((i) => stroke(`M92,${52 + i * 14} L164,${52 + i * 14}`, '#7E8894', 3)).join('') +
  rect(84, 108, 88, 14, 4, '#5A6470') + glossEll(108, 64, 6, 18, 0.5, -10);

export const vinyl_record = () =>
  circle(128, 128, 104, '#232328') + [44, 56, 68, 80, 92].map((r) => `<circle cx="128" cy="128" r="${r}" fill="none" stroke="#3A3A42" stroke-width="2"/>`).join('') +
  circle(128, 128, 34, '#E8524A', { sw: 3 }) + circle(128, 128, 6, '#F4F0E8', { stroke: false, flat: true }) +
  path('M60,72 C80,50 106,40 128,40 L128,60 C110,60 92,68 78,84 Z', '#FFFFFF', { stroke: false, flat: true, opacity: 0.15 });

export const cassette = () =>
  rect(26, 62, 204, 134, 14, '#F2C531') + rect(52, 82, 152, 64, 8, '#F4F0E8', { sw: 3 }) +
  circle(92, 114, 18, '#2B2B30') + circle(164, 114, 18, '#2B2B30') + circle(92, 114, 7, '#F4F0E8', { stroke: false, flat: true }) + circle(164, 114, 7, '#F4F0E8', { stroke: false, flat: true }) +
  rect(110, 104, 36, 20, 3, '#6B4A3A', { sw: 2 }) + path('M70,196 L82,166 L174,166 L186,196 Z', '#E0AF1E', { sw: 4 });

export const guitar_pick = () =>
  path('M128,222 C96,190 46,130 46,90 C46,54 86,38 128,38 C170,38 210,54 210,90 C210,130 160,190 128,222 Z', '#7C5CFF') +
  path('M128,70 L140,96 L168,96 L146,112 L154,140 L128,124 L102,140 L110,112 L88,96 L116,96 Z', '#F9C846', { sw: 3 }) + glossEll(88, 76, 16, 8, 0.4, -20);

export const drumsticks = () =>
  group(rect(60, 118, 180, 18, 9, '#E2B07A') + ell(52, 127, 18, 12, '#E8C49A'), 'rotate(-35 128 128)') +
  group(rect(60, 118, 180, 18, 9, '#D29A5E') + ell(52, 127, 18, 12, '#E2B07A'), 'rotate(-55 128 128) translate(10 28)');

export const maracas = () =>
  group(rect(118, 140, 20, 96, 8, '#C88A4E') + ell(128, 92, 48, 60, '#E8524A') + stroke('M84,92 L172,92', '#F9C846', 8) + circle(108, 70, 6, '#4FB36A', { stroke: false, flat: true }) + circle(148, 70, 6, '#4FB36A', { stroke: false, flat: true }), 'rotate(-20 100 128) translate(-30 0)') +
  group(rect(118, 140, 20, 96, 8, '#C88A4E') + ell(128, 92, 48, 60, '#3FB8A6') + stroke('M84,92 L172,92', '#F28CA8', 8), 'rotate(20 156 128) translate(30 0)');

export const harmonica = () =>
  rect(24, 96, 208, 64, 10, '#C9CED6') + rect(24, 116, 208, 24, 2, '#3A4652', { sw: 3 }) +
  [...Array(10).keys()].map((i) => rect(36 + i * 19.5, 122, 10, 12, 2, '#1E1E24', { stroke: false })).join('') + gloss('M32,102 L224,102 L224,110 L32,110 Z', 0.5);

export const metronome = () =>
  path('M96,30 L160,30 L206,226 L50,226 Z', '#9A6234') + path('M108,52 L148,52 L180,206 L76,206 Z', '#F4E2C2', { sw: 3 }) +
  stroke('M128,196 L160,60', '#2B2B30', 5) + rect(144, 96, 22, 16, 4, '#C9A23B', { sw: 3 }) +
  [80, 100, 120, 140, 160, 180].map((y) => line(120, y, 136, y, '#8A6A4A', 2)).join('');

export const sheet_music = () =>
  rect(48, 30, 160, 200, 6, '#FBF8F2', { stroke: '#C9B89A' }) +
  [70, 130].map((y) => [0, 1, 2, 3, 4].map((i) => line(64, y + i * 8, 192, y + i * 8, '#5A5A64', 2)).join('')).join('') +
  [[84, 90], [110, 82], [136, 94], [162, 78], [92, 146], [124, 154], [158, 142]].map(([x, y]) => ell(x, y, 8, 6, '#2B2B30', { stroke: false, flat: true }) + line(x + 7, y, x + 7, y - 28, '#2B2B30', 3)).join('') +
  stroke('M64,196 L180,196 M64,210 L150,210', '#C9B89A', 4);

export const ukulele = () =>
  group(rect(116, 20, 24, 110, 4, '#7A4E2D') + rect(110, 10, 36, 26, 8, '#5A3A20') +
  path('M128,118 C164,118 176,136 168,154 C186,168 188,206 160,222 C140,232 116,232 96,222 C68,206 70,168 88,154 C80,136 92,118 128,118 Z', '#E2A05A') +
  circle(128, 160, 14, '#5A3A20', { sw: 3 }) + rect(108, 196, 40, 10, 3, '#5A3A20') + stroke('M122,36 L122,196 M128,36 L128,196 M134,36 L134,196', '#F4F0E8', 1.5), 'rotate(-30 128 128)');

// ---- pet ----
export const dog_bone = () =>
  group(rect(70, 112, 116, 32, 8, '#F4E6CC', { stroke: false }) + circle(62, 104, 24, '#F4E6CC') + circle(62, 152, 24, '#F4E6CC') +
  circle(194, 104, 24, '#F4E6CC') + circle(194, 152, 24, '#F4E6CC') + rect(64, 110, 128, 36, 8, '#F4E6CC') + gloss('M78,116 L180,116 L180,124 L78,124 Z', 0.4), 'rotate(-25 128 128)');

export const pet_bowl = () =>
  path('M28,128 L228,128 L208,206 C206,214 198,220 188,220 L68,220 C58,220 50,214 48,206 Z', '#C9CED6') + ell(128, 128, 100, 24, '#E1E5EA') +
  ell(128, 128, 78, 16, '#A0643B', { stroke: false }) + [[100, 124], [128, 120], [150, 128], [116, 132], [140, 134]].map(([x, y]) => circle(x, y, 6, '#7A4520', { stroke: false })).join('') +
  `<text x="128" y="190" text-anchor="middle" font-family="Arial Rounded MT Bold,Arial" font-weight="900" font-size="30" fill="#E8524A">♥</text>`;

export const tennis_ball = () =>
  circle(128, 128, 84, '#D7E84A') + stroke('M62,72 C100,100 100,156 62,184 M194,72 C156,100 156,156 194,184', '#FFFFFF', 7) + glossEll(96, 92, 14, 24, 0.4, -40);

export const pet_collar = () =>
  stroke('M44,128 C44,70 212,70 212,128 C212,186 44,186 44,128 Z', '#C21E4A', 26) +
  stroke('M44,128 C44,70 212,70 212,128 C212,186 44,186 44,128 Z', '#E5397A', 18) +
  rect(104, 150, 48, 30, 6, '#C9CED6') + circle(128, 196, 18, '#E5B84A') + `<text x="128" y="203" text-anchor="middle" font-family="Arial" font-weight="900" font-size="18" fill="#8A6A2A">♥</text>`;

export const toy_mouse = () =>
  stroke('M58,150 C30,150 26,190 50,200', '#E8A0A8', 5) +
  path('M60,150 C60,100 120,80 176,110 C200,122 216,140 212,154 C200,170 120,180 60,150 Z', '#9AA4AF') +
  circle(160, 92, 18, '#9AA4AF') + circle(160, 92, 8, '#E8A0A8', { stroke: false, flat: true }) + circle(196, 132, 4, '#2B2B30', { stroke: false, flat: true }) +
  circle(214, 150, 6, '#E8A0A8', { sw: 2 });

export const fish_food = () =>
  rect(98, 38, 60, 26, 8, '#E8524A') + cylinder(128, 64, 100, 160, '#F4F0E8', { ry: 12, lid: false }) +
  band(128, 104, 100, 70, 12, '#3FB8C9') + path('M100,140 C114,124 140,124 152,140 C140,156 114,156 100,140 Z M152,140 L168,128 L168,152 Z', '#F9A23B', { sw: 3 }) +
  circle(112, 136, 3, '#2B2B30', { stroke: false, flat: true });

export const pet_brush = () =>
  group(rect(114, 150, 28, 90, 12, '#5FB3A0') + rect(56, 60, 144, 96, 18, '#5FB3A0') + rect(68, 72, 120, 72, 10, '#2F3A45', { sw: 3 }) +
  [...Array(4).keys()].map((r) => [...Array(7).keys()].map((c) => circle(80 + c * 16, 84 + r * 16, 3, '#C9CED6', { stroke: false, flat: true })).join('')).join(''), 'rotate(-15 128 128)');

export const squeaky_toy = () =>
  path('M40,150 C40,110 70,92 108,96 C120,70 150,62 172,76 C200,94 218,124 210,160 C202,200 160,220 120,214 C70,208 40,186 40,150 Z', '#F28A2E') +
  circle(170, 112, 7, '#2B2B30', { stroke: false, flat: true }) + path('M200,128 L232,136 L204,148 Z', '#F9C846', { sw: 3 }) +
  [[80, 150], [120, 180], [140, 140]].map(([x, y]) => circle(x, y, 10, '#F9C846', { sw: 2 })).join('');

// ---- sewing ----
export const yarn_ball = () =>
  circle(128, 132, 84, '#E86A8A') +
  stroke('M60,90 C110,120 150,200 140,214 M52,130 C100,140 150,180 176,206 M84,62 C120,90 196,110 210,150 M120,50 C160,70 206,96 212,120 M60,170 C90,150 180,90 196,80', shade('#E86A8A', -0.25), 4) +
  stroke('M196,180 C220,200 224,220 236,226', '#E86A8A', 6);

export const knitting_needles = () =>
  group(rect(40, 116, 190, 12, 6, '#C88A4E') + circle(36, 122, 12, '#E8524A'), 'rotate(-40 128 128)') +
  group(rect(40, 116, 190, 12, 6, '#C88A4E') + circle(36, 122, 12, '#3F8FCB'), 'rotate(-140 128 128)') +
  circle(128, 150, 40, '#8FB8E8') + stroke('M96,140 C120,150 140,130 160,140 M98,160 C120,170 140,150 158,160', shade('#8FB8E8', -0.3), 4);

export const button = () =>
  circle(128, 128, 86, '#3FB8A6') + circle(128, 128, 64, '#5FCFBC', { sw: 3 }) +
  [[108, 108], [148, 108], [108, 148], [148, 148]].map(([x, y]) => circle(x, y, 10, '#2F8F80', { sw: 3 })).join('') + glossEll(88, 84, 14, 24, 0.35, -40);

export const thimble = () =>
  path('M72,212 L84,90 C88,46 168,46 172,90 L184,212 Z', '#C9CED6') + ell(128, 212, 56, 14, '#B8C2CC') +
  [...Array(6).keys()].map((r) => [...Array(7 - Math.abs(3 - r) % 2).keys()].map((c) => circle(96 + c * 11, 90 + r * 18, 3, '#8E949C', { stroke: false, flat: true })).join('')).join('') +
  glossEll(100, 110, 6, 28, 0.5, -5);

export const pin_cushion = () =>
  ell(128, 190, 92, 28, '#C99A6A') + path('M44,180 C40,110 80,76 128,76 C176,76 216,110 212,180 Z', '#E8524A') +
  stroke('M128,78 L128,180 M84,92 C96,120 98,150 92,180 M172,92 C160,120 158,150 164,180', shade('#E8524A', -0.3), 3) +
  [[90, 70, '#F9C846'], [140, 50, '#3F8FCB'], [176, 76, '#4FB36A'], [110, 96, '#7C5CFF']].map(([x, y, c]) => line(x, y, x + 10, y + 34, '#8E949C', 3) + circle(x, y, 8, c, { sw: 2 })).join('');

export const thread_spool = () =>
  rect(66, 40, 124, 24, 8, '#C88A4E') + rect(66, 192, 124, 24, 8, '#C88A4E') + rect(78, 62, 100, 132, 6, '#3F8FCB') +
  [...Array(12).keys()].map((i) => line(80, 70 + i * 10.5, 176, 68 + i * 10.5, shade('#3F8FCB', -0.25), 2)).join('') +
  stroke('M176,150 C204,160 216,190 228,220', '#3F8FCB', 3);

export const soft_tape = () =>
  `<circle cx="120" cy="120" r="66" fill="none" stroke="${outline('#F9C846')}" stroke-width="46"/><circle cx="120" cy="120" r="66" fill="none" stroke="#F9C846" stroke-width="38"/>` +
  [...Array(24).keys()].map((i) => { const a = (i / 24) * Math.PI * 2; return line(120 + Math.cos(a) * 50, 120 + Math.sin(a) * 50, 120 + Math.cos(a) * (i % 2 ? 60 : 66), 120 + Math.sin(a) * (i % 2 ? 60 : 66), '#5A4A2A', 2); }).join('') +
  path('M150,170 L230,214 L220,234 L140,190 Z', '#F9C846', { sw: 4 }) + rect(214, 212, 22, 26, 3, '#C9CED6', { sw: 3 });

export const embroidery_hoop = () =>
  circle(128, 128, 92, '#D29A5E') + circle(128, 128, 78, '#FBF6EE', { sw: 3 }) + rect(116, 22, 24, 22, 4, '#C9CED6') +
  flowerHead(110, 120, 6, '#E86A8A', 16) + flowerHead(152, 150, 6, '#7C5CFF', 12) + stroke('M110,138 C114,170 130,180 146,166', '#4FA35A', 4);

// ---- art ----
export const glue_gun = () =>
  path('M40,80 L184,80 C200,80 210,92 210,108 L210,118 C210,134 200,144 184,144 L118,144 L132,226 L94,226 L80,144 L40,144 C30,144 24,136 24,126 L24,98 C24,88 30,80 40,80 Z', '#3FB8A6') +
  path('M210,104 L238,110 L210,118 Z', '#C9CED6', { sw: 3 }) + rect(0, 100, 30, 16, 6, '#F4F0E8', { sw: 3, opacity: 0.9 }) + rect(110, 150, 14, 34, 6, '#F9C846', { sw: 3 });

export const paintbrush = () =>
  group(rect(116, 116, 24, 124, 10, '#E8524A') + rect(112, 92, 32, 30, 4, '#C9CED6') +
  path('M112,94 C108,60 118,30 128,16 C138,30 148,60 144,94 Z', '#7A4E2D') + path('M116,40 C120,28 124,22 128,16 C132,22 136,28 140,40 C134,34 122,34 116,40 Z', '#3F8FCB', { stroke: false }), 'rotate(-30 128 128)');

export const paint_tube = () =>
  group(path('M40,98 L180,108 L180,148 L40,158 C32,158 28,152 28,146 L28,110 C28,104 32,98 40,98 Z', '#F4F0E8') +
  path('M28,104 L60,102 L60,154 L28,152 Z', '#E8524A', { sw: 3 }) + rect(178, 112, 24, 32, 4, '#C9CED6') + rect(200, 116, 24, 24, 6, '#2B2B30') +
  rect(90, 116, 60, 24, 4, '#E8524A', { sw: 2 }), 'rotate(-20 128 128)');

export const artist_palette = () =>
  path('M128,36 C192,36 232,76 228,124 C224,160 196,160 180,150 C164,140 150,150 156,170 C162,192 150,220 116,220 C64,220 28,180 28,130 C28,76 72,36 128,36 Z', '#D9A86A') +
  circle(170, 112, 14, '#FBF6EE', { sw: 3 }) +
  [[84, 84, '#E8524A'], [124, 66, '#F9C846'], [168, 72, '#4FB36A'], [70, 126, '#3F8FCB'], [88, 170, '#7C5CFF'], [126, 186, '#F4F0E8']].map(([x, y, c]) => ell(x, y, 16, 13, c, { sw: 3 })).join('');

export const crayon = () =>
  group(rect(44, 104, 150, 48, 8, '#3F8FCB') + rect(70, 100, 98, 56, 4, '#F4F0E8', { sw: 3 }) + stroke('M80,128 L158,128', '#3F8FCB', 6) +
  path('M194,108 L230,128 L194,148 Z', '#3F8FCB'), 'rotate(-30 128 128)');

export const colored_pencil = () =>
  group(rect(30, 114, 166, 28, 4, '#4FB36A') + path('M196,114 L230,128 L196,142 Z', '#F2D3A5', { sw: 4 }) + path('M218,122 L230,128 L218,134 Z', '#4FB36A', { stroke: false, flat: true }) +
  rect(22, 114, 14, 28, 2, '#2E7A40', { sw: 3 }) + stroke('M30,124 L196,124', shade('#4FB36A', 0.3), 3), 'rotate(-30 128 128)');

export const sketchbook = () =>
  rect(44, 52, 168, 160, 8, '#2F2F3A') + rect(54, 46, 152, 160, 4, '#FBF8F2', { stroke: '#C9B89A' }) +
  [...Array(9).keys()].map((i) => `<circle cx="${66 + i * 16}" cy="46" r="7" fill="none" stroke="#8E949C" stroke-width="4"/>`).join('') +
  stroke('M80,170 C100,110 140,100 170,140 C150,160 120,150 110,130', '#5A5A64', 4) + circle(150, 96, 14, '#F9C846', { sw: 3 });

export const brush_jar = () =>
  group(rect(80, 20, 12, 120, 5, '#E8524A'), 'rotate(-12 86 140)') + group(rect(130, 16, 12, 120, 5, '#3F8FCB'), 'rotate(8 136 140)') + group(rect(160, 30, 12, 110, 5, '#F9C846'), 'rotate(18 166 140)') +
  path('M62,104 L194,104 L186,222 C186,228 180,232 174,232 L82,232 C76,232 70,228 70,222 Z', GLASS, { opacity: 0.7, stroke: '#7FA9BD', sw: 4 }) +
  path('M66,160 L190,160 L186,222 C186,228 180,232 174,232 L82,232 C76,232 70,228 70,222 Z', '#9FB8E8', { opacity: 0.6, stroke: false }) + gloss('M76,114 L88,114 L90,220 L80,220 Z', 0.5);

export const clay_block = () =>
  box3d(48, 112, 120, 88, 40, '#F28A6A') +
  stroke('M64,140 C80,130 96,150 112,140 C128,130 140,150 156,140', shade('#F28A6A', -0.25), 4);
