'use strict';
// 标题界面预览：山水墨色背景 + 居中卷轴主卡（八卦印章 / 标题 / 开局参数 / 主按钮）
const { P, R, text, rng } = require('./lib');
const K = require('./kit');

// 阶梯圆盘
function disc(cx, cy, r, fill, extra) {
  let s = '';
  for (let y = -r; y <= r; y += 2) {
    const hw = Math.round(Math.sqrt(Math.max(0, r * r - y * y)) / 2) * 2;
    if (hw > 0) s += R(cx - hw, cy + y, hw * 2, 2, fill, extra);
  }
  return s;
}

// 八卦印章
function bagua(cx, cy, r) {
  let s = disc(cx, cy, r, P.goldD);
  s += disc(cx, cy, r - 4, P.gold);
  s += disc(cx, cy, r - 8, P.paperHi);
  s += disc(cx, cy, r - 12, P.ink4);
  s += disc(cx, cy, r - 14, P.paperHi);
  // 八卦爻
  const trigrams = [[1, 1, 1], [0, 1, 1], [1, 0, 1], [0, 0, 1], [1, 1, 0], [0, 1, 0], [1, 0, 0], [0, 0, 0]];
  const rr = r - 22;
  trigrams.forEach((tg, k) => {
    const ang = (k * Math.PI) / 4 - Math.PI / 2;
    const px = Math.round((cx + rr * Math.cos(ang)) / 2) * 2;
    const py = Math.round((cy + rr * Math.sin(ang)) / 2) * 2;
    for (let i = 0; i < 3; i++) {
      const off = (i - 1) * 4;
      const broken = tg[i] === 0;
      if (k % 4 === 0 || k % 4 === 2) {
        // 上下：横向爻
        const y = py + off;
        s += broken ? R(px - 6, y, 5, 2, P.ink) + R(px + 1, y, 5, 2, P.ink) : R(px - 6, y, 12, 2, P.ink);
      } else if (k % 4 === 1 || k % 4 === 3) {
        // 左右：纵向爻
        const x = px + off;
        s += broken ? R(x, py - 6, 2, 5, P.ink) + R(x, py + 1, 2, 5, P.ink) : R(x, py - 6, 2, 12, P.ink);
      } else {
        // 斜向：点阵爻
        const dx = Math.round(Math.cos(ang) * off), dy = Math.round(Math.sin(ang) * off);
        s += broken ? R(px + dx - 2, py + dy - 2, 2, 2, P.ink) + R(px + dx + 2, py + dy + 2, 2, 2, P.ink) : R(px + dx - 2, py + dy - 2, 4, 4, P.ink);
      }
    }
  });
  // 太极
  const cr = Math.round((r - 34) / 2) * 2;
  s += disc(cx, cy, cr + 2, P.ink3);
  s += disc(cx, cy, cr, P.ink);
  for (let y = -cr; y <= cr; y += 2) {
    const hw = Math.round(Math.sqrt(Math.max(0, cr * cr - y * y)) / 2) * 2;
    if (hw > 0) s += R(cx, cy + y, hw, 2, P.paperHi);
  }
  s += R(cx - 4, cy - Math.round(cr * 0.5), 4, 4, P.paperHi);
  s += R(cx + 2, cy + Math.round(cr * 0.5) - 2, 4, 4, P.ink);
  return s;
}

// 山水背景
function titleBg() {
  let s = R(0, 0, 1280, 720, '#1A2424');
  s += R(0, 0, 1280, 720, 'url(#grainE)');
  // 月与晕
  s += disc(1050, 140, 62, '#2A3836');
  s += disc(1050, 140, 50, '#384642');
  s += disc(1050, 140, 38, '#D8CDA6');
  s += disc(1050, 140, 34, '#E9E0BC');
  // 远中近三层山：平滑山脊 + 山脊亮边
  const layers = [{ base: 430, amp: 120, tone: '#2B3A39', rim: '#3A4C4A', seed: 3, f: 0.0042 },
    { base: 540, amp: 96, tone: '#223030', rim: '#2C3C3B', seed: 11, f: 0.0058 },
    { base: 640, amp: 70, tone: '#172020', rim: '#1F2B2B', seed: 23, f: 0.0085 }];
  for (const L of layers) {
    const r = rng(L.seed);
    const p1 = r() * 6, p2 = r() * 6, p3 = r() * 6;
    let prev = null;
    for (let x = 0; x < 1280; x += 4) {
      const k = 0.55 * Math.sin(x * L.f + p1) + 0.3 * Math.sin(x * L.f * 2.3 + p2) + 0.15 * Math.sin(x * L.f * 5.1 + p3);
      const y = L.base - Math.round((k * L.amp) / 4) * 4;
      s += R(x, y, 4, 720 - y, L.tone);
      s += R(x, y, 4, 4, L.rim);
      prev = y;
    }
    // 山间云雾
    const my = L.base + 30;
    s += `<g fill="#D8CDA6" fill-opacity="0.06">` + R(0, my, 1280, 12, '#D8CDA6') + R(160, my + 14, 820, 8, '#D8CDA6') + '</g>';
  }
  // 松影
  const pines = [[110, 610], [240, 640], [1080, 620], [1190, 650], [50, 660]];
  for (const [px, py] of pines) {
    s += R(px, py, 8, 60, '#0E1414');
    for (let i = 0; i < 5; i++) s += R(px - 20 + i * 3, py + i * 10, 48 - i * 6, 6, '#0E1414');
  }
  // 暗角
  s += K.ageEdges(0, 0, 1280, 720, [[0, 24, 0.3], [24, 24, 0.18], [48, 20, 0.1]]);
  return s;
}

function title() {
  let s = titleBg();
  const x = 330, y = 90, w = 620, h = 540;
  s += K.scrollPanel(x, y, w, h);
  const cx = x + 28, cw = w - 56;
  s += bagua(x + w / 2, y + 76, 46);
  s += K.heading(cx, y + 154, cw, '万古仙途 · 道统演化', { size: 22, flourish: true });
  s += text(x + w / 2, y + 176, '凡俗起微末 × 宗门模拟经营 × 天道卡牌羁绊 × 天骄修仙', { size: 12, fill: P.ink3, anchor: 'middle' });
  s += R(cx, y + 188, cw, 2, P.ink4);
  // 种子行
  s += text(cx, y + 224, '世界种子', { size: 13, fill: P.ink2 });
  s += K.input(cx + 84, y + 200, cw - 84 - 132, 38, '1024', { size: 13 });
  s += K.button(cx + cw - 124, y + 200, 124, 38, '随机生成', { variant: 'slate', size: 13 });
  // 地图尺寸
  s += text(cx, y + 268, '地图尺寸', { size: 13, fill: P.ink2 });
  ['512', '1024', '2048', '4096'].forEach((t, i) => {
    s += K.button(cx + 84 + i * ((cw - 84) / 4), y + 246, (cw - 84) / 4 - 6, 34, t, { variant: i === 1 ? 'gold' : 'ghost', size: 12, num: true });
  });
  // 邻近宗门
  s += text(cx, y + 310, '邻近宗门', { size: 13, fill: P.ink2 });
  ['0 个', '2 个', '3 个'].forEach((t, i) => {
    s += K.button(cx + 84 + i * ((cw - 84) / 3), y + 288, (cw - 84) / 3 - 6, 32, t, { variant: i === 1 ? 'gold' : 'ghost', size: 12 });
  });
  // 演化节奏
  s += text(cx, y + 350, '演化节奏', { size: 13, fill: P.ink2 });
  ['标准', '史诗'].forEach((t, i) => {
    s += K.button(cx + 84 + i * ((cw - 84) / 2), y + 328, (cw - 84) / 2 - 6, 32, t, { variant: i === 0 ? 'gold' : 'ghost', size: 12 });
  });
  // 主按钮
  s += K.button(cx, y + 372, cw, 38, '新建仙途', { variant: 'gold', size: 15, weight: 'bold' });
  s += K.button(cx, y + 418, cw / 2 - 4, 34, '读取存档', { variant: 'slate', size: 13 });
  s += K.button(cx + cw / 2 + 4, y + 418, cw / 2 - 4, 34, '编年史', { variant: 'slate', size: 13 });
  s += K.button(cx, y + 460, cw / 2 - 4, 32, '设置', { variant: 'ghost', size: 12 });
  s += K.button(cx + cw / 2 + 4, y + 460, cw / 2 - 4, 32, '退出', { variant: 'cin', size: 12 });
  s += text(x + w / 2, y + 510, 'v3.0 国风重构版', { size: 11, fill: P.ink4, anchor: 'middle' });
  return K.svg(1280, 720, s);
}

module.exports = { title, titleBg };
