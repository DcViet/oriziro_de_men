// Dựng toàn bộ tranh: node build.mjs [tên-nhóm]
import path from 'node:path';
import { renderPng } from './lib.mjs';
import { demen, cuoc } from './chars.mjs';

const OUTDIR = path.resolve(import.meta.dirname, '../../godot/art');
const only = process.argv[2];
const want = (g) => !only || only === g;

if (want('chars')) {
  for (const p of ['runA', 'runB', 'jump']) {
    const n = renderPng(demen(p), path.join(OUTDIR, `chars/demen_${p}.png`), 0.6);
    console.log('demen', p, n);
  }
  for (const p of ['up', 'down']) {
    const n = renderPng(cuoc(p), path.join(OUTDIR, `chars/cuoc_${p}.png`), 1);
    console.log('cuoc', p, n);
  }
}

if (want('props')) {
  const { rock, thorn, puddle, dragonfly, web, dew } = await import('./props.mjs');
  const out = (n) => path.join(OUTDIR, `props/${n}.png`);
  renderPng(rock(), out('rock'), 0.5);
  renderPng(thorn(), out('thorn'), 0.5);
  renderPng(puddle(), out('puddle'), 0.5);
  renderPng(dragonfly(1), out('dragonfly_a'), 0.6);
  renderPng(dragonfly(-1), out('dragonfly_b'), 0.6);
  renderPng(web(), out('web'), 0.8);
  renderPng(dew(), out('dew'), 0.7);
  console.log('props ok');
}

if (want('board')) {
  const { board } = await import('./board.mjs');
  const n = renderPng(board(), path.resolve(import.meta.dirname, '../../docs/reference/placeholder_sprites_board.png'), 1);
  console.log('board', n);
}

if (want('map')) {
  const { mapSvg } = await import('./map.mjs');
  const n = renderPng(mapSvg(), path.resolve(import.meta.dirname, '../../docs/reference/map_layout_reference.png'), 1);
  console.log('map', n);
}
