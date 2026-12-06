'use strict';
// 像素羊皮纸 SVG 生成器 · 组件库
const { P, R, pr, box, text, grainDef, fiberDef, stain, icon } = require('./lib');

const BTN = {
  slate: { fill: P.paperMid, line: P.ink3, hi: P.paperHi, lo: P.paperLo, fg: P.ink2 },
  gold: { fill: P.gold, line: P.goldD, hi: P.goldL, lo: P.goldD, fg: P.ink },
  jade: { fill: P.jade, line: P.jadeD, hi: P.jadeL, lo: P.jadeD, fg: P.paperHi },
  cin: { fill: P.cin, line: P.cinD, hi: P.cinL, lo: P.cinD, fg: P.paperHi },
  ghost: { fill: P.paperHi, line: P.ink4, hi: P.paperHi, lo: P.paperMid, fg: P.ink3 },
};

function defs() {
  return '<defs>' +
    grainDef('grainA', 11, [P.paperMid, P.paperLo], 0.03, 0.55) +
    grainDef('grainB', 23, [P.paperLo, P.paperDeep], 0.016, 0.5) +
    fiberDef('fiberA', 29, P.paperLo, 12, 0.28) +
    fiberDef('fiberB', 31, P.paperHi, 8, 0.3) +
    grainDef('grainC', 37, ['#31452F', '#3B5138', '#223026'], 0.12) +
    grainDef('grainD', 53, ['#231A11', '#2C2116', '#1A130C'], 0.12) +
    grainDef('grainE', 61, ['#223030', '#1E2A2A', '#263434'], 0.1) +
    '</defs>';
}

// 做旧暗角：沿边缘的阶梯加深带
function ageEdges(x, y, w, h, bands) {
  const b = bands || [[0, 8, 0.2], [8, 8, 0.12], [16, 8, 0.07], [24, 6, 0.04]];
  let s = '';
  for (const [off, t, a] of b) {
    s += `<g fill="${P.edge}" fill-opacity="${a}">`;
    s += R(x, y + off, w, t) + R(x, y + h - off - t, w, t);
    s += R(x + off, y + off + t, t, h - (off + t) * 2) + R(x + w - off - t, y + off + t, t, h - (off + t) * 2);
    s += '</g>';
  }
  return s;
}

// 纸张底纹：纸纹 + 纤维
function paperTex(x, y, w, h) {
  return R(x, y, w, h, 'url(#grainA)') + R(x, y, w, h, 'url(#fiberA)') + R(x, y, w, h, 'url(#fiberB)');
}

// 边缘做旧碎点：打破暗角带的规整感
function edgeSpecks(x, y, w, h, seed, count) {
  const { rng } = require('./lib');
  const r = rng(seed || 5);
  let s = `<g fill="${P.edgeDeep}" fill-opacity="0.2">`;
  for (let i = 0; i < (count || 26); i++) {
    const side = Math.floor(r() * 4);
    const t = Math.floor(r() * 7) * 2;
    const len = 4 + Math.floor(r() * 4) * 2;
    if (side === 0) s += R(x + r() * (w - len), y + t, len, 2, P.edgeDeep);
    else if (side === 1) s += R(x + r() * (w - len), y + h - t - 2, len, 2, P.edgeDeep);
    else if (side === 2) s += R(x + t, y + r() * (h - len), 2, len, P.edgeDeep);
    else s += R(x + w - t - 2, y + r() * (h - len), 2, len, P.edgeDeep);
  }
  return s + '</g>';
}

function svg(w, h, body) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}" shape-rendering="crispEdges">` +
    defs() + body + '</svg>';
}

// 横向轴杆：木杆 + 两端金轴头
function roller(x, y, w, h) {
  let s = '';
  s += R(x - 16, y + h / 2 - 4, 6, 8, P.woodD);
  s += R(x + w + 10, y + h / 2 - 4, 6, 8, P.woodD);
  s += box(x - 10, y - 4, 14, h + 8, { fill: P.gold, line: P.goldD, hi: P.goldL, lo: P.goldD, c: 2 });
  s += box(x + w - 4, y - 4, 14, h + 8, { fill: P.gold, line: P.goldD, hi: P.goldL, lo: P.goldD, c: 2 });
  s += box(x, y, w, h, { fill: P.wood, line: P.woodD, hi: P.woodL, lo: P.woodD, c: 2 });
  for (let i = 0; i < w; i += 48) s += R(x + i + 20, y + 2, 2, h - 4, P.woodD);
  return s;
}

// 卷轴大面板：上下轴杆 + 羊皮纸主体 + 内框线 + 污渍
function scrollPanel(x, y, w, h, o) {
  o = o || {};
  const body = box(x, y, w, h, { fill: o.fill || P.paper, line: P.ink2, hi: P.paperHi, lo: P.paperLo, c: 4 });
  let s = body;
  s += paperTex(x + 2, y + 2, w - 4, h - 4);
  s += ageEdges(x + 2, y + 2, w - 4, h - 4);
  s += edgeSpecks(x + 2, y + 2, w - 4, h - 4, Math.round(x * 7 + y * 13) + 5, 26);
  // 内框线
  const m = 10;
  s += R(x + m, y + m + 6, w - m * 2, 2, P.ink4);
  s += R(x + m, y + h - m - 8, w - m * 2, 2, P.ink4);
  s += R(x + m, y + m + 6, 2, h - m * 2 - 12, P.ink4);
  s += R(x + w - m - 2, y + m + 6, 2, h - m * 2 - 12, P.ink4);
  // 四角回纹
  const corners = [[x + m + 4, y + m + 10], [x + w - m - 12, y + m + 10], [x + m + 4, y + h - m - 16], [x + w - m - 12, y + h - m - 16]];
  for (const [cx, cy] of corners) {
    s += R(cx, cy, 8, 2, P.ink3) + R(cx, cy, 2, 8, P.ink3) + R(cx + 4, cy + 4, 4, 2, P.ink3) + R(cx + 4, cy + 4, 2, 4, P.ink3);
  }
  // 污渍：最多 1 处，低透明度，保持中心干净
  const st = (o.stains || []).slice(0, 1);
  for (const [sx, sy, rx, ry, seed] of st) s += stain(sx, sy, rx * 0.7, ry * 0.7, seed, P.paperDeep, 0.1);
  // 上下轴杆
  s += roller(x - 6, y - 8, w + 12, 14);
  s += roller(x - 6, y + h - 6, w + 12, 14);
  return s;
}

// 羊皮纸卡片：浅米色底 + 细双线边框 + 四角回纹
function card(x, y, w, h, o) {
  o = o || {};
  const fill = o.fill || P.paperHi, line = o.line || P.ink3;
  let s = `<path d="${pr(x, y, w, h, 2)}" fill="${line}"/>`;
  s += `<path d="${pr(x + 2, y + 2, w - 4, h - 4, 2)}" fill="${fill}"/>`;
  s += paperTex(x + 2, y + 2, w - 4, h - 4);
  s += ageEdges(x + 2, y + 2, w - 4, h - 4, [[0, 4, 0.1], [4, 4, 0.06]]);
  if (h >= 60) {
    const m = 6;
    s += R(x + m, y + m, w - m * 2, 2, P.ink5) + R(x + m, y + h - m - 2, w - m * 2, 2, P.ink5);
    s += R(x + m, y + m, 2, h - m * 2, P.ink5) + R(x + w - m - 2, y + m, 2, h - m * 2, P.ink5);
  }
  if (o.ornament && h >= 60) {
    const k = 10;
    s += R(x + k, y + k, 6, 2, P.ink4) + R(x + k, y + k, 2, 6, P.ink4);
    s += R(x + w - k - 6, y + k, 6, 2, P.ink4) + R(x + w - k - 2, y + k, 2, 6, P.ink4);
    s += R(x + k, y + h - k - 2, 6, 2, P.ink4) + R(x + k, y + h - k - 6, 2, 6, P.ink4);
    s += R(x + w - k - 6, y + h - k - 2, 6, 2, P.ink4) + R(x + w - k - 2, y + h - k - 6, 2, 6, P.ink4);
  }
  return s;
}

// 按钮：variant + state(normal/hover/pressed/disabled)
function button(x, y, w, h, label, o) {
  o = o || {};
  const v = BTN[o.variant || 'slate'];
  const state = o.state || 'normal';
  const size = o.size || 12;
  let s = '';
  if (state === 'disabled') {
    s += box(x, y, w, h, { fill: P.paperMid, line: P.ink5, c: 2, flat: true });
    s += text(x + w / 2, y + h / 2 + size * 0.36, label, { size, fill: P.ink5, anchor: 'middle' });
    return s;
  }
  if (state === 'hover') s += R(x - 2, y - 2, w + 4, h + 4, P.goldL);
  const fill = state === 'hover' ? (o.variant === 'slate' || !o.variant ? P.paperHi : v.hi) : v.fill;
  const pressed = state === 'pressed';
  s += box(x, y, w, h, { fill: pressed ? v.lo : fill, line: v.line, hi: pressed ? v.line : v.hi, lo: pressed ? v.hi : v.lo, c: 2 });
  const dy = pressed ? 1 : 0;
  s += text(x + w / 2 + dy, y + h / 2 + size * 0.36 + dy, label, { size, fill: v.fg, anchor: 'middle', weight: o.weight });
  return s;
}

// 资源 chip
function chip(x, y, label, ic, o) {
  o = o || {};
  const h = o.h || 20, w = o.w || (28 + label.length * 12);
  let s = box(x, y, w, h, { fill: P.paperHi, line: P.ink4, hi: P.paperHi, lo: P.paperMid, c: 2 });
  if (ic) s += icon(ic, x + 4, y + (h - 16) / 2, 2);
  s += text(x + (ic ? 24 : 8), y + h / 2 + 4, label, { size: o.size || 11, fill: o.fill || P.ink2 });
  return { svg: s, w };
}

// 进度条：凹槽 + 分段填充
const BAR_TONE = { [P.gold]: [P.goldL, P.goldD], [P.jade]: [P.jadeL, P.jadeD], [P.cin]: [P.cinL, P.cinD] };
function bar(x, y, w, h, ratio, o) {
  o = o || {};
  const fill = o.fill || P.gold;
  const tone = BAR_TONE[fill] || [P.goldL, P.goldD];
  let s = box(x, y, w, h, { fill: P.ink2, line: P.ink, hi: P.ink, lo: P.ink3, c: 2 });
  const fw = Math.max(0, Math.round((w - 8) * ratio / 2) * 2);
  if (fw > 0) {
    s += R(x + 4, y + 4, fw, h - 8, fill);
    s += R(x + 4, y + 4, fw, 2, o.hi || tone[0]);
    for (let i = 8; i < fw; i += 8) s += R(x + 4 + i, y + 4, 2, h - 8, o.lo || tone[1]);
  }
  return s;
}

// 页签行
function tabs(x, y, items, active, o) {
  o = o || {};
  const h = o.h || 26, gap = o.gap || 4;
  let cx = x, s = '';
  items.forEach((it, i) => {
    const w = o.w || (it.length * 13 + 22);
    s += button(cx, y, w, h, it, { variant: i === active ? 'gold' : 'ghost', size: o.size || 12, weight: i === active ? 'bold' : null });
    cx += w + gap;
  });
  return { svg: s, w: cx - x - gap };
}

// 提示框：墨底纸字
function tooltip(x, y, w, h, lines) {
  let s = box(x, y, w, h, { fill: P.ink2, line: P.ink, hi: P.ink3, lo: P.ink, c: 2 });
  lines.forEach((ln, i) => {
    s += text(x + 10, y + 20 + i * 16, ln, { size: 11, fill: i === 0 ? P.goldL : P.paperMid });
  });
  return s;
}

// 输入框：内凹
function input(x, y, w, h, value, o) {
  o = o || {};
  let s = box(x, y, w, h, { fill: P.paperHi, line: P.ink3, hi: P.paperLo, lo: P.paperHi, c: 2 });
  s += R(x + 2, y + 2, w - 4, 2, P.paperLo);
  if (value) s += text(x + 10, y + h / 2 + 5, value, { size: o.size || 12, fill: P.ink2 });
  return s;
}

// 标题两侧装饰：菱形 + 短横线
function flourish(cx, y, tw) {
  const a = P.ink4;
  const l = cx - tw / 2 - 10, r = cx + tw / 2 + 10;
  let s = '';
  s += R(l - 6, y - 6, 2, 2, a) + R(l - 4, y - 8, 2, 2, a) + R(l - 4, y - 4, 2, 2, a) + R(l - 2, y - 6, 2, 2, a);
  s += R(l - 22, y - 6, 14, 2, a);
  s += R(r + 4, y - 6, 2, 2, a) + R(r + 6, y - 8, 2, 2, a) + R(r + 6, y - 4, 2, 2, a) + R(r + 8, y - 6, 2, 2, a);
  s += R(r + 14, y - 6, 14, 2, a);
  return s;
}

// 标题：文字 + 两侧墨线（flourish 时改为居中 + 菱形装饰）
function heading(x, y, w, label, o) {
  o = o || {};
  const size = o.size || 13;
  const tw = label.length * (size + 1);
  const center = o.align === 'center' || o.flourish;
  const tx = center ? x + w / 2 : x;
  let s = text(tx, y, label, { size, fill: o.fill || P.ink, anchor: center ? 'middle' : null, weight: 'bold' });
  if (o.flourish) return s + flourish(x + w / 2, y, tw);
  if (o.rule !== false) {
    const lx = center ? x : x + tw + 10;
    const lw = center ? (w - tw) / 2 - 10 : w - tw - 10;
    if (lw > 8) {
      s += R(lx, y - 5, lw, 2, P.ink4);
      s += R(lx + lw - 4, y - 9, 4, 2, P.ink4);
    }
  }
  return s;
}

module.exports = { BTN, defs, svg, roller, scrollPanel, card, button, chip, bar, tabs, tooltip, input, heading, flourish, paperTex, ageEdges, edgeSpecks };
