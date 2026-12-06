'use strict';
// 弹窗预览：奇遇（640 宽，全屏遮罩 + 居中卷轴）
const { P, R, text } = require('./lib');
const K = require('./kit');

function modal() {
  let s = R(0, 0, 1280, 720, '#17120C');
  s += R(0, 0, 1280, 720, 'url(#grainD)');
  // 遮罩下隐约可见的 HUD 轮廓
  s += R(0, 0, 1280, 52, '#2A2118') + R(244, 676, 792, 38, '#2A2118') + R(10, 58, 356, 46, '#2A2118');
  const x = 320, y = 150, w = 640, h = 404;
  s += K.scrollPanel(x, y, w, h);
  const cx = x + 28, cw = w - 56;
  s += K.heading(cx, y + 50, cw, '奇遇 · 寒潭古洞', { size: 16, flourish: true });
  s += R(cx, y + 60, cw, 2, P.ink4);
  s += K.card(cx, y + 74, cw, 132);
  const story = ['后山寒潭水汽氤氲，潭底隐约有灵光浮动。', '你运起神识探查，发现潭底石壁上刻着一段残缺功法，', '旁边还生着三株百年灵草。', '潭中似有妖兽气息，若贸然深入恐有损伤。'];
  story.forEach((ln, i) => { s += text(cx + 16, y + 100 + i * 26, ln, { size: 13, fill: P.ink2 }); });
  s += text(cx, y + 234, '你将如何抉择？', { size: 13, fill: P.goldD, weight: 'bold' });
  const choices = [['深入潭底取功法', '风险：可能受伤 · 收益：残缺功法', 'cin'],
    ['采摘灵草后返回', '稳健：获得百年灵草 ×3', 'jade'],
    ['召集门人一同前往', '耗时：3 天 · 收益：功法与灵草', 'gold']];
  choices.forEach((c, i) => {
    const by = y + 250 + i * 44;
    s += K.button(cx, by, cw, 36, c[0], { variant: c[2], size: 13, weight: 'bold' });
    s += text(cx + cw - 14, by + 24, c[1], { size: 11, fill: c[2] === 'cin' ? P.paperHi : P.ink2, anchor: 'end' });
  });
  return K.svg(1280, 720, s);
}

module.exports = { modal };
