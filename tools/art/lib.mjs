// Thư viện vẽ SVG cho bộ tranh "Hơi Đất": gradient, đường cong mượt, ống cơ thể
// có viền và ánh sáng. Mọi hình đều có ánh sáng đến từ trên-trái.
import { Resvg } from '@resvg/resvg-js';
import fs from 'node:fs';
import path from 'node:path';

export const OUT = '#2b1608';

const f = (n) => (Math.round(n * 100) / 100).toString();

/** Hạt giống ngẫu nhiên lặp lại được. */
export function rng(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s + 0x6d2b79f5) >>> 0;
    let t = s;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** Gradient tuyến tính theo tọa độ tuyệt đối. stops: [[offset, color, opacity?], ...] */
export function lg(id, x1, y1, x2, y2, stops) {
  const s = stops
    .map(([o, c, a]) => `<stop offset="${o}" stop-color="${c}"${a !== undefined ? ` stop-opacity="${a}"` : ''}/>`)
    .join('');
  return `<linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}">${s}</linearGradient>`;
}

export function rg(id, cx, cy, r, stops, fx, fy) {
  const s = stops
    .map(([o, c, a]) => `<stop offset="${o}" stop-color="${c}"${a !== undefined ? ` stop-opacity="${a}"` : ''}/>`)
    .join('');
  const focus = fx !== undefined ? ` fx="${fx}" fy="${fy}"` : '';
  return `<radialGradient id="${id}" gradientUnits="userSpaceOnUse" cx="${cx}" cy="${cy}" r="${r}"${focus}>${s}</radialGradient>`;
}

/** Đường cong kín hoặc hở đi qua các điểm (Catmull-Rom đổi sang Bézier). */
export function smooth(pts, closed = true, tension = 0.5) {
  const n = pts.length;
  const P = (i) => (closed ? pts[(i + n) % n] : pts[Math.max(0, Math.min(n - 1, i))]);
  let d = `M${f(pts[0][0])} ${f(pts[0][1])}`;
  const last = closed ? n : n - 1;
  for (let i = 0; i < last; i++) {
    const p0 = P(i - 1), p1 = P(i), p2 = P(i + 1), p3 = P(i + 2);
    const c1 = [p1[0] + ((p2[0] - p0[0]) * tension) / 3 * 2 * 0.5 * 1, p1[1] + ((p2[1] - p0[1]) * tension) / 3 * 2 * 0.5 * 1];
    const c2 = [p2[0] - ((p3[0] - p1[0]) * tension) / 3 * 2 * 0.5 * 1, p2[1] - ((p3[1] - p1[1]) * tension) / 3 * 2 * 0.5 * 1];
    d += `C${f(c1[0])} ${f(c1[1])} ${f(c2[0])} ${f(c2[1])} ${f(p2[0])} ${f(p2[1])}`;
  }
  return d + (closed ? 'Z' : '');
}

/** Lấy mẫu dày dọc đường Catmull-Rom qua các điểm. */
export function sample(pts, per = 14) {
  const out = [];
  const n = pts.length;
  const P = (i) => pts[Math.max(0, Math.min(n - 1, i))];
  for (let i = 0; i < n - 1; i++) {
    const p0 = P(i - 1), p1 = P(i), p2 = P(i + 1), p3 = P(i + 2);
    for (let s = 0; s < per; s++) {
      const t = s / per, t2 = t * t, t3 = t2 * t;
      out.push([
        0.5 * (2 * p1[0] + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3),
        0.5 * (2 * p1[1] + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3),
      ]);
    }
  }
  out.push(pts[n - 1]);
  return out;
}

function radiusAt(radii, t) {
  const k = t * (radii.length - 1);
  const i = Math.min(Math.floor(k), radii.length - 2);
  const u = k - i;
  const e = u * u * (3 - 2 * u);
  return radii[i] * (1 - e) + radii[i + 1] * e;
}

/**
 * Ống cơ thể: chuỗi vòng tròn bán kính đổi dần dọc đường cong.
 * Ba lớp: viền, màu nền (có thể là gradient), vệt sáng lệch về phía nguồn sáng.
 * o: { fill, hi, hiOpacity, ow, light:[dx,dy] }
 */
export function tube(pts, radii, o) {
  const dense = sample(pts, 16);
  const N = dense.length;
  const ow = o.ow ?? 2.6;
  const [lx, ly] = o.light ?? [-0.3, -0.34];
  let a = '', b = '', c = '';
  dense.forEach(([x, y], i) => {
    const r = radiusAt(radii, i / (N - 1));
    a += `<circle cx="${f(x)}" cy="${f(y)}" r="${f(r + ow)}"/>`;
    b += `<circle cx="${f(x)}" cy="${f(y)}" r="${f(r)}"/>`;
    if (o.hi && r > 3) c += `<circle cx="${f(x + lx * r)}" cy="${f(y + ly * r)}" r="${f(r * 0.4)}"/>`;
  });
  return (
    `<g fill="${o.outline ?? OUT}">${a}</g>` +
    `<g fill="${o.fill}">${b}</g>` +
    (o.hi ? `<g fill="${o.hi}" opacity="${o.hiOpacity ?? 0.5}">${c}</g>` : '')
  );
}

/** Dựng SVG hoàn chỉnh. */
export function svg(w, h, defs, body, extra = '') {
  return `<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" ${extra}><defs>${defs}</defs>${body}</svg>`;
}

/** Hạt giấy mịn: nhiễu fractal chuyển thành lớp tối mờ. */
export function grainDefs(id, freq = 0.9, strength = 0.18, seed = 3) {
  return (
    `<filter id="${id}" x="0" y="0" width="100%" height="100%">` +
    `<feTurbulence type="fractalNoise" baseFrequency="${freq}" numOctaves="3" seed="${seed}" result="n"/>` +
    `<feColorMatrix in="n" type="matrix" values="0 0 0 0 0.16  0 0 0 0 0.09  0 0 0 0 0.03  0 0 0 ${strength * 2.4} ${-strength * 0.6}"/>` +
    `</filter>`
  );
}

export function blurDefs(id, sd) {
  return `<filter id="${id}" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="${sd}"/></filter>`;
}

const FONT = path.resolve(import.meta.dirname, '../../godot/ui/Exo2.ttf');

/** Vẽ SVG ra PNG nền trong suốt. */
export function renderPng(svgText, file, scale = 1) {
  const r = new Resvg(svgText, {
    fitTo: { mode: 'zoom', value: scale },
    font: { fontFiles: [FONT], loadSystemFonts: false, defaultFontFamily: 'Exo 2' },
    shapeRendering: 2,
    textRendering: 1,
  });
  const png = r.render().asPng();
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, png);
  return png.length;
}
