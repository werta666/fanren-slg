'use strict';
// 游戏内 9-slice 素材（ui_gq_*）：所有可平铺区域保证周期性，装饰只落在四角固定区
const { P, R, pr, rng } = require('./lib');

function tileGrain(x, y, cw, ch, seed, density, tones) {
  const r = rng(seed);
  let s = '';
  const count = Math.round((cw * ch) / 4 * density);
  for (let i = 0; i < count; i++) {
    const gx = Math.floor(r() * (cw / 2)) * 2;
    const gy = Math.floor(r() * (ch / 2)) * 2;
    const gw = r() < 0.25 ? 4 : 2;
    const tone = tones[Math.floor(r() * tones.length)];
    s += R(x + gx, y + gy, Math.min(gw, cw - gx), 2, tone);
    if (gx + gw > cw) s += R(x, y + gy, gx + gw - cw, 2, tone);
  }
  return s;
}

// 做旧带：沿整边绘制，方向上均匀，可安全平铺
function ageBands(x, y, w, h, bands) {
  let s = '';
  for (const [off, t, a] of bands) {
    const op = ` fill-opacity="${a}"`;
    s += R(x, y + off, w, t, P.edge, op) + R(x, y + h - off - t, w, t, P.edge, op);
    s += R(x + off, y + off + t, t, h - (off + t) * 2, P.edge, op) + R(x + w - off - t, y + off + t, t, h - (off + t) * 2, P.edge, op);
  }
  return s;
}

function frameLine(x, y, w, h, t, color) {
  return R(x, y, w, t, color) + R(x, y + h - t, w, t, color) + R(x, y, t, h, color) + R(x + w - t, y, t, h, color);
}

const PAPER_TONES = [P.paperMid, P.paperLo];
const LIGHT_TONES = [P.paper, P.paperMid];

// 繁复铜饰轴头 24x24：斜面 + 内框 + 中心钉 + 四角铆钉
function ornateCap(x, y) {
  let s = '';
  s += R(x, y, 24, 24, P.goldD);
  s += R(x + 2, y + 2, 20, 20, P.gold);
  s += R(x + 2, y + 2, 20, 2, P.goldL) + R(x + 2, y + 2, 2, 20, P.goldL);
  s += R(x + 2, y + 20, 20, 2, P.goldD) + R(x + 20, y + 2, 2, 20, P.goldD);
  s += R(x + 6, y + 6, 12, 12, P.goldD);
  s += R(x + 8, y + 8, 8, 8, P.goldL);
  s += R(x + 10, y + 10, 4, 4, P.goldD);
  for (const [rx, ry] of [[4, 4], [18, 4], [4, 18], [18, 18]]) s += R(x + rx, y + ry, 2, 2, P.goldL);
  return s;
}

// 卷轴大面板 128x128，margin L/R 28、T/B 26
function scroll() {
  let s = '';
  s += R(6, 12, 116, 104, P.ink2);
  s += R(8, 14, 112, 100, P.paper);
  s += tileGrain(28, 26, 72, 76, 101, 0.03, PAPER_TONES);
  // 只做左右纵向做旧带（位于左右 margin 内，沿 y 均匀，可安全平铺）；上下做旧会被轴杆覆盖
  for (const [off, t, a] of [[0, 4, 0.2], [4, 4, 0.12], [8, 4, 0.07]]) {
    const op = ` fill-opacity="${a}"`;
    s += R(8 + off, 18, t, 90, P.edge, op) + R(120 - off - t, 18, t, 90, P.edge, op);
  }
  // 墨线内框 + 金丝内框（两者都落在上下/左右 margin 内，可安全平铺）
  s += frameLine(20, 20, 88, 88, 2, P.ink4);
  s += frameLine(22, 22, 84, 84, 2, P.gold);
  for (const [fx, fy] of [[24, 24], [100, 24], [24, 102], [100, 102]]) {
    s += R(fx, fy, 4, 2, P.goldL) + R(fx, fy, 2, 4, P.goldL);
  }
  // 上下轴杆：中段均匀 + 周期金箍（周期 24，整除中心宽 72）
  for (const top of [2, 110]) {
    s += R(10, top, 108, 16, P.woodD);
    s += R(12, top + 2, 104, 12, P.wood);
    s += R(12, top + 2, 104, 2, P.woodL);
    s += R(12, top + 12, 104, 2, P.woodD);
    for (const bx of [28, 52, 76]) s += R(bx, top + 2, 2, 12, P.goldD) + R(bx + 2, top + 2, 2, 12, P.goldL);
  }
  for (const [cx, cy] of [[0, 0], [104, 0], [0, 104], [104, 104]]) s += ornateCap(cx, cy);
  return s;
}

// 横向卷轴横幅 112x96，margin L/R 26、T/B 24（左右竖向轴杆 + 四角铜饰）
function banner() {
  let s = '';
  s += R(18, 10, 76, 76, P.ink2);
  s += R(20, 12, 72, 72, P.paper);
  s += tileGrain(26, 24, 60, 48, 909, 0.03, PAPER_TONES);
  s += R(20, 24, 2, 48, P.edge, ' fill-opacity="0.18"') + R(90, 24, 2, 48, P.edge, ' fill-opacity="0.18"');
  s += frameLine(22, 16, 68, 64, 2, P.ink4);
  s += frameLine(24, 18, 64, 60, 2, P.gold);
  // 左右竖向轴杆 + 周期金箍（周期 24，整除中心高 48）
  for (const bx of [2, 94]) {
    s += R(bx, 4, 16, 88, P.woodD);
    s += R(bx + 2, 6, 12, 84, P.wood);
    s += R(bx + 2, 6, 2, 84, P.woodL);
    s += R(bx + 12, 6, 2, 84, P.woodD);
    for (const by of [24, 48]) s += R(bx + 2, by, 12, 2, P.goldD) + R(bx + 2, by + 2, 12, 2, P.goldL);
  }
  for (const [cx, cy] of [[0, 0], [88, 0], [0, 72], [88, 72]]) s += ornateCap(cx, cy);
  return s;
}

// 无轴头羊皮纸面板 64x64，margin 16
function panel() {
  let s = `<path d="${pr(0, 0, 64, 64, 2)}" fill="${P.ink2}"/>`;
  s += `<path d="${pr(2, 2, 60, 60, 2)}" fill="${P.paper}"/>`;
  s += tileGrain(16, 16, 32, 32, 202, 0.03, PAPER_TONES);
  s += ageBands(2, 2, 60, 60, [[0, 4, 0.2], [4, 4, 0.12]]);
  s += frameLine(10, 10, 44, 44, 2, P.ink4);
  s += frameLine(12, 12, 40, 40, 2, P.gold);
  return s;
}

// 浅米卡片 64x64，margin 14
function card() {
  let s = `<path d="${pr(0, 0, 64, 64, 2)}" fill="${P.ink3}"/>`;
  s += `<path d="${pr(2, 2, 60, 60, 2)}" fill="${P.paperHi}"/>`;
  s += tileGrain(14, 14, 36, 36, 303, 0.025, LIGHT_TONES);
  s += ageBands(2, 2, 60, 60, [[0, 4, 0.1], [4, 4, 0.06]]);
  s += frameLine(6, 6, 52, 52, 2, P.ink5);
  for (const [cx, cy] of [[8, 8], [52, 8], [8, 52], [52, 52]]) {
    s += R(cx, cy, 4, 2, P.ink4) + R(cx, cy, 2, 4, P.ink4);
  }
  return s;
}

// 小地图底板 64x64，margin 12
function minimap() {
  let s = `<path d="${pr(0, 0, 64, 64, 2)}" fill="${P.ink3}"/>`;
  s += `<path d="${pr(2, 2, 60, 60, 2)}" fill="${P.paperHi}"/>`;
  s += tileGrain(12, 12, 40, 40, 404, 0.025, LIGHT_TONES);
  s += ageBands(2, 2, 60, 60, [[0, 4, 0.1], [4, 4, 0.06]]);
  s += frameLine(6, 6, 52, 52, 2, P.ink5);
  return s;
}

// 顶栏 / 底部导航条 64x48，margin L/R 18、T/B 8
function strip() {
  let s = '';
  s += R(8, 0, 48, 48, P.paper);
  s += tileGrain(18, 8, 28, 32, 505, 0.03, PAPER_TONES);
  s += R(8, 0, 48, 2, P.ink2) + R(8, 46, 48, 2, P.ink2) + R(8, 0, 2, 48, P.ink2) + R(54, 0, 2, 48, P.ink2);
  s += ageBands(10, 2, 44, 44, [[0, 2, 0.16], [2, 2, 0.09]]);
  for (const cx of [0, 56]) {
    s += R(cx, 0, 8, 48, P.goldD);
    s += R(cx + 2, 2, 4, 44, P.gold);
    s += R(cx + 2, 2, 4, 2, P.goldL);
    s += R(cx + 2, 44, 4, 2, P.goldD);
  }
  return s;
}

// 资源 chip 48x32，margin 10
function chip() {
  let s = `<path d="${pr(0, 0, 48, 32, 2)}" fill="${P.ink4}"/>`;
  s += `<path d="${pr(2, 2, 44, 28, 2)}" fill="${P.paperHi}"/>`;
  s += tileGrain(10, 10, 28, 12, 606, 0.02, LIGHT_TONES);
  s += ageBands(2, 2, 44, 28, [[0, 2, 0.08]]);
  return s;
}

// 提示框 48x48，margin 12（墨底）
function tooltip() {
  let s = `<path d="${pr(0, 0, 48, 48, 2)}" fill="${P.ink}"/>`;
  s += `<path d="${pr(2, 2, 44, 44, 2)}" fill="${P.ink2}"/>`;
  s += frameLine(4, 4, 40, 40, 2, P.ink3);
  return s;
}

// 输入框 48x32，margin 10
function input(focus) {
  let s = `<path d="${pr(0, 0, 48, 32, 2)}" fill="${focus ? P.goldD : P.ink3}"/>`;
  s += `<path d="${pr(2, 2, 44, 28, 2)}" fill="${P.paperHi}"/>`;
  s += R(2, 2, 44, 2, P.paperLo) + R(2, 2, 2, 28, P.paperLo);
  s += tileGrain(10, 10, 28, 12, 707, 0.02, LIGHT_TONES);
  return s;
}

const BTN = {
  slate: { fill: P.paperMid, line: P.ink3, hi: P.paperHi, lo: P.paperLo },
  gold: { fill: P.gold, line: P.goldD, hi: P.goldL, lo: P.goldD },
  jade: { fill: P.jade, line: P.jadeD, hi: P.jadeL, lo: P.jadeD },
  cinnabar: { fill: P.cin, line: P.cinD, hi: P.cinL, lo: P.cinD },
};

// 按钮 48x36，margin 12
function button(variant, state) {
  const v = BTN[variant];
  if (state === 'disabled') {
    return `<path d="${pr(0, 0, 48, 36, 2)}" fill="${P.ink5}"/><path d="${pr(2, 2, 44, 32, 2)}" fill="${P.paperMid}"/>`;
  }
  const fill = state === 'hover' ? (variant === 'slate' ? P.paperHi : v.hi) : (state === 'pressed' ? v.lo : v.fill);
  const line = state === 'hover' ? P.goldL : v.line;
  const hi = state === 'pressed' ? v.line : v.hi;
  const lo = state === 'pressed' ? v.hi : v.lo;
  let s = `<path d="${pr(0, 0, 48, 36, 2)}" fill="${line}"/>`;
  s += `<path d="${pr(2, 2, 44, 32, 2)}" fill="${fill}"/>`;
  s += R(4, 2, 40, 2, hi) + R(2, 4, 2, 28, hi);
  s += R(4, 32, 40, 2, lo) + R(44, 4, 2, 28, lo);
  return s;
}

// 进度条底槽 32x16，margin 6
function barBg() {
  let s = `<path d="${pr(0, 0, 32, 16, 2)}" fill="${P.ink}"/>`;
  s += `<path d="${pr(2, 2, 28, 12, 2)}" fill="${P.ink2}"/>`;
  s += R(2, 2, 28, 2, P.ink);
  return s;
}

// 进度条填充 32x16，margin 6；分段刻痕周期 10，整除中心宽 20
function barFill(color, hi, lo) {
  let s = R(0, 0, 32, 16, color);
  s += R(0, 0, 32, 2, hi);
  for (const nx of [6, 16]) s += R(nx, 2, 2, 12, lo);
  return s;
}

function list() {
  const out = [];
  const add = (name, w, h, body) => out.push({ name, w, h, body });
  add('ui_gq_scroll', 128, 128, scroll());
  add('ui_gq_banner', 112, 96, banner());
  add('ui_gq_panel', 64, 64, panel());
  add('ui_gq_card', 64, 64, card());
  add('ui_gq_minimap', 64, 64, minimap());
  add('ui_gq_topbar', 64, 48, strip());
  add('ui_gq_dock', 64, 48, strip());
  add('ui_gq_chip', 48, 32, chip());
  add('ui_gq_tooltip', 48, 48, tooltip());
  add('ui_gq_input_normal', 48, 32, input(false));
  add('ui_gq_input_focus', 48, 32, input(true));
  for (const v of ['slate', 'gold', 'jade', 'cinnabar']) {
    for (const st of ['normal', 'hover', 'pressed', 'disabled']) add(`ui_gq_btn_${v}_${st}`, 48, 36, button(v, st));
  }
  add('ui_gq_bar_bg', 32, 16, barBg());
  add('ui_gq_bar_fill_gold', 32, 16, barFill(P.gold, P.goldL, P.goldD));
  add('ui_gq_bar_fill_jade', 32, 16, barFill(P.jade, P.jadeL, P.jadeD));
  add('ui_gq_bar_fill_cinnabar', 32, 16, barFill(P.cin, P.cinL, P.cinD));
  return out;
}

module.exports = { list, scroll, banner, panel, card, minimap, strip, chip, tooltip, input, button, barBg, barFill, ornateCap };
