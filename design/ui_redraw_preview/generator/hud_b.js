'use strict';
// HUD 预览 B：选中修士 + 已选修士列表 + 导航子栏展开 + 快进弹窗
const { P, R, box, text } = require('./lib');
const K = require('./kit');
const A = require('./hud_a');

function selectionPanelCult(x, y) {
  const w = 440, h = 90;
  let s = K.card(x, y, w, h, { ornament: true });
  s += text(x + 16, y + 22, '已选中 2 名修士：云舒[打坐] · 墨白[闭关]', { size: 11, fill: P.ink, weight: 'bold' });
  s += K.button(x + w - 82, y + 8, 66, 20, '命格', { variant: 'gold', size: 10 });
  const orders = ['打坐吐纳', '闭关冲关', '参悟功法', '驻炉炼丹', '画符温器', '御剑巡山', '协助营建', '待命'];
  orders.forEach((o, i) => {
    const bx = x + 16 + (i % 4) * 102, by = y + 34 + Math.floor(i / 4) * 26;
    s += K.button(bx, by, 98, 22, o, { variant: i === 0 ? 'jade' : 'slate', size: 11 });
  });
  return s;
}

function cultSelectedPanel(x, y) {
  const w = 218, h = 204;
  let s = K.card(x, y, w, h, { ornament: true });
  s += K.heading(x + 14, y + 22, w - 28, '已选修士', { size: 12, flourish: true });
  const rows = [['云舒', '炼气三层', 0.72, P.jade], ['墨白', '筑基一层', 0.45, P.gold], ['青岚', '炼气七层', 0.9, P.cin]];
  rows.forEach((r, i) => {
    const ry = y + 36 + i * 54;
    s += box(x + 12, ry, w - 24, 46, { fill: P.paper, line: P.ink4, c: 2 });
    s += text(x + 22, ry + 18, r[0], { size: 12, fill: P.ink, weight: 'bold' });
    s += text(x + w - 22, ry + 18, r[1], { size: 10, fill: P.jadeD, anchor: 'end' });
    s += K.bar(x + 22, ry + 26, w - 44, 10, r[2], { fill: r[3] });
  });
  return s;
}

function navMemberBar() {
  const x = 470, y = 638, w = 340, h = 32;
  let s = box(x, y, w, h, { fill: P.paper, line: P.ink2, hi: P.paperHi, lo: P.paperLo, c: 2 });
  s += K.paperTex(x + 2, y + 2, w - 4, h - 4);
  s += K.ageEdges(x + 2, y + 2, w - 4, h - 4, [[0, 4, 0.14], [4, 4, 0.08]]);
  s += K.button(x + 82, y + 4, 86, 24, '建造', { variant: 'gold', size: 11 });
  s += K.button(x + 172, y + 4, 86, 24, '数据', { variant: 'slate', size: 11 });
  return s;
}

function skipPopup(x, y) {
  const w = 346, h = 210;
  let s = K.card(x, y, w, h, { ornament: true });
  s += text(x + 16, y + 24, '岁月快进推演（最多 1 年 / 360 天）', { size: 13, fill: P.ink, weight: 'bold' });
  s += K.button(x + w - 44, y + 8, 28, 22, '×', { variant: 'cin', size: 12 });
  const presets = ['+7天', '+15天', '+1月(30天)', '+3月(90天)', '+6月(180天)', '+1年(360天)'];
  presets.forEach((p, i) => {
    const bx = x + 16 + (i % 3) * 106, by = y + 40 + Math.floor(i / 3) * 28;
    s += K.button(bx, by, 100, 24, p, { variant: 'slate', size: 11 });
  });
  s += text(x + 16, y + 116, '自定义天数：', { size: 12, fill: P.ink2 });
  s += K.input(x + 96, y + 100, w - 112, 24, '30 天', { size: 12 });
  s += box(x + 16, y + 134, 14, 14, { fill: P.paperHi, line: P.ink3, c: 2, flat: true });
  s += R(x + 19, y + 139, 8, 2, P.jadeD) + R(x + 21, y + 137, 2, 6, P.jadeD);
  s += text(x + 38, y + 146, '遇重大奇遇 / 大劫提前停下', { size: 11, fill: P.ink2 });
  s += K.button(x + 16, y + 162, w - 32, 28, '确认推演岁月', { variant: 'gold', size: 12, weight: 'bold' });
  return s;
}

function hudB() {
  let s = A.worldBg(1280, 720, 19);
  s += A.topBar();
  s += A.logBanner(10, 58);
  s += A.objectiveCard(10, 112);
  s += skipPopup(924, 62);
  s += cultSelectedPanel(1052, 284);
  s += selectionPanelCult(10, 582);
  s += A.minimap(1096, 494);
  s += navMemberBar();
  s += A.bottomBar();
  return K.svg(1280, 720, s);
}

module.exports = { hudB, selectionPanelCult, cultSelectedPanel, navMemberBar, skipPopup };
