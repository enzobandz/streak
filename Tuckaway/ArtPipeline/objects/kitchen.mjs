// Drinkware, tableware and kitchen utensils.
import { path, rect, ell, circle, poly, line, stroke, gloss, glossEll, cylinder, band, shade, outline, group } from '../lib/svg.mjs';

const GLASS = '#CFE9F4';
const glassBody = (d) => path(d, GLASS, { opacity: 0.75, stroke: '#7FA9BD', sw: 4 });
const handle = (d, c) => stroke(d, outline(c), 22) + stroke(d, c, 13);

export const mug = () =>
  handle('M176,104 C214,104 214,170 176,170', '#4F8FCB') +
  cylinder(122, 72, 112, 140, '#4F8FCB', { ry: 14, top: '#3E73A8' }) + ell(122, 72, 48, 10, '#6B4A3A', { flat: true, stroke: false }) +
  path('M100,128 C100,116 112,110 122,118 C132,110 144,116 144,128 C144,144 122,158 122,158 C122,158 100,144 100,128 Z', '#FFFFFF', { stroke: false, flat: true, opacity: 0.9 });

export const teacup = () =>
  ell(128, 192, 96, 22, '#F4EEE6') + ell(128, 186, 70, 14, '#E8DED2', { stroke: false, flat: true }) +
  handle('M180,118 C214,116 210,164 176,158', '#F7F2EA') +
  path('M58,102 L198,102 C196,150 168,186 128,186 C88,186 60,150 58,102 Z', '#F7F2EA') + ell(128, 102, 70, 14, '#C98A4A', { sw: 4 }) +
  stroke('M70,124 C100,136 156,136 186,124', '#7BAFD4', 6) + [96, 128, 160].map((x) => circle(x, 150, 6, '#E58FA8', { sw: 2 })).join('');

export const espresso_cup = () =>
  ell(128, 186, 74, 18, '#2F3A45') + handle('M164,124 C190,124 190,160 164,160', '#2F3A45') +
  path('M84,104 L172,104 L164,168 C162,180 150,186 128,186 C106,186 94,180 92,168 Z', '#2F3A45') +
  ell(128, 104, 44, 10, '#6B3F22', { sw: 4 }) + ell(122, 102, 22, 4, '#C89A6A', { stroke: false, flat: true }) + glossEll(100, 136, 6, 20, 0.35, 0);

export const takeaway_cup = () =>
  path('M78,74 L178,74 L164,222 C164,228 158,232 152,232 L104,232 C98,232 92,228 92,222 Z', '#F4EBDC') +
  rect(70, 54, 116, 24, 8, '#FFFFFF') + rect(84, 40, 88, 18, 6, '#F0F0F0') +
  path('M82,124 L174,124 L168,182 L88,182 Z', '#7A5038', { sw: 4 }) + circle(128, 152, 14, '#F4EBDC', { sw: 3 }) +
  gloss('M88,84 L98,84 L106,214 L98,214 Z', 0.4);

export const water_glass = () =>
  glassBody('M72,54 L184,54 L170,220 C170,226 164,230 158,230 L98,230 C92,230 86,226 86,220 Z') +
  path('M80,120 L176,120 L170,220 C170,226 164,230 158,230 L98,230 C92,230 86,226 86,220 Z', '#8CC8E8', { opacity: 0.55, stroke: false }) +
  ell(128, 54, 56, 10, '#E8F6FB', { stroke: '#7FA9BD', sw: 4, opacity: 0.9 }) +
  gloss('M84,66 L96,66 L104,214 L96,214 Z', 0.6) + gloss('M158,70 L164,70 L156,200 L152,200 Z', 0.4);

export const latte_glass = () =>
  glassBody('M80,48 L176,48 L170,224 C170,230 164,234 158,234 L98,234 C92,234 86,230 86,224 Z') +
  path('M84,150 L172,150 L170,224 C170,230 164,234 158,234 L98,234 C92,234 86,230 86,224 Z', '#9A6A48', { opacity: 0.95, stroke: false }) +
  path('M82,100 L174,100 L172,150 L84,150 Z', '#D9B48E', { opacity: 0.95, stroke: false }) +
  path('M80,60 L176,60 L174,100 L82,100 Z', '#FFF6EA', { stroke: false }) + ell(128, 48, 48, 9, '#FFF6EA', { stroke: '#7FA9BD', sw: 4 }) +
  gloss('M90,62 L100,62 L104,220 L94,220 Z', 0.5);

export const enamel_mug = () =>
  handle('M180,102 C218,102 218,166 180,166', '#F2F0EA') +
  cylinder(122, 76, 116, 132, '#F2F0EA', { ry: 14, top: '#E6E2D8' }) + ell(122, 76, 50, 10, '#2F4F6F', { flat: true, stroke: false }) +
  band(122, 76, 116, 10, 14, '#2F4F6F', { sw: 3 }) + band(122, 196, 116, 8, 14, '#2F4F6F', { sw: 2 }) +
  [[96, 140], [146, 160], [116, 176]].map(([x, y]) => circle(x, y, 5, '#9AA8B3', { stroke: false, flat: true })).join('');

export const water_bottle = () =>
  rect(104, 28, 48, 34, 10, '#2F4858') + rect(110, 58, 36, 14, 4, '#5A6F7E') +
  path('M88,74 C88,66 168,66 168,74 L172,214 C172,226 162,234 150,234 L106,234 C94,234 84,226 84,214 Z', '#5CC5B4') +
  band(128, 132, 86, 26, 6, '#2F4858') + gloss('M96,86 L108,86 L106,220 L96,220 Z', 0.4);

export const plate = () =>
  ell(128, 132, 106, 82, '#F7F4EE') + ell(128, 132, 72, 54, '#EFE9E0', { sw: 3 }) +
  stroke('M44,132 C44,90 82,58 128,58', '#6FA8D6', 5, { dash: '10 10' }) + glossEll(90, 98, 30, 10, 0.6, -25);

export const bowl = () =>
  ell(128, 106, 96, 26, '#F0E6D8') + ell(128, 106, 84, 18, '#E2D4C2', { stroke: false, flat: true }) +
  path('M32,106 C36,170 80,206 128,206 C176,206 220,170 224,106 C210,124 170,132 128,132 C86,132 46,124 32,106 Z', '#E46B4F') +
  stroke('M50,150 C90,170 166,170 206,150', '#F7D27A', 7) + rect(98, 202, 60, 14, 6, '#C9563D', { sw: 4 });

export const teapot = () =>
  handle('M74,110 C34,112 34,178 78,176', '#7FC6B5') +
  path('M180,132 C200,120 214,98 226,92 L232,100 C218,118 210,150 186,168 Z', '#7FC6B5') +
  path('M70,118 C70,90 100,80 128,80 C156,80 186,90 186,118 L190,170 C190,198 162,212 128,212 C94,212 66,198 66,170 Z', '#7FC6B5') +
  ell(128, 84, 46, 10, '#6AB2A1') + circle(128, 66, 12, '#F7D27A') +
  stroke('M80,146 C100,158 156,158 176,146', '#FFFFFF', 5, { opacity: 0.8 }) + glossEll(96, 120, 10, 22, 0.4, -10);

export const fork = () =>
  group(path('M118,96 L138,96 L142,226 C142,234 114,234 114,226 Z', '#C9CED6') +
  path('M96,24 L104,24 L106,80 L114,80 L114,24 L122,24 L124,80 L132,80 L134,24 L142,24 L144,80 L152,80 L152,24 L160,24 L160,86 C160,104 96,104 96,86 Z', '#D8DDE4') +
  gloss('M120,110 L126,110 L128,220 L122,220 Z', 0.55), 'rotate(-20 128 128)');

export const spoon = () =>
  group(path('M120,124 L136,124 L140,230 C140,238 116,238 116,230 Z', '#C9CED6') +
  ell(128, 70, 40, 56, '#D8DDE4') + ell(128, 70, 26, 40, '#B9C0C9', { stroke: false }) + glossEll(116, 56, 6, 16, 0.6, 0), 'rotate(-20 128 128)');

export const salt_shaker = () =>
  path('M88,60 C88,40 168,40 168,60 L168,76 L88,76 Z', '#C9CED6') +
  [[112, 52], [128, 48], [144, 52]].map(([x, y]) => circle(x, y, 3, '#5A6470', { stroke: false, flat: true })).join('') +
  path('M84,76 L172,76 L180,210 C180,222 170,230 158,230 L98,230 C86,230 76,222 76,210 Z', GLASS, { opacity: 0.7, stroke: '#7FA9BD', sw: 4 }) +
  path('M82,130 L174,130 L180,210 C180,222 170,230 158,230 L98,230 C86,230 76,222 76,210 Z', '#FFFFFF', { stroke: false, flat: true, opacity: 0.95 }) +
  gloss('M90,86 L100,86 L96,214 L88,214 Z', 0.55);

export const napkin = () =>
  poly([[40, 150], [128, 70], [216, 150], [128, 210]], '#E8A0A8') + poly([[40, 150], [128, 70], [128, 150]], '#F2B9BF', { sw: 4 }) +
  stroke('M70,150 L128,98 L186,150', '#FFFFFF', 3, { dash: '6 6', opacity: 0.8 });

export const milk_jug = () =>
  handle('M168,96 C204,100 202,160 166,164', '#F3EFE8') +
  path('M74,80 L84,64 L60,52 L106,56 L176,62 L180,200 C180,214 166,224 150,224 L106,224 C90,224 76,214 76,200 Z', '#F3EFE8') +
  ell(124, 62, 50, 9, '#FFFFFF', { sw: 4 }) + stroke('M80,170 C110,184 150,184 178,170', '#88B7DC', 6) + glossEll(96, 120, 8, 26, 0.5, 0);

export const ketchup_bottle = () =>
  rect(108, 26, 40, 24, 6, '#F3F3F0') + path('M104,50 L152,50 L160,74 L96,74 Z', '#F3F3F0') +
  path('M92,74 C78,80 70,96 70,116 L70,206 C70,220 82,232 96,232 L160,232 C174,232 186,220 186,206 L186,116 C186,96 178,80 164,74 Z', '#D5232C') +
  rect(80, 128, 96, 60, 10, '#FFF3DE', { sw: 4 }) + path('M110,170 C110,146 128,138 128,138 C128,138 146,146 146,170 C146,180 110,180 110,170 Z', '#D5232C', { sw: 3 }) +
  gloss('M80,96 L92,92 L90,210 L80,210 Z', 0.4);

export const chopsticks = () =>
  group(rect(70, 22, 18, 212, 6, '#B97A45') + rect(70, 22, 18, 46, 6, '#D24C3E'), 'rotate(-18 79 128)') +
  group(rect(150, 22, 18, 212, 6, '#B97A45') + rect(150, 22, 18, 46, 6, '#D24C3E'), 'rotate(14 159 128)');

export const whisk = () =>
  group(rect(114, 150, 28, 90, 12, '#3A7FB5') + stroke('M128,150 C70,110 92,30 128,24 C164,30 186,110 128,150', '#C9CED6', 7) +
  stroke('M128,150 C90,110 106,36 128,24 C150,36 166,110 128,150', '#D8DDE4', 6) + stroke('M128,150 L128,24', '#D8DDE4', 5) +
  stroke('M128,150 C70,110 92,30 128,24 C164,30 186,110 128,150', '#7E8894', 2), 'rotate(-25 128 128)');

export const spatula = () =>
  group(rect(116, 132, 24, 108, 10, '#2E2E33') + path('M82,26 L174,26 C180,26 184,30 184,36 L178,128 C178,134 172,140 166,140 L90,140 C84,140 78,134 78,128 L72,36 C72,30 76,26 82,26 Z', '#E9603E') +
  [100, 120, 140, 160].map((x) => rect(x - 4, 46, 8, 64, 4, shade('#E9603E', -0.3), { stroke: false })).join(''), 'rotate(-22 128 128)');

export const ladle = () =>
  group(rect(118, 20, 18, 140, 8, '#C9CED6') + path('M72,150 C72,140 184,140 184,150 C184,196 160,226 128,226 C96,226 72,196 72,150 Z', '#D8DDE4') +
  ell(128, 150, 56, 12, '#9AA4AF', { sw: 4 }) + circle(127, 30, 8, '#FFFFFF', { sw: 3 }), 'rotate(-20 128 128)');

export const rolling_pin = () =>
  group(rect(18, 116, 42, 24, 10, '#9A6234') + rect(196, 116, 42, 24, 10, '#9A6234') + rect(56, 96, 144, 64, 28, '#E1B07A') +
  gloss('M70,104 L186,104 L186,114 L70,114 Z', 0.45), 'rotate(-25 128 128)');

export const oven_mitt = () =>
  path('M72,218 L72,110 C72,64 96,44 130,44 C166,44 188,66 188,104 L188,150 C188,164 176,170 166,162 L162,140 L160,218 Z', '#E0574F') +
  path('M188,104 C214,98 228,112 222,132 C218,148 196,154 184,146', '#E0574F') + rect(64, 196, 104, 34, 10, '#F6E6D2') +
  [[96, 96], [128, 80], [140, 120], [104, 140], [160, 92]].map(([x, y]) => circle(x, y, 6, '#F6E6D2', { stroke: false, flat: true })).join('');

export const measuring_cup = () =>
  handle('M180,98 C214,98 214,160 180,160', '#7FA9BD') +
  path('M64,66 L60,54 L76,64 L192,64 L178,220 C178,226 172,230 166,230 L90,230 C84,230 78,226 78,220 Z', GLASS, { opacity: 0.75, stroke: '#7FA9BD', sw: 4 }) +
  stroke('M150,100 L170,100 M154,130 L170,130 M156,160 L168,160 M158,190 L168,190', '#D9433A', 4) +
  path('M76,150 L180,150 L178,220 C178,226 172,230 166,230 L90,230 C84,230 78,226 78,220 Z', '#FFFFFF', { stroke: false, flat: true, opacity: 0.6 }) +
  gloss('M86,76 L98,76 L100,214 L92,214 Z', 0.55);

export const wooden_spoon = () =>
  group(rect(119, 112, 18, 128, 8, '#C88A4E') + ell(128, 74, 34, 50, '#D29A5E') + ell(128, 74, 22, 36, '#BE8247', { stroke: false }), 'rotate(24 128 128)');

export const frying_pan = () =>
  group(rect(150, 116, 100, 26, 12, '#2B2B30') + circle(236, 129, 5, '#888', { stroke: false, flat: true }) +
  ell(100, 128, 88, 82, '#3A3A40') + ell(100, 124, 70, 64, '#55555D', { stroke: false }) + glossEll(76, 96, 24, 10, 0.25, -30), 'rotate(-20 128 128) translate(4,0)');
