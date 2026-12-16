// Làm sạch kênh alpha: bỏ các đốm bán trong suốt rời khỏi hình chính (bụi sót sau khi tách nền).
// Chỉ cắt alpha, không đổi màu điểm ảnh còn lại. Dùng chung cho các bộ ảnh họa sĩ giao.
const SOLID = 48; // alpha tối thiểu để coi là một phần của hình
const MIN_AREA = 400; // đảo nhỏ hơn mức này (điểm ảnh) bị coi là bụi
const KEEP_PAD = 3; // giữ viền mềm quanh phần đã giữ
const FLOOR = 10; // alpha dưới mức này về 0

export function clean(png) {
  const { width: w, height: h, data } = png;
  const mask = new Uint8Array(w * h);
  for (let i = 0; i < w * h; i++) mask[i] = data[i * 4 + 3] >= SOLID ? 1 : 0;
  const label = new Int32Array(w * h).fill(-1);
  const areas = [];
  const stack = [];
  for (let s = 0; s < w * h; s++) {
    if (!mask[s] || label[s] >= 0) continue;
    const id = areas.length;
    let area = 0;
    stack.push(s);
    label[s] = id;
    while (stack.length) {
      const p = stack.pop();
      area++;
      const x = p % w, y = (p / w) | 0;
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          const nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          const q = ny * w + nx;
          if (mask[q] && label[q] < 0) {
            label[q] = id;
            stack.push(q);
          }
        }
      }
    }
    areas.push(area);
  }
  // Phần giữ lại: các đảo đủ lớn, nở ra KEEP_PAD điểm ảnh.
  const keep = new Uint8Array(w * h);
  for (let p = 0; p < w * h; p++) if (label[p] >= 0 && areas[label[p]] >= MIN_AREA) keep[p] = 1;
  const near = new Uint8Array(w * h);
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (!keep[y * w + x]) continue;
      for (let dy = -KEEP_PAD; dy <= KEEP_PAD; dy++) {
        for (let dx = -KEEP_PAD; dx <= KEEP_PAD; dx++) {
          const nx = x + dx, ny = y + dy;
          if (nx >= 0 && ny >= 0 && nx < w && ny < h) near[ny * w + nx] = 1;
        }
      }
    }
  }
  let removed = 0;
  for (let p = 0; p < w * h; p++) {
    const a = data[p * 4 + 3];
    if (!near[p] || a < FLOOR) {
      if (a > 0) removed++;
      data[p * 4 + 3] = 0;
      data[p * 4] = data[p * 4 + 1] = data[p * 4 + 2] = 0;
    }
  }
  return removed;
}

