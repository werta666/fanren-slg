'use strict';
// 生成游戏内素材：SVG 拼版 -> 无头 Edge 栅格化 -> 按坐标裁切为 assets/ui/ui_gq_*.png
// 用法：node build_assets.js <工程根目录>
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const K = require('./kit');
const { list } = require('./assets');
const { titleBg } = require('./title');

const root = process.argv[2];
if (!root) { console.error('usage: node build_assets.js <projectRoot>'); process.exit(1); }
const outDir = path.join(root, 'assets', 'ui');
const tmp = path.join(process.env.TEMP || '.', 'ui_gq_build');
fs.mkdirSync(tmp, { recursive: true });
fs.mkdirSync(outDir, { recursive: true });

const EDGE = ['C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
  'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe'].find((p) => fs.existsSync(p));
if (!EDGE) { console.error('msedge not found'); process.exit(1); }

const SHEET_W = 1280, GAP = 16;
function layout(items) {
  const sheets = [];
  let cur = { w: 0, h: 0, body: '', items: [] };
  let x = 0, y = 0, rowH = 0;
  for (const it of items) {
    if (x + it.w > SHEET_W) { x = 0; y += rowH + GAP; rowH = 0; }
    cur.body += `<g transform="translate(${x},${y})">${it.body}</g>`;
    cur.items.push({ name: it.name, x, y, w: it.w, h: it.h });
    x += it.w + GAP;
    rowH = Math.max(rowH, it.h);
    cur.w = Math.max(cur.w, x - GAP);
    cur.h = Math.max(cur.h, y + rowH);
  }
  sheets.push(cur);
  return sheets;
}

function shoot(svgPath, pngPath, w, h) {
  execFileSync(EDGE, ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
    '--default-background-color=00000000', `--window-size=${w},${h}`, `--screenshot=${pngPath}`,
    'file:///' + svgPath.replace(/\\/g, '/')], { stdio: 'ignore' });
}

const small = list();
const sheets = layout(small);
const jobs = [];
sheets.forEach((sh, i) => {
  const svg = path.join(tmp, `sheet${i}.svg`);
  const png = path.join(tmp, `sheet${i}.png`);
  fs.writeFileSync(svg, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${sh.w} ${sh.h}" width="${sh.w}" height="${sh.h}" shape-rendering="crispEdges">${K.defs()}${sh.body}</svg>`, 'utf8');
  shoot(svg, png, sh.w, sh.h);
  for (const it of sh.items) jobs.push({ sheet: png, name: it.name, x: it.x, y: it.y, w: it.w, h: it.h });
});

// 标题背景单独一张
const bgSvg = path.join(tmp, 'title_bg.svg');
const bgPng = path.join(tmp, 'title_bg.png');
fs.writeFileSync(bgSvg, K.svg(1280, 720, titleBg()), 'utf8');
shoot(bgSvg, bgPng, 1280, 720);
jobs.push({ sheet: bgPng, name: 'ui_gq_title_bg', x: 0, y: 0, w: 1280, h: 720 });

const jobFile = path.join(tmp, 'jobs.json');
fs.writeFileSync(jobFile, JSON.stringify({ outDir, jobs }, null, 2), 'utf8');
const ps = path.join(__dirname, 'crop_assets.ps1');
const out = execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ps, '-JobFile', jobFile], { encoding: 'utf8' });
process.stdout.write(out);
