import fs from 'node:fs';
const src = fs.readFileSync('public/game.js', 'utf8');
const engine = src.slice(src.indexOf('// ---------------------------------------------------------------- engine'), src.indexOf('// ---------------------------------------------------------------- audio'));
const data = JSON.parse(fs.readFileSync('public/data.json', 'utf8'));
const lib = JSON.parse(fs.readFileSync('../Engine/Sources/TuckawayCore/Resources/levels.json', 'utf8'));
const run = new Function('K', engine + '; return { compile, initial, apply, solve };');
const E = run(data.kinds);
const parse = (c) => {
  if (c[0] === 'o') return { t: 'o', c: +c.slice(1) };
  if (c[0] === 's') return { t: 's', i: +c.slice(1) };
  if (c[0] === 'w') return { t: 'w', p: +c.slice(1) };
  if (c.endsWith('t')) return { t: 'c', p: +c.slice(1, -1), to: 'tray' };
  if (c.includes('@')) { const [p, s] = c.slice(1).split('@'); return { t: 'c', p: +p, to: +s }; }
  return { t: 'c', p: +c.slice(1), to: 'auto' };
};
let replayOK = 0, solvedOK = 0;
for (let i = 0; i < data.levels.length; i++) {
  const R = E.compile(data.levels[i]);
  let s = E.initial(R);
  for (const code of lib.packs.classic[i].solution) { const r = E.apply(R, s, parse(code), false); if (r.err) { console.log('level', i + 1, 'move', code, 'error', r.err); break; } }
  if (s.outcome === 'won') replayOK++; else console.log('level', i + 1, 'replay outcome', s.outcome);
  const sol = E.solve(R, E.initial(R), 20000);
  if (sol.ok) { let t = E.initial(R); for (const m of sol.path) E.apply(R, t, m, false); if (t.outcome === 'won') solvedOK++; else console.log('level', i + 1, 'JS solution did not win'); }
  else console.log('level', i + 1, 'JS solver failed');
}
console.log(`Swift solutions replayed to a win in JS engine: ${replayOK}/${data.levels.length}; JS solver wins: ${solvedOK}/${data.levels.length}`);
