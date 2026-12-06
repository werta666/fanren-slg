'use strict';
// 像素羊皮纸 SVG 生成器 · 核心工具
const P = {
  paper: '#DBC59A', paperHi: '#E9D8B2', paperMid: '#CDB68A', paperLo: '#B99F72', paperDeep: '#9C8156',
  edge: '#6A4F31', edgeDeep: '#4A3520',
  ink: '#2E1F12', ink2: '#4A3320', ink3: '#6B4E30', ink4: '#8C6E48', ink5: '#A88E66',
  cin: '#A33A2A', cinD: '#70211A', cinL: '#C6604B',
  gold: '#B98E45', goldD: '#7E5E26', goldL: '#D9B96E',
  jade: '#3E7355', jadeD: '#264C38', jadeL: '#73A78B',
  slate: '#6B5F4E', slateD: '#443B2F', slateL: '#8E826E',
  wood: '#4E3320', woodD: '#2C1B0F', woodL: '#6E4B2E',
  world: '#27352B', world2: '#2F4033', world3: '#3A4C3A', world4: '#46583F',
};
const FONT = "KaiTi, STKaiti, 'Kaiti SC', SimSun, 'Songti SC', serif";
const FONT_NUM = "SimSun, 'Songti SC', KaiTi, serif";

// 可复现随机数
function rng(seed) {
  let s = seed >>> 0;
  return function () {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

const n = (v) => Math.round(v);
const R = (x, y, w, h, f, extra) =>
  `<rect x="${n(x)}" y="${n(y)}" width="${n(w)}" height="${n(h)}" fill="${f}"${extra || ''}/>`;

// 阶梯圆角路径（像素圆角，c=2 单阶，c=4 双阶）
function pr(x, y, w, h, c) {
  x = n(x); y = n(y); w = n(w); h = n(h);
  if (c <= 2) {
    return `M${x + 2},${y}H${x + w - 2}V${y + 2}H${x + w}V${y + h - 2}H${x + w - 2}V${y + h}H${x + 2}V${y + h - 2}H${x}V${y + 2}H${x + 2}Z`;
  }
  return `M${x + 4},${y}H${x + w - 4}V${y + 2}H${x + w - 2}V${y + 4}H${x + w}V${y + h - 4}H${x + w - 2}V${y + h - 2}H${x + w - 4}V${y + h}H${x + 4}V${y + h - 2}H${x + 2}V${y + h - 4}H${x}V${y + 4}H${x + 2}V${y + 2}H${x + 4}Z`;
}

// 像素斜面盒：描边 + 填充 + 上左高光 + 下右暗边
function box(x, y, w, h, o) {
  o = o || {};
  const fill = o.fill || P.paper, line = o.line || P.ink2;
  const hi = o.hi || P.paperHi, lo = o.lo || P.paperLo, c = o.c || 2;
  let s = `<path d="${pr(x, y, w, h, c)}" fill="${line}"/>`;
  s += `<path d="${pr(x + 2, y + 2, w - 4, h - 4, c)}" fill="${fill}"/>`;
  if (o.flat) return s;
  s += R(x + 4, y + 2, w - 8, 2, hi);
  s += R(x + 2, y + 4, 2, h - 8, hi);
  s += R(x + 4, y + h - 4, w - 8, 2, lo);
  s += R(x + w - 4, y + 4, 2, h - 8, lo);
  return s;
}

function text(x, y, str, o) {
  o = o || {};
  const size = o.size || 12;
  const fam = (o.num || size <= 12) ? FONT_NUM : FONT;
  const anchor = o.anchor ? ` text-anchor="${o.anchor}"` : '';
  const weight = o.weight ? ` font-weight="${o.weight}"` : '';
  const ls = o.ls ? ` letter-spacing="${o.ls}"` : '';
  return `<text x="${n(x)}" y="${n(y)}" font-size="${size}" font-family="${fam}" fill="${o.fill || P.ink2}"${anchor}${weight}${ls}>${str}</text>`;
}

// 纸纹 pattern：稀疏 2px 色块
function grainDef(id, seed, tones, density, alpha) {
  const r = rng(seed);
  let s = `<pattern id="${id}" width="64" height="64" patternUnits="userSpaceOnUse">`;
  const count = Math.round(64 * 64 / 4 * (density || 0.1));
  const op = alpha ? ` fill-opacity="${alpha}"` : '';
  for (let i = 0; i < count; i++) {
    const x = Math.floor(r() * 32) * 2, y = Math.floor(r() * 32) * 2;
    const w = r() < 0.25 ? 4 : 2;
    s += R(x, y, w, 2, tones[Math.floor(r() * tones.length)], op);
  }
  return s + '</pattern>';
}

// 纸纤维 pattern：稀疏横向短纹
function fiberDef(id, seed, tone, count, alpha) {
  const r = rng(seed);
  let s = `<pattern id="${id}" width="96" height="96" patternUnits="userSpaceOnUse">`;
  for (let i = 0; i < (count || 14); i++) {
    const x = Math.floor(r() * 48) * 2, y = Math.floor(r() * 48) * 2;
    const w = 6 + Math.floor(r() * 5) * 2;
    s += R(x, y, w, 2, tone, ` fill-opacity="${alpha || 0.3}"`);
  }
  return s + '</pattern>';
}

// 污渍：阶梯椭圆叠加
function stain(cx, cy, rx, ry, seed, tone, alpha) {
  const r = rng(seed);
  let s = `<g fill="${tone}" fill-opacity="${alpha || 0.35}">`;
  for (let y = -ry; y <= ry; y += 2) {
    const k = 1 - (y / ry) * (y / ry);
    if (k <= 0) continue;
    const half = rx * Math.sqrt(k) * (0.72 + 0.4 * r());
    s += R(cx - half, cy + y, half * 2, 2, tone);
  }
  return s + '</g>';
}

// 像素点阵图标：8x8 位图，scale=2 -> 16x16
const ICONS = {
  grain: ['..3.3...', '.31313..', '.31313..', '..313...', '...2....', '...2....', '...2....', '...2....'],
  wood: ['...1....', '.1.1.1..', '.13131..', '..131...', '...2....', '...2....', '...2....', '...2....'],
  stone: ['........', '..1111..', '.122221.', '.123321.', '.122221.', '.111111.', '........', '........'],
  coal: ['........', '..111...', '.12221..', '.12321.1', '.122211.', '..1111..', '........', '........'],
  silver: ['..1111..', '.122221.', '.123321.', '.123321.', '.122221.', '..1111..', '........', '........'],
  iron: ['........', '.111111.', '.123321.', '.122221.', '.111111.', '...11...', '...11...', '........'],
  herb: ['...3....', '..313...', '.31313..', '..313...', '...2....', '...2....', '..2.2...', '........'],
  spirit: ['...1....', '..121...', '.12321..', '.12321..', '..121...', '...1....', '........', '........'],
  jade: ['..1111..', '.122221.', '.123321.', '.123321.', '.122221.', '..1111..', '........', '........'],
  pill: ['..1111..', '.122221.', '.123321.', '.123321.', '.122221.', '..1111..', '........', '........'],
  talisman: ['.111111.', '.122221.', '.121121.', '.122221.', '.121121.', '.122221.', '.111111.', '........'],
  demon: ['..1..1..', '.122122.', '.123321.', '.122221.', '.121121.', '..1111..', '........', '........'],
  blood: ['...1....', '..121...', '.12221..', '.12321..', '.12221..', '..111...', '........', '........'],
  aura: ['...3....', '.3.3.3..', '..313...', '.3.3.3..', '...3....', '........', '........', '........'],
  pop: ['..1..1..', '.1.11.1.', '..1221..', '.1.11.1.', '..1..1..', '........', '........', '........'],
};
const ICON_TONE = {
  grain: [P.ink, P.goldD, P.gold, P.goldL], wood: [P.ink, P.woodD, P.wood, P.woodL],
  stone: [P.ink, P.slateD, P.slate, P.slateL], coal: [P.ink, P.ink2, P.ink3, P.ink4],
  silver: [P.ink, P.slateL, '#C9CFD6', '#EEF2F5'], iron: [P.ink, P.slateD, P.slate, P.slateL],
  herb: [P.ink, P.jadeD, P.jade, P.jadeL], spirit: [P.ink, P.jadeD, '#5FA8C9', '#A6DBF0'],
  jade: [P.ink, P.jadeD, P.jade, P.jadeL], pill: [P.ink, P.cinD, P.cin, P.cinL],
  talisman: [P.ink, P.goldD, P.gold, P.goldL], demon: [P.ink, '#3B2A4A', '#6B4A8A', '#A07AC9'],
  blood: [P.ink, P.cinD, P.cin, P.cinL], aura: [P.ink, P.jadeD, P.jade, P.jadeL],
  pop: [P.ink, P.ink2, P.ink3, P.ink4],
};
function icon(name, x, y, scale) {
  const bm = ICONS[name];
  if (!bm) return '';
  const sc = scale || 2, tone = ICON_TONE[name] || ICON_TONE.stone;
  let s = '<g>';
  for (let r = 0; r < bm.length; r++) {
    for (let c = 0; c < bm[r].length; c++) {
      const ch = bm[r][c];
      if (ch === '.') continue;
      s += R(x + c * sc, y + r * sc, sc, sc, tone[Number(ch) - 1]);
    }
  }
  return s + '</g>';
}

module.exports = { P, FONT, FONT_NUM, rng, R, pr, box, text, grainDef, fiberDef, stain, icon, ICONS };
