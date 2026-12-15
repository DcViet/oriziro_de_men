// Bản đồ cắt ngang "Hơi Đất": ảnh nền tĩnh cho map_layer.gd.
// Tọa độ khớp map_art.gd (thế giới 1600 x 900); ảnh phủ thêm lề: x -300..1900, y -150..1050.
import { OUT, lg, rg, smooth, sample, rng, grainDefs, blurDefs } from './lib.mjs';

export const MAP_BOX = { x: -300, y: -150, w: 2200, h: 1200 };

const f = (n) => Math.round(n * 10) / 10;
const TAU = Math.PI * 2;

// Cùng công thức với Art.hash01 / Art.blob_points trong GDScript.
const hash01 = (i, salt = 0) => {
  const v = Math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
  return v - Math.floor(v);
};
const surfaceY = (x) => 272 + 10 * Math.sin(x * 0.006 + 0.8) + 6 * Math.sin(x * 0.017);

function blobPts(cx, cy, rx, ry, seed, wob = 0.05, n = 32) {
  const ph = hash01(seed) * TAU;
  const pts = [];
  for (let i = 0; i < n; i++) {
    const a = (TAU * i) / n;
    const r = 1 + wob * Math.sin(a * 3 + ph) + wob * 0.6 * Math.sin(a * 5 + ph * 2.1);
    pts.push([cx + Math.cos(a) * rx * r, cy + Math.sin(a) * ry * r]);
  }
  return pts;
}
const blobPath = (cx, cy, rx, ry, seed, wob = 0.05) => smooth(blobPts(cx, cy, rx, ry, seed, wob, 32), true, 0.5);

const EDGES = {
  'home-a': [[250, 345], [325, 398], [420, 432]],
  'a-ch1': [[420, 432], [414, 350], [420, 276]],
  'a-b': [[420, 432], [560, 452], [700, 432]],
  'b-ch2': [[700, 432], [692, 505], [700, 585]],
  'b-c': [[700, 432], [850, 416], [1000, 432]],
  'c-ch3': [[1000, 432], [1006, 345], [1000, 262]],
  'c-d': [[1000, 432], [1120, 447], [1230, 432]],
  'd-ch5': [[1230, 432], [1242, 570], [1230, 720]],
  'd-e': [[1230, 432], [1320, 416], [1400, 432]],
  'e-ch4': [[1400, 432], [1394, 340], [1400, 252]],
};
const DECOR = [
  [[560, 392], [560, 452]], [[860, 385], [850, 416]], [[1110, 520], [1120, 447]],
  [[480, 585], [510, 520], [560, 452]], [[985, 655], [1030, 600], [1110, 560]],
  [[1455, 558], [1478, 495], [1500, 445]], [[262, 548], [262, 470], [325, 398]],
  [[605, 588], [570, 612], [568, 640]], [[1060, 706], [1100, 716], [1135, 722]],
  [[1400, 432], [1500, 445], [1700, 440]],
];
const ROOMS = [
  { c: [250, 345], rx: 112, ry: 66, kind: 'home', seed: 1 },
  { c: [560, 340], rx: 72, ry: 50, kind: 'library', seed: 2 },
  { c: [860, 328], rx: 88, ry: 56, kind: 'dining', seed: 3 },
  { c: [1110, 570], rx: 74, ry: 52, kind: 'pantry', seed: 4 },
  { c: [480, 650], rx: 92, ry: 60, kind: 'garden', seed: 5 },
  { c: [985, 710], rx: 78, ry: 52, kind: 'bedroom', seed: 6 },
  { c: [1455, 610], rx: 84, ry: 58, kind: 'library', seed: 7 },
  { c: [262, 605], rx: 88, ry: 56, kind: 'pantry', seed: 8 },
  { c: [700, 590], rx: 98, ry: 62, kind: 'roots', seed: 9 },
  { c: [1230, 725], rx: 104, ry: 64, kind: 'deep', seed: 10 },
];

const P = (pts) => pts.map((p) => `${f(p[0])},${f(p[1])}`).join(' ');
const rect = (x, y, w, h, fill, extra = '') => `<rect x="${f(x)}" y="${f(y)}" width="${f(w)}" height="${f(h)}" fill="${fill}" ${extra}/>`;
const ell = (cx, cy, rx, ry, fill, extra = '') => `<ellipse cx="${f(cx)}" cy="${f(cy)}" rx="${f(rx)}" ry="${f(ry)}" fill="${fill}" ${extra}/>`;
const rr = (x, y, w, h, r, fill, extra = '') => `<rect x="${f(x)}" y="${f(y)}" width="${f(w)}" height="${f(h)}" rx="${f(r)}" fill="${fill}" ${extra}/>`;

// Rễ cây thon dần theo đường cong.
function rootStroke(pts, w0, w1, fill, hi, ow = 2) {
  const d = sample(pts, 12);
  let a = '', b = '', c = '';
  d.forEach(([x, y], i) => {
    const t = i / (d.length - 1);
    const r = (w0 + (w1 - w0) * t) / 2;
    a += `<circle cx="${f(x)}" cy="${f(y)}" r="${f(r + ow)}"/>`;
    b += `<circle cx="${f(x)}" cy="${f(y)}" r="${f(r)}"/>`;
    if (hi && r > 2) c += `<circle cx="${f(x - r * 0.3)}" cy="${f(y - r * 0.3)}" r="${f(r * 0.4)}"/>`;
  });
  return `<g fill="#3a1f0c" opacity="0.9">${a}</g><g fill="${fill}">${b}</g>${hi ? `<g fill="${hi}" opacity="0.6">${c}</g>` : ''}`;
}

function sky() {
  let g = '';
  g += rect(-300, -150, 2200, 480, 'url(#sky)');
  // Mây gouache: nhiều khối mềm, đáy hơi xám xanh.
  for (let i = 0; i < 9; i++) {
    const cx = -200 + i * 250 + hash01(i, 1) * 120, cy = 30 + 80 * hash01(i, 2), s = 0.8 + 0.7 * hash01(i, 3);
    let c = '';
    for (let k = 0; k < 5; k++) {
      const ox = (k - 2) * 44 * s, oy = (k % 2) * -8 * s - Math.abs(k - 2) * 3;
      c += ell(cx + ox, cy + oy + 8, (58 - Math.abs(k - 2) * 8) * s, 22 * s, '#b8d4e0', 'opacity="0.55"');
    }
    for (let k = 0; k < 5; k++) {
      const ox = (k - 2) * 44 * s, oy = (k % 2) * -8 * s - Math.abs(k - 2) * 3;
      c += ell(cx + ox, cy + oy, (56 - Math.abs(k - 2) * 8) * s, 21 * s, '#fffdf4', 'opacity="0.92"');
    }
    g += `<g filter="url(#cloudBlur)">${c}</g>`;
  }
  // Mặt trời mờ sau mây.
  g += `<circle cx="1180" cy="70" r="150" fill="url(#sun)"/>`;
  return g;
}

function hills() {
  const layers = [
    [200, 120, 0.0034, 0.5, '#c4dfa8', '#d8ecbf', 'h1'],
    [238, 100, 0.0045, 2.2, '#a9d28f', '#c3e5a8', 'h2'],
    [268, 80, 0.0058, 4.0, '#8cc372', '#a9d78f', 'h3'],
  ];
  let g = '';
  layers.forEach(([base, amp, freq, ph, col, hi, id], li) => {
    const top = [];
    for (let x = -300; x <= 1900; x += 24) {
      const u = x * freq + ph;
      top.push([x, base - amp * (0.5 + 0.32 * Math.sin(u) + 0.18 * Math.sin(u * 2.3 + 1.1))]);
    }
    const line = smooth(top, false, 0.5);
    const d = `${line} L1900 340 L-300 340 Z`;
    g += `<path d="${d}" fill="url(#${id})"/>`;
    // Sườn sáng phía trên, dải tối ở chân đồi.
    g += `<path d="${line}" fill="none" stroke="${hi}" stroke-width="5" stroke-opacity="0.8" stroke-linecap="round" transform="translate(0 3)"/>`;
    // Nét cọ chéo.
    let h = '';
    for (let x = -300, i = 0; x < 1900; x += 13, i++) {
      const u = x * freq + ph;
      const tp = base - amp * (0.5 + 0.32 * Math.sin(u) + 0.18 * Math.sin(u * 2.3 + 1.1));
      const ly = tp + 10 + (base + 40 - tp) * hash01(i, Math.floor(base));
      h += `M${f(x)} ${f(ly)}l-10 ${f(14 + 10 * hash01(i, 9))}`;
    }
    g += `<path d="${h}" stroke="${hi}" stroke-width="2.2" stroke-opacity="${0.5 + li * 0.1}" stroke-linecap="round" fill="none"/>`;
    // Bóng mờ dần về phía chân đồi.
    g += `<path d="${d}" fill="url(#hShade)" opacity="${0.4 - li * 0.1}"/>`;
  });
  return g;
}

function backScenery() {
  let g = '';
  for (let i = 0; i < 20; i++) {
    const x = -100 + i * 108 + hash01(i, 3) * 50;
    if (x > 120 && x < 520) continue;
    const by = 196 + 46 * hash01(i, 4), s = 0.7 + 0.7 * hash01(i, 5);
    const gc = hash01(i, 6);
    const dark = gc < 0.5 ? '#3f7a3c' : '#55873a', mid = gc < 0.5 ? '#5e9a4e' : '#79a84a', hi = gc < 0.5 ? '#8cc26a' : '#b5d072';
    g += rect(x - 2.5 * s, by - 6 * s, 5 * s, 20 * s, '#5d4a2c');
    g += `<path d="${blobPath(x, by - 20 * s, 19 * s, 21 * s, i + 20, 0.08)}" fill="${dark}" stroke="#2f5a2a" stroke-width="1.6"/>`;
    g += `<path d="${blobPath(x - 3 * s, by - 23 * s, 15 * s, 17 * s, i + 40, 0.08)}" fill="${mid}"/>`;
    g += `<path d="${blobPath(x - 7 * s, by - 29 * s, 8 * s, 8 * s, i + 60, 0.1)}" fill="${hi}" opacity="0.8"/>`;
  }
  [760, 1175].forEach((hx) => {
    const hy = 192 + (hx - 760) * 0.02;
    g += rect(hx - 14, hy - 16, 28, 18, '#f3e6c6', 'stroke="#8a6a3a" stroke-width="1.4"');
    g += `<path d="M${hx - 20} ${hy - 15} L${hx} ${hy - 32} L${hx + 20} ${hy - 15} Z" fill="#c4673a" stroke="#7a3a1c" stroke-width="1.6" stroke-linejoin="round"/>`;
    g += `<path d="M${hx - 14} ${hy - 17} L${hx} ${hy - 29}" stroke="#e8946a" stroke-width="2.4" stroke-linecap="round"/>`;
    g += rect(hx - 4, hy - 10, 8, 12, '#7a4a22') + rect(hx + 7, hy - 12, 5, 5, '#8fc4d8', 'stroke="#7a4a22" stroke-width="1"');
  });
  [560, 1020].forEach((fx) => {
    const fy = 246;
    let p = '';
    for (let q = 0; q < 7; q++) p += `M${fx + q * 22} ${fy - 12 - q * 1.5}L${fx + q * 22} ${fy + 8 - q * 1.5}`;
    g += `<path d="M${fx} ${fy - 6}L${fx + 132} ${fy - 15}M${fx} ${fy + 1}L${fx + 132} ${fy - 8}" stroke="#4a3018" stroke-width="5" stroke-linecap="round"/>`;
    g += `<path d="${p}" stroke="#4a3018" stroke-width="6" stroke-linecap="round"/>`;
    g += `<path d="M${fx} ${fy - 6}L${fx + 132} ${fy - 15}M${fx} ${fy + 1}L${fx + 132} ${fy - 8}" stroke="#a87a46" stroke-width="2.4" stroke-linecap="round"/>`;
    g += `<path d="${p}" stroke="#b88a52" stroke-width="3" stroke-linecap="round"/>`;
  });
  return g;
}

function soil() {
  let g = '';
  const top = [];
  for (let x = -300; x <= 1900; x += 24) top.push([x, surfaceY(x)]);
  const edge = smooth(top, false, 0.5);
  const d = `${edge} L1900 1050 L-300 1050 Z`;
  g += `<path d="${d}" fill="url(#soil)"/>`;
  g += `<g clip-path="url(#soilClip)">`;
  // Mảng đất sẫm tạo tầng.
  const R = rng(31);
  for (let i = 0; i < 34; i++) {
    const cx = -500 + R() * 2600, cy = 330 + R() * 800, rx = 90 + 160 * R(), ry = 36 + 70 * R();
    g += `<path d="${blobPath(cx, cy, rx, ry, i, 0.2)}" fill="${R() < 0.5 ? '#1c0e05' : '#a86a30'}" opacity="${f(0.1 + R() * 0.12)}" filter="url(#mid)"/>`;
  }
  // Nét cọ chéo trong đất.
  let s = '';
  for (let i = 0; i < 520; i++) {
    const x = -300 + R() * 2200, y = 290 + R() * 780, l = 10 + R() * 22;
    s += `M${f(x)} ${f(y)}l${f(l)} ${f(-l * 0.4)}`;
  }
  g += `<path d="${s}" stroke="#d8a060" stroke-opacity="0.14" stroke-width="2" stroke-linecap="round" fill="none"/>`;
  let s2 = '';
  for (let i = 0; i < 420; i++) {
    const x = -300 + R() * 2200, y = 290 + R() * 780, l = 10 + R() * 22;
    s2 += `M${f(x)} ${f(y)}l${f(l)} ${f(-l * 0.4)}`;
  }
  g += `<path d="${s2}" stroke="#1c0e05" stroke-opacity="0.2" stroke-width="2" stroke-linecap="round" fill="none" transform="translate(0 3)"/>`;
  // Sỏi, đá cuội: nhiều tông, có bóng.
  for (let i = 0; i < 120; i++) {
    const cx = -300 + R() * 2200, cy = 320 + R() * 740, sz = 4 + 11 * R(), rot = R() * 180;
    const tone = ['#9a8e80', '#b2a592', '#7d7468', '#c4b8a2'][i % 4];
    g += `<g transform="rotate(${f(rot)} ${f(cx)} ${f(cy)})">${ell(cx + 1.5, cy + 2, sz * 1.3, sz, '#1c0e05', 'opacity="0.4"')}${ell(cx, cy, sz * 1.3, sz, tone, 'stroke="#2c1a0c" stroke-width="1.3"')}${ell(cx - sz * 0.3, cy - sz * 0.3, sz * 0.7, sz * 0.45, '#fff4dc', 'opacity="0.4"')}</g>`;
  }
  // Rễ nền sẫm chạy chéo.
  for (let i = 0; i < 16; i++) {
    const sx = -300 + hash01(i, 9) * 2000, sy = 300 + hash01(i, 10) * 560, dir = hash01(i, 11) > 0.5 ? 1 : -1;
    const pts = [];
    for (let k = 0; k < 5; k++) pts.push([sx + dir * k * 90, sy + Math.sin(k * 1.3 + i) * 40 + k * 20]);
    g += rootStroke(pts, 10 + 8 * hash01(i, 12), 2, '#4a2a12', '#7a4a22', 1.4);
  }
  g += `</g>`;
  return g;
}

function tunnelsLayer() {
  const all = [...DECOR.map((t) => ({ t, w: 34 })), ...Object.entries(EDGES).map(([k, t]) => ({ t, w: k.includes('ch') ? 38 : 46 }))];
  let ao = '', dark = '', rim = '', fill = '', shade = '', hi = '';
  all.forEach(({ t, w }) => {
    const d = smooth(t, false, 0.5);
    const up = smooth(t.map(([x, y]) => [x, y - w * 0.22]), false, 0.5);
    const dn = smooth(t.map(([x, y]) => [x, y + w * 0.2]), false, 0.5);
    ao += `<path d="${d}" stroke-width="${w + 56}"/>`;
    dark += `<path d="${d}" stroke-width="${w + 16}"/>`;
    rim += `<path d="${d}" stroke-width="${w + 8}"/>`;
    fill += `<path d="${d}" stroke-width="${w}"/>`;
    shade += `<path d="${dn}" stroke-width="${w * 0.36}"/>`;
    hi += `<path d="${up}" stroke-width="${w * 0.28}"/>`;
  });
  const grp = (c, inner, extra = '') => `<g fill="none" stroke="${c}" stroke-linecap="round" stroke-linejoin="round" ${extra}>${inner}</g>`;
  let g = '';
  g += grp('#140a03', ao, 'opacity="0.34" filter="url(#aoBlur)"');
  g += grp('#3a1f0c', dark);
  g += grp('#b98448', rim);
  g += grp('url(#tun)', fill);
  g += grp('#a8703a', shade, 'opacity="0.55" filter="url(#thin)"');
  g += grp('#fbe6b8', hi, 'opacity="0.7" filter="url(#thin)"');
  // Ván lát sàn nhẹ trên các hầm ngang: vết cọ ngắn.
  return g;
}

function ladders() {
  let g = '';
  [[414, 330], [1006, 330], [1394, 330], [1240, 580], [692, 505]].forEach(([x, y]) => {
    const t = y - 46, b = y + 46;
    g += `<path d="M${x - 9} ${t}L${x - 9} ${b}M${x + 9} ${t}L${x + 9} ${b}" stroke="#2c1608" stroke-width="6" stroke-linecap="round"/>`;
    g += `<path d="M${x - 9} ${t}L${x - 9} ${b}M${x + 9} ${t}L${x + 9} ${b}" stroke="#a8743a" stroke-width="3.2" stroke-linecap="round"/>`;
    let r = '';
    for (let k = 0; k < 8; k++) r += `M${x - 9} ${t + 6 + k * 12}L${x + 9} ${t + 6 + k * 12}`;
    g += `<path d="${r}" stroke="#2c1608" stroke-width="5" stroke-linecap="round"/><path d="${r}" stroke="#c48a4a" stroke-width="2.6" stroke-linecap="round"/>`;
  });
  return g;
}

function bigTrees() {
  let g = '';
  const sy = surfaceY(150);
  const trunk = (pts, id, bark) => {
    let s = `<polygon points="${P(pts)}" fill="#6a5632" stroke="#4a3a20" stroke-width="3" stroke-linejoin="round"/>`;
    s += `<polygon points="${P(pts)}" fill="url(#${id})"/>`;
    return s + bark;
  };
  let bark1 = '', bark2 = '';
  const R = rng(77);
  for (let i = 0; i < 16; i++) {
    const x = 45 + i * 16;
    bark1 += `M${x} -40Q${x + 14 + R() * 8} 80 ${x + 4 + R() * 14} ${f(150 + R() * 100)}`;
  }
  for (let i = 0; i < 12; i++) {
    const x = 262 + i * 13;
    bark2 += `M${x} -40Q${x + 12 + R() * 8} 70 ${x + 8 + R() * 10} ${f(140 + R() * 100)}`;
  }
  const t1 = [[30, -40], [200, -40], [228, 160], [280, sy + 4], [10, sy + 14], [70, 150]];
  const t2 = [[250, -40], [410, -40], [430, 140], [490, surfaceY(420)], [330, surfaceY(330) + 2], [310, 130]];
  g += `<g clip-path="url(#t1c)">`;
  g += trunk(t1, 'trunkA', `<path d="${bark1}" stroke="#6a5632" stroke-opacity="0.45" stroke-width="2.4" fill="none" stroke-linecap="round"/>`);
  g += `</g>`;
  g += `<g clip-path="url(#t2c)">`;
  g += trunk(t2, 'trunkB', `<path d="${bark2}" stroke="#6a5632" stroke-opacity="0.45" stroke-width="2.4" fill="none" stroke-linecap="round"/>`);
  g += `</g>`;
  g += `<polyline points="${P(t1.concat([t1[0]]))}" fill="none" stroke="#3a2a14" stroke-width="3" stroke-linejoin="round"/>`;
  g += `<polyline points="${P(t2.concat([t2[0]]))}" fill="none" stroke="#3a2a14" stroke-width="3" stroke-linejoin="round"/>`;
  const roots = [
    [[70, 268], [60, 330], [110, 410], [60, 480]], [[120, 270], [150, 360], [190, 440], [150, 520]],
    [[230, 272], [300, 330], [350, 390], [400, 470]], [[280, 270], [370, 320], [470, 345], [520, 410]],
    [[20, 280], [-20, 340], [10, 420], [-40, 500]], [[340, 280], [420, 300], [480, 290], [560, 330]],
    [[170, 280], [200, 330], [310, 345], [350, 420]],
  ];
  roots.forEach((r) => (g += rootStroke(r, 16, 2.5, '#d6b07a', '#f3dcae', 2.4)));
  // Cây xanh xám bên phải.
  const rx = 1480, ry = surfaceY(rx);
  const tp = [[rx - 18, ry - 150], [rx + 18, ry - 150], [rx + 26, ry], [rx - 26, ry]];
  g += `<polygon points="${P(tp)}" fill="url(#trunkC)" stroke="#3a2a14" stroke-width="3" stroke-linejoin="round"/>`;
  let cb = '';
  for (let i = 0; i < 6; i++) cb += `M${rx - 14 + i * 6} ${ry - 140}q3 70 ${i - 2} 140`;
  g += `<path d="${cb}" stroke="#4a3320" stroke-opacity="0.5" stroke-width="1.8" fill="none"/>`;
  for (let i = 0; i < 9; i++) {
    const cx = rx + (hash01(i, 21) - 0.5) * 150, cy = ry - 190 - hash01(i, 22) * 70, s = 46 + 34 * hash01(i, 23);
    g += `<path d="${blobPath(cx, cy, s, s * 0.85, i + 50, 0.12)}" fill="#4f7e6c" stroke="#2f5648" stroke-width="2"/>`;
  }
  for (let i = 0; i < 9; i++) {
    const cx = rx + (hash01(i, 24) - 0.5) * 140, cy = ry - 196 - hash01(i, 25) * 66, s = 30 + 26 * hash01(i, 26);
    g += `<path d="${blobPath(cx, cy, s, s * 0.85, i + 70, 0.12)}" fill="#7fae98"/>`;
    g += `<path d="${blobPath(cx - s * 0.25, cy - s * 0.3, s * 0.5, s * 0.4, i + 90, 0.14)}" fill="#bfe0cc" opacity="0.75"/>`;
  }
  for (let i = 0; i < 16; i++) {
    const cx = rx + (hash01(i, 27) - 0.5) * 150, cy = ry - 190 - hash01(i, 28) * 90;
    g += `<circle cx="${f(cx)}" cy="${f(cy)}" r="5.4" fill="#2c4a7a"/><circle cx="${f(cx)}" cy="${f(cy)}" r="4.2" fill="#4a72b0"/><circle cx="${f(cx - 1.4)}" cy="${f(cy - 1.6)}" r="1.4" fill="#cfe2ff"/>`;
  }
  [
    [[rx - 10, ry], [rx - 70, ry + 50], [rx - 150, ry + 70], [rx - 220, ry + 120]],
    [[rx + 10, ry], [rx + 60, ry + 60], [rx + 120, ry + 90], [rx + 130, ry + 150]],
    [[rx, ry], [rx - 20, ry + 90], [rx + 20, ry + 150], [rx - 10, ry + 210]],
    [[rx - 6, ry], [rx - 110, ry + 20], [rx - 200, ry + 30], [rx - 300, ry + 70]],
  ].forEach((r) => (g += rootStroke(r, 12, 2, '#d6b07a', '#f3dcae', 2.2)));
  return g;
}

function stump() {
  const x = 780, y = surfaceY(x);
  let g = '';
  [[[x - 14, y], [x - 40, y + 70], [x - 60, y + 130]], [[x + 14, y], [x + 30, y + 80], [x + 10, y + 150]], [[x, y], [x - 6, y + 90], [x - 20, y + 170]]].forEach((r) => (g += rootStroke(r, 12, 3, '#5a4028', '#8a6a44', 1.8)));
  const poly = [[x - 26, y + 4], [x - 16, y - 70], [x - 20, y - 96], [x - 6, y - 84], [x + 4, y - 110], [x + 14, y - 78], [x + 24, y - 60], [x + 30, y + 4]];
  g += `<polygon points="${P(poly)}" fill="url(#stump)" stroke="#3a2a14" stroke-width="3" stroke-linejoin="round"/>`;
  g += `<path d="M${x - 8} ${y} L${x - 8} ${y - 60} M${x + 8} ${y} L${x + 10} ${y - 50} M${x + 18} ${y} L${x + 20} ${y - 30}" stroke="#6a5a46" stroke-width="2" opacity="0.6"/>`;
  g += `<path d="M${x - 19} ${y + 2} L${x - 11} ${y - 66} L${x - 2} ${y - 80}" fill="none" stroke="#e6d8c0" stroke-width="4" stroke-linecap="round" opacity="0.7"/>`;
  return g;
}

function surfaceGrass() {
  let g = '';
  const base = [];
  for (let x = -300; x <= 1900; x += 24) base.push([x, surfaceY(x) + 3]);
  const line = smooth(base, false, 0.5);
  g += `<path d="${line}" fill="none" stroke="#2f5a1c" stroke-width="22" stroke-linecap="round" opacity="0.8"/>`;
  g += `<path d="${line}" fill="none" stroke="#4f8f32" stroke-width="18" stroke-linecap="round"/>`;
  g += `<path d="${line}" fill="none" stroke="#7bbf48" stroke-width="9" stroke-linecap="round" transform="translate(0 -5)"/>`;
  g += `<path d="${line}" fill="none" stroke="#b6e07a" stroke-width="3.4" stroke-linecap="round" transform="translate(0 -8)" opacity="0.8"/>`;
  let i = 0, bladesA = '', bladesB = '', flowers = '';
  for (let x = -300; x < 1900; x += 8.5, i++) {
    const y = surfaceY(x), h = 12 + 20 * hash01(i, 31), lean = (hash01(i, 32) - 0.5) * 14;
    const d = `M${f(x - 3)} ${f(y + 3)}Q${f(x + lean * 0.3)} ${f(y - h * 0.6)} ${f(x + lean)} ${f(y - h)}Q${f(x + 1)} ${f(y - h * 0.5)} ${f(x + 3)} ${f(y + 3)}Z`;
    if (i % 2 === 0) bladesA += d; else bladesB += d;
    if (hash01(i, 33) > 0.94) {
      const fc = ['#f7d84a', '#f19ac2', '#ffffff', '#e8643a'][i % 4];
      flowers += `<path d="M${f(x)} ${f(y)}L${f(x)} ${f(y - 24)}" stroke="#3f7a28" stroke-width="2"/><circle cx="${f(x)}" cy="${f(y - 27)}" r="5" fill="${fc}" stroke="#2f5a1c" stroke-width="1.2"/><circle cx="${f(x)}" cy="${f(y - 27)}" r="1.8" fill="#8a4a1c"/>`;
    }
  }
  g += `<path d="${bladesB}" fill="#3f7a28"/><path d="${bladesA}" fill="#6fb040" stroke="#2f5a1c" stroke-width="0.8"/>${flowers}`;
  // Cửa hang chương trên mặt đất.
  [[420, surfaceY(420) + 4], [1000, surfaceY(1000) + 4], [1400, surfaceY(1400) + 4]].forEach(([x, y]) => {
    g += ell(x, y + 2, 32, 11, '#3a1f0c') + ell(x, y + 3, 26, 8, '#140a03') + ell(x, y + 1, 26, 3, '#7a4a22', 'opacity="0.6"');
  });
  return g;
}

function hangingRoots() {
  let g = '';
  [[520, 436], [640, 438], [905, 412], [1075, 438], [1170, 440], [310, 392], [1345, 418]].forEach(([x, y], i) => {
    const l = 30 + 26 * hash01(i, 40);
    g += rootStroke([[x, y - 26], [x + 4, y - 26 + l * 0.5], [x - 3, y - 26 + l]], 7, 1.6, '#5a3a1c', '#8a6038', 1.4);
  });
  return g;
}

// ---------------------------------------------------------------- phòng và đồ đạc
function lamp(x, y, s, id) {
  let g = '';
  g += `<circle cx="${f(x)}" cy="${f(y + 4 * s)}" r="${f(46 * s)}" fill="url(#lampGlow)"/>`;
  g += `<path d="M${f(x)} ${f(y - 50 * s)}L${f(x)} ${f(y)}" stroke="#3a2008" stroke-width="2.2"/>`;
  g += `<path d="M${f(x - 10 * s)} ${f(y)}L${f(x - 4.5 * s)} ${f(y - 12 * s)}L${f(x + 4.5 * s)} ${f(y - 12 * s)}L${f(x + 10 * s)} ${f(y)}Z" fill="#e87a3a" stroke="#5a2a0c" stroke-width="1.8" stroke-linejoin="round"/>`;
  g += `<path d="M${f(x - 6 * s)} ${f(y - 2 * s)}L${f(x - 3 * s)} ${f(y - 10 * s)}" stroke="#ffc08a" stroke-width="2" stroke-linecap="round"/>`;
  g += `<circle cx="${f(x)}" cy="${f(y + 2 * s)}" r="${f(3.6 * s)}" fill="#fff6c8" stroke="#e8a63a" stroke-width="1"/>`;
  return g;
}
function table(x, y, s) {
  return rect(x - 2 * s, y, 4 * s, 22 * s, '#6b4020', 'stroke="#3a2008" stroke-width="1.4"') + ell(x, y + 2 * s, 25 * s, 6 * s, '#3a2008') + ell(x, y, 24 * s, 5.5 * s, '#8a5a2b') + ell(x, y - 1 * s, 21 * s, 4 * s, '#b0804a') + ell(x - 6 * s, y - 2 * s, 9 * s, 1.4 * s, '#e6c08a', 'opacity="0.7"');
}
function bug(x, y, s, sd) {
  const kind = sd % 3;
  const col = ['#c4452e', '#3a5a8a', '#6a8a3a'][kind], hi = ['#ec7a5e', '#6a8ac2', '#9ac26a'][kind];
  let g = '';
  g += ell(x, y + 1, 9 * s, 2.4 * s, '#2a1408', 'opacity="0.35"');
  g += `<path d="M${f(x - 3)} ${f(y)}l-1 -3M${f(x + 3)} ${f(y)}l1 -3" stroke="#2a1a10" stroke-width="2" stroke-linecap="round"/>`;
  g += ell(x, y - 8 * s, 8.6 * s, 9.6 * s, '#2a1a10') + ell(x, y - 8 * s, 7.4 * s, 8.4 * s, col) + ell(x - 2.4 * s, y - 11 * s, 3 * s, 4 * s, hi, 'opacity="0.8"');
  g += `<path d="M${f(x)} ${f(y - 16 * s)}L${f(x)} ${f(y - 0.5 * s)}" stroke="#2a1a10" stroke-width="1.2" opacity="0.7"/>`;
  g += ell(x, y - 20 * s, 5.8 * s, 5.4 * s, '#2a1a10') + `<circle cx="${f(x - 2 * s)}" cy="${f(y - 21 * s)}" r="${f(1.5 * s)}" fill="#fff"/><circle cx="${f(x + 2 * s)}" cy="${f(y - 21 * s)}" r="${f(1.5 * s)}" fill="#fff"/>`;
  g += `<path d="M${f(x - 2 * s)} ${f(y - 24 * s)}l-4 -7M${f(x + 2 * s)} ${f(y - 24 * s)}l4 -7" stroke="#2a1a10" stroke-width="1.4" stroke-linecap="round"/>`;
  if (kind === 0) [[-3, -10], [3, -6], [2, -13]].forEach(([dx, dy]) => (g += `<circle cx="${f(x + dx * s)}" cy="${f(y + dy * s)}" r="${f(1.5 * s)}" fill="#2a1a10"/>`));
  return g;
}
function shelf(x, y, w, h, s, sd, items) {
  let g = rect(x, y, w, h, '#4a2a10') + rect(x + 3 * s, y + 3 * s, w - 6 * s, h - 6 * s, '#8a5a2b');
  const rows = 3;
  const pal = ['#c4452e', '#3a7a8a', '#e0b03a', '#6a8a3a', '#8a4a8a'];
  for (let r = 0; r < rows; r++) {
    const ry = y + ((r + 1) * h) / (rows + 0.2) - 1.5;
    g += rect(x + 3 * s, ry, w - 6 * s, 3, '#4a2a10');
    let px = x + 5 * s, k = 0;
    while (px < x + w - 8 * s) {
      const bw = (4 + 4 * hash01(sd * 10 + r * 7 + k, 1)) * s, bh = (9 + 8 * hash01(sd * 10 + r * 7 + k, 2)) * s;
      const col = pal[Math.floor(hash01(sd * 10 + r * 7 + k, 3) * 5) % 5];
      if (items === 'jars') {
        g += `<ellipse cx="${f(px + bw * 0.5)}" cy="${f(ry - bh * 0.5)}" rx="${f(bw * 0.62)}" ry="${f(bh * 0.5)}" fill="${col}" stroke="#2a1408" stroke-width="1"/>`;
        g += `<rect x="${f(px + bw * 0.2)}" y="${f(ry - bh - 1)}" width="${f(bw * 0.6)}" height="3" fill="#8a6a3a"/>`;
        g += `<ellipse cx="${f(px + bw * 0.3)}" cy="${f(ry - bh * 0.62)}" rx="1.2" ry="${f(bh * 0.22)}" fill="#fff" opacity="0.5"/>`;
      } else {
        g += rect(px, ry - bh, bw, bh, col, 'stroke="#2a1408" stroke-width="0.9"') + rect(px + 0.8, ry - bh + 1, 1.2, bh - 2, '#fff', 'opacity="0.28"');
        g += rect(px, ry - bh * 0.7, bw, 1.2, '#f4e2a0', 'opacity="0.6"');
      }
      px += bw + 1.6 * s;
      k++;
    }
  }
  return g;
}
function picture(x, y, w, h, col) {
  return rect(x - 1.5, y - 1.5, w + 3, h + 3, '#4a2a10') + rect(x, y, w, h, col) + rect(x, y + h * 0.55, w, h * 0.45, '#000', 'opacity="0.12"') + `<circle cx="${f(x + w * 0.7)}" cy="${f(y + h * 0.3)}" r="${f(h * 0.16)}" fill="#fff6c8" opacity="0.85"/>`;
}

const props = {
  home(c, s, fy) {
    let g = '';
    g += rect(c[0] - 92 * s, fy - 22 * s, 70 * s, 8 * s, '#4a2a10') + rect(c[0] - 92 * s, fy - 14 * s, 5 * s, 14 * s, '#4a2a10') + rect(c[0] - 27 * s, fy - 14 * s, 5 * s, 14 * s, '#4a2a10');
    g += rr(c[0] - 92 * s, fy - 36 * s, 70 * s, 16 * s, 3 * s, '#4f8d9a', 'stroke="#2a4a54" stroke-width="1.6"');
    g += rect(c[0] - 91 * s, fy - 35 * s, 68 * s, 4 * s, '#8cc4cc');
    for (let i = 0; i < 6; i++) g += `<path d="M${f(c[0] - 80 * s + i * 11 * s)} ${f(fy - 32 * s)}l4 12" stroke="#2a5a66" stroke-width="2" opacity="0.5"/>`;
    g += ell(c[0] - 80 * s, fy - 40 * s, 12 * s, 5.4 * s, '#f6efd8', 'stroke="#8a7a5a" stroke-width="1.2"');
    g += rect(c[0] - 94 * s, fy - 44 * s, 4 * s, 32 * s, '#4a2a10');
    g += table(c[0] + 30 * s, fy - 16 * s, s);
    g += `<path d="M${f(c[0] + 22 * s)} ${f(fy - 21 * s)}l0 -6l7 0l0 6z" fill="#e8d6a0" stroke="#6a4a20" stroke-width="1.2"/>`;
    g += bug(c[0] + 62 * s, fy + 2 * s, s, 4);
    for (let i = 0; i < 3; i++) g += picture(c[0] - 40 * s + i * 22 * s, c[1] - 50 * s + (i % 2) * 6 * s, 16 * s, 12 * s, ['#9ac27a', '#e0b03a', '#c4752e'][i]);
    g += lamp(c[0] + 6 * s, c[1] - 28 * s, s);
    return g;
  },
  library(c, s, fy, sd) {
    let g = shelf(c[0] - 52 * s, c[1] - 48 * s, 62 * s, 70 * s, s, sd, 'books');
    g += rr(c[0] + 20 * s, fy - 22 * s, 28 * s, 20 * s, 4 * s, '#a8452e', 'stroke="#5a1a0c" stroke-width="1.6"');
    g += rect(c[0] + 20 * s, fy - 34 * s, 8 * s, 14 * s, '#8a3524', 'stroke="#5a1a0c" stroke-width="1.4"');
    g += rect(c[0] + 23 * s, fy - 20 * s, 22 * s, 3, '#e0b03a', 'opacity="0.7"');
    g += bug(c[0] + 36 * s, fy - 8 * s, s, sd);
    g += lamp(c[0] + 4 * s, c[1] - 34 * s, s);
    return g;
  },
  dining(c, s, fy, sd) {
    let g = table(c[0], fy - 14 * s, s * 1.15);
    g += bug(c[0] - 32 * s, fy + 2 * s, s, sd) + bug(c[0] + 32 * s, fy + 2 * s, s, sd + 1);
    g += rect(c[0] - 12 * s, fy - 25 * s, 8 * s, 9 * s, '#f6efd8', 'stroke="#8a7a5a" stroke-width="1.2"');
    g += ell(c[0] + 12 * s, fy - 22 * s, 6.6 * s, 3.2 * s, '#e0b03a', 'stroke="#8a5a14" stroke-width="1.2"');
    g += lamp(c[0], c[1] - 30 * s, s);
    for (let i = 0; i < 3; i++) g += picture(c[0] - 54 * s + i * 40 * s, c[1] - 46 * s, 14 * s, 11 * s, ['#9ac27a', '#e0b03a', '#c4752e'][i]);
    return g;
  },
  pantry(c, s, fy, sd) {
    let g = shelf(c[0] - 56 * s, c[1] - 44 * s, 58 * s, 66 * s, s, sd, 'jars');
    for (let i = 0; i < 2; i++) {
      const x = c[0] + 22 * s + i * 16 * s;
      g += ell(x, fy - 8 * s, 11.6 * s, 10.6 * s, '#2a1408') + ell(x, fy - 8 * s, 10.6 * s, 9.6 * s, '#c9a86a') + ell(x - 3 * s, fy - 11 * s, 3.4 * s, 4 * s, '#f4e2b0', 'opacity="0.7"');
      g += rect(x - 4 * s, fy - 20 * s, 8 * s, 4 * s, '#8a6a3a', 'stroke="#4a2a10" stroke-width="1.2"');
    }
    g += lamp(c[0] + 10 * s, c[1] - 30 * s, s);
    return g;
  },
  garden(c, s, fy, sd) {
    let g = '';
    for (let i = 0; i < 4; i++) {
      const px = c[0] - 60 * s + i * 38 * s;
      g += `<path d="M${f(px - 8 * s)} ${f(fy - 13 * s)}L${f(px + 8 * s)} ${f(fy - 13 * s)}L${f(px + 6 * s)} ${f(fy)}L${f(px - 6 * s)} ${f(fy)}Z" fill="#b05a2e" stroke="#4a200c" stroke-width="1.6" stroke-linejoin="round"/>`;
      g += rect(px - 8.4 * s, fy - 15 * s, 16.8 * s, 3.4 * s, '#c8703a', 'stroke="#4a200c" stroke-width="1.2"');
      for (let l = 0; l < 5; l++) {
        const a = -Math.PI / 2 + (l - 2) * 0.5;
        const x2 = px + Math.cos(a) * 16 * s, y2 = fy - 14 * s + Math.sin(a) * 16 * s;
        g += `<path d="M${f(px)} ${f(fy - 14 * s)}Q${f(px + Math.cos(a) * 8 * s + 4)} ${f(fy - 14 * s + Math.sin(a) * 12 * s)} ${f(x2)} ${f(y2)}" stroke="#2f6b2e" stroke-width="${f(7 * s)}" stroke-linecap="round" fill="none"/>`;
        g += `<path d="M${f(px)} ${f(fy - 14 * s)}Q${f(px + Math.cos(a) * 8 * s + 4)} ${f(fy - 14 * s + Math.sin(a) * 12 * s)} ${f(x2)} ${f(y2)}" stroke="${['#5fa84a', '#7ac35a', '#8ad060'][(i + l) % 3]}" stroke-width="${f(4.2 * s)}" stroke-linecap="round" fill="none"/>`;
      }
    }
    g += lamp(c[0], c[1] - 36 * s, s);
    return g;
  },
  bedroom(c, s, fy) {
    let g = rect(c[0] - 50 * s, fy - 20 * s, 78 * s, 8 * s, '#4a2a10') + rect(c[0] - 50 * s, fy - 12 * s, 5 * s, 12 * s, '#4a2a10') + rect(c[0] + 23 * s, fy - 12 * s, 5 * s, 12 * s, '#4a2a10');
    g += rr(c[0] - 50 * s, fy - 34 * s, 78 * s, 16 * s, 3 * s, '#c4752e', 'stroke="#6a3410" stroke-width="1.6"');
    g += rect(c[0] - 49 * s, fy - 33 * s, 76 * s, 4 * s, '#eaa862');
    for (let i = 0; i < 7; i++) g += `<path d="M${f(c[0] - 40 * s + i * 11 * s)} ${f(fy - 29 * s)}l6 10" stroke="#8a4410" stroke-width="2.4" opacity="0.5"/>`;
    g += ell(c[0] - 38 * s, fy - 38 * s, 11.6 * s, 5.4 * s, '#f6efd8', 'stroke="#8a7a5a" stroke-width="1.2"');
    g += rect(c[0] - 52 * s, fy - 42 * s, 4 * s, 30 * s, '#4a2a10');
    g += lamp(c[0] + 40 * s, c[1] - 30 * s, s);
    return g;
  },
  roots(c, s, fy) {
    let g = '';
    g += rootStroke([[c[0] - 80 * s, c[1] - 50 * s], [c[0] - 60 * s, c[1] - 20 * s], [c[0] - 74 * s, fy]], 8 * s, 2, '#5a3a1c', '#8a6038', 1.4);
    g += rootStroke([[c[0] + 70 * s, c[1] - 56 * s], [c[0] + 56 * s, c[1] - 10 * s], [c[0] + 64 * s, fy]], 8 * s, 2, '#5a3a1c', '#8a6038', 1.4);
    g += `<path d="M${f(c[0] - 70 * s)} ${f(c[1] - 10 * s)}Q${f(c[0] - 25 * s)} ${f(c[1] + 26 * s)} ${f(c[0] + 20 * s)} ${f(c[1] - 6 * s)}" stroke="#2a1408" stroke-width="${f(11 * s)}" stroke-linecap="round" fill="none"/>`;
    g += `<path d="M${f(c[0] - 70 * s)} ${f(c[1] - 10 * s)}Q${f(c[0] - 25 * s)} ${f(c[1] + 26 * s)} ${f(c[0] + 20 * s)} ${f(c[1] - 6 * s)}" stroke="#b0452e" stroke-width="${f(8 * s)}" stroke-linecap="round" fill="none"/>`;
    g += `<path d="M${f(c[0] - 66 * s)} ${f(c[1] - 12 * s)}Q${f(c[0] - 25 * s)} ${f(c[1] + 18 * s)} ${f(c[0] + 16 * s)} ${f(c[1] - 9 * s)}" stroke="#e87a5e" stroke-width="${f(2.6 * s)}" stroke-linecap="round" fill="none" opacity="0.8"/>`;
    g += lamp(c[0] + 40 * s, c[1] - 28 * s, s * 1.2);
    return g;
  },
  deep(c, s, fy) {
    let g = '';
    const cols = [['#4fb8d0', '#9fe6f4', '#2a7a90'], ['#7acce0', '#c8f4fc', '#3a8aa0'], ['#e8a0d0', '#ffd8f0', '#a84a88']];
    for (let i = 0; i < 5; i++) {
      const bx = c[0] - 62 * s + i * 30 * s, h = (26 + 24 * hash01(i, 50)) * s;
      const [mid, hi, dk] = cols[i % 3];
      g += `<circle cx="${f(bx)}" cy="${f(fy - h * 0.5)}" r="${f(h * 0.9)}" fill="${mid}" opacity="0.18" filter="url(#mid)"/>`;
      g += `<polygon points="${f(bx - 8 * s)},${f(fy)} ${f(bx - 2 * s)},${f(fy - h)} ${f(bx + 6 * s)},${f(fy - h * 0.8)} ${f(bx + 9 * s)},${f(fy)}" fill="${dk}" stroke="#1a2a3a" stroke-width="1.4" stroke-linejoin="round"/>`;
      g += `<polygon points="${f(bx - 6 * s)},${f(fy)} ${f(bx - 2 * s)},${f(fy - h)} ${f(bx + 2 * s)},${f(fy - h * 0.85)} ${f(bx + 1 * s)},${f(fy)}" fill="${hi}" opacity="0.9"/>`;
      g += `<polygon points="${f(bx - 2 * s)},${f(fy - h)} ${f(bx + 2 * s)},${f(fy - h * 0.85)} ${f(bx - 2.6 * s)},${f(fy - h * 0.7)}" fill="#fff" opacity="0.7"/>`;
    }
    for (let i = 0; i < 3; i++) {
      const mx = c[0] - 40 * s + i * 40 * s;
      g += rr(mx - 2.4 * s, fy - 14 * s, 4.8 * s, 14 * s, 2 * s, '#f6efd8', 'stroke="#8a7a5a" stroke-width="1"');
      g += `<ellipse cx="${f(mx)}" cy="${f(fy - 15 * s)}" rx="${f(12 * s)}" ry="${f(6.6 * s)}" fill="#7a2a58" stroke="#3a0c2a" stroke-width="1.4"/>`;
      g += `<ellipse cx="${f(mx - 1)}" cy="${f(fy - 16 * s)}" rx="${f(10.4 * s)}" ry="${f(5.2 * s)}" fill="#e0609a"/>`;
      g += `<circle cx="${f(mx - 3.4 * s)}" cy="${f(fy - 18 * s)}" r="${f(1.8 * s)}" fill="#fff0f6"/><circle cx="${f(mx + 3.6 * s)}" cy="${f(fy - 16 * s)}" r="${f(1.2 * s)}" fill="#fff0f6"/>`;
    }
    g += lamp(c[0], c[1] - 36 * s, s * 1.2);
    return g;
  },
};

function rooms() {
  let g = '';
  ROOMS.forEach((r) => {
    const [cx, cy] = r.c, { rx, ry, seed: sd, kind } = r;
    const deep = kind === 'deep', garden = kind === 'garden';
    const base = deep ? '#c98a5a' : garden ? '#c9b97a' : '#e6b272';
    const glow = deep ? '#ffd2a0' : garden ? '#f2e8a8' : '#ffe6ae';
    g += `<path d="${blobPath(cx, cy + 5, rx + 22, ry + 22, sd, 0.05)}" fill="#140a03" opacity="0.32" filter="url(#aoBlur)"/>`;
    g += `<path d="${blobPath(cx, cy, rx + 18, ry + 18, sd, 0.05)}" fill="#3a1f0c"/>`;
    g += `<path d="${blobPath(cx, cy, rx + 9, ry + 9, sd, 0.05)}" fill="#c99552"/>`;
    g += `<path d="${blobPath(cx, cy - 2, rx + 8, ry + 8, sd, 0.05)}" fill="none" stroke="#f0cc92" stroke-width="2" opacity="0.6" transform="translate(-1 -1)"/>`;
    g += `<clipPath id="rc${sd}"><path d="${blobPath(cx, cy, rx, ry, sd, 0.05)}"/></clipPath>`;
    g += `<path d="${blobPath(cx, cy, rx, ry, sd, 0.05)}" fill="${base}"/>`;
    g += `<g clip-path="url(#rc${sd})">`;
    for (let i = 1; i < 5; i++) {
      const k = 1 - i * 0.2;
      const mix = i / 4;
      g += `<path d="${blobPath(cx, cy - 4, rx * k, ry * k, sd, 0.05)}" fill="${glow}" opacity="${f(0.2 + mix * 0.2)}"/>`;
    }
    // Vân tường: các nét cọ cong.
    const R = rng(sd * 5);
    let w = '';
    for (let i = 0; i < 26; i++) {
      const x = cx - rx + R() * rx * 2, y = cy - ry + R() * ry * 1.2, l = 8 + R() * 16;
      w += `M${f(x)} ${f(y)}q${f(l / 2)} ${f(-3)} ${f(l)} ${f(1)}`;
    }
    g += `<path d="${w}" stroke="#a8743a" stroke-opacity="0.2" stroke-width="2" fill="none" stroke-linecap="round"/>`;
    // Sàn.
    const fy = cy + ry * 0.4;
    g += `<path d="M${f(cx - rx - 20)} ${f(fy)} L${f(cx + rx + 20)} ${f(fy)} L${f(cx + rx + 20)} ${f(cy + ry + 20)} L${f(cx - rx - 20)} ${f(cy + ry + 20)} Z" fill="url(#floor)"/>`;
    g += `<path d="M${f(cx - rx - 20)} ${f(fy)} L${f(cx + rx + 20)} ${f(fy)}" stroke="#7a4a1c" stroke-width="3"/><path d="M${f(cx - rx - 20)} ${f(fy + 2)} L${f(cx + rx + 20)} ${f(fy + 2)}" stroke="#e0a868" stroke-width="1.4" opacity="0.7"/>`;
    let boards = '';
    for (let i = -5; i <= 5; i++) boards += `M${f(cx + i * rx * 0.2)} ${f(fy + 3)}L${f(cx + i * rx * 0.28)} ${f(cy + ry + 20)}`;
    g += `<path d="${boards}" stroke="#7a4a1c" stroke-opacity="0.35" stroke-width="1.4" fill="none"/>`;
    const s = rx / 90;
    g += props[kind](r.c, s, fy, sd);
    // Tối dần ở mép phòng để tạo khối.
    g += `<path d="${blobPath(cx, cy, rx, ry, sd, 0.05)}" fill="none" stroke="#5a3414" stroke-width="14" opacity="0.28" filter="url(#mid)"/>`;
    g += `</g>`;
  });
  return g;
}

export function mapSvg() {
  const { x, y, w, h } = MAP_BOX;
  const defs = [
    lg('sky', 0, -150, 0, 330, [[0, '#7ec6e6'], [0.45, '#a9dcee'], [1, '#f6f2d6']]),
    rg('sun', 1180, 70, 150, [[0, '#fffbe0', 0.95], [0.4, '#fff4c0', 0.4], [1, '#fff4c0', 0]]),
    lg('h1', 0, 80, 0, 340, [[0, '#d6ebc0'], [1, '#b6d69a']]),
    lg('h2', 0, 140, 0, 340, [[0, '#b9dea0'], [1, '#98c67e']]),
    lg('h3', 0, 190, 0, 340, [[0, '#9ed282'], [1, '#7ab25e']]),
    lg('hShade', 0, 160, 0, 340, [[0, '#2f5a1c', 0], [1, '#2f5a1c', 0.55]]),
    lg('soil', 0, 272, 0, 1050, [[0, '#8f5a26'], [0.35, '#6a3c18'], [1, '#2a1409']]),
    lg('tun', 0, 250, 0, 780, [[0, '#f2d49c'], [1, '#d09a58']]),
    lg('floor', 0, 300, 0, 800, [[0, '#c98a48'], [1, '#a2682c']]),
    lg('trunkA', 30, 0, 280, 0, [[0, '#f2e4c0'], [0.55, '#d6c298'], [1, '#a8946a']]),
    lg('trunkB', 250, 0, 490, 0, [[0, '#f4e8c6'], [0.55, '#d8c69c'], [1, '#aa966c']]),
    lg('trunkC', 1450, 0, 1510, 0, [[0, '#a88458'], [1, '#5a4228']]),
    lg('stump', 750, 0, 810, 0, [[0, '#d8ccb6'], [1, '#8f8068']]),
    rg('lampGlow', 0, 0, 1, [[0, '#ffe6a0', 0.5], [1, '#ffe6a0', 0]]).replace('gradientUnits="userSpaceOnUse" cx="0" cy="0" r="1"', 'gradientUnits="objectBoundingBox" cx="0.5" cy="0.5" r="0.5"'),
    blurDefs('cloudBlur', 5), blurDefs('aoBlur', 14), blurDefs('mid', 6), blurDefs('thin', 1.4),
    grainDefs('grain', 0.75, 0.2, 11),
    `<clipPath id="soilClip"><path d="${smooth(Array.from({ length: 93 }, (_, i) => [-300 + i * 24, surfaceY(-300 + i * 24)]), false, 0.5)} L1900 1050 L-300 1050 Z"/></clipPath>`,
    `<clipPath id="t1c"><rect x="-300" y="-150" width="2200" height="1200"/></clipPath>`,
    `<clipPath id="t2c"><rect x="-300" y="-150" width="2200" height="1200"/></clipPath>`,
  ].join('');
  let body = '';
  body += sky() + hills() + backScenery();
  body += soil();
  body += bigTrees() + stump();
  body += tunnelsLayer() + ladders() + rooms();
  body += surfaceGrass() + hangingRoots();
  // Tối dần theo độ sâu và hạt giấy.
  body += `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="url(#depth)"/>`;
  body += `<rect x="${x}" y="${y}" width="${w}" height="${h}" filter="url(#grain)" opacity="0.55"/>`;
  const extra = lg('depth', 0, 400, 0, 1050, [[0, '#000', 0], [1, '#0a0402', 0.38]]);
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="${x} ${y} ${w} ${h}"><defs>${defs}${extra}</defs>${body}</svg>`;
}
