// Nhập bộ sprite Dế Mèn do họa sĩ giao (De_Men_Sprites_V2/) vào godot/art/demen/.
// Làm sạch: bỏ các đốm bán trong suốt rời khỏi hình chính (bụi còn sót sau khi tách nền),
// giữ nguyên viền, râu, khăn. Chỉ cắt alpha, không đổi màu điểm ảnh của nhân vật.
//   node import_demen.mjs [thư-mục-nguồn]
import fs from 'node:fs';
import path from 'node:path';
import { PNG } from 'pngjs';

const SRC = path.resolve(process.argv[2] ?? path.join(import.meta.dirname, '../../De_Men_Sprites_V2'));
const DST = path.resolve(import.meta.dirname, '../../godot/art/demen');
// Chỉ nhập hoạt ảnh hướng phải; hướng trái là ảnh lật (theo README của họa sĩ).
const ANIMS = ['walk_right', 'jump_right', 'sit_right', 'punch_right', 'kick_right'];

import { clean } from './clean_alpha.mjs';

const meta = JSON.parse(fs.readFileSync(path.join(SRC, 'animations.json'), 'utf8'));
let total = 0, bytes = 0;
for (const name of ANIMS) {
  const info = meta.animations[name];
  const dir = path.join(DST, name);
  fs.rmSync(dir, { recursive: true, force: true }); // bỏ khung cũ còn sót khi số khung đổi (sit: 6 -> 5)
  fs.mkdirSync(dir, { recursive: true });
  for (let i = 0; i < info.count; i++) {
    const nn = String(i).padStart(2, '0');
    const png = PNG.sync.read(fs.readFileSync(path.join(SRC, 'frames', name, `${nn}.png`)));
    total += clean(png);
    const out = PNG.sync.write(png, { deflateLevel: 9, colorType: 6 });
    fs.writeFileSync(path.join(dir, `${nn}.png`), out);
    bytes += out.length;
  }
  console.log(name, info.count, 'khung');
}
console.log(`đã bỏ ${total} điểm ảnh bụi; tổng ${(bytes / 1048576).toFixed(1)} MB`);
