'use strict';
// HUD 预览 A：选中凡人 + 目标卡 + 建筑详情 + 小地图 + 底部导航分组
const { P, R, box, text, stain, icon } = require('./lib');
const K = require('./kit');

function worldBg(w, h, seed) {
  const { rng } = require('./lib');
  const r = rng(seed || 7);
  let s = R(0, 0, w, h, P.world);
  s += R(0, 0, w, h, 'url(#grainC)');
  for (let i = 0; i < 26; i++) {
    const x = r() * w, y = r() * h, rx = 40 + r() * 90, ry = 24 + r() * 50;
    s += stain(x, y, rx, ry, 100 + i, i % 3 === 0 ? P.world4 : i % 3 === 1 ? P.world3 : '#1F2A22', 0.5);
  }
  // 简易地块与建筑剪影
  for (let i = 0; i < 9; i++) {
    const x = 140 + Math.floor(r() * 900), y = 150 + Math.floor(r() * 380);
    s += R(x, y, 48, 32, '#3A2F22') + R(x, y, 48, 4, '#4A3C2B');
    s += R(x + 6, y + 10, 10, 14, '#221A12') + R(x + 28, y + 10, 12, 10, '#221A12');
    s += R(x - 4, y - 8, 56, 8, '#5A3A26') + R(x + 2, y - 14, 44, 6, '#6B4630');
  }
  return s;
}

function topBar() {
  let s = box(0, 0, 1280, 52, { fill: P.paper, line: P.ink2, hi: P.paperHi, lo: P.paperLo, c: 2 });
  s += K.paperTex(2, 2, 1276, 48);
  s += K.ageEdges(2, 2, 1276, 48, [[0, 4, 0.14], [4, 4, 0.08]]);
  s += R(0, 50, 1280, 2, P.ink2) + R(0, 46, 1280, 2, P.ink4);
  s += R(0, 0, 10, 52, P.gold) + R(8, 0, 2, 52, P.goldD) + R(0, 0, 10, 4, P.goldL);
  s += R(1270, 0, 10, 52, P.gold) + R(1270, 0, 2, 52, P.goldD) + R(1270, 0, 10, 4, P.goldL);
  // Row1 文本
  s += text(20, 22, '纪元 0 · 凡俗微末', { size: 12, fill: P.goldD, weight: 'bold' });
  s += text(142, 22, '[附属 0/2]', { size: 11, fill: P.ink3 });
  s += text(220, 22, '尚未入仙道的凡俗小镇', { size: 12, fill: P.jadeD });
  s += text(400, 22, '第1年·1月1日·春', { size: 12, fill: P.ink2, num: true });
  s += icon('aura', 516, 8, 2);
  s += text(538, 22, '凡俗安宁', { size: 11, fill: P.jadeD });
  // Row1 按钮
  const btns = [['暂停', 44, 'slate'], ['1x', 36, 'gold'], ['2x', 36, 'slate'], ['4x', 36, 'slate'], ['8x', 36, 'slate'],
    ['快进', 56, 'gold'], ['托管', 56, 'slate'], ['堪舆[F]', 64, 'slate'], ['极简[H]', 64, 'slate'],
    ['100%', 42, 'slate'], ['GM', 36, 'gold'], ['存档', 44, 'jade']];
  let x = 606;
  for (const [label, w, v] of btns) {
    s += K.button(x, 6, w, 22, label, { variant: v, size: 11 });
    x += w + 4;
  }
  // Row2 资源 chip
  const chips = [['人 5/8(80)', 'pop', 78], ['粮 45', 'grain', 60], ['木 30', 'wood', 60], ['石 15', 'stone', 60],
    ['煤 10', 'coal', 60], ['银 25', 'silver', 60], ['灵气 10', 'aura', 68]];
  let cx = 20;
  for (const [label, ic, w] of chips) {
    const c = K.chip(cx, 28, label, ic, { w, h: 20 });
    s += c.svg; cx += w + 6;
  }
  // 资源分组页签
  const groups = ['全部', '基础', '修仙', '战备'];
  groups.forEach((g, i) => {
    s += K.button(cx + i * 38, 29, 34, 18, g, { variant: i === 1 ? 'gold' : 'ghost', size: 10 });
  });
  return s;
}

function logBanner(x, y) {
  let s = K.card(x, y, 356, 46, { ornament: true });
  s += text(x + 14, y + 19, '荒野开坑：凡人搭起茅舍，请指派村民砍树采石起步。', { size: 11, fill: P.ink2 });
  s += text(x + 14, y + 36, '春雨润田，粮仓略有盈余。', { size: 11, fill: P.ink4 });
  return s;
}

function objectiveCard(x, y) {
  let s = K.card(x, y, 330, 196, { ornament: true });
  s += K.heading(x + 14, y + 22, 132, '目标', { size: 12, flourish: true });
  s += K.button(x + 152, y + 10, 60, 20, '空闲: 5', { variant: 'slate', size: 10 });
  s += K.button(x + 216, y + 10, 58, 20, '门人去向', { variant: 'ghost', size: 10 });
  s += K.button(x + 278, y + 10, 38, 20, '收起', { variant: 'ghost', size: 10 });
  const rows = [['建造 3 座居所', '2/3'], ['采集 60 石料', '45/60'], ['开垦 2 块灵田', '0/2'], ['招募 1 名修士', '0/1']];
  rows.forEach((r, i) => {
    const ry = y + 44 + i * 26;
    s += box(x + 16, ry, 14, 14, { fill: i === 0 ? P.jadeL : P.paperHi, line: P.ink3, c: 2, flat: true });
    if (i === 0) s += R(x + 19, ry + 5, 8, 2, P.jadeD) + R(x + 21, ry + 3, 2, 6, P.jadeD);
    s += text(x + 38, ry + 12, r[0], { size: 12, fill: P.ink2 });
    s += text(x + 306, ry + 12, r[1], { size: 11, fill: P.ink4, anchor: 'end', num: true });
  });
  s += R(x + 14, y + 152, 302, 2, P.ink5);
  s += text(x + 16, y + 172, '左键选择 · 右键派遣 · 洞府可派人探险', { size: 11, fill: P.ink4 });
  return s;
}

function detailCard(x, y) {
  const w = 308, h = 400;
  let s = K.scrollPanel(x, y, w, h);
  const cx = x + 20, cw = w - 40;
  s += R(cx, y + 26, 44, 44, P.ink3) + R(cx + 2, y + 28, 40, 40, '#5A4632');
  s += R(cx + 6, y + 44, 32, 18, '#3B2C1E') + R(cx + 12, y + 34, 20, 12, '#6B5236');
  s += text(cx + 54, y + 44, '青云铸剑台 [1星]', { size: 15, fill: P.ink, weight: 'bold' });
  s += text(cx + 54, y + 62, '层级：半山外门 | 五行：金', { size: 11, fill: P.jadeD });
  s += K.button(x + w - 56, y + 26, 36, 24, '×', { variant: 'cin', size: 13 });
  s += R(cx, y + 78, cw, 2, P.ink4);
  s += text(cx, y + 98, '【施工中】进度 12 / 20', { size: 11, fill: P.goldD });
  s += K.bar(cx, y + 106, cw, 12, 0.6, { fill: P.gold });
  s += text(cx, y + 138, '驻守劳工：1 / 2 人', { size: 11, fill: P.jadeD });
  s += K.button(cx, y + 146, cw / 2 - 4, 24, '+ 调派闲人', { variant: 'jade', size: 11 });
  s += K.button(cx + cw / 2 + 4, y + 146, cw / 2 - 4, 24, '- 撤回', { variant: 'slate', size: 11 });
  s += R(cx, y + 180, cw, 2, P.ink5);
  s += text(cx, y + 200, '五行相生连线', { size: 11, fill: P.ink3 });
  s += text(cx, y + 218, '铸剑台 · 炼器坊 · 藏经阁', { size: 11, fill: P.ink4 });
  s += text(cx, y + 242, '剑修弟子在此铸剑，可提升法宝品质与战力。', { size: 11, fill: P.ink3 });
  s += K.button(cx, y + 258, cw, 28, '升至 2 星', { variant: 'gold', size: 12, weight: 'bold' });
  s += R(cx, y + 296, cw, 2, P.ink5);
  s += K.input(cx, y + 306, cw / 2 - 4, 26, '100%全额返还', { size: 11 });
  s += K.button(cx + cw / 2 + 4, y + 306, cw / 2 - 4, 26, '拆除建筑', { variant: 'cin', size: 11 });
  return s;
}

function selectionPanel(x, y) {
  const w = 440, h = 90;
  let s = K.card(x, y, w, h, { ornament: true });
  s += text(x + 16, y + 22, '已选中 2 名：石娃[伐木] · 阿禾[待命]', { size: 11, fill: P.ink, weight: 'bold' });
  s += K.button(x + w - 82, y + 8, 66, 20, '命格', { variant: 'gold', size: 10 });
  const orders = ['伐木', '采石', '采煤', '寒铁', '耕作', '灵草', '采灵矿', '待命'];
  orders.forEach((o, i) => {
    const bx = x + 16 + (i % 4) * 102, by = y + 34 + Math.floor(i / 4) * 26;
    s += K.button(bx, by, 98, 22, o, { variant: i === 0 ? 'gold' : 'slate', size: 11 });
  });
  return s;
}

function minimap(x, y) {
  const w = 174, h = 178;
  let s = K.card(x, y, w, h, { ornament: true });
  s += text(x + 14, y + 20, '堪舆 1024', { size: 11, fill: P.ink2 });
  s += K.button(x + 96, y + 6, 32, 20, '回宗', { variant: 'ghost', size: 10 });
  s += K.button(x + 132, y + 6, 30, 20, '近域', { variant: 'slate', size: 10 });
  s += K.input(x + 14, y + 30, 110, 20, '主山门 · 青云', { size: 10 });
  s += K.button(x + 128, y + 30, 34, 20, '+记', { variant: 'ghost', size: 10 });
  // 小地图画布
  const mx = x + 14, my = y + 56, mw = 146, mh = 108;
  s += R(mx - 2, my - 2, mw + 4, mh + 4, P.ink2);
  s += R(mx, my, mw, mh, P.world2);
  const { rng } = require('./lib');
  const r = rng(42);
  for (let i = 0; i < 40; i++) {
    const tx = mx + Math.floor(r() * 36) * 4, ty = my + Math.floor(r() * 26) * 4;
    s += R(tx, ty, 4, 4, ['#3F5A44', '#4E6B4C', '#2B3D2F', '#5A5038'][Math.floor(r() * 4)]);
  }
  s += R(mx + 66, my + 48, 12, 12, P.gold) + R(mx + 68, my + 50, 8, 8, P.goldL);
  s += R(mx + 30, my + 70, 8, 8, P.cin) + R(mx + 104, my + 26, 8, 8, P.cin);
  return s;
}

function bottomBar() {
  const x = 244, y = 676, w = 792, h = 38;
  let s = box(x, y, w, h, { fill: P.paper, line: P.ink2, hi: P.paperHi, lo: P.paperLo, c: 2 });
  s += K.paperTex(x + 2, y + 2, w - 4, h - 4);
  s += K.ageEdges(x + 2, y + 2, w - 4, h - 4, [[0, 4, 0.14], [4, 4, 0.08]]);
  s += R(x, y, 8, h, P.gold) + R(x + w - 8, y, 8, h, P.gold) + R(x + 6, y, 2, h, P.goldD) + R(x + w - 8, y, 2, h, P.goldD);
  const groups = [['营造', 'build'], ['人物', 'people'], ['修行', 'cultivate'], ['宗门', 'sect']];
  groups.forEach((g, i) => {
    const bx = x + 24 + i * 188;
    s += K.button(bx, y + 5, 176, 28, g[0], { variant: i === 0 ? 'gold' : 'slate', size: 13, weight: 'bold' });
  });
  return s;
}

function hudA() {
  let s = worldBg(1280, 720, 7);
  s += topBar();
  s += logBanner(10, 58);
  s += objectiveCard(10, 112);
  s += detailCard(962, 62);
  s += selectionPanel(10, 582);
  s += minimap(1096, 494);
  s += bottomBar();
  return K.svg(1280, 720, s);
}

module.exports = { hudA, worldBg, topBar, logBanner, objectiveCard, detailCard, selectionPanel, minimap, bottomBar };
