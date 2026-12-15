// Bảng mẫu "Hơi Đất": tranh tổng hợp mọi sprite, dựng như một tờ tài liệu của ngành khoa học tưởng tượng.
import fs from 'node:fs';
import path from 'node:path';
import { renderPng, svg, grainDefs, blurDefs, lg } from './lib.mjs';

const ART = path.resolve(import.meta.dirname, '../../godot/art');
const img = (rel, x, y, w, h, extra = '') => {
  const b64 = fs.readFileSync(path.join(ART, rel)).toString('base64');
  return `<image x="${x}" y="${y}" width="${w}" height="${h}" ${extra} xlink:href="data:image/png;base64,${b64}"/>`;
};

export function board() {
  const W = 2400, H = 1500;
  const defs = [
    grainDefs('grain', 0.8, 0.2, 7),
    blurDefs('soft', 7),
    lg('paper', 0, 0, 0, H, [[0, '#f1e3c6'], [1, '#e6d2ac']]),
  ].join('');
  let g = '';
  g += `<rect width="${W}" height="${H}" fill="url(#paper)"/>`;
  // Khung và vạch chia như bản vẽ.
  g += `<rect x="60" y="60" width="${W - 120}" height="${H - 120}" fill="none" stroke="#4a2208" stroke-width="2"/>`;
  g += `<rect x="72" y="72" width="${W - 144}" height="${H - 144}" fill="none" stroke="#4a2208" stroke-width="0.8" stroke-opacity="0.6"/>`;
  for (let i = 0; i <= 48; i++) {
    const x = 72 + (i * (W - 144)) / 48, long = i % 4 === 0;
    g += `<path d="M${x} 72 v${long ? 16 : 8}" stroke="#4a2208" stroke-width="1" stroke-opacity="0.7"/><path d="M${x} ${H - 72} v${long ? -16 : -8}" stroke="#4a2208" stroke-width="1" stroke-opacity="0.7"/>`;
  }
  const t = (x, y, s, size = 17, anchor = 'start', op = 0.8, wt = 300) =>
    `<text x="${x}" y="${y}" font-size="${size}" fill="#4a2208" fill-opacity="${op}" text-anchor="${anchor}" font-weight="${wt}" letter-spacing="2.4">${s}</text>`;

  // Tiêu đề rất nhỏ.
  g += t(110, 128, 'HƠI ĐẤT', 22, 'start', 0.95, 500);
  g += t(110, 154, 'bảng mẫu sprite  ·  Dế Mèn Du Ký', 15);
  g += t(W - 110, 128, 'ORIZIRO STUDIO', 18, 'end', 0.9, 500);
  g += t(W - 110, 154, 'orizirostudio.com', 15, 'end');

  // Hàng 1: ba tư thế Dế Mèn trên vạch đất.
  const row1 = 560;
  g += `<path d="M110 ${row1} H${W - 110}" stroke="#4a2208" stroke-width="1.2" stroke-opacity="0.6"/>`;
  const dem = [['demen_runA', 'chạy · nhịp A'], ['demen_runB', 'chạy · nhịp B'], ['demen_jump', 'nhảy']];
  dem.forEach(([n, label], i) => {
    const x = 130 + i * 520;
    g += `<ellipse cx="${x + 260}" cy="${row1 + 6}" rx="200" ry="14" fill="#2b1608" opacity="0.28" filter="url(#soft)"/>`;
    { const dw = 480, dh = dw * (350 / 720); g += img(`chars/${n}.png`, x + 10, row1 - dh * (318 / 350), dw, dh); }
    g += t(x + 250, row1 + 46, label, 17, 'middle');
    g += `<path d="M${x + 4} ${row1 + 24} h492" stroke="#4a2208" stroke-opacity="0.5"/>`;
    for (let k = 0; k <= 10; k++) g += `<path d="M${x + 4 + k * 49.2} ${row1 + 24} v${k % 5 === 0 ? 10 : 5}" stroke="#4a2208" stroke-opacity="0.6"/>`;
  });

  // Cột phải: Chị Cốc, hai nhịp vỗ cánh.
  const cx0 = 1720;
  g += `<ellipse cx="${cx0 + 280}" cy="${row1 + 6}" rx="250" ry="14" fill="#2b1608" opacity="0.28" filter="url(#soft)"/>`;
  { const dw = 560, dh = dw * (580 / 820); g += img('chars/cuoc_down.png', cx0 - 10, row1 - dh * (556 / 580), dw, dh); }
  g += t(cx0 + 280, row1 + 46, 'chị Cốc · nhịp vỗ cánh', 17, 'middle');

  // Hàng 2: vật cản.
  const row2 = 1110;
  g += `<path d="M110 ${row2} H${W - 110}" stroke="#4a2208" stroke-width="1.2" stroke-opacity="0.6"/>`;
  const props = [
    ['rock', 'đá', 260, 214, 250], ['thorn', 'gai', 360, 190, 330], ['puddle', 'vũng nước', 580, 130, 480],
    ['dragonfly_a', 'chuồn chuồn', 360, 210, 320], ['web', 'mạng nhện', 260, 340, 210], ['dew', 'hạt sương', 84, 104, 84],
  ];
  let px = 130;
  props.forEach(([n, label, w, h, dw]) => {
    const dh = dw * (h / w);
    g += `<ellipse cx="${px + dw / 2}" cy="${row2 + 4}" rx="${dw * 0.45}" ry="10" fill="#2b1608" opacity="0.26" filter="url(#soft)"/>`;
    const ty = n === 'web' ? row2 - dh - 50 : n === 'dragonfly_a' ? row2 - dh - 90 : row2 - dh + (n === 'dew' ? 8 : 10);
    g += img(`props/${n}.png`, px, ty, dw, dh);
    g += t(px + dw / 2, row2 + 44, label, 16, 'middle');
    px += dw + 52;
  });

  // Dải bảng màu.
  const sw = [['#4a2208', '#8a4a1c', '#e0a050'], ['#2f180a', '#6b3f1d', '#b9824a'], ['#c2661f', '#f2a63a', '#ffe6ae'], ['#2f6b2e', '#5aa83f', '#b8dc7a'], ['#2f6f96', '#5ea8d0', '#d6f3ff'], ['#12192a', '#24324d', '#5d7499']];
  sw.forEach((tri, i) => {
    tri.forEach((c, k) => {
      const x = 130 + i * 160 + k * 46;
      g += `<rect x="${x}" y="${H - 250}" width="40" height="40" rx="3" fill="${c}" stroke="#2b1608" stroke-width="1.6"/>`;
    });
  });
  g += t(130, H - 190, 'tối  ·  giữa  ·  sáng', 14, 'start', 0.7);
  g += t(W - 110, H - 100, 'gouache  ·  viền nâu ấm  ·  hạt giấy', 14, 'end', 0.7);
  g += `<rect x="72" y="72" width="${W - 144}" height="${H - 144}" fill="#000" filter="url(#grain)" opacity="0.5"/>`;
  return svg(W, H, defs, g);
}
