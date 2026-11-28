// Renders every catalog object (and other art) to PNG with headless Chromium.
//
//   node render.mjs objects [--only id,id] [--sheet sheet.png]
//
// Output goes straight into the Xcode asset catalog (sprite atlas), so the app always
// ships exactly what the catalog defines. Missing drawings fail the build.
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { svgDoc, resetIds } from './lib/svg.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const catalog = JSON.parse(fs.readFileSync(path.join(here, 'catalog.json'), 'utf8'));
const assets = path.join(root, 'App/Tuckaway/Resources/Assets.xcassets');

const args = process.argv.slice(2);
const opt = (name) => { const i = args.indexOf(name); return i >= 0 ? args[i + 1] : undefined; };

export async function loadDrawers() {
  const dir = path.join(here, 'objects');
  const drawers = {};
  for (const f of fs.readdirSync(dir).filter((f) => f.endsWith('.mjs')).sort()) {
    const mod = await import(path.join(dir, f));
    for (const [k, v] of Object.entries(mod)) {
      if (drawers[k]) throw new Error(`duplicate drawer ${k} in ${f}`);
      drawers[k] = v;
    }
  }
  return drawers;
}

function writeImageSet(dir, name, png) {
  const set = path.join(dir, `${name}.imageset`);
  fs.mkdirSync(set, { recursive: true });
  fs.writeFileSync(path.join(set, `${name}.png`), png);
  fs.writeFileSync(path.join(set, 'Contents.json'), JSON.stringify({
    images: [{ idiom: 'universal', filename: `${name}.png`, scale: '3x' }],
    info: { author: 'xcode', version: 1 },
  }, null, 2));
}

async function renderSVGs(page, items, size) {
  // items: [{name, svg}] -> Map name -> png buffer
  const out = new Map();
  await page.setViewportSize({ width: size, height: size });
  for (const it of items) {
    await page.setContent(`<html><body style="margin:0;background:transparent">${it.svg}</body></html>`);
    out.set(it.name, await page.locator('svg').screenshot({ omitBackground: true }));
  }
  return out;
}

async function sheet(page, items, file, cols = 10, cell = 150) {
  const html = `<html><body style="margin:0;background:#f4efe6;font:12px -apple-system,Helvetica">
  <div style="display:grid;grid-template-columns:repeat(${cols},${cell}px);gap:6px;padding:8px">
  ${items.map((it) => `<div style="background:#fffaf2;border-radius:10px;text-align:center;padding:4px">
    <div style="width:${cell - 20}px;height:${cell - 20}px;margin:auto">${it.svg.replace(/width="\d+" height="\d+"/, `width="${cell - 20}" height="${cell - 20}"`)}</div>
    <div style="color:#5a4a3a">${it.label}</div></div>`).join('')}
  </div></body></html>`;
  await page.setViewportSize({ width: cols * (cell + 6) + 16, height: 800 });
  await page.setContent(html);
  await page.screenshot({ path: file, fullPage: true });
}

async function main() {
  const cmd = args[0] || 'objects';
  const browser = await chromium.launch();
  const page = await browser.newPage();
  if (cmd === 'objects') {
    const drawers = await loadDrawers();
    const only = opt('--only')?.split(',');
    const kinds = catalog.kinds.filter((k) => !only || only.includes(k.id));
    const missing = kinds.filter((k) => !drawers[k.id]).map((k) => k.id);
    const items = kinds.filter((k) => drawers[k.id]).map((k) => {
      resetIds(k.id);
      return { name: `obj_${k.id}`, label: k.names.en, svg: svgDoc(drawers[k.id](), 288) };
    });
    if (opt('--sheet')) {
      await sheet(page, items, opt('--sheet'));
      console.log(`sheet ${opt('--sheet')} (${items.length} objects)`);
    }
    if (!args.includes('--no-write')) {
      const atlas = path.join(assets, 'Objects.spriteatlas');
      fs.mkdirSync(atlas, { recursive: true });
      fs.writeFileSync(path.join(atlas, 'Contents.json'), JSON.stringify({ info: { author: 'xcode', version: 1 } }, null, 2));
      const pngs = await renderSVGs(page, items, 288);
      for (const [name, png] of pngs) writeImageSet(atlas, name, png);
      console.log(`rendered ${pngs.size} objects`);
    }
    if (missing.length) {
      console.log(`MISSING ${missing.length} drawings: ${missing.join(', ')}`);
      if (!only && !args.includes('--allow-missing')) process.exitCode = 1;
    }
  } else {
    const mod = await import(path.join(here, `${cmd}.mjs`));
    await mod.run({ page, browser, root, assets, catalog, writeImageSet, renderSVGs, sheet, args });
  }
  await browser.close();
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main().catch((e) => { console.error(e); process.exit(1); });
