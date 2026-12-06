'use strict';
const fs = require('fs');
const path = require('path');
const { hudA } = require('./hud_a');
const { hudB } = require('./hud_b');
const { panel } = require('./panel');
const { modal } = require('./modal');
const { sheet } = require('./sheet');
const { title } = require('./title');

const out = process.argv[2];
if (!out) { console.error('usage: node build.js <outDir>'); process.exit(1); }
fs.mkdirSync(out, { recursive: true });

const files = [
  ['01_hud_state_a.svg', hudA(), 'HUD 状态 A · 选中凡人', '顶栏 / 日志条 / 目标卡 / 建筑详情卷轴 / 选中指令面板 / 小地图 / 底部导航分组'],
  ['02_hud_state_b.svg', hudB(), 'HUD 状态 B · 选中修士', '修士指令面板 / 已选修士列表 / 导航子栏 / 快进弹窗'],
  ['03_panel_disciples.svg', panel(), '大面板 · 生灵谱系', '1152×564 居中卷轴：筛选头 + 左列表 + 右详情（属性 / 装备 / 灵根 / 体质）'],
  ['04_modal_encounter.svg', modal(), '弹窗 · 奇遇', '全屏遮罩 + 640 宽居中卷轴：标题 / 故事卡 / 三选项'],
  ['05_component_sheet.svg', sheet(), '组件规范页', '按钮四变体×四态 / 资源 chip / 进度条 / 页签 / 输入 / 卡片 / 提示框 / 轴头 / 色板'],
  ['06_title_screen.svg', title(), '标题界面', '山水墨色背景 + 居中卷轴主卡：八卦印章 / 标题 / 种子与开局参数 / 主按钮 / 版本号'],
];
for (const [name, svg] of files) fs.writeFileSync(path.join(out, name), svg, 'utf8');

const html = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8"/>
<title>像素羊皮纸 UI 重绘预览</title>
<style>
  body { margin: 0; padding: 32px; background: #20180F; color: #E9DAB2;
         font-family: KaiTi, STKaiti, "Kaiti SC", SimSun, serif; }
  h1 { font-size: 24px; margin: 0 0 6px; letter-spacing: 2px; }
  p.lead { margin: 0 0 28px; color: #A8936C; font-size: 14px; }
  section { margin: 0 0 40px; }
  h2 { font-size: 17px; margin: 0 0 4px; color: #E6C873; }
  p.cap { margin: 0 0 12px; font-size: 13px; color: #A8936C; }
  .frame { border: 2px solid #4A3620; background: #17120C; line-height: 0; max-width: 1280px; }
  .frame img { width: 100%; height: auto; image-rendering: pixelated; display: block; }
</style>
</head>
<body>
<h1>像素羊皮纸 UI 重绘预览</h1>
<p class="lead">SVG 绘制 · 1280×720 视口 · 2px 像素网格 · 仅预览，未接入游戏工程</p>
${files.map(([name, , title, cap]) => `<section>
  <h2>${title}</h2>
  <p class="cap">${cap}</p>
  <div class="frame"><img src="${name}" alt="${title}"/></div>
</section>`).join('\n')}
</body>
</html>
`;
fs.writeFileSync(path.join(out, 'index.html'), html, 'utf8');
console.log('written:', files.map((f) => f[0]).join(', '), '+ index.html');
