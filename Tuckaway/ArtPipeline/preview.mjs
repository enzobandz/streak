// QA-only layout preview: draws real levels from levels.json with the same geometry rules as
// GameScene (field = square, sprite side = radius * 2.3 * unit, layer order, blocked shading).
// NOT an app screenshot - used to check that generated clutter reads clearly.
//   node render.mjs preview c0001 c0040 ...
import fs from 'node:fs';
import path from 'node:path';

export async function run({ page, root, catalog, args }) {
  const ids = args.slice(1).filter((a) => !a.startsWith('--'));
  const lib = JSON.parse(fs.readFileSync(path.join(root, 'Engine/Sources/TuckawayCore/Resources/levels.json'), 'utf8'));
  const all = Object.values(lib.packs).flat();
  const kinds = Object.fromEntries(catalog.kinds.map((k) => [k.id, k]));
  const radius = (k) => [0, 46, 58, 70][kinds[k].size];
  const atlas = path.join(root, 'App/Tuckaway/Resources/Assets.xcassets/Objects.spriteatlas');
  const img = (k) => 'data:image/png;base64,' + fs.readFileSync(path.join(atlas, `obj_${k}.imageset/obj_${k}.png`)).toString('base64');
  const scene = path.join(root, 'App/Tuckaway/Resources/Assets.xcassets/Scene');
  const sceneImg = (n) => 'data:image/png;base64,' + fs.readFileSync(path.join(scene, `${n}.imageset/${n}.png`)).toString('base64');
  const back = (env) => 'data:image/jpeg;base64,' + fs.readFileSync(path.join(root, `App/Tuckaway/Resources/Assets.xcassets/Backdrops/room_${env}.imageset/room_${env}.jpg`)).toString('base64');
  const cells = [];
  for (const id of ids) {
    const L = all.find((l) => l.id === id);
    if (!L) { console.log('no level', id); continue; }
    const S = 390; // field side in px
    const u = S / 1000;
    const removed = new Set();
    const free = (i) => {
      const p = L.pieces[i];
      if (p[5] >= 0) return false;
      return p[7].every((b) => removed.has(b));
    };
    const sorted = L.pieces.map((p, i) => ({ p, i })).sort((a, b) => a.p[4] - b.p[4]);
    let s = '';
    for (const c of L.compartments || []) {
      s += `<img src="${sceneImg(`furniture_${c.style}_closed`)}" style="position:absolute;left:${(c.x - c.w * 0.54) * u}px;top:${(c.y - c.h * 0.575) * u}px;width:${c.w * u * 1.08}px;height:${c.h * u * 1.15}px">`;
    }
    for (const { p, i } of sorted) {
      if (p[5] >= 0) continue;
      const side = radius(p[0]) * 2.3 * u;
      const dark = free(i) ? '' : 'filter:brightness(0.62) saturate(0.7);';
      s += `<img src="${img(p[0])}" style="position:absolute;left:${p[1] * u - side / 2}px;top:${p[2] * u - side / 2}px;width:${side}px;height:${side}px;transform:rotate(${p[3]}deg);${dark}filter:drop-shadow(2px 4px 2px rgba(0,0,0,.25))${dark ? ' brightness(0.62) saturate(0.7)' : ''}">`;
    }
    const shelf = L.containers.slice(0, L.activeSlots).map((c) => {
      const k = c.rule.startsWith('k:') ? c.rule.slice(2) : null;
      return `<div style="position:relative;width:96px;height:80px"><img src="${sceneImg(`container_${c.style}_back`)}" style="position:absolute;width:96px;height:80px"><img src="${sceneImg(`container_${c.style}_front`)}" style="position:absolute;width:96px;height:80px">${k ? `<img src="${img(k)}" style="position:absolute;left:36px;top:52px;width:24px;height:24px">` : `<span style="position:absolute;left:30px;top:56px;font:bold 10px sans-serif">${c.rule}</span>`}</div>`;
    }).join('');
    const m = L.metrics;
    cells.push(`<div style="width:${S + 20}px;background:url(${back(L.environment)}) center/cover;border-radius:18px;padding:10px;font:12px -apple-system,sans-serif;color:#3f3026">
      <div style="background:#fffaf2cc;border-radius:10px;padding:4px 8px;margin-bottom:6px"><b>${L.id}</b> · ${L.environment} · ${m.pieces} items · tray ${L.trayCapacity} · ${m.tier} (score ${m.score}, casual win ${m.casualWinRate}%)</div>
      <div style="display:flex;gap:6px;justify-content:center;height:84px">${shelf}</div>
      <div style="position:relative;width:${S}px;height:${S}px;margin-top:6px">${s}</div>
      <div style="display:flex;gap:4px;justify-content:center;margin-top:6px">${Array.from({ length: Math.min(L.trayCapacity, 8) }, () => '<div style="width:36px;height:36px;border-radius:8px;background:#ecdcc4"></div>').join('')}</div></div>`);
  }
  await page.setViewportSize({ width: 1720, height: 900 });
  await page.setContent(`<html><body style="margin:0;padding:12px;background:#f4efe6;display:flex;flex-wrap:wrap;gap:12px">${cells.join('')}</body></html>`);
  const out = path.join(root, 'Docs/art-review/level-previews.png');
  await page.screenshot({ path: out, fullPage: true });
  console.log('wrote', out);
}
