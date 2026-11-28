// Toys, stationery, gadgets, gaming, tools.
import { path, rect, ell, circle, poly, line, stroke, gloss, glossEll, cylinder, band, box3d, shade, outline, group } from '../lib/svg.mjs';

const thick = (d, c, w) => stroke(d, outline(c), w + 8) + stroke(d, c, w);

// ---- toys ----
export const teddy_bear = () =>
  circle(78, 64, 24, '#B9824E') + circle(178, 64, 24, '#B9824E') + circle(78, 64, 11, '#E8C49A', { sw: 3 }) + circle(178, 64, 11, '#E8C49A', { sw: 3 }) +
  ell(128, 184, 62, 56, '#B9824E') + circle(70, 166, 20, '#B9824E') + circle(186, 166, 20, '#B9824E') +
  circle(90, 222, 22, '#B9824E') + circle(166, 222, 22, '#B9824E') + ell(128, 190, 32, 30, '#E8C49A', { sw: 3 }) +
  circle(128, 100, 56, '#C48D58') + ell(128, 118, 24, 18, '#E8C49A', { sw: 3 }) + ell(128, 110, 8, 6, '#3A2418', { stroke: false, flat: true }) +
  circle(106, 92, 6, '#2A1A10', { stroke: false, flat: true }) + circle(150, 92, 6, '#2A1A10', { stroke: false, flat: true }) +
  path('M100,150 L128,162 L156,150 L156,166 L128,158 L100,166 Z', '#D9433A', { sw: 3 });

export const rubber_duck = () =>
  path('M44,150 C44,120 70,110 100,118 C96,72 124,46 156,50 C186,54 200,80 194,106 C214,120 222,150 210,176 C196,206 160,216 120,214 C76,212 44,190 44,150 Z', '#F9D43B') +
  path('M188,92 L232,98 C232,110 218,118 196,112 Z', '#F28A2E') + circle(164, 82, 7, '#2A2A2A', { stroke: false, flat: true }) +
  path('M84,150 C100,170 140,174 164,150', shade('#F9D43B', -0.25), { flat: true, stroke: shade('#F9D43B', -0.4), sw: 4, opacity: 0.6 }) + glossEll(130, 72, 10, 18, 0.5, -30);

export const toy_car = () =>
  path('M30,160 L36,128 C40,118 50,114 62,114 L84,114 L106,80 C110,74 116,72 124,72 L168,72 C178,72 186,78 190,86 L206,114 L214,116 C224,118 230,126 230,136 L230,160 Z', '#2F8FD8') +
  poly([[110, 112], [126, 86], [150, 86], [150, 112]], '#CFE9F4', { sw: 4 }) + poly([[162, 112], [162, 86], [176, 86], [192, 112]], '#CFE9F4', { sw: 4 }) +
  circle(78, 166, 24, '#2B2B30') + circle(78, 166, 10, '#C9CED6', { sw: 3 }) + circle(184, 166, 24, '#2B2B30') + circle(184, 166, 10, '#C9CED6', { sw: 3 }) +
  rect(216, 128, 14, 10, 3, '#FFE27A', { sw: 2 }) + gloss('M50,122 L90,122 L84,132 L46,132 Z', 0.4);

export const building_block = () =>
  box3d(54, 92, 120, 120, 36, '#E8524A') +
  `<text x="114" y="182" text-anchor="middle" font-family="Arial Rounded MT Bold, Arial" font-weight="900" font-size="86" fill="#FFF6E4" stroke="${outline('#E8524A')}" stroke-width="4">A</text>`;

export const yo_yo = () =>
  stroke('M128,40 C150,30 170,20 176,14', '#8A6A3A', 3) + circle(128, 140, 84, '#7B5CC4') + circle(128, 140, 58, '#9C82E0', { sw: 4 }) +
  circle(128, 140, 18, '#F4E3C3', { sw: 4 }) + glossEll(88, 100, 14, 26, 0.4, -40);

export const toy_robot = () =>
  rect(110, 30, 6, 18, 2, '#8E949C', { stroke: false }) + circle(113, 28, 7, '#E8524A', { sw: 3 }) +
  rect(76, 46, 104, 70, 16, '#B8C2CC') + rect(92, 64, 72, 30, 10, '#2F3A45') + circle(112, 79, 7, '#7FE0F0', { stroke: false }) + circle(144, 79, 7, '#7FE0F0', { stroke: false }) +
  rect(70, 122, 116, 80, 14, '#A6B0BB') + rect(98, 138, 60, 40, 8, '#E8524A', { sw: 3 }) + [[112, 158], [128, 158], [144, 158]].map(([x, y]) => circle(x, y, 4, '#FFE27A', { stroke: false, flat: true })).join('') +
  rect(40, 128, 24, 64, 10, '#B8C2CC') + rect(192, 128, 24, 64, 10, '#B8C2CC') + rect(84, 202, 32, 34, 8, '#8E949C') + rect(140, 202, 32, 34, 8, '#8E949C');

export const toy_rocket = () =>
  group(path('M128,20 C160,44 172,90 170,150 L86,150 C84,90 96,44 128,20 Z', '#F4F0E8') +
  path('M128,20 C148,34 158,52 164,72 L92,72 C98,52 108,34 128,20 Z', '#E8524A') + circle(128, 104, 18, '#5BB7E8', { sw: 5 }) +
  path('M86,118 L52,170 L62,184 L90,160 Z', '#E8524A') + path('M170,118 L204,170 L194,184 L166,160 Z', '#E8524A') +
  rect(98, 150, 60, 22, 6, '#8E949C') + path('M104,172 L152,172 C150,204 140,222 128,236 C116,222 106,204 104,172 Z', '#F9A23B', { sw: 4 }) +
  gloss('M98,70 L108,70 L104,146 L94,146 Z', 0.35), 'rotate(18 128 128)');

export const spinning_top = () =>
  rect(118, 24, 20, 44, 8, '#9A6234') + path('M40,96 C40,72 216,72 216,96 L128,232 Z', '#3FB8A6') +
  path('M40,96 C40,120 216,120 216,96 C216,72 40,72 40,96 Z', '#5FCFBC') + stroke('M58,128 L198,128 M80,162 L176,162', '#F7D27A', 8) + glossEll(80, 92, 20, 8, 0.4, -10);

export const toy_train = () =>
  rect(110, 46, 30, 40, 4, '#2B2B30') + rect(30, 86, 120, 90, 10, '#E8524A') + rect(146, 60, 82, 116, 10, '#3F8FCB') +
  rect(160, 76, 54, 40, 6, '#CFE9F4', { sw: 4 }) + rect(24, 170, 210, 18, 6, '#2F3A45') +
  [[62, 198], [118, 198], [192, 198]].map(([x, y]) => circle(x, y, 22, '#F9C846') + circle(x, y, 7, '#8A6A3A', { stroke: false, flat: true })).join('') +
  ell(125, 40, 22, 10, '#C9CED6');

export const kite = () =>
  poly([[128, 24], [208, 108], [128, 200], [48, 108]], '#E8524A') + poly([[128, 24], [208, 108], [128, 108]], '#F7D27A', { sw: 4 }) +
  poly([[128, 108], [128, 200], [48, 108]], '#5BB7E8', { sw: 4 }) + stroke('M128,24 L128,200 M48,108 L208,108', '#6E4630', 3) +
  stroke('M128,200 C110,214 146,226 124,240', '#6E4630', 3) + [[118, 214, 20], [134, 230, -20]].map(([x, y, a]) => `<path d="M${x - 8},${y} L${x},${y - 6} L${x + 8},${y} L${x},${y + 6} Z" fill="#E8524A" transform="rotate(${a} ${x} ${y})"/>`).join('');

export const beach_ball = () =>
  circle(128, 128, 96, '#FFFFFF') +
  path('M128,32 C92,60 80,100 82,128 L128,128 Z M128,32 C164,60 176,100 174,128 L128,128 Z', '#E8524A', { stroke: false }) +
  path('M82,128 C80,170 98,206 128,224 L128,128 Z', '#3F8FCB', { stroke: false }) + path('M174,128 C176,170 158,206 128,224 L128,128 Z', '#F9C846', { stroke: false }) +
  path('M32,128 C60,128 82,128 82,128 C80,100 92,60 128,32 C80,36 36,76 32,128 Z', '#4FB36A', { stroke: false }) +
  `<circle cx="128" cy="128" r="96" fill="none" stroke="${outline('#3F8FCB')}" stroke-width="5"/>` + circle(128, 128, 14, '#FFFFFF', { sw: 3 }) + glossEll(84, 82, 18, 30, 0.45, -40);

export const dice = () =>
  path('M58,92 L128,56 L204,92 L132,130 Z', '#FFFFFF', { stroke: '#7A7A84', sw: 5 }) +
  path('M58,92 L132,130 L132,220 L60,180 Z', '#EDEDF2', { stroke: '#7A7A84', sw: 5 }) +
  path('M132,130 L204,92 L200,180 L132,220 Z', '#D9D9E2', { stroke: '#7A7A84', sw: 5 }) +
  circle(130, 92, 9, '#D9433A', { stroke: false, flat: true }) +
  [[82, 132], [108, 170], [95, 151]].map(([x, y]) => circle(x, y, 8, '#2B2B30', { stroke: false, flat: true })).join('') +
  [[152, 130], [184, 114], [152, 182], [184, 166]].map(([x, y]) => circle(x, y, 8, '#2B2B30', { stroke: false, flat: true })).join('');

export const board_game = () =>
  box3d(30, 96, 176, 120, 22, '#3E7CB1') + rect(42, 108, 152, 96, 6, '#F4E9D2', { sw: 3 }) +
  [...Array(6).keys()].map((i) => rect(52 + i * 24, 120, 20, 20, 3, ['#E8524A', '#F9C846', '#4FB36A', '#3F8FCB'][i % 4], { sw: 2 })).join('') +
  circle(80, 172, 14, '#E8524A', { sw: 3 }) + circle(118, 172, 14, '#4FB36A', { sw: 3 }) + rect(150, 160, 28, 28, 5, '#FFFFFF', { sw: 3 });

// ---- stationery ----
export const pencil = () =>
  group(rect(46, 112, 150, 32, 4, '#F7C531') + stroke('M46,122 L196,122 M46,134 L196,134', shade('#F7C531', -0.2), 2) +
  path('M196,112 L232,128 L196,144 Z', '#F2D3A5', { sw: 4 }) + path('M220,123 L232,128 L220,133 Z', '#2B2B30', { stroke: false, flat: true }) +
  rect(30, 112, 20, 32, 2, '#C9CED6', { sw: 4 }) + rect(14, 112, 20, 32, 8, '#F28CA8', { sw: 4 }), 'rotate(-30 128 128)');

export const ballpoint_pen = () =>
  group(rect(40, 114, 160, 28, 12, '#2F6FC9') + path('M200,118 L230,128 L200,138 Z', '#C9CED6', { sw: 3 }) +
  rect(22, 116, 24, 24, 6, '#C9CED6', { sw: 4 }) + rect(60, 100, 70, 10, 4, '#C9CED6', { sw: 3 }) +
  gloss('M50,118 L190,118 L190,124 L50,124 Z', 0.45), 'rotate(-30 128 128)');

export const stapler = () =>
  path('M30,186 L226,186 L226,206 C226,214 220,218 212,218 L44,218 C36,218 30,214 30,206 Z', '#2B2B30') +
  path('M34,180 L40,130 C42,118 52,110 66,110 L206,124 C220,126 228,136 226,150 L224,176 Z', '#D9433A') +
  rect(200, 150, 28, 30, 6, '#8E949C') + gloss('M52,122 L200,134 L198,144 L52,134 Z', 0.4);

export const sticky_notes = () =>
  rect(58, 70, 140, 140, 6, '#F9E270', { angle: 120 }) + rect(48, 58, 140, 140, 6, '#FBEA86') +
  path('M48,58 L188,58 L188,80 L48,80 Z', '#F4D85A', { sw: 4 }) + stroke('M68,110 L168,110 M68,134 L150,134 M68,158 L160,158', '#C9B04A', 4);

export const notebook = () =>
  rect(62, 34, 136, 188, 10, '#4FA3C9') + rect(62, 34, 26, 188, 6, '#3A84A8') +
  [54, 80, 106, 132, 158, 184, 206].map((y) => circle(75, y, 5, '#F4F0E8', { sw: 2 })).join('') +
  rect(108, 70, 72, 40, 6, '#F4F0E8', { sw: 3 }) + stroke('M116,84 L170,84 M116,96 L156,96', '#9AB', 3) + rect(178, 34, 12, 72, 2, '#E8524A', { sw: 2 });

export const scissors = () =>
  group(stroke('M128,128 L222,60', '#B8C2CC', 14) + stroke('M128,128 L222,196', '#C9CED6', 14) +
  stroke('M128,128 L222,60 M128,128 L222,196', outline('#C9CED6'), 2) +
  `<circle cx="70" cy="86" r="30" fill="none" stroke="${outline('#E8524A')}" stroke-width="22"/><circle cx="70" cy="86" r="30" fill="none" stroke="#E8524A" stroke-width="15"/>` +
  `<circle cx="70" cy="170" r="30" fill="none" stroke="${outline('#E8524A')}" stroke-width="22"/><circle cx="70" cy="170" r="30" fill="none" stroke="#E8524A" stroke-width="15"/>` +
  stroke('M96,104 L128,128 L96,152', '#E8524A', 14) + circle(128, 128, 8, '#8E949C'), 'rotate(-15 128 128)');

export const tape_dispenser = () =>
  path('M30,200 C30,130 70,92 128,92 C176,92 214,120 226,160 L226,200 C226,210 220,216 210,216 L46,216 C36,216 30,210 30,200 Z', '#5FB8A8') +
  circle(120, 150, 46, '#DDEFF7', { stroke: '#8FB4C4', sw: 4, opacity: 0.85 }) + circle(120, 150, 22, '#5FB8A8', { sw: 4 }) +
  path('M206,138 L232,130 L232,146 L210,154 Z', '#8E949C', { sw: 3 });

export const eraser = () =>
  group(rect(44, 92, 168, 72, 14, '#F28CA8') + rect(44, 92, 74, 72, 14, '#7FB8E8') + rect(104, 92, 16, 72, 0, '#7FB8E8', { stroke: false }) +
  gloss('M56,100 L200,100 L200,110 L56,110 Z', 0.4), 'rotate(-14 128 128)');

export const ruler = () =>
  group(rect(10, 98, 236, 60, 6, '#F2C37A') + [...Array(21).keys()].map((i) => line(22 + i * 10.6, 98, 22 + i * 10.6, i % 5 === 0 ? 130 : 116, '#6E4630', 3)).join('') +
  gloss('M16,146 L240,146 L240,152 L16,152 Z', 0.3), 'rotate(-30 128 128)');

export const glue_stick = () =>
  rect(92, 26, 72, 54, 14, '#F4F0E8') + cylinder(128, 80, 76, 150, '#9C6AD0', { ry: 10, lid: false }) +
  band(128, 110, 76, 60, 10, '#F9E270') + rect(88, 210, 80, 22, 8, '#7B4FB3');

export const pencil_sharpener = () =>
  box3d(64, 100, 110, 100, 34, '#C9CED6') + circle(118, 150, 26, '#2B2B30') + circle(118, 150, 12, '#5A6470', { stroke: false }) +
  stroke('M82,116 L82,186 M154,116 L154,186', '#8E949C', 3);

export const paper_clip = () =>
  group(stroke('M90,210 L90,70 C90,30 166,30 166,70 L166,190 C166,220 118,220 118,190 L118,90', '#7A8390', 22) +
  stroke('M90,210 L90,70 C90,30 166,30 166,70 L166,190 C166,220 118,220 118,190 L118,90', '#C9CED6', 14) +
  stroke('M92,180 L92,80', '#FFFFFF', 4, { opacity: 0.6 }), 'rotate(25 128 128)');

// ---- tech ----
export const calculator = () =>
  rect(58, 30, 140, 200, 18, '#3A4652') + rect(74, 46, 108, 46, 6, '#BFE3C8', { sw: 4 }) +
  [...Array(4).keys()].map((r) => [...Array(3).keys()].map((c) => rect(76 + c * 36, 106 + r * 30, 28, 22, 6, r === 3 && c === 2 ? '#F28A2E' : '#E8EDF2', { sw: 3 })).join('')).join('') +
  `<text x="172" y="80" text-anchor="end" font-family="Menlo,monospace" font-size="26" fill="#2F4F3A">42</text>`;

export const usb_drive = () =>
  group(rect(60, 96, 120, 64, 14, '#E8524A') + rect(176, 108, 52, 40, 4, '#C9CED6') + rect(196, 118, 10, 8, 1, '#5A6470', { stroke: false }) + rect(196, 132, 10, 8, 1, '#5A6470', { stroke: false }) +
  circle(80, 128, 8, '#F4F0E8', { sw: 3 }) + gloss('M72,104 L170,104 L170,112 L72,112 Z', 0.4), 'rotate(-30 128 128)');

export const headphones = () =>
  stroke('M50,150 C50,60 206,60 206,150', '#2B2B30', 22) + stroke('M50,150 C50,60 206,60 206,150', '#E8EDF2', 12) +
  rect(30, 128, 46, 82, 20, '#F28CA8') + rect(180, 128, 46, 82, 20, '#F28CA8') +
  rect(62, 140, 18, 58, 8, '#E8EDF2') + rect(176, 140, 18, 58, 8, '#E8EDF2');

export const tv_remote = () =>
  group(rect(86, 20, 84, 216, 30, '#2F3A45') + circle(128, 56, 12, '#E8524A', { sw: 3 }) + circle(128, 108, 24, '#5A6470', { sw: 4 }) + circle(128, 108, 9, '#8E949C', { sw: 2 }) +
  [...Array(3).keys()].map((r) => [...Array(3).keys()].map((c) => circle(104 + c * 24, 154 + r * 24, 8, '#8E949C', { sw: 2 })).join('')).join(''), 'rotate(20 128 128)');

export const camera = () =>
  rect(28, 76, 200, 130, 18, '#2F3A45') + rect(28, 116, 200, 60, 0, '#8A6A4A', { stroke: false }) + rect(52, 60, 50, 24, 6, '#5A6470') +
  rect(180, 64, 30, 18, 4, '#C9CED6') + circle(128, 142, 46, '#C9CED6') + circle(128, 142, 32, '#2B2B30') + circle(128, 142, 18, '#3F6EA8', { stroke: false }) +
  glossEll(118, 132, 8, 5, 0.6, -30) + `<rect x="28" y="76" width="200" height="130" rx="18" fill="none" stroke="${outline('#2F3A45')}" stroke-width="5"/>`;

export const alarm_clock = () =>
  stroke('M80,206 L64,230 M176,206 L192,230', '#5A6470', 10) + circle(80, 58, 26, '#E8524A') + circle(176, 58, 26, '#E8524A') +
  stroke('M128,44 L128,32', '#5A6470', 8) + circle(128, 136, 84, '#E8524A') + circle(128, 136, 64, '#FFFDF6', { sw: 4 }) +
  stroke('M128,136 L128,96 M128,136 L156,148', '#2B2B30', 6) + [[128, 82], [182, 136], [128, 190], [74, 136]].map(([x, y]) => circle(x, y, 4, '#2B2B30', { stroke: false, flat: true })).join('');

export const battery = () =>
  group(rect(40, 96, 164, 64, 12, '#2B2B30') + rect(40, 96, 70, 64, 12, '#F28A2E') + rect(96, 96, 14, 64, 0, '#F28A2E', { stroke: false }) +
  rect(200, 114, 20, 28, 4, '#C9CED6') + stroke('M146,128 L170,128 M158,116 L158,140', '#F4F0E8', 5) + gloss('M48,104 L196,104 L196,112 L48,112 Z', 0.35), 'rotate(-25 128 128)');

// ---- gaming ----
export const computer_mouse = () =>
  stroke('M128,40 C128,20 150,14 160,18', '#5A6470', 5) +
  path('M128,44 C170,44 194,80 194,140 C194,196 166,226 128,226 C90,226 62,196 62,140 C62,80 86,44 128,44 Z', '#E8EDF2') +
  stroke('M128,46 L128,112 M66,112 L190,112', '#B8C2CC', 4) + rect(120, 62, 16, 30, 8, '#7C5CFF', { sw: 3 }) + glossEll(92, 96, 8, 26, 0.5, -10);

export const game_controller = () =>
  path('M66,86 L190,86 C222,86 240,130 236,178 C234,206 206,212 190,190 L170,164 L86,164 L66,190 C50,212 22,206 20,178 C16,130 34,86 66,86 Z', '#4A4E69') +
  rect(60, 116, 16, 46, 4, '#2B2B30', { stroke: false }) + rect(45, 131, 46, 16, 4, '#2B2B30', { stroke: false }) +
  circle(184, 118, 10, '#F9C846', { sw: 3 }) + circle(204, 138, 10, '#E8524A', { sw: 3 }) + circle(164, 138, 10, '#4FB36A', { sw: 3 }) + circle(184, 158, 10, '#3F8FCB', { sw: 3 }) +
  circle(104, 150, 14, '#2B2B30') + circle(152, 150, 14, '#2B2B30') + glossEll(80, 96, 22, 6, 0.3, -5);

export const gaming_headset = () =>
  stroke('M50,150 C50,52 206,52 206,150', '#2B2B30', 24) + stroke('M50,150 C50,52 206,52 206,150', '#4A4E69', 14) +
  ell(56, 168, 34, 46, '#2B2B30') + ell(200, 168, 34, 46, '#2B2B30') + ell(56, 168, 22, 32, '#7C5CFF', { sw: 3 }) + ell(200, 168, 22, 32, '#7C5CFF', { sw: 3 }) +
  stroke('M60,200 C70,230 110,236 132,226', '#2B2B30', 8) + circle(136, 224, 10, '#4A4E69');

export const game_cartridge = () =>
  path('M58,40 L178,40 L198,60 L198,216 C198,222 194,226 188,226 L68,226 C62,226 58,222 58,216 Z', '#8E949C') +
  rect(76, 64, 104, 96, 6, '#7C5CFF', { sw: 4 }) + path('M96,140 L128,88 L160,140 Z', '#FFE27A', { sw: 3 }) +
  [...Array(6).keys()].map((i) => rect(80 + i * 16, 196, 10, 24, 2, '#E5B84A', { sw: 2 })).join('');

export const joystick = () =>
  path('M36,170 L220,170 L208,224 L48,224 Z', '#2B2B30') + rect(28, 156, 200, 24, 8, '#3A3E55') +
  rect(118, 80, 20, 82, 8, '#C9CED6') + circle(128, 72, 34, '#E8524A') + glossEll(116, 60, 10, 6, 0.5, -30) +
  circle(184, 160, 12, '#F9C846', { sw: 3 }) + circle(66, 160, 12, '#3F8FCB', { sw: 3 });

export const arcade_token = () =>
  circle(128, 128, 88, '#E5B84A') + circle(128, 128, 66, '#F2CC5E', { sw: 4 }) +
  path('M100,112 L156,112 L148,152 L108,152 Z', '#E5B84A', { sw: 4 }) + circle(116, 124, 6, outline('#E5B84A'), { stroke: false, flat: true }) +
  circle(140, 124, 6, outline('#E5B84A'), { stroke: false, flat: true }) + glossEll(86, 90, 16, 26, 0.4, -40);

// ---- tools ----
export const wrench = () =>
  group(rect(112, 74, 32, 152, 12, '#A6B0BB') + path('M90,30 C80,60 92,88 128,96 C164,88 176,60 166,30 L148,46 L148,66 L108,66 L108,46 Z', '#B8C2CC') +
  circle(128, 204, 12, '#7E8894', { sw: 3 }), 'rotate(40 128 128)');

export const hammer = () =>
  group(rect(114, 70, 28, 166, 10, '#C88A4E') + path('M60,40 L196,40 C204,40 210,46 210,54 L210,78 C210,86 204,92 196,92 L60,92 C50,92 34,80 34,66 C34,52 50,40 60,40 Z', '#8E949C') +
  rect(110, 196, 36, 44, 8, '#2B2B30'), 'rotate(-35 128 128)');

export const screwdriver = () =>
  group(rect(108, 22, 40, 100, 16, '#F2C531') + stroke('M118,34 L118,110 M138,34 L138,110', shade('#F2C531', -0.3), 4) +
  rect(118, 118, 20, 84, 4, '#C9CED6') + path('M118,198 L138,198 L134,232 L122,232 Z', '#8E949C'), 'rotate(35 128 128)');

export const pliers = () =>
  group(stroke('M128,120 L76,236 M128,120 L180,236', outline('#3F8FCB'), 30) + stroke('M128,120 L76,236 M128,120 L180,236', '#3F8FCB', 22) +
  path('M114,22 L128,120 L100,120 C96,80 98,46 114,22 Z', '#8E949C') + path('M142,22 L128,120 L156,120 C160,80 158,46 142,22 Z', '#A6B0BB') +
  circle(128, 120, 12, '#C9CED6'), 'translate(128 118) scale(0.82) translate(-128 -128) rotate(-30 128 128)');

export const tape_measure = () =>
  rect(48, 64, 140, 140, 36, '#F2C531') + circle(118, 134, 40, '#2B2B30') + circle(118, 134, 18, '#5A6470', { stroke: false }) +
  path('M184,180 L236,180 L236,204 L184,204 Z', '#F7E08A', { sw: 4 }) + stroke('M196,180 L196,192 M210,180 L210,188 M224,180 L224,192', '#2B2B30', 3) +
  rect(228, 174, 10, 36, 2, '#8E949C', { sw: 3 });

export const paint_can = () =>
  stroke('M70,92 C70,40 186,40 186,92', '#7E8894', 6) + cylinder(128, 86, 132, 136, '#C9CED6', { ry: 18 }) +
  band(128, 110, 132, 78, 18, '#4FB3A9') + path('M110,86 C110,100 106,112 112,128 C118,140 126,132 124,118 C122,104 126,96 124,86 Z', '#4FB3A9', { sw: 3 });

export const flashlight = () =>
  group(rect(40, 104, 132, 48, 16, '#2F3A45') + path('M170,92 L214,80 L214,176 L170,164 Z', '#E8524A') +
  rect(210, 80, 14, 96, 4, '#C9CED6') + rect(92, 112, 24, 12, 4, '#F9C846', { sw: 2 }) + stroke('M56,110 L56,146 M70,110 L70,146', '#5A6470', 3), 'rotate(-25 128 128)');

export const work_glove = () =>
  path('M70,222 L70,124 L56,90 C50,74 66,64 76,78 L92,104 L92,44 C92,30 112,30 112,44 L114,96 L120,34 C120,20 142,20 142,34 L140,96 L150,46 C150,32 170,34 170,48 L162,110 L176,74 C180,60 200,64 196,80 L182,150 L182,222 Z', '#E8B04A') +
  rect(62, 200, 128, 32, 8, '#5A8FC9') + stroke('M92,110 L92,140 M140,104 L140,136', shade('#E8B04A', -0.3), 3);

export const oil_can = () =>
  path('M146,96 L224,52 L230,62 L160,116 Z', '#A6B0BB') + ell(118, 96, 40, 12, '#B8C2CC') +
  path('M46,170 C46,120 78,96 118,96 C158,96 190,120 190,170 L190,206 C190,216 182,224 172,224 L64,224 C54,224 46,216 46,206 Z', '#D9433A') +
  rect(54, 150, 128, 40, 6, '#F9C846', { sw: 3 }) + circle(118, 84, 10, '#7E8894');

export const spray_paint = () =>
  rect(100, 28, 56, 34, 8, '#E8524A') + rect(118, 18, 20, 16, 4, '#2B2B30') + cylinder(128, 62, 96, 164, '#3F8FCB', { ry: 12 }) +
  band(128, 110, 96, 64, 12, '#F4F0E8') + [[110, 140, '#E8524A'], [130, 130, '#F9C846'], [146, 150, '#4FB36A']].map(([x, y, c]) => circle(x, y, 10, c, { sw: 2 })).join('');
