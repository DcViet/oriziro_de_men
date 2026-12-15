// Vật cản, hạt sương. Tất cả đứng trên đường nền y = H - 14 (chừa chỗ cho viền).
import { OUT, lg, rg, smooth, tube, svg, sample, rng } from './lib.mjs';

const f = (n) => Math.round(n * 10) / 10;

// ------------------------------------------------------------ Đá
export function rock() {
  const W = 260, H = 214, gy = 200;
  const body = smooth([[14, gy], [8, 154], [28, 104], [68, 62], [128, 38], [190, 54], [228, 98], [248, 152], [246, gy]], true, 0.42);
  const defs = [
    lg('rk', 0, 36, 0, gy, [[0, '#ddd3bf'], [0.35, '#a99f8d'], [0.75, '#6d665b'], [1, '#403a33']]),
    lg('moss', 0, 40, 0, 110, [[0, '#9ccf5a'], [1, '#4a8a2c']]),
    `<clipPath id="rkc"><path d="${body}"/></clipPath>`,
  ].join('');
  let g = '';
  g += `<path d="${body}" fill="${OUT}" stroke="${OUT}" stroke-width="8" stroke-linejoin="round"/>`;
  g += `<path d="${body}" fill="url(#rk)"/>`;
  g += `<g clip-path="url(#rkc)">`;
  g += `<path d="M20 120 L70 68 L130 42 L118 96 L62 126 Z" fill="#fff4dc" opacity="0.38"/>`;
  g += `<path d="M190 54 L228 98 L248 152 L246 ${gy} L196 ${gy} L208 124 Z" fill="#1f1a16" opacity="0.36"/>`;
  g += `<path d="M62 126 L118 96 L130 150 L96 ${gy} L40 ${gy} Z" fill="#fff4dc" opacity="0.1"/>`;
  g += `<path d="M118 96 L130 150 L158 ${gy}" fill="none" stroke="#2c2620" stroke-opacity="0.55" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>`;
  g += `<path d="M150 70 L162 104 L152 124" fill="none" stroke="#2c2620" stroke-opacity="0.5" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>`;
  g += `<path d="M44 150 L70 168 L66 186" fill="none" stroke="#2c2620" stroke-opacity="0.45" stroke-width="2.2" stroke-linecap="round"/>`;
  // Rêu bám ở đỉnh bên phải.
  const moss = smooth([[120, 40], [160, 40], [206, 62], [222, 90], [204, 84], [190, 100], [170, 82], [150, 92], [136, 74], [112, 70]]);
  g += `<path d="${moss}" fill="url(#moss)" stroke="#2f5a1c" stroke-width="2.4" stroke-linejoin="round"/>`;
  g += `<path d="M130 48 Q166 44 200 64" fill="none" stroke="#d6f08a" stroke-opacity="0.7" stroke-width="3" stroke-linecap="round"/>`;
  const R = rng(5);
  for (let i = 0; i < 26; i++) g += `<circle cx="${f(30 + R() * 200)}" cy="${f(70 + R() * 130)}" r="${f(1 + R() * 2.4)}" fill="#2c2620" opacity="${f(0.15 + R() * 0.2)}"/>`;
  g += `</g>`;
  return svg(W, H, defs, g);
}

// ------------------------------------------------------------ Gai
export function thorn() {
  const W = 380, H = 190, gy = 176;
  const defs = [
    lg('bl', 0, 20, 0, gy, [[0, '#a9d060'], [0.35, '#4e8f33'], [1, '#1f4a22']]),
    lg('bl2', 0, 20, 0, gy, [[0, '#8dbd4a'], [0.4, '#3d7a2a'], [1, '#183b1c']]),
  ].join('');
  let g = '';
  const R = rng(9);
  const blades = [
    [58, 92, -16], [112, 128, -8], [170, 150, 2], [226, 134, 10], [282, 104, 16], [326, 76, 20],
    [86, 70, -22], [140, 96, -10], [200, 112, 6], [254, 90, 12], [304, 62, 22],
  ];
  blades.forEach(([bx, h, lean], i) => {
    const grad = i < 6 ? 'url(#bl)' : 'url(#bl2)';
    const tipx = bx + lean * 1.6, tipy = gy - h;
    const d = `M${bx - 15} ${gy + 2} C${bx - 12} ${gy - h * 0.45} ${tipx - 6} ${gy - h * 0.82} ${tipx} ${tipy} C${tipx + 8} ${gy - h * 0.7} ${bx + 14} ${gy - h * 0.38} ${bx + 15} ${gy + 2} Z`;
    g += `<path d="${d}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
    g += `<path d="${d}" fill="${grad}"/>`;
    g += `<path d="M${bx - 8} ${gy - 4} C${bx - 8} ${gy - h * 0.45} ${tipx - 4} ${gy - h * 0.8} ${tipx - 1} ${tipy + 8}" fill="none" stroke="#e8f6a0" stroke-opacity="0.55" stroke-width="2.6" stroke-linecap="round"/>`;
    g += `<path d="M${tipx} ${tipy} L${tipx + 2} ${tipy + 16}" stroke="#7a2e1a" stroke-width="3.4" stroke-linecap="round"/>`;
    // Gai nhỏ hai bên thân.
    for (let k = 1; k <= 3; k++) {
      const t = k / 4, side = k % 2 ? -1 : 1;
      const px = bx + lean * 1.6 * t * t + side * (12 - 7 * t), py = gy - h * t;
      g += `<path d="M${f(px)} ${f(py)} l${side * 12} -9 l-1 12 Z" fill="#6b3a1c" stroke="${OUT}" stroke-width="1.6" stroke-linejoin="round"/>`;
    }
  });
  // Đám cỏ khô và quả mọng đỏ ở chân.
  g += `<path d="M20 ${gy + 4} Q180 ${gy - 14} 340 ${gy + 4} L340 ${gy + 8} L20 ${gy + 8} Z" fill="#2a4a1c" stroke="${OUT}" stroke-width="3" stroke-linejoin="round"/>`;
  [[96, gy - 12], [158, gy - 18], [236, gy - 16], [292, gy - 10]].forEach(([x, y]) => {
    g += `<circle cx="${x}" cy="${y}" r="7" fill="${OUT}"/><circle cx="${x}" cy="${y}" r="5.4" fill="#d6402a"/><circle cx="${x - 1.8}" cy="${y - 2}" r="1.8" fill="#ffd0b8"/>`;
  });
  return svg(W, H, defs, g);
}

// ------------------------------------------------------------ Vũng nước
export function puddle() {
  const W = 580, H = 130;
  const defs = [
    lg('mud', 0, 40, 0, 120, [[0, '#8a5a30'], [1, '#4a2c14']]),
    lg('wat', 0, 52, 0, 108, [[0, '#cdeefa'], [0.35, '#7cc0e2'], [1, '#2f6f96']]),
    `<clipPath id="wc"><ellipse cx="290" cy="76" rx="252" ry="32"/></clipPath>`,
  ].join('');
  let g = '';
  g += `<ellipse cx="290" cy="84" rx="280" ry="40" fill="#1c0e05" opacity="0.28"/>`;
  g += `<ellipse cx="290" cy="76" rx="278" ry="42" fill="${OUT}"/>`;
  g += `<ellipse cx="290" cy="74" rx="272" ry="38" fill="url(#mud)"/>`;
  g += `<ellipse cx="290" cy="70" rx="262" ry="30" fill="#b98a58" opacity="0.5"/>`;
  g += `<ellipse cx="290" cy="76" rx="254" ry="33" fill="${OUT}" opacity="0.85"/>`;
  g += `<ellipse cx="290" cy="76" rx="252" ry="32" fill="url(#wat)"/>`;
  g += `<g clip-path="url(#wc)">`;
  g += `<path d="M60 64 Q150 54 240 62 Q150 70 60 64 Z" fill="#fff" opacity="0.65"/>`;
  g += `<path d="M300 58 Q400 50 500 60 Q400 66 300 58 Z" fill="#fff" opacity="0.5"/>`;
  g += `<path d="M120 86 Q200 80 280 88" fill="none" stroke="#fff" stroke-opacity="0.4" stroke-width="2.6" stroke-linecap="round"/>`;
  g += `<ellipse cx="290" cy="76" rx="252" ry="32" fill="none" stroke="#143a52" stroke-opacity="0.5" stroke-width="7"/>`;
  [[360, 78, 40, 9], [180, 74, 26, 6], [440, 82, 22, 5]].forEach(([x, y, rx, ry]) => {
    g += `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}" fill="none" stroke="#fff" stroke-opacity="0.6" stroke-width="2"/>`;
    g += `<ellipse cx="${x}" cy="${y}" rx="${rx * 0.55}" ry="${ry * 0.55}" fill="none" stroke="#fff" stroke-opacity="0.45" stroke-width="1.6"/>`;
  });
  g += `</g>`;
  const R = rng(21);
  for (let i = 0; i < 16; i++) {
    const a = R() * Math.PI * 2, x = 290 + Math.cos(a) * 268, y = 74 + Math.sin(a) * 36;
    const r = 4 + R() * 7;
    g += `<ellipse cx="${f(x)}" cy="${f(y)}" rx="${f(r * 1.3)}" ry="${f(r)}" fill="${OUT}"/><ellipse cx="${f(x - 1)}" cy="${f(y - 1.4)}" rx="${f(r * 1.05)}" ry="${f(r * 0.78)}" fill="#a39a8a"/>`;
  }
  return svg(W, H, defs, g);
}

// ------------------------------------------------------------ Chuồn chuồn
export function dragonfly(flap = 0) {
  const W = 360, H = 210;
  const defs = [
    lg('dtail', 0, 90, 0, 120, [[0, '#ff8a6a'], [0.5, '#d93a2e'], [1, '#7a1a14']]),
    lg('dthx', 0, 80, 0, 120, [[0, '#4fd0c8'], [1, '#17706a']]),
    rg('deye', 252, 96, 20, [[0, '#9cf0e8'], [0.5, '#2aa7a0'], [1, '#0f4a48']], 246, 90),
    lg('dwing', 0, 20, 0, 180, [[0, '#ffffff', 0.7], [1, '#a8e2f2', 0.42]]),
  ].join('');
  const wing = (pts, rot, ox, oy) => {
    const d = smooth(pts, true, 0.45);
    let w = `<g transform="rotate(${rot} ${ox} ${oy})">`;
    w += `<path d="${d}" fill="url(#dwing)" stroke="${OUT}" stroke-opacity="0.8" stroke-width="2.4" stroke-linejoin="round"/>`;
    for (let i = 0; i < 7; i++) {
      const t = (i + 1) / 8;
      const [bx, by] = pts[0];
      const tx = pts[2][0] + (pts[3][0] - pts[2][0]) * t, ty = pts[2][1] + (pts[3][1] - pts[2][1]) * t;
      w += `<path d="M${bx} ${by} L${f(tx)} ${f(ty)}" stroke="#2b5a6a" stroke-opacity="0.45" stroke-width="1.3" fill="none"/>`;
    }
    for (let i = 1; i < 5; i++) {
      const t = i / 5, ax = pts[0][0] + (pts[2][0] - pts[0][0]) * t, ay = pts[0][1] + (pts[2][1] - pts[0][1]) * t;
      const bx2 = pts[0][0] + (pts[4][0] - pts[0][0]) * t, by2 = pts[0][1] + (pts[4][1] - pts[0][1]) * t;
      w += `<path d="M${f(ax)} ${f(ay)} L${f(bx2)} ${f(by2)}" stroke="#2b5a6a" stroke-opacity="0.3" stroke-width="1" fill="none"/>`;
    }
    w += `<path d="M${pts[0][0]} ${pts[0][1]} L${pts[2][0]} ${pts[2][1]}" stroke="#2b1608" stroke-opacity="0.75" stroke-width="2.2"/>`;
    return w + `</g>`;
  };
  let g = '';
  // Cánh sau (xa) rồi thân rồi cánh trước.
  g += wing([[204, 100], [160, 150], [100, 178], [60, 170], [110, 138], [170, 116]], flap * 0.6, 204, 100);
  g += wing([[208, 92], [164, 48], [100, 24], [58, 34], [110, 66], [170, 84]], -flap * 0.6, 208, 92);
  g += tube([[34, 108], [84, 106], [140, 104], [196, 100]], [3.4, 5.2, 6.8, 9], { fill: 'url(#dtail)', hi: '#ffc8b0', ow: 2.6 });
  for (let i = 0; i < 7; i++) {
    const x = 52 + i * 21;
    g += `<path d="M${x} ${f(98 + (x - 52) * -0.03)} q-3 11 0 20" fill="none" stroke="#2b1608" stroke-opacity="0.55" stroke-width="3"/>`;
  }
  g += tube([[184, 98], [212, 96], [238, 94]], [15, 17, 14], { fill: 'url(#dthx)', hi: '#c8fff6', ow: 3 });
  // Chân.
  [[206, 112, 214, 132, 204, 144], [220, 112, 232, 134, 226, 148]].forEach(([a, b, c, d2, e, h]) => {
    g += `<path d="M${a} ${b} L${c} ${d2} L${e} ${h}" fill="none" stroke="${OUT}" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/>`;
  });
  // Đầu với đôi mắt kép to.
  g += `<circle cx="254" cy="96" r="22" fill="${OUT}"/><circle cx="254" cy="96" r="19.4" fill="url(#deye)"/>`;
  g += `<circle cx="262" cy="90" r="6" fill="#fff" opacity="0.85"/><circle cx="246" cy="104" r="2.4" fill="#fff" opacity="0.6"/>`;
  g += `<circle cx="272" cy="104" r="7" fill="${OUT}"/><circle cx="272" cy="104" r="5" fill="#2aa7a0"/>`;
  return svg(W, H, defs, g);
}

// ------------------------------------------------------------ Mạng nhện + nhện
export function web() {
  const W = 260, H = 340;
  const cx = 130, cy = 188, R0 = 92;
  const defs = [
    rg('abd', 130, 202, 18, [[0, '#6a4a7a'], [0.5, '#2a1c34'], [1, '#0e0814']], 124, 196),
    lg('thr', 0, 0, 0, 120, [[0, '#ffffff', 0.9], [1, '#ffffff', 0.7]]),
  ].join('');
  let g = '';
  const rad = [];
  const N = 12;
  for (let i = 0; i < N; i++) {
    const a = (i / N) * Math.PI * 2 + 0.12;
    rad.push([Math.cos(a), Math.sin(a)]);
  }
  const line = (d, w, c, o) => `<path d="${d}" fill="none" stroke="${c}" stroke-opacity="${o}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
  let strands = '';
  for (let i = 0; i < N; i++) strands += `M${cx} ${cy} L${f(cx + rad[i][0] * R0)} ${f(cy + rad[i][1] * R0)} `;
  const rings = [16, 30, 44, 58, 72, 86];
  rings.forEach((r) => {
    for (let i = 0; i < N; i++) {
      const a = rad[i], b = rad[(i + 1) % N];
      const mx = (a[0] + b[0]) / 2, my = (a[1] + b[1]) / 2, ml = Math.hypot(mx, my);
      const qx = (mx / ml) * r * 0.93, qy = (my / ml) * r * 0.93;
      strands += `M${f(cx + a[0] * r)} ${f(cy + a[1] * r)} Q${f(cx + qx)} ${f(cy + qy)} ${f(cx + b[0] * r)} ${f(cy + b[1] * r)} `;
    }
  });
  g += line(`M130 -6 L130 ${cy - R0}`, 5, '#2b1608', 0.35) + line(`M130 -6 L130 ${cy - R0}`, 2.4, '#fff', 0.95);
  g += line(strands, 4.2, '#2b1608', 0.3);
  g += line(strands, 1.8, '#fff', 0.92);
  // Giọt sương đọng trên tơ.
  const R = rng(14);
  rings.slice(1).forEach((r, k) => {
    for (let i = 0; i < N; i += 2) {
      if (R() < 0.45) continue;
      const a = rad[(i + k) % N], dx = cx + a[0] * r * 0.97, dy = cy + a[1] * r * 0.97;
      g += `<circle cx="${f(dx)}" cy="${f(dy)}" r="3.6" fill="#bfe8f8" stroke="${OUT}" stroke-width="1"/><circle cx="${f(dx - 1)}" cy="${f(dy - 1.2)}" r="1.1" fill="#fff"/>`;
    }
  });
  // Chú nhện ở giữa mạng.
  const legs = [
    [[-9, 182], [-36, 160], [-60, 170]], [[-10, 188], [-42, 184], [-64, 202]], [[-10, 194], [-38, 208], [-54, 232]], [[-8, 199], [-28, 226], [-36, 252]],
  ];
  legs.forEach((L) => {
    [1, -1].forEach((s) => {
      const pts = L.map(([x, y]) => [cx + s * -x, y]);
      g += tube([[cx + s * 6, pts[0][1]], ...pts.slice(0)], [3.2, 2.6, 2, 1.4], { fill: '#1c1424', ow: 1.6, hi: '#6a5a7a', hiOpacity: 0.3 });
    });
  });
  g += `<ellipse cx="${cx}" cy="204" rx="19" ry="23" fill="${OUT}"/><ellipse cx="${cx}" cy="204" rx="16.6" ry="20.6" fill="url(#abd)"/>`;
  g += `<path d="M${cx - 6} 196 L${cx + 6} 196 L${cx} 204 L${cx + 6} 212 L${cx - 6} 212 L${cx} 204 Z" fill="#d93a2e" opacity="0.9"/>`;
  g += `<circle cx="${cx}" cy="178" r="12" fill="${OUT}"/><circle cx="${cx}" cy="178" r="9.8" fill="#34264a"/>`;
  g += `<circle cx="${cx - 3.6}" cy="175" r="2.4" fill="#ff5a4a"/><circle cx="${cx + 3.6}" cy="175" r="2.4" fill="#ff5a4a"/><circle cx="${cx - 3.6}" cy="174.2" r="0.9" fill="#fff"/><circle cx="${cx + 3.6}" cy="174.2" r="0.9" fill="#fff"/>`;
  return svg(W, H, defs, g);
}

// ------------------------------------------------------------ Hạt sương
export function dew() {
  const W = 84, H = 104;
  const body = 'M42 8 C42 8 12 46 12 68 C12 86 26 96 42 96 C58 96 72 86 72 68 C72 46 42 8 42 8 Z';
  const defs = [
    rg('dw', 34, 70, 44, [[0, '#f4fdff'], [0.35, '#a8e4f8'], [0.8, '#4fa8d0'], [1, '#2a6e96']], 30, 62),
  ].join('');
  let g = '';
  g += `<path d="${body}" fill="${OUT}" stroke="${OUT}" stroke-width="7" stroke-linejoin="round"/>`;
  g += `<path d="${body}" fill="url(#dw)"/>`;
  g += `<path d="M24 62 C22 74 28 84 38 88" fill="none" stroke="#fff" stroke-opacity="0.85" stroke-width="5" stroke-linecap="round"/>`;
  g += `<ellipse cx="32" cy="52" rx="5" ry="9" fill="#fff" opacity="0.9" transform="rotate(14 32 52)"/>`;
  g += `<path d="M52 88 C62 84 68 76 68 66" fill="none" stroke="#d6f6ff" stroke-opacity="0.7" stroke-width="3" stroke-linecap="round"/>`;
  return svg(W, H, defs, g);
}
