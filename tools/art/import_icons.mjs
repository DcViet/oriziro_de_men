// Cắt tờ icon do họa sĩ giao (lưới 3 x 2, nền trong suốt) thành từng PNG trong godot/art/ui/.
//   node import_icons.mjs <tờ-icon.png>
// Thứ tự theo hàng: cỏ, giọt nước, giỏ cỏ / huy chương, lá đọng sương, bình nước.
import fs from 'node:fs';
import path from 'node:path';
import { PNG } from 'pngjs';
import { clean } from './clean_alpha.mjs';

const SRC = path.resolve(process.argv[2] ?? '');
const DST = path.resolve(import.meta.dirname, '../../godot/art/ui');
const NAMES = ['grass', 'drop', 'basket', 'medal', 'leaf', 'bottle'];
const PAD = 6;

const sheet = PNG.sync.read(fs.readFileSync(SRC));
const cw = sheet.width / 3, ch = sheet.height / 2;
fs.mkdirSync(DST, { recursive: true });
NAMES.forEach((name, k) => {
  const cx = (k % 3) * cw, cy = Math.floor(k / 3) * ch;
  const cell = new PNG({ width: cw, height: ch });
  PNG.bitblt(sheet, cell, cx, cy, cw, ch, 0, 0);
  const removed = clean(cell);
  let x0 = cw, y0 = ch, x1 = 0, y1 = 0;
  for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) if (cell.data[(y * cw + x) * 4 + 3] > 0) { x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); }
  x0 = Math.max(0, x0 - PAD); y0 = Math.max(0, y0 - PAD); x1 = Math.min(cw - 1, x1 + PAD); y1 = Math.min(ch - 1, y1 + PAD);
  const out = new PNG({ width: x1 - x0 + 1, height: y1 - y0 + 1 });
  PNG.bitblt(cell, out, x0, y0, out.width, out.height, 0, 0);
  fs.writeFileSync(path.join(DST, name + '.png'), PNG.sync.write(out, { deflateLevel: 9 }));
  console.log(name, out.width + 'x' + out.height, 'bụi bỏ', removed);
});
