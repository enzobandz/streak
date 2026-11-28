// Reading, decor, travel, outdoor, beach, holiday, dollhouse miniatures, laundry.
import { path, rect, ell, circle, poly, line, stroke, gloss, glossEll, cylinder, band, box3d, shade, outline, group } from '../lib/svg.mjs';

const GLASS = '#CFE9F4';

// ---- reading ----
export const book = () =>
  path('M58,52 L190,40 L204,52 L204,214 L72,226 L58,214 Z', '#F4EEE0', { stroke: '#B8A88A' }) +
  rect(52, 40, 140, 176, 8, '#B8433A') + rect(52, 40, 22, 176, 6, '#9A3530') +
  rect(92, 76, 80, 42, 6, '#E5B84A', { sw: 3 }) + stroke('M84,160 L176,160 M84,176 L160,176', '#E5B84A', 4);

export const magazine = () =>
  group(rect(56, 36, 144, 188, 4, '#F4F0E8', { stroke: '#B8B0A0' }) + rect(64, 44, 128, 112, 2, '#7FC6E8', { sw: 2 }) +
  circle(128, 120, 30, '#F28CA8', { sw: 3 }) + rect(64, 44, 128, 24, 2, '#E8524A', { sw: 2 }) +
  stroke('M72,174 L184,174 M72,190 L170,190 M72,206 L176,206', '#9A9A9A', 4), 'rotate(-8 128 128)');

export const bookend = () =>
  path('M60,224 L60,60 C60,46 70,36 84,36 L120,36 L120,196 L196,196 L196,224 Z', '#8A5A3A') +
  path('M84,176 C84,120 110,90 120,80', '#FFFFFF', { stroke: false, flat: true, opacity: 0.12 }) +
  ell(150, 150, 42, 46, '#C9A23B') + circle(150, 114, 26, '#C9A23B') + circle(140, 108, 4, '#5A3A20', { stroke: false, flat: true });

export const bookmark = () =>
  path('M96,24 L160,24 L160,220 L128,192 L96,220 Z', '#3F8FCB') + circle(128, 60, 14, '#F9C846', { sw: 3 }) +
  stroke('M128,24 C118,10 104,8 96,14', '#E8524A', 4) + stroke('M108,100 L148,100 M108,120 L148,120', '#FFFFFF', 4, { opacity: 0.7 });

export const globe = () =>
  stroke('M70,70 C40,110 44,170 90,206', '#C9A23B', 10) + rect(112, 206, 32, 16, 4, '#8A5A3A') + ell(128, 228, 56, 10, '#6E4630') +
  circle(128, 128, 76, '#5BB7E8') +
  path('M84,96 C96,80 120,80 128,96 C134,110 118,124 104,122 C94,136 80,126 84,96 Z M140,124 C156,112 180,120 184,140 C186,160 170,184 152,180 C150,160 136,150 140,124 Z M110,160 C120,156 130,168 124,184 C114,186 104,174 110,160 Z', '#6DB84A', { sw: 3 }) +
  glossEll(98, 92, 12, 24, 0.4, -30);

export const magnifying_glass = () =>
  group(rect(120, 150, 24, 90, 10, '#7A4E2D') + circle(132, 90, 66, '#C9A23B') + circle(132, 90, 52, GLASS, { stroke: '#8FB4C4', sw: 3, opacity: 0.85 }) +
  gloss('M100,64 C110,50 126,44 140,46 C120,58 110,76 106,94 Z', 0.7), 'rotate(-35 128 128)');

export const scroll = () =>
  rect(70, 54, 116, 150, 4, '#F2E2BE') +
  rect(52, 34, 152, 28, 14, '#D9B98A') + rect(52, 196, 152, 28, 14, '#D9B98A') + rect(40, 40, 16, 16, 6, '#8A5A3A') + rect(200, 40, 16, 16, 6, '#8A5A3A') +
  rect(40, 202, 16, 16, 6, '#8A5A3A') + rect(200, 202, 16, 16, 6, '#8A5A3A') + stroke('M90,90 L166,90 M90,110 L156,110 M90,130 L166,130 M90,150 L140,150', '#B8A07A', 4) +
  rect(112, 160, 32, 32, 16, '#C93A2E', { sw: 3 });

export const ink_bottle = () =>
  path('M60,120 C60,104 76,96 92,96 L164,96 C180,96 196,104 196,120 L196,206 C196,218 186,226 174,226 L82,226 C70,226 60,218 60,206 Z', '#2F3A6A') +
  rect(98, 70, 60, 30, 6, '#1E2440') + rect(76, 140, 104, 50, 6, '#F2E2BE', { sw: 3 }) + stroke('M92,166 L164,166', '#2F3A6A', 4) +
  gloss('M72,112 L84,112 L84,214 L72,214 Z', 0.35);

export const quill = () =>
  group(path('M128,232 L124,140 C90,120 70,70 86,24 C120,40 150,80 140,140 Z', '#F4F0E8') +
  stroke('M128,230 C122,170 110,110 92,40', '#B8B0A0', 3) + [60, 80, 100, 120].map((y) => stroke(`M${96 + (y - 60) / 5},${y} L${120 + (y - 60) / 3},${y + 10}`, '#D8D0C0', 2)).join('') +
  path('M124,200 L132,200 L128,236 Z', '#2B2B30', { sw: 2 }), 'rotate(25 128 128)');

export const postcard = () =>
  group(rect(28, 66, 200, 128, 6, '#F8F4EA', { stroke: '#B8B0A0' }) + rect(38, 76, 96, 108, 4, '#7FC6E8', { sw: 2 }) +
  path('M38,150 L70,120 L96,144 L114,126 L134,150 L134,184 L38,184 Z', '#6DB84A', { sw: 2 }) + circle(110, 98, 10, '#F9C846', { sw: 2 }) +
  rect(186, 82, 32, 38, 3, '#E8524A', { sw: 2 }) + stroke('M150,140 L216,140 M150,158 L216,158 M150,176 L200,176', '#9A9A9A', 3), 'rotate(-8 128 128)');

export const map = () =>
  poly([[34, 62], [94, 44], [160, 62], [222, 44], [222, 194], [160, 212], [94, 194], [34, 212]], '#F2E2BE') +
  poly([[94, 44], [160, 62], [160, 212], [94, 194]], '#E6D3A8', { sw: 3 }) +
  stroke('M54,170 C80,140 110,160 130,120 C150,90 180,110 200,80', '#C93A2E', 4, { dash: '8 8' }) +
  path('M196,76 L210,90 M210,76 L196,90', '#C93A2E', { flat: true, stroke: '#C93A2E', sw: 5 }) + circle(64, 90, 14, '#6DB84A', { sw: 2 });

// ---- decor ----
export const pillow = () =>
  path('M30,90 C30,60 60,56 128,60 C196,56 226,60 226,90 L226,172 C226,200 196,204 128,198 C60,204 30,200 30,172 Z', '#F4EEF6') +
  stroke('M54,82 C90,92 166,92 202,82', shade('#F4EEF6', -0.2), 3) + stroke('M54,180 C90,170 166,170 202,180', shade('#F4EEF6', -0.2), 3) +
  glossEll(80, 100, 26, 10, 0.5, -5);

export const cushion = () =>
  path('M44,52 C88,64 168,64 212,52 C200,96 200,160 212,204 C168,192 88,192 44,204 C56,160 56,96 44,52 Z', '#E8955A') +
  circle(128, 128, 9, shade('#E8955A', -0.3), { sw: 2 }) + stroke('M70,78 L186,178 M186,78 L70,178', shade('#E8955A', -0.15), 4, { opacity: 0.6 });

export const folded_blanket = () =>
  rect(32, 70, 192, 46, 18, '#7AA6D9') + rect(32, 110, 192, 46, 18, '#6A96C9') + rect(32, 150, 192, 46, 18, '#7AA6D9') +
  stroke('M56,92 L200,92 M56,172 L200,172', '#F4F0E8', 5, { dash: '10 10' }) + stroke('M56,132 L200,132', '#F4F0E8', 5, { dash: '10 10' });

export const candle = () =>
  ell(128, 216, 64, 14, '#C9A23B') + cylinder(128, 96, 76, 118, '#F7EBDA', { ry: 10 }) +
  stroke('M128,96 L128,78', '#3A2A2A', 4) + path('M128,30 C146,50 144,74 128,82 C112,74 110,50 128,30 Z', '#F9A23B', { sw: 3 }) +
  path('M128,48 C136,60 134,72 128,76 C122,72 120,60 128,48 Z', '#FFE27A', { stroke: false }) +
  path('M92,104 C92,120 98,126 98,136 C98,144 92,146 92,140 Z', '#F7EBDA', { sw: 3 });

export const picture_frame = () =>
  rect(48, 40, 160, 180, 10, '#C88A4E') + rect(66, 58, 124, 144, 4, '#BFE3F2', { sw: 4 }) +
  path('M66,170 L106,130 L132,154 L156,128 L190,162 L190,202 L66,202 Z', '#6DB84A', { sw: 3 }) + circle(98, 92, 14, '#F9C846', { sw: 3 });

export const vase = () =>
  path('M100,40 L156,40 L150,70 C190,96 200,150 182,194 C172,218 152,230 128,230 C104,230 84,218 74,194 C56,150 66,96 106,70 Z', '#4F8FCB') +
  ell(128, 40, 30, 8, '#3E73A8') + stroke('M80,140 C110,156 146,156 176,140 M84,168 C112,182 144,182 172,168', '#F4F0E8', 6) + glossEll(98, 120, 8, 30, 0.4, -5);

export const coaster = () =>
  ell(128, 140, 96, 72, '#B9824E') + ell(128, 132, 96, 72, '#D9A86A') + ell(128, 132, 70, 52, '#C99A5E', { sw: 3 }) +
  stroke('M70,132 C90,120 166,120 186,132', shade('#D9A86A', -0.2), 3);

export const tissue_box = () =>
  box3d(42, 110, 150, 96, 30, '#8FC9B8') + path('M92,98 C96,60 116,46 132,56 C148,40 168,60 154,96 Z', '#FFFFFF', { stroke: '#B8C8C8', sw: 4 }) +
  ell(122, 98, 34, 8, '#5A8F80', { flat: true, stroke: false }) + circle(80, 158, 12, '#F4F0E8', { stroke: false, flat: true }) + circle(150, 170, 10, '#F4F0E8', { stroke: false, flat: true });

export const snow_globe = () =>
  path('M64,192 L192,192 L206,232 L50,232 Z', '#8A5A3A') + circle(128, 116, 82, GLASS, { opacity: 0.8, stroke: '#8FB4C4', sw: 4 }) +
  path('M60,150 C80,140 176,140 196,150 C190,176 164,194 128,194 C92,194 66,176 60,150 Z', '#FFFFFF', { stroke: false }) +
  poly([[128, 80], [156, 150], [100, 150]], '#3F8F5A', { sw: 3 }) + poly([[128, 60], [150, 110], [106, 110]], '#4FA35A', { sw: 3 }) +
  [[90, 90], [170, 100], [150, 70], [100, 130], [176, 130]].map(([x, y]) => circle(x, y, 4, '#FFFFFF', { stroke: false, flat: true })).join('') +
  gloss('M74,84 C84,60 104,46 126,42 C104,58 90,76 84,100 Z', 0.6);

export const hourglass = () =>
  rect(54, 24, 148, 22, 6, '#8A5A3A') + rect(54, 210, 148, 22, 6, '#8A5A3A') + rect(64, 44, 12, 168, 4, '#6E4630') + rect(180, 44, 12, 168, 4, '#6E4630') +
  path('M86,46 L170,46 C170,96 140,112 128,128 C140,144 170,160 170,210 L86,210 C86,160 116,144 128,128 C116,112 86,96 86,46 Z', GLASS, { opacity: 0.75, stroke: '#8FB4C4', sw: 4 }) +
  path('M100,78 L156,78 C150,100 136,112 128,124 C120,112 106,100 100,78 Z', '#F2C77A', { stroke: false }) +
  path('M96,208 C100,182 116,170 128,168 C140,170 156,182 160,208 Z', '#F2C77A', { stroke: false }) + line(128, 126, 128, 170, '#F2C77A', 3);

// ---- travel ----
export const key_card = () =>
  group(rect(36, 72, 184, 116, 14, '#2F3A45') + rect(36, 92, 184, 26, 0, '#C9A23B', { stroke: false }) + rect(56, 140, 40, 28, 4, '#E5B84A', { sw: 2 }) +
  stroke('M120,152 L196,152 M120,168 L172,168', '#8E949C', 4) + gloss('M44,80 L212,80 L212,88 L44,88 Z', 0.3), 'rotate(-12 128 128)');

export const service_bell = () =>
  rect(32, 186, 192, 26, 8, '#8A5A3A') + path('M44,186 C44,110 82,78 128,78 C174,78 212,110 212,186 Z', '#E5B84A') +
  rect(118, 46, 20, 34, 6, '#C9CED6') + ell(128, 46, 18, 7, '#C9CED6') + glossEll(88, 130, 12, 30, 0.45, -20);

export const luggage_tag = () =>
  group(stroke('M128,30 C150,10 186,20 180,50', '#8A5A3A', 6) + path('M86,54 L170,54 L170,226 C170,232 166,236 160,236 L96,236 C90,236 86,232 86,226 Z', '#C9794A') +
  circle(128, 76, 9, '#F4F0E8', { sw: 3 }) + rect(98, 110, 60, 80, 6, '#F4F0E8', { sw: 3 }) + stroke('M108,130 L148,130 M108,150 L140,150 M108,170 L146,170', '#9A9A9A', 3), 'rotate(14 128 128)');

export const door_hanger = () =>
  path('M64,28 L192,28 L192,226 C192,232 188,236 182,236 L74,236 C68,236 64,232 64,226 Z', '#3F8FCB') +
  circle(128, 70, 26, '#F4F0E8', { sw: 4 }) + rect(104, 70, 48, 4, 0, '#3F8FCB', { stroke: false }) +
  `<path d="M110,168 C110,140 146,140 146,168 L136,168 C136,152 120,152 120,168 Z" fill="#F4F0E8"/><circle cx="148" cy="140" r="10" fill="#F9C846"/>` +
  stroke('M88,196 L168,196 M98,212 L158,212', '#F4F0E8', 5);

export const passport = () =>
  rect(64, 32, 128, 192, 10, '#2F4F7F') + circle(128, 112, 34, '#2F4F7F', { stroke: '#E5B84A', sw: 5 }) +
  stroke('M94,112 L162,112 M128,78 L128,146 M104,90 C120,100 136,100 152,90 M104,134 C120,124 136,124 152,134', '#E5B84A', 3) +
  rect(92, 168, 72, 10, 3, '#E5B84A', { stroke: false }) + rect(104, 186, 48, 8, 3, '#E5B84A', { stroke: false });

export const travel_pillow = () =>
  path('M128,36 C190,36 226,84 226,138 C226,190 196,222 170,222 C150,222 146,204 156,186 C176,154 168,110 128,104 C88,110 80,154 100,186 C110,204 106,222 86,222 C60,222 30,190 30,138 C30,84 66,36 128,36 Z', '#9CC8A8') +
  stroke('M54,110 C70,80 100,60 128,60', '#FFFFFF', 6, { opacity: 0.5 }) + rect(118, 28, 20, 22, 6, '#6E8F78', { sw: 3 });

export const mini_toiletry = () =>
  rect(108, 40, 40, 34, 8, '#E8524A') + path('M92,74 L164,74 L170,212 C170,222 162,230 152,230 L104,230 C94,230 86,222 86,212 Z', '#F4F0E8', { opacity: 0.95 }) +
  path('M90,140 L166,140 L170,212 C170,222 162,230 152,230 L104,230 C94,230 86,222 86,212 Z', '#9FD8E8', { stroke: false, opacity: 0.8 }) +
  rect(98, 98, 60, 30, 6, '#E8524A', { sw: 3 }) + gloss('M96,84 L106,84 L104,214 L96,214 Z', 0.4);

// ---- outdoor ----
export const lantern = () =>
  stroke('M96,56 C96,20 160,20 160,56', '#3A3A40', 7) + rect(80, 50, 96, 24, 8, '#2F5D3A') +
  path('M88,74 L168,74 L176,196 L80,196 Z', GLASS, { opacity: 0.7, stroke: '#3A3A40', sw: 5 }) + ell(128, 140, 26, 38, '#FFE27A', { stroke: false }) +
  path('M128,118 C138,130 136,150 128,156 C120,150 118,130 128,118 Z', '#F9A23B', { stroke: false }) +
  rect(72, 194, 112, 30, 8, '#2F5D3A') + stroke('M88,74 L80,196 M168,74 L176,196', '#3A3A40', 5);

export const compass = () =>
  circle(128, 134, 88, '#C9A23B') + circle(128, 134, 70, '#FBF6EE', { sw: 3 }) + circle(128, 38, 12, '#C9A23B') +
  poly([[128, 76], [142, 134], [128, 134]], '#D9433A', { sw: 2 }) + poly([[128, 76], [114, 134], [128, 134]], '#B8352E', { sw: 2 }) +
  poly([[128, 192], [142, 134], [114, 134]], '#5A6470', { sw: 2 }) + circle(128, 134, 6, '#C9A23B', { sw: 2 }) +
  [[128, 70], [192, 134], [128, 198], [64, 134]].map(([x, y]) => circle(x, y, 3, '#5A4A2A', { stroke: false, flat: true })).join('');

export const canteen = () =>
  stroke('M60,90 C30,40 226,40 196,90', '#6E4630', 8) + rect(112, 30, 32, 28, 6, '#5A6470') +
  ell(128, 146, 88, 88, '#5F7A4A') + ell(128, 146, 70, 70, '#6F8A5A', { sw: 3 }) + rect(116, 56, 24, 18, 4, '#5A6470') + glossEll(92, 110, 12, 30, 0.3, -20);

export const binoculars = () =>
  rect(48, 70, 64, 130, 22, '#2F3A45') + rect(144, 70, 64, 130, 22, '#2F3A45') + rect(104, 96, 48, 34, 8, '#5A6470') +
  circle(80, 196, 30, '#3A4652') + circle(176, 196, 30, '#3A4652') + circle(80, 196, 20, '#5BB7E8', { stroke: false }) + circle(176, 196, 20, '#5BB7E8', { stroke: false }) +
  glossEll(74, 190, 6, 10, 0.5, -30) + glossEll(170, 190, 6, 10, 0.5, -30) + rect(56, 104, 48, 50, 10, '#6E4630', { sw: 3 }) + rect(152, 104, 48, 50, 10, '#6E4630', { sw: 3 });

export const pinecone = () =>
  stroke('M128,40 L128,22', '#6E4630', 7) +
  path('M128,36 C176,52 190,120 168,176 C156,206 142,226 128,230 C114,226 100,206 88,176 C66,120 80,52 128,36 Z', '#9A6234') +
  [...Array(6).keys()].map((r) => [...Array(r % 2 ? 4 : 3).keys()].map((c) => {
    const n = r % 2 ? 4 : 3, x = 128 + (c - (n - 1) / 2) * 24 * (1 - Math.abs(r - 2.5) / 7), y = 64 + r * 28;
    return path(`M${x - 12},${y} C${x - 10},${y + 16} ${x + 10},${y + 16} ${x + 12},${y} C${x + 6},${y + 6} ${x - 6},${y + 6} ${x - 12},${y} Z`, '#B97A45', { sw: 2 });
  }).join('')).join('');

export const matchbox = () =>
  box3d(42, 118, 150, 84, 30, '#E8524A') + rect(56, 130, 122, 60, 4, '#F4E2C2', { sw: 3 }) +
  path('M100,176 C90,160 100,146 116,140 C114,152 124,156 128,148 C138,160 134,176 116,182 Z', '#F9A23B', { sw: 3 }) +
  [...Array(3).keys()].map((i) => rect(150 + i * 10, 70, 6, 52, 2, '#E8D9B5', { sw: 2 }) + circle(153 + i * 10, 70, 6, '#B8352E', { sw: 2 })).join('');

export const firewood = () =>
  group(rect(34, 96, 188, 70, 30, '#8A5A3A') + ell(204, 131, 22, 35, '#E2B07A') +
  `<circle cx="204" cy="131" r="12" fill="none" stroke="#B9824E" stroke-width="3"/><circle cx="204" cy="131" r="22" fill="none" stroke="#B9824E" stroke-width="2"/>` +
  stroke('M60,112 L140,108 M70,146 L170,150 M100,128 L180,126', shade('#8A5A3A', -0.3), 4) + path('M110,96 L130,74 L136,96 Z', '#4FA35A', { sw: 3 }), 'rotate(-12 128 128)');

export const multitool = () =>
  group(path('M50,110 L206,110 C220,110 230,120 230,134 C230,148 220,158 206,158 L50,158 C36,158 26,148 26,134 C26,120 36,110 50,110 Z', '#D9433A') +
  path('M60,110 L44,40 L56,36 L84,110 Z', '#C9CED6') + path('M180,110 L196,58 L206,62 L196,110 Z', '#B8C2CC') +
  `<rect x="118" y="124" width="22" height="20" fill="#FFFFFF"/><rect x="125" y="118" width="8" height="32" fill="#FFFFFF"/><rect x="113" y="130" width="32" height="8" fill="#FFFFFF"/>` +
  circle(50, 134, 7, '#C9CED6', { sw: 2 }) + circle(206, 134, 7, '#C9CED6', { sw: 2 }), 'rotate(-20 128 128)');

// ---- beach ----
export const seashell = () =>
  path('M128,222 C86,214 40,170 40,112 C40,70 84,44 128,44 C172,44 216,70 216,112 C216,170 170,214 128,222 Z', '#F7C9B0') +
  [-50, -30, -10, 10, 30, 50].map((a) => stroke('M128,214 L128,' + (64 + Math.abs(a) * 1.1), shade('#F7C9B0', -0.25), 4).replace('<path', `<path transform="rotate(${a} 128 214)"`)).join('') +
  path('M96,214 L128,234 L160,214 Z', '#E8A88A', { sw: 4 });

export const starfish = () =>
  poly([...Array(10).keys()].map((i) => { const a = -Math.PI / 2 + (i * Math.PI) / 5, r = i % 2 ? 40 : 100; return [128 + Math.cos(a) * r, 134 + Math.sin(a) * r]; }), '#F28A4E') +
  [...Array(5).keys()].map((i) => { const a = -Math.PI / 2 + (i * 2 * Math.PI) / 5; return [0.4, 0.6, 0.8].map((f) => circle(128 + Math.cos(a) * 100 * f, 134 + Math.sin(a) * 100 * f, 4, '#FFD9B0', { stroke: false, flat: true })).join(''); }).join('');

export const sunscreen = () =>
  group(rect(96, 26, 64, 30, 8, '#F9A23B') + path('M86,56 L170,56 L176,226 C176,232 170,236 164,236 L92,236 C86,236 80,232 80,226 Z', '#FFFFFF', { stroke: '#B8C2CC' }) +
  rect(84, 96, 88, 80, 8, '#3FB8C9', { sw: 3 }) + circle(128, 126, 18, '#F9C846', { sw: 3 }) + stroke('M102,158 L154,158', '#FFFFFF', 5), 'rotate(-12 128 128)');

export const sand_bucket = () =>
  stroke('M64,92 C64,30 192,30 192,92', '#3FB8C9', 8) + path('M48,92 L208,92 L190,222 C190,228 184,232 178,232 L78,232 C72,232 66,228 66,222 Z', '#F9C846') +
  ell(128, 92, 80, 14, '#F2B92A') + ell(128, 92, 66, 9, '#E8D2A0', { stroke: false, flat: true }) + poly([[110, 140], [128, 118], [146, 140], [128, 170]], '#3FB8C9', { sw: 3 }) +
  gloss('M64,104 L76,104 L84,220 L76,220 Z', 0.35);

export const snorkel_mask = () =>
  stroke('M196,140 L196,40 C196,28 208,24 214,34', '#F9A23B', 14) + stroke('M196,140 L196,40 C196,28 208,24 214,34', outline('#F9A23B'), 2) +
  rect(30, 96, 172, 92, 40, '#3FB8C9') + rect(46, 110, 64, 62, 26, GLASS, { stroke: '#2F8F9F', sw: 4, opacity: 0.85 }) +
  rect(120, 110, 64, 62, 26, GLASS, { stroke: '#2F8F9F', sw: 4, opacity: 0.85 }) + glossEll(64, 128, 6, 14, 0.6, -20) + glossEll(138, 128, 6, 14, 0.6, -20);

export const lifebuoy = () =>
  `<circle cx="128" cy="128" r="76" fill="none" stroke="${outline('#E8524A')}" stroke-width="62"/>` +
  `<circle cx="128" cy="128" r="76" fill="none" stroke="#FFFFFF" stroke-width="54"/>` +
  [0, 90, 180, 270].map((a) => `<path d="M128,52 A76,76 0 0 1 182,74" fill="none" stroke="#E8524A" stroke-width="54" transform="rotate(${a} 128 128)"/>`).join('') +
  stroke('M128,128 m-104,0 a104,104 0 1,0 208,0 a104,104 0 1,0 -208,0', '#F4E2C2', 4, { dash: '14 10' });

// ---- holiday ----
export const ornament = () =>
  rect(110, 30, 36, 26, 6, '#E5B84A') + stroke('M120,30 C120,12 136,12 136,30', '#C9A23B', 4) +
  circle(128, 136, 84, '#C21E3A') + stroke('M48,120 C90,140 166,140 208,120 M52,160 C90,176 166,176 204,160', '#F9C846', 7) +
  [[96, 140], [128, 140], [160, 140]].map(([x, y]) => circle(x, y, 6, '#FFFFFF', { stroke: false, flat: true })).join('') + glossEll(90, 96, 14, 28, 0.45, -35);

export const candy_cane = () =>
  `<path d="M150,236 L150,90 C150,40 82,40 82,90" fill="none" stroke="${outline('#FFFFFF')}" stroke-width="40" stroke-linecap="round"/>` +
  `<path d="M150,236 L150,90 C150,40 82,40 82,90" fill="none" stroke="#FFFFFF" stroke-width="32" stroke-linecap="round"/>` +
  `<path d="M150,236 L150,90 C150,40 82,40 82,90" fill="none" stroke="#D9233E" stroke-width="32" stroke-dasharray="16 18"/>`;

export const gift_box = () =>
  box3d(46, 104, 140, 116, 30, '#3F8FCB') + rect(102, 104, 28, 116, 0, '#E8524A', { sw: 3 }) +
  poly([[102, 104], [130, 104], [160, 83], [132, 83]], '#E8524A', { sw: 3 }) +
  path('M118,90 C90,50 66,64 80,84 C88,96 108,94 118,90 Z', '#E8524A') + path('M120,90 C140,48 170,58 160,80 C152,96 132,94 120,90 Z', '#E8524A');

export const star_topper = () =>
  rect(116, 186, 24, 48, 6, '#C9A23B') +
  poly([...Array(10).keys()].map((i) => { const a = -Math.PI / 2 + (i * Math.PI) / 5, r = i % 2 ? 40 : 92; return [128 + Math.cos(a) * r, 110 + Math.sin(a) * r]; }), '#F9C846') +
  poly([...Array(10).keys()].map((i) => { const a = -Math.PI / 2 + (i * Math.PI) / 5, r = i % 2 ? 20 : 46; return [128 + Math.cos(a) * r, 110 + Math.sin(a) * r]; }), '#FFE88A', { stroke: false });

export const stocking = () =>
  path('M88,30 L170,30 L170,150 C170,150 210,160 214,190 C218,220 192,234 170,230 L110,226 C86,224 76,204 84,184 Z', '#D9233E') +
  rect(80, 24, 98, 44, 14, '#F4F0E8') + path('M178,186 C204,190 212,212 196,228 L170,230 C166,214 168,196 178,186 Z', '#F4F0E8', { sw: 3 }) +
  [[110, 110], [140, 140], [114, 170], [150, 196]].map(([x, y]) => circle(x, y, 6, '#F4F0E8', { stroke: false, flat: true })).join('');

export const gingerbread = () =>
  path('M128,28 C152,28 166,46 160,72 L204,92 C220,100 214,124 196,120 L164,112 L176,200 C178,222 154,228 146,208 L128,170 L110,208 C102,228 78,222 80,200 L92,112 L60,120 C42,124 36,100 52,92 L96,72 C90,46 104,28 128,28 Z', '#C9803F') +
  circle(114, 52, 5, '#2B2B30', { stroke: false, flat: true }) + circle(142, 52, 5, '#2B2B30', { stroke: false, flat: true }) +
  stroke('M114,66 C122,74 134,74 142,66', '#FFFFFF', 4) + [[128, 100], [128, 126], [128, 152]].map(([x, y]) => circle(x, y, 7, '#E8524A', { sw: 2 })).join('') +
  stroke('M64,104 L80,100 M176,100 L192,104 M92,196 L104,192 M152,192 L164,196', '#FFFFFF', 4);

export const jingle_bell = () =>
  path('M108,52 C108,30 148,30 148,52', '#C9A23B', { flat: true, stroke: '#8A6A2A', sw: 6, opacity: 1 }) +
  circle(128, 136, 80, '#E5B84A') + stroke('M54,128 C90,116 166,116 202,128', shade('#E5B84A', -0.3), 6) +
  rect(106, 158, 44, 12, 6, '#5A4A2A') + circle(128, 186, 12, '#5A4A2A') + glossEll(92, 100, 14, 24, 0.45, -35) +
  path('M150,66 L196,40 L192,74 Z', '#2F8F4A', { sw: 3 });

// ---- dollhouse ----
export const mini_chair = () =>
  rect(80, 30, 96, 110, 10, '#E8A0B4') + rect(70, 130, 116, 30, 8, '#F4C6D2') + rect(78, 156, 16, 74, 4, '#C88A4E') + rect(162, 156, 16, 74, 4, '#C88A4E') +
  stroke('M98,52 L158,52 M98,74 L158,74 M98,96 L158,96', '#F4C6D2', 6);

export const mini_bed = () =>
  rect(30, 86, 28, 136, 8, '#C88A4E') + rect(198, 120, 28, 102, 8, '#C88A4E') + rect(52, 150, 152, 44, 8, '#F4F0E8') +
  rect(52, 136, 152, 30, 10, '#8FB8E8') + rect(60, 118, 44, 30, 12, '#FFFFFF') + rect(46, 190, 164, 16, 4, '#A86F3E');

export const mini_lamp = () =>
  ell(128, 224, 46, 12, '#5A6470') + rect(120, 110, 16, 116, 6, '#C9A23B') +
  path('M72,118 L96,40 L160,40 L184,118 Z', '#F7E3A8') + stroke('M80,104 L176,104', '#E5B84A', 5) + ell(128, 40, 32, 8, '#F2D78A');

export const mini_bathtub = () =>
  path('M24,100 L232,100 L218,186 C214,204 198,214 180,214 L76,214 C58,214 42,204 38,186 Z', '#F7F7F4') + rect(18, 90, 220, 20, 10, '#EDEDEA') +
  path('M44,110 L212,110 L204,150 L52,150 Z', '#9FD8F0', { stroke: false, opacity: 0.8 }) + rect(58, 210, 20, 22, 6, '#C9A23B') + rect(178, 210, 20, 22, 6, '#C9A23B') +
  stroke('M196,90 L196,48 C196,36 212,32 216,44', '#C9CED6', 8) + [[80, 96], [104, 88], [92, 74]].map(([x, y]) => circle(x, y, 9, '#FFFFFF', { stroke: '#B8DDF0', sw: 2 })).join('');

export const mini_piano = () =>
  rect(30, 60, 196, 120, 10, '#2B2B30') + rect(30, 140, 196, 40, 4, '#F4F0E8') +
  [...Array(13).keys()].map((i) => line(30 + i * 15, 140, 30 + i * 15, 180, '#B8B0A0', 2)).join('') +
  [...Array(12).keys()].filter((i) => ![2, 6, 9].includes(i % 7)).map((i) => rect(40 + i * 15, 140, 9, 24, 1, '#2B2B30', { stroke: false })).join('') +
  rect(44, 180, 16, 50, 4, '#2B2B30') + rect(196, 180, 16, 50, 4, '#2B2B30') + rect(96, 70, 64, 40, 3, '#F4F0E8', { sw: 2 });

export const mini_sofa = () =>
  rect(40, 70, 176, 80, 24, '#5FB3A0') + rect(24, 110, 44, 90, 18, '#4FA390') + rect(188, 110, 44, 90, 18, '#4FA390') +
  rect(60, 130, 136, 60, 14, '#6FC3B0') + stroke('M128,134 L128,186', shade('#6FC3B0', -0.25), 3) +
  rect(40, 196, 16, 30, 4, '#8A5A3A') + rect(200, 196, 16, 30, 4, '#8A5A3A');

export const mini_fridge = () =>
  rect(64, 24, 128, 208, 16, '#BFE3F2') + stroke('M64,100 L192,100', '#8FB4C4', 4) + rect(170, 46, 10, 38, 4, '#8FB4C4') + rect(170, 116, 10, 58, 4, '#8FB4C4') +
  rect(80, 46, 30, 30, 4, '#F9C846', { sw: 2 }) + circle(98, 140, 10, '#F28CA8', { sw: 2 }) + glossEll(80, 140, 6, 40, 0.4, 0);

// ---- laundry ----
export const detergent = () =>
  path('M60,72 L176,72 C190,72 198,82 198,96 L198,210 C198,222 190,230 178,230 L66,230 C54,230 46,222 46,210 L46,96 C46,82 50,72 60,72 Z', '#3FA3D9') +
  stroke('M154,72 C154,40 206,40 206,90 L198,110', '#2F8BC0', 12) + rect(66, 40, 52, 34, 8, '#F9A23B') +
  rect(62, 122, 120, 76, 10, '#FFFFFF', { sw: 3 }) + [[100, 150, 14], [130, 166, 10], [150, 144, 8]].map(([x, y, r]) => circle(x, y, r, '#BFE3F2', { stroke: '#3FA3D9', sw: 2 })).join('');

export const clothespin = () =>
  group(rect(56, 92, 168, 30, 8, '#D29A5E') + rect(56, 132, 168, 30, 8, '#C88A4E') +
  `<circle cx="148" cy="126" r="16" fill="none" stroke="#8E949C" stroke-width="6"/>` + stroke('M140,112 L190,96 M140,140 L190,156', '#8E949C', 5), 'rotate(-30 128 128)');

export const clothes_iron = () =>
  path('M28,192 C28,130 78,94 150,94 L212,94 C224,94 230,104 228,116 L218,192 Z', '#E8EDF2') +
  path('M24,190 L224,190 L222,212 L20,212 Z', '#8E949C') + stroke('M100,94 C100,50 200,50 206,94', '#3F8FCB', 18) +
  circle(160, 150, 12, '#E8524A', { sw: 3 }) + glossEll(80, 150, 30, 8, 0.4, -25);

export const lint_roller = () =>
  group(rect(116, 138, 24, 100, 10, '#7C5CFF') + stroke('M128,140 L128,110 L80,110', '#5A6470', 8) +
  rect(40, 52, 80, 120, 18, '#F4F0E8', { stroke: '#B8B0A0' }) + stroke('M44,86 L116,86 M44,118 L116,118 M44,150 L116,150', '#D8D0C0', 3), 'rotate(-15 128 128)');

export const spray_bottle = () =>
  path('M100,48 L164,48 L170,68 L94,68 Z', '#4FB36A') + path('M100,48 L72,48 L64,64 L100,64 Z', '#4FB36A') + rect(140, 64, 14, 40, 4, '#3E9A56') +
  path('M96,68 L160,68 L162,96 C186,110 190,130 190,150 L188,214 C188,224 180,232 170,232 L86,232 C76,232 68,224 68,214 L66,150 C66,130 70,110 94,96 Z', '#BFE3F2', { opacity: 0.9 }) +
  path('M70,160 L188,160 L188,214 C188,224 180,232 170,232 L86,232 C76,232 68,224 68,214 Z', '#7FD0E0', { stroke: false, opacity: 0.8 }) + gloss('M80,110 L92,106 L90,214 L80,214 Z', 0.45);

export const dryer_sheets = () =>
  box3d(46, 104, 150, 108, 30, '#F28CB1') + path('M100,94 C100,60 150,56 152,92 Z', '#FFFFFF', { stroke: '#D8C8D0', sw: 4 }) +
  ell(126, 94, 30, 7, '#C86A90', { flat: true, stroke: false }) + stroke('M64,156 C80,138 104,138 120,156 C136,174 160,174 176,156', '#FFFFFF', 6);
