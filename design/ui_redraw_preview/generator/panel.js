'use strict';
// 大面板预览：生灵谱系（1152×564，居中）
const { P, R, box, text, icon } = require('./lib');
const K = require('./kit');

function discipleRow(x, y, w, d, active) {
  let s = K.card(x, y, w, 50, { fill: active ? P.paper : P.paperHi, line: active ? P.goldD : P.ink4, ornament: active });
  s += R(x + 10, y + 10, 30, 30, P.ink3) + R(x + 12, y + 12, 26, 26, active ? P.goldL : '#C9B58A');
  s += R(x + 18, y + 18, 14, 14, active ? P.goldD : P.ink4);
  s += text(x + 50, y + 22, d[0], { size: 13, fill: P.ink, weight: 'bold' });
  s += text(x + 50, y + 40, d[1], { size: 11, fill: P.jadeD });
  s += text(x + w - 12, y + 22, d[2], { size: 10, fill: P.ink3, anchor: 'end' });
  s += text(x + w - 12, y + 40, d[3], { size: 10, fill: d[4] || P.ink4, anchor: 'end' });
  return s;
}

function panel() {
  const x = 64, y = 96, w = 1152, h = 564;
  let s = R(0, 0, 1280, 720, '#1B241E');
  s += R(0, 0, 1280, 720, 'url(#grainC)');
  s += K.scrollPanel(x, y, w, h);
  const cx = x + 24, cw = w - 48;
  // Header
  s += icon('pop', cx, y + 24, 3);
  s += text(cx + 32, y + 44, '生灵谱系', { size: 15, fill: P.ink, weight: 'bold' });
  const filters = ['全部', '修士', '凡人', '血裔', '排序:资质'];
  let fx = cx + 132;
  filters.forEach((f, i) => {
    const fw = i === 4 ? 86 : 64;
    s += K.button(fx, y + 24, fw, 28, f, { variant: i === 0 ? 'gold' : 'ghost', size: 12 });
    fx += fw + 4;
  });
  s += text(fx + 12, y + 44, '门人 12 · 修士 4 · 凡人 8', { size: 11, fill: P.ink3 });
  s += K.button(x + w - 24 - 176 - 4 - 64, y + 24, 176, 30, '招募门人', { variant: 'jade', size: 12, weight: 'bold' });
  s += K.button(x + w - 24 - 64, y + 24, 64, 30, '关闭', { variant: 'cin', size: 12 });
  s += R(cx, y + 62, cw, 2, P.ink4);
  // 左侧列表
  const lx = cx, lw = 316;
  const rows = [['云舒', '炼气三层 · 剑修', '女 · 18岁', '打坐', P.jadeD], ['墨白', '筑基一层 · 丹修', '男 · 34岁', '闭关', P.goldD],
    ['青岚', '炼气七层 · 符修', '女 · 22岁', '画符', P.jadeD], ['石娃', '凡人 · 樵夫', '男 · 16岁', '伐木', P.ink4],
    ['阿禾', '凡人 · 农夫', '女 · 19岁', '耕作', P.ink4], ['铁柱', '凡人 · 矿工', '男 · 27岁', '采石', P.ink4]];
  rows.forEach((r, i) => { s += discipleRow(lx, y + 76 + i * 56, lw - 16, r, i === 1); });
  // 右侧详情
  const rx = cx + lw + 8, rw = cw - lw - 8;
  s += K.card(rx, y + 76, rw, 86, { ornament: true });
  s += text(rx + 16, y + 102, '墨白', { size: 15, fill: P.ink, weight: 'bold' });
  s += box(rx + 64, y + 88, 76, 20, { fill: P.jade, line: P.jadeD, c: 2, flat: true });
  s += text(rx + 102, y + 102, '筑基一层', { size: 11, fill: P.paperHi, anchor: 'middle' });
  s += text(rx + 150, y + 102, '丹修 · 青云峰', { size: 11, fill: P.ink3 });
  s += text(rx + 16, y + 128, '寿元 34 / 120', { size: 11, fill: P.ink3, num: true });
  s += K.bar(rx + 116, y + 118, 180, 12, 0.28, { fill: P.jade });
  s += text(rx + 310, y + 128, '资质 82', { size: 11, fill: P.goldD, num: true });
  const tags = [['心性沉稳', P.jadeD], ['体弱', P.cinD], ['在洞府闭关', P.ink3]];
  let tx = rx + 16;
  tags.forEach((t) => {
    const tw = t[0].length * 12 + 18;
    s += box(tx, y + 138, tw, 18, { fill: P.paper, line: t[1], c: 2, flat: true });
    s += text(tx + 9, y + 151, t[0], { size: 10, fill: t[1] });
    tx += tw + 6;
  });
  const tb = K.tabs(rx, y + 172, ['属性', '装备', '肉身', '羁绊'], 0, { w: 84, h: 26 });
  s += tb.svg;
  // 属性页
  s += K.card(rx, y + 206, rw, 132);
  const stats = [['气血', 0.72, P.cin], ['灵力', 0.55, P.gold], ['悟性', 0.82, P.jade], ['根骨', 0.48, P.gold], ['战力', 0.63, P.cin], ['气运', 0.35, P.jade]];
  stats.forEach((st, i) => {
    const bx = rx + 16 + (i % 2) * (rw / 2 - 8), by = y + 220 + Math.floor(i / 2) * 38;
    s += text(bx, by + 12, st[0], { size: 12, fill: P.ink2 });
    s += K.bar(bx + 44, by, rw / 2 - 76, 12, st[1], { fill: st[2] });
    s += text(rx + rw - 20, by + 12, String(Math.round(st[1] * 100)), { size: 11, fill: P.ink3, anchor: 'end', num: true });
  });
  // 灵根 / 体质
  s += K.card(rx, y + 346, rw / 2 - 4, 86, { ornament: true });
  s += K.heading(rx + 14, y + 368, rw / 2 - 32, '灵根', { size: 12, flourish: true });
  s += text(rx + 14, y + 390, '木火双灵根 · 亲和 82', { size: 11, fill: P.jadeD });
  s += text(rx + 14, y + 410, '炼丹效率 +18%', { size: 11, fill: P.ink3 });
  s += K.card(rx + rw / 2 + 4, y + 346, rw / 2 - 4, 86, { ornament: true });
  s += K.heading(rx + rw / 2 + 18, y + 368, rw / 2 - 32, '体质', { size: 12, flourish: true });
  s += text(rx + rw / 2 + 18, y + 390, '寒玉体 · 灵力亲和', { size: 11, fill: P.goldD });
  s += text(rx + rw / 2 + 18, y + 410, '闭关突破成功率 +6%', { size: 11, fill: P.ink3 });
  // 装备页摘要
  s += K.card(rx, y + 440, rw, 96);
  s += K.heading(rx + 14, y + 462, rw - 28, '功法与法宝', { size: 12, flourish: true });
  s += text(rx + 14, y + 486, '主修功法：', { size: 11, fill: P.ink3 });
  s += K.input(rx + 78, y + 472, 240, 24, '《长春功》第三重', { size: 11 });
  s += text(rx + 334, y + 486, '法宝：', { size: 11, fill: P.ink3 });
  s += K.input(rx + 374, y + 472, 240, 24, '青玉丹炉 · 二品', { size: 11 });
  s += K.button(rx + 14, y + 506, 132, 28, '引气入体', { variant: 'jade', size: 12 });
  s += K.button(rx + 154, y + 506, 176, 28, '突破筑基二层', { variant: 'gold', size: 12, weight: 'bold' });
  return K.svg(1280, 720, s);
}

module.exports = { panel };
