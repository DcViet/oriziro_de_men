// Dế Mèn và Chị Cốc. Nhìn nghiêng, quay mặt sang phải, ánh sáng từ trên-trái.
import { OUT, lg, rg, smooth, tube, svg, sample, rng } from './lib.mjs';

/** Chân phụ: [hông, gối, bàn chân] → ống thon, kèm mấy đốt bàn nhỏ ở cuối. */
function leg(p, r, fill, hi, tarsus = 20) {
  const [h, k, ft] = p;
  const out = tube([h, k, ft], r, { fill, hi, hiOpacity: 0.45, ow: 2.4 });
  const dx = Math.sign(ft[0] - k[0]) || 1;
  const t = tube([ft, [ft[0] + dx * tarsus * 0.55, ft[1] + 1], [ft[0] + dx * tarsus, ft[1] + 0.5]], [3.4, 2.8, 2], { fill, ow: 2 });
  return out + t;
}

const DEM_POSES = {
  runA: {
    hind: [[178, 174], [98, 130], [60, 250]],
    mid: [[246, 202], [250, 232], [228, 258]],
    front: [[296, 198], [322, 226], [346, 258]],
    farHind: [[172, 172], [112, 136], [98, 252]],
    farMid: [[238, 202], [224, 232], [250, 258]],
    farFront: [[288, 198], [304, 230], [310, 258]],
    tilt: 0, wing: 0, bodyY: 0,
  },
  runB: {
    hind: [[178, 174], [108, 122], [76, 232]],
    mid: [[246, 202], [266, 226], [262, 258]],
    front: [[296, 198], [308, 230], [296, 256]],
    farHind: [[172, 172], [94, 136], [52, 250]],
    farMid: [[238, 202], [238, 232], [214, 258]],
    farFront: [[288, 198], [326, 222], [352, 250]],
    tilt: 0, wing: 0, bodyY: -4,
  },
  jump: {
    hind: [[178, 174], [108, 154], [34, 200]],
    mid: [[246, 202], [274, 216], [296, 242]],
    front: [[296, 198], [332, 208], [366, 226]],
    farHind: [[172, 172], [112, 164], [46, 216]],
    farMid: [[238, 202], [262, 220], [276, 246]],
    farFront: [[288, 198], [320, 214], [346, 234]],
    tilt: -9, wing: -7, bodyY: 0,
  },
};

export function demen(poseName = 'runA') {
  const P = DEM_POSES[poseName];
  const W = 440, H = 280;
  const defs = [
    lg('body', 0, 118, 0, 208, [[0, '#c26e30'], [0.35, '#8a4418'], [0.75, '#52230a'], [1, '#33150a']]),
    lg('belly', 0, 176, 0, 208, [[0, '#e0a050', 0], [1, '#e0a050', 0.55]]),
    lg('wing', 0, 112, 0, 190, [[0, '#7a3a14'], [0.5, '#4a2008'], [1, '#2c1206']]),
    lg('wingHi', 20, 0, 250, 0, [[0, '#f2c27a', 0], [0.55, '#f2c27a', 0.55], [1, '#f2c27a', 0]]),
    lg('head', 0, 116, 0, 190, [[0, '#cf7a38'], [0.5, '#95491b'], [1, '#5a280d']]),
    lg('thigh', 0, 90, 0, 190, [[0, '#cf7a38'], [0.5, '#8d4418'], [1, '#4a1f08']]),
    lg('shin', 0, 120, 0, 260, [[0, '#a85a24'], [1, '#52230a']]),
    lg('small', 0, 190, 0, 262, [[0, '#8d4418'], [1, '#3d1a07']]),
    lg('far', 0, 130, 0, 262, [[0, '#6b3312'], [1, '#2c1206']]),
    rg('eye', 335, 144, 15, [[0, '#fff3cf'], [0.55, '#f2b64a'], [1, '#b8661c']], 331, 139),
    rg('iris', 337, 146, 9, [[0, '#a8501c'], [1, '#3a1606']]),
    `<clipPath id="bodyClip"><path d="${smooth([[52, 176], [70, 150], [118, 128], [180, 120], [238, 122], [286, 132], [318, 150], [322, 172], [296, 192], [250, 200], [190, 206], [120, 204], [78, 196]])}"/></clipPath>`,
    `<clipPath id="wingClip"><path d="${wingPath()}"/></clipPath>`,
  ].join('');

  const farCol = 'url(#far)';
  let g = '';
  // Chân xa: tối hơn, nằm sau thân.
  g += leg(P.farHind, [15, 11, 4], farCol, '#8a4a1c');
  g += leg(P.farMid, [8, 5.5, 3.5], farCol);
  g += leg(P.farFront, [8, 5.5, 3.5], farCol);
  // Thân và các đường đốt bụng.
  const bodyD = smooth([[52, 176], [70, 150], [118, 128], [180, 120], [238, 122], [286, 132], [318, 150], [322, 172], [296, 192], [250, 200], [190, 206], [120, 204], [78, 196]]);
  g += `<path d="${bodyD}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
  g += `<path d="${bodyD}" fill="url(#body)"/>`;
  g += `<g clip-path="url(#bodyClip)">`;
  g += `<path d="${bodyD}" fill="url(#belly)"/>`;
  for (let i = 0; i < 6; i++) {
    const x = 78 + i * 24;
    g += `<path d="M${x} 122 Q${x - 14} 166 ${x + 6} 210" fill="none" stroke="#2c1206" stroke-opacity="0.35" stroke-width="2.2"/>`;
    g += `<path d="M${x + 3} 124 Q${x - 10} 166 ${x + 9} 210" fill="none" stroke="#f0b868" stroke-opacity="0.22" stroke-width="1.4"/>`;
  }
  g += `<ellipse cx="200" cy="130" rx="90" ry="8" fill="#ffd89a" opacity="0.28"/>`;
  g += `</g>`;
  // Đuôi (cerci).
  g += tube([[56, 182], [34, 190], [14, 204]], [3.2, 2.4, 1.4], { fill: '#5a280d', ow: 1.6 });
  g += tube([[60, 176], [36, 176], [12, 184]], [3.2, 2.4, 1.4], { fill: '#6b3312', ow: 1.6 });
  // Cánh phủ lưng.
  g += `<g transform="rotate(${P.wing} 244 130)">`;
  g += `<path d="${wingPath()}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
  g += `<path d="${wingPath()}" fill="url(#wing)"/>`;
  g += `<g clip-path="url(#wingClip)">`;
  for (let i = 0; i < 9; i++) {
    const ex = 24 + i * 11, ey = 192 - Math.abs(4 - i) * 2;
    g += `<path d="M244 128 Q${(244 + ex) / 2} ${(128 + ey) / 2 - 12} ${ex} ${ey}" fill="none" stroke="#e0a050" stroke-opacity="0.32" stroke-width="1.4"/>`;
  }
  for (let i = 0; i < 6; i++) {
    const x = 70 + i * 28;
    g += `<path d="M${x} 118 Q${x - 16} 160 ${x - 40} 196" fill="none" stroke="#2c1206" stroke-opacity="0.35" stroke-width="1.2"/>`;
  }
  g += `<path d="M246 124 C190 112 120 120 62 150 L58 158 C122 134 190 128 246 134 Z" fill="url(#wingHi)"/>`;
  g += `</g></g>`;
  // Chân gần: giữa và trước.
  g += leg(P.mid, [9, 6, 4], 'url(#small)', '#d08a48');
  g += leg(P.front, [9, 6, 4], 'url(#small)', '#d08a48');
  // Mảnh giáp ngực sau đầu.
  const proD = smooth([[258, 126], [292, 122], [320, 138], [322, 164], [296, 176], [262, 172], [248, 150]]);
  g += `<path d="${proD}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
  g += `<path d="${proD}" fill="url(#head)"/>`;
  g += `<path d="M262 134 Q292 124 314 140" fill="none" stroke="#ffd89a" stroke-opacity="0.5" stroke-width="3" stroke-linecap="round"/>`;
  // Chân sau gần: đùi to, ống chân có gai.
  const [hh, hk, hf] = P.hind;
  g += tube([hh, [(hh[0] + hk[0]) / 2 - 4, (hh[1] + hk[1]) / 2 - 2], hk], [21, 19, 8], { fill: 'url(#thigh)', hi: '#ffd89a', hiOpacity: 0.5, ow: 2.8 });
  g += `<circle cx="${hk[0]}" cy="${hk[1]}" r="9" fill="#52230a" stroke="${OUT}" stroke-width="2.4"/>`;
  g += tube([hk, [(hk[0] + hf[0]) / 2 - 6, (hk[1] + hf[1]) / 2], hf], [7.4, 6, 4.4], { fill: 'url(#shin)', hi: '#e0a050', hiOpacity: 0.4, ow: 2.4 });
  // Gai trên ống chân.
  const spine = sample([hk, [(hk[0] + hf[0]) / 2 - 6, (hk[1] + hf[1]) / 2], hf], 8);
  for (let i = 8; i < spine.length - 6; i += 7) {
    const [sx, sy] = spine[i];
    g += `<path d="M${f2(sx - 5)} ${f2(sy)} l-9 4 l9 3 Z" fill="#2c1206" stroke="${OUT}" stroke-width="1" stroke-linejoin="round"/>`;
  }
  g += tube([hf, [hf[0] + 12, hf[1] + 1], [hf[0] + 24, hf[1] + 0.5]], [4, 3, 2], { fill: 'url(#small)', ow: 2 });
  // Đầu.
  const headD = smooth([[292, 152], [298, 128], [324, 116], [350, 124], [360, 150], [352, 176], [326, 190], [300, 176]]);
  g += `<path d="${headD}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
  g += `<path d="${headD}" fill="url(#head)"/>`;
  g += `<path d="M300 132 Q320 118 346 128" fill="none" stroke="#ffd89a" stroke-opacity="0.55" stroke-width="3.2" stroke-linecap="round"/>`;
  // Hàm.
  g += `<path d="M338 182 Q352 190 362 176 Q354 170 346 174 Z" fill="#33150a" stroke="${OUT}" stroke-width="2" stroke-linejoin="round"/>`;
  g += `<path d="M334 174 Q346 180 358 172" fill="none" stroke="#2c1206" stroke-width="2.4" stroke-linecap="round"/>`;
  // Mắt: to, long lanh, hơi tự phụ.
  g += `<ellipse cx="335" cy="145" rx="15" ry="16" fill="${OUT}"/>`;
  g += `<ellipse cx="335" cy="145" rx="13" ry="14" fill="url(#eye)"/>`;
  g += `<ellipse cx="337" cy="147" rx="8.2" ry="9.4" fill="url(#iris)"/>`;
  g += `<ellipse cx="338" cy="148" rx="4.6" ry="5.6" fill="#0a0503"/>`;
  g += `<circle cx="341" cy="142.5" r="3" fill="#fff"/><circle cx="333.4" cy="152" r="1.3" fill="#fff" opacity="0.8"/>`;
  g += `<path d="M320 134 Q336 126 352 138" fill="none" stroke="${OUT}" stroke-width="5" stroke-linecap="round"/>`;
  // Râu dài.
  g += `<path d="M338 122 C356 84 392 58 428 24" fill="none" stroke="${OUT}" stroke-width="5.6" stroke-linecap="round"/>`;
  g += `<path d="M338 122 C356 84 392 58 428 24" fill="none" stroke="#7a3a14" stroke-width="3" stroke-linecap="round"/>`;
  g += `<path d="M326 122 C336 74 366 36 396 10" fill="none" stroke="${OUT}" stroke-width="5.6" stroke-linecap="round"/>`;
  g += `<path d="M326 122 C336 74 366 36 396 10" fill="none" stroke="#7a3a14" stroke-width="3" stroke-linecap="round"/>`;

  const rot = P.tilt ? ` transform="rotate(${P.tilt} 200 180)"` : '';
  return svg(W + 40, H + 70, defs, `<g transform="translate(20 60)"><g transform="translate(0 ${P.bodyY})"><g${rot}>${g}</g></g></g>`);
}

const f2 = (n) => Math.round(n * 10) / 10;

function wingPath() {
  return smooth([[248, 126], [204, 114], [134, 120], [74, 144], [30, 180], [18, 194], [40, 192], [92, 184], [152, 170], [208, 152], [250, 140]]);
}

// ------------------------------------------------------------ Chị Cốc

export function cuoc(wingPose = 'down') {
  const W = 760, H = 470;
  const farRot = wingPose === 'up' ? -14 : 26;
  const defs = [
    lg('cbody', 0, 220, 0, 384, [[0, '#4a6396'], [0.3, '#26355a'], [0.7, '#141c33'], [1, '#0a0f1c']]),
    lg('cwing', 0, 230, 0, 392, [[0, '#3a4d7a'], [0.5, '#1c2744'], [1, '#0d1424']]),
    lg('cwingFar', 0, 20, 0, 250, [[0, '#26355a'], [1, '#0e1526']]),
    lg('cneck', 0, 100, 0, 270, [[0, '#4a6396'], [0.5, '#222f50'], [1, '#101728']]),
    lg('chead', 0, 80, 0, 130, [[0, '#4a6396'], [1, '#141c33']]),
    lg('cbeak', 0, 90, 0, 136, [[0, '#ffd66a'], [0.5, '#e8a72b'], [1, '#a8661a']]),
    lg('cfoot', 0, 436, 0, 460, [[0, '#f0a43a'], [1, '#b8661c']]),
    lg('cleg', 0, 380, 0, 446, [[0, '#3a2a22'], [1, '#17100c']]),
    rg('ciris', 515, 98, 10, [[0, '#ff7a5a'], [0.6, '#d93a2e'], [1, '#7a1410']], 512, 94),
    `<clipPath id="fwClip"><path d="${farWing()}"/></clipPath>`,
    `<clipPath id="cbodyClip"><path d="${bodyD()}"/></clipPath>`,
  ].join('');

  let g = '';
  // Cánh xa vỗ ở phía sau.
  g += `<g transform="rotate(${farRot} 312 242)">`;
  g += `<path d="${farWing()}" fill="${OUT}" stroke="${OUT}" stroke-width="7" stroke-linejoin="round"/>`;
  g += `<path d="${farWing()}" fill="url(#cwingFar)"/>`;
  g += `<g clip-path="url(#fwClip)">`;
  for (let i = 0; i < 9; i++) {
    const a = -Math.PI * 0.5 + 0.35 - i * 0.12;
    g += `<path d="M310 242 L${310 + Math.cos(a) * 260} ${242 + Math.sin(a) * 260}" stroke="#7d93c0" stroke-opacity="0.28" stroke-width="2"/>`;
  }
  g += `<path d="M300 236 C290 140 240 60 190 26" fill="none" stroke="#8fa6d4" stroke-opacity="0.35" stroke-width="5"/>`;
  g += `</g>`;
  g += `</g>`;
  // Đuôi, thân.
  g += `<path d="${bodyD()}" fill="${OUT}" stroke="${OUT}" stroke-width="7" stroke-linejoin="round"/>`;
  g += `<path d="${bodyD()}" fill="url(#cbody)"/>`;
  g += `<g clip-path="url(#cbodyClip)">`;
  const R = rng(11);
  for (let row = 0; row < 8; row++) {
    for (let col = 0; col < 14; col++) {
      const x = 40 + col * 27 + (row % 2) * 13, y = 232 + row * 19;
      g += `<path d="M${x} ${y} q8 -2 14 6 q-6 8 -14 -6z" fill="none" stroke="#7d93c0" stroke-opacity="${0.1 + R() * 0.16}" stroke-width="1.3"/>`;
    }
  }
  g += `<ellipse cx="240" cy="238" rx="130" ry="10" fill="#8fa6d4" opacity="0.28"/>`;
  g += `</g>`;
  // Chân và bàn chân màng.
  g += tube([[280, 366], [278, 404], [296, 440]], [13, 10, 7], { fill: 'url(#cleg)', ow: 2.6 });
  g += `<path d="M276 440 Q330 432 372 446 L364 456 Q330 450 304 458 L272 456 Z" fill="${OUT}" stroke="${OUT}" stroke-width="5" stroke-linejoin="round"/>`;
  g += `<path d="M278 442 Q330 435 368 447 L360 454 Q330 448 304 455 L276 453 Z" fill="url(#cfoot)"/>`;
  g += `<path d="M304 450 L330 441 M304 452 L350 448" stroke="#8a4a14" stroke-width="1.6" fill="none"/>`;
  // Cánh gần gập bên hông.
  g += `<path d="${nearWing()}" fill="${OUT}" stroke="${OUT}" stroke-width="7" stroke-linejoin="round"/>`;
  g += `<path d="${nearWing()}" fill="url(#cwing)"/>`;
  for (let i = 0; i < 13; i++) {
    const t = i / 12;
    const x = 332 - t * 280, y = 250 + t * 110 + Math.sin(t * 3) * 6;
    g += `<path d="M${x} ${y} q-22 12 -46 30 q18 -2 40 -12 Z" fill="#0d1424" fill-opacity="0.35" stroke="#5d7499" stroke-opacity="0.3" stroke-width="1.2"/>`;
  }
  g += `<path d="M330 252 C250 230 160 248 92 306 C150 270 240 250 330 262 Z" fill="#8fa6d4" opacity="0.38"/>`;
  // Cổ dài cong chữ S.
  g += tube([[352, 262], [404, 226], [430, 176], [452, 132], [486, 108]], [46, 38, 27, 22, 19], { fill: 'url(#cneck)', hi: '#7d93c0', hiOpacity: 0.4, ow: 3.2 });
  // Đầu.
  g += `<ellipse cx="508" cy="104" rx="38" ry="27" transform="rotate(-6 508 104)" fill="${OUT}"/>`;
  g += `<ellipse cx="508" cy="104" rx="35" ry="24" transform="rotate(-6 508 104)" fill="url(#chead)"/>`;
  g += `<path d="M482 90 Q506 76 534 88" fill="none" stroke="#9cb2de" stroke-opacity="0.5" stroke-width="3.4" stroke-linecap="round"/>`;
  // Túi cổ họng màu vàng cam và mỏ có móc.
  g += `<path d="M534 112 Q566 108 572 134 Q548 142 530 130 Z" fill="${OUT}" stroke="${OUT}" stroke-width="4" stroke-linejoin="round"/>`;
  g += `<path d="M535 113 Q564 110 568 132 Q548 138 532 128 Z" fill="#e8a72b"/>`;
  const beak = 'M530 92 C576 90 626 98 662 112 C676 118 678 130 670 134 C664 128 658 124 650 124 C610 125 568 124 530 122 Z';
  g += `<path d="${beak}" fill="${OUT}" stroke="${OUT}" stroke-width="6" stroke-linejoin="round"/>`;
  g += `<path d="${beak}" fill="url(#cbeak)"/>`;
  g += `<path d="M538 110 C590 110 636 114 664 124" fill="none" stroke="#7a4410" stroke-width="2.4" stroke-linecap="round"/>`;
  g += `<path d="M542 95 C590 94 634 101 664 114" fill="none" stroke="#fff0b0" stroke-opacity="0.6" stroke-width="2.6" stroke-linecap="round"/>`;
  // Mắt dữ.
  g += `<circle cx="516" cy="98" r="14" fill="${OUT}"/><circle cx="516" cy="98" r="11.4" fill="#f6e8b8"/>`;
  g += `<circle cx="518" cy="99" r="8.4" fill="url(#ciris)"/><circle cx="519" cy="99" r="4.3" fill="#080503"/>`;
  g += `<circle cx="521.5" cy="95" r="2.4" fill="#fff"/>`;
  g += `<path d="M498 86 Q516 78 534 90" fill="none" stroke="${OUT}" stroke-width="5.6" stroke-linecap="round"/>`;
  return svg(W + 60, H + 110, defs, `<g transform="translate(30 100)">${g}</g>`);
}

function bodyD() {
  return smooth([[22, 322], [74, 272], [160, 236], [250, 222], [336, 232], [384, 264], [392, 312], [352, 358], [272, 384], [170, 382], [90, 356], [44, 340]]);
}
function nearWing() {
  return smooth([[336, 252], [270, 232], [190, 244], [112, 286], [60, 346], [40, 394], [92, 382], [164, 354], [242, 332], [312, 302], [352, 276]]);
}
function farWing() {
  return smooth([[310, 240], [284, 130], [222, 40], [178, 20], [182, 70], [148, 50], [160, 110], [122, 104], [180, 190], [250, 244]]);
}
