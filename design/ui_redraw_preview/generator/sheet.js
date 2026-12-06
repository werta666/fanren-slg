'use strict';
// 组件规范页：按钮四态 / 资源 chip / 进度条 / 页签 / 卡片 / 提示框 / 输入
const { P, R, box, text, icon } = require('./lib');
const K = require('./kit');

function sheet() {
  let s = R(0, 0, 1280, 720, P.paper);
  s += K.paperTex(0, 0, 1280, 720);
  s += K.ageEdges(0, 0, 1280, 720, [[0, 12, 0.22], [12, 12, 0.13], [24, 10, 0.08], [34, 8, 0.04]]);
  s += K.heading(32, 40, 1216, '像素羊皮纸组件规范', { size: 15, flourish: true });
  // 按钮矩阵
  s += K.heading(32, 78, 560, '按钮 · 四变体 × 四态', { size: 13 });
  const variants = [['slate', '墨灰'], ['gold', '鎏金'], ['jade', '青玉'], ['cin', '朱砂']];
  const states = ['normal', 'hover', 'pressed', 'disabled'];
  variants.forEach((v, vi) => {
    states.forEach((st, si) => {
      s += K.button(32 + si * 138, 92 + vi * 34, 128, 26, `${v[1]}·${st}`, { variant: v[0], state: st, size: 11 });
    });
  });
  // 尺寸档
  s += K.heading(32, 244, 560, '按钮尺寸档', { size: 13 });
  s += K.button(32, 258, 92, 28, '主按钮 28', { variant: 'gold', size: 13, weight: 'bold' });
  s += K.button(136, 258, 98, 22, '常规 22', { variant: 'slate', size: 11 });
  s += K.button(246, 258, 66, 20, '紧凑 20', { variant: 'ghost', size: 10 });
  s += K.button(324, 258, 36, 24, '×', { variant: 'cin', size: 13 });
  // 资源 chip
  s += K.heading(640, 78, 608, '资源 chip（基础 / 修仙 / 战备）', { size: 13 });
  const chips = [['人 5/8(80)', 'pop'], ['粮 45', 'grain'], ['木 30', 'wood'], ['石 15', 'stone'], ['煤 10', 'coal'], ['银 25', 'silver'],
    ['铁 0', 'iron'], ['药 0', 'herb'], ['灵 0', 'spirit'], ['玉 0', 'jade'], ['丹 0', 'pill'], ['符 0/0', 'talisman'],
    ['妖丹 0', 'demon'], ['妖血 0', 'blood'], ['灵气 10', 'aura']];
  chips.forEach((c, i) => {
    const cx = 640 + (i % 5) * 122, cy = 92 + Math.floor(i / 5) * 28;
    const w = 28 + c[0].length * 11;
    s += K.chip(cx, cy, c[0], c[1], { w: Math.max(60, w), h: 22 }).svg;
  });
  // 进度条
  s += K.heading(640, 212, 608, '进度条 · 三色分段', { size: 13 });
  s += K.bar(640, 226, 280, 14, 0.72, { fill: P.gold });
  s += K.bar(940, 226, 280, 14, 0.45, { fill: P.jade });
  s += K.bar(640, 250, 280, 18, 0.88, { fill: P.cin });
  s += K.bar(940, 250, 280, 10, 0.3, { fill: P.gold });
  // 页签
  s += K.heading(32, 316, 560, '页签 / 分组', { size: 13 });
  const t1 = K.tabs(32, 330, ['属性', '装备', '肉身', '羁绊'], 1, { w: 84, h: 26 });
  s += t1.svg;
  const t2 = K.tabs(32, 366, ['全部', '基础', '修仙', '战备'], 0, { w: 44, h: 20, size: 10 });
  s += t2.svg;
  // 输入与下拉
  s += K.heading(640, 316, 608, '输入框 / 下拉 / 勾选', { size: 13 });
  s += K.input(640, 330, 240, 28, '输入种子：1024', { size: 12 });
  s += K.input(896, 330, 240, 28, '100%全额返还  ▾', { size: 12 });
  s += box(640, 372, 14, 14, { fill: P.paperHi, line: P.ink3, c: 2, flat: true });
  s += R(643, 377, 8, 2, P.jadeD) + R(645, 375, 2, 6, P.jadeD);
  s += text(662, 384, '遇重大奇遇 / 大劫提前停下', { size: 11, fill: P.ink2 });
  // 卡片与提示框
  s += K.heading(32, 420, 560, '卡片 / 卷轴小卡 / 提示框', { size: 13 });
  s += K.card(32, 434, 240, 110, { ornament: true });
  s += K.heading(46, 458, 212, '目标卡', { size: 12 });
  s += text(46, 482, '建造 3 座居所', { size: 12, fill: P.ink2 });
  s += K.bar(46, 494, 200, 10, 0.66, { fill: P.gold });
  s += text(46, 526, '左键选择 · 右键派遣', { size: 11, fill: P.ink4 });
  s += K.scrollPanel(292, 444, 250, 100);
  s += text(312, 484, '卷轴小卡（带轴头）', { size: 12, fill: P.ink, weight: 'bold' });
  s += text(312, 506, '用于日志条、目标卡、详情卡', { size: 11, fill: P.ink3 });
  s += K.tooltip(32, 560, 300, 74, ['仓储上限', '粮 45 / 120 · 木 30 / 80', '超出部分将溢出损耗']);
  // 轴头特写
  s += K.heading(640, 420, 608, '卷轴轴头 / 面板端头', { size: 13 });
  s += K.scrollPanel(640, 450, 560, 150);
  s += text(668, 496, '大面板卷轴：上下轴杆 + 金轴头 + 内框线 + 四角回纹', { size: 12, fill: P.ink2 });
  s += text(668, 520, '9-slice 建议：轴头固定 24px，中段轴杆横向延伸', { size: 11, fill: P.ink3 });
  s += text(668, 544, '污渍置于最底层，随机翻转，避免遮挡文字', { size: 11, fill: P.ink3 });
  s += K.button(668, 560, 120, 26, '确认', { variant: 'gold', size: 12, weight: 'bold' });
  s += K.button(796, 560, 120, 26, '取消', { variant: 'slate', size: 12 });
  // 色板
  s += K.heading(640, 640, 608, '色板', { size: 13 });
  const pal = [['纸', P.paper], ['纸亮', P.paperHi], ['纸暗', P.paperLo], ['墨', P.ink], ['墨2', P.ink2], ['墨3', P.ink3],
    ['朱砂', P.cin], ['鎏金', P.gold], ['青玉', P.jade], ['木', P.wood], ['石', P.slate]];
  pal.forEach((p, i) => {
    const px = 640 + i * 56;
    s += box(px, 654, 48, 32, { fill: p[1], line: P.ink2, c: 2, flat: true });
    s += text(px + 24, 700, p[0], { size: 10, fill: P.ink3, anchor: 'middle' });
  });
  return K.svg(1280, 720, s);
}

module.exports = { sheet };
