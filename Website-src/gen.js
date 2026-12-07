// One-time generator: builds static SVG fragments and injects them into the template.
const fs = require('fs');
const path = require('path');
const SCR = __dirname;
const OUT = path.join(__dirname, '..', 'Website');
const f = (n) => Math.round(n * 100) / 100;

// ---------- sample data (illustrative only) ----------
const C = {
  purple: '#C6A0F6', teal: '#81C9B9', blue: '#8AB4F8', red: '#F28B82',
  orange: '#F2B37A', sky: '#A8C7FA', grey: '#5F6368', dim: '#3C4043',
};
const data = [
  { name: 'Библиотека', size: 96, color: C.purple, kids: [['Containers', 31], ['Application Support', 27], ['Caches', 22], ['ещё 4 папки', 16]] },
  { name: 'Фото', size: 72, color: C.teal, kids: [['Медиатека', 66], ['ещё 2 папки', 6]] },
  { name: 'Программы', size: 64, color: C.blue, kids: [['Xcode', 19], ['Игры', 16], ['ещё 38 программ', 29]] },
  { name: 'Документы', size: 41, color: C.red, kids: [['Проекты', 24], ['Сканы', 9], ['ещё 6 папок', 8]] },
  { name: 'Загрузки', size: 38, color: C.orange, slice: true, kids: [['Установщики', 17], ['Видео', 13], ['ещё 41 файл', 8]] },
  { name: 'Система', size: 34, color: C.grey, note: 'защищено macOS', kids: [['macOS', 34]] },
  { name: 'Музыка', size: 18, color: C.sky, kids: [['Медиатека', 18]] },
  { name: 'ещё 5 папок', size: 9, color: C.dim, kids: [] },
];
const total = data.reduce((s, d) => s + d.size, 0);
const kidOpacity = [0.78, 0.6, 0.46, 0.34];

// ---------- sunburst ----------
const CX = 200, CY = 200;
const R0 = 74, R1 = 132, R2 = 134, R3 = 192;
const pt = (r, a) => [CX + r * Math.cos(a), CY + r * Math.sin(a)];
function sector(r0, r1, a0, a1) {
  const large = a1 - a0 > Math.PI ? 1 : 0;
  const [x0, y0] = pt(r1, a0), [x1, y1] = pt(r1, a1);
  const [x2, y2] = pt(r0, a1), [x3, y3] = pt(r0, a0);
  return `M${f(x0)} ${f(y0)}A${r1} ${r1} 0 ${large} 1 ${f(x1)} ${f(y1)}L${f(x2)} ${f(y2)}A${r0} ${r0} 0 ${large} 0 ${f(x3)} ${f(y3)}Z`;
}
// Rotate so the 'Загрузки' slice points right (-15deg) and can slide out toward the tag.
const before = data.slice(0, data.findIndex((d) => d.slice)).reduce((s, d) => s + d.size, 0);
const sliceMid = ((before + data.find((d) => d.slice).size / 2) / total) * Math.PI * 2;
let a = (-15 * Math.PI) / 180 - sliceMid;
let sb = '';
for (const d of data) {
  const span = (d.size / total) * Math.PI * 2;
  const a0 = a, a1 = a + span;
  const mid = (a0 + a1) / 2;
  const dx = f(Math.cos(mid)), dy = f(Math.sin(mid));
  let g = `<g class="sb-seg${d.slice ? ' sb-slice' : ''}" data-name="${d.name}" data-size="${d.size}"${d.note ? ` data-note="${d.note}"` : ''} style="--dx:${dx};--dy:${dy};--c:${d.color}" tabindex="-1">`;
  g += `<path class="sb-r1" d="${sector(R0, R1, a0, a1)}" fill="${d.color}"/>`;
  let k = a0;
  d.kids.forEach(([n, s], i) => {
    const ks = (s / total) * Math.PI * 2;
    g += `<path class="sb-r2" d="${sector(R2, R3, k, k + ks)}" fill="${d.color}" fill-opacity="${kidOpacity[Math.min(i, 3)]}"><title>${n}, ${s} ГБ</title></path>`;
    k += ks;
  });
  g += '</g>';
  sb += g;
  a = a1;
}
const sunburst = `<svg class="sunburst" viewBox="0 0 400 400" role="img" aria-labelledby="sb-title">
<title id="sb-title">Пример круговой диаграммы диска Macintosh HD: ${total} ГБ</title>
<defs><mask id="sb-mask" maskUnits="userSpaceOnUse" x="0" y="0" width="400" height="400"><circle id="sb-sweep" cx="200" cy="200" r="100" fill="none" stroke="#fff" stroke-width="210" pathLength="1" stroke-dasharray="1 2" transform="rotate(-90 200 200)"/></mask></defs>
<g class="sb-rings" mask="url(#sb-mask)">${sb}</g>
<circle class="sb-hole" cx="200" cy="200" r="${R0 - 4}"/>
</svg>`;

// ---------- treemap (squarified, two levels) ----------
function squarify(items, x, y, w, h) {
  // items: [{v, ...}] sorted desc; returns [{...item, x,y,w,h}]
  const out = [];
  const sum = items.reduce((s, i) => s + i.v, 0);
  const scale = (w * h) / sum;
  let rest = items.map((i) => ({ ...i, area: i.v * scale }));
  let rx = x, ry = y, rw = w, rh = h;
  const worst = (row, side) => {
    const s = row.reduce((t, r) => t + r.area, 0);
    let m = 0;
    for (const r of row) {
      const q = Math.max((side * side * r.area) / (s * s), (s * s) / (side * side * r.area));
      m = Math.max(m, q);
    }
    return m;
  };
  while (rest.length) {
    const side = Math.min(rw, rh);
    let row = [rest[0]];
    let i = 1;
    while (i < rest.length && worst([...row, rest[i]], side) <= worst(row, side)) { row.push(rest[i]); i++; }
    rest = rest.slice(i);
    const s = row.reduce((t, r) => t + r.area, 0);
    if (rw >= rh) {
      const cw = s / rh; let cy = ry;
      for (const r of row) { const ch = r.area / cw; out.push({ ...r, x: rx, y: cy, w: cw, h: ch }); cy += ch; }
      rx += cw; rw -= cw;
    } else {
      const ch = s / rw; let cx = rx;
      for (const r of row) { const cw = r.area / ch; out.push({ ...r, x: cx, y: ry, w: cw, h: ch }); cx += cw; }
      ry += ch; rh -= ch;
    }
  }
  return out;
}
const TW = 1000, TH = 560;
const top = squarify(data.map((d) => ({ v: d.size, d })), 0, 0, TW, TH);
const pc = (n, of) => f((n / of) * 100) + '%';
let tm = '';
top.forEach((t, idx) => {
  const d = t.d;
  tm += `<div class="tm-block" style="--i:${idx};--c:${d.color};left:${pc(t.x, TW)};top:${pc(t.y, TH)};width:${pc(t.w, TW)};height:${pc(t.h, TH)}" data-name="${d.name}" data-size="${d.size}">`;
  tm += `<div class="tm-inner"><p class="tm-label"><span class="tm-name">${d.name}</span> <span class="tm-size">${d.size} ГБ</span></p>`;
  if (d.kids.length) {
    // kids laid out in a box with the block's approximate aspect (minus header)
    const kw = t.w, kh = Math.max(t.h - 44, t.h * 0.4);
    const inner = squarify(d.kids.map(([n, s]) => ({ v: s, n })), 0, 0, kw, kh);
    tm += '<div class="tm-kids">';
    inner.forEach((k, i) => {
      tm += `<span class="tm-kid" style="left:${pc(k.x, kw)};top:${pc(k.y, kh)};width:${pc(k.w, kw)};height:${pc(k.h, kh)};--o:${kidOpacity[Math.min(i, 3)]}" title="${k.n}, ${k.v} ГБ"></span>`;
    });
    tm += '</div>';
  }
  tm += '</div></div>';
});
const treemap = `<div class="treemap" role="img" aria-label="Пример карты блоков: те же папки, площадь блока пропорциональна размеру">${tm}</div>`;

// ---------- cake line icon ----------
// Ellipse-based cake: top centre (60,46), rx 44, ry 19, two layers of height 16.
function cake({ stroke = 'currentColor', fill = 'var(--cake-fill)', sw = 3.2, id = 'cake' } = {}) {
  const cx = 56, cy = 44, rx = 42, ry = 18, H = 17;
  const deg = Math.PI / 180;
  const a1 = -18 * deg, a2 = 52 * deg; // wedge cut out
  const P = (t, dy = 0, ox = 0, oy = 0) => [f(cx + ox + rx * Math.cos(t)), f(cy + oy + ry * Math.sin(t) + dy)];
  const arc = (from, to, dy = 0, ox = 0, oy = 0, sweep = 1) => {
    const [x, y] = P(to, dy, ox, oy);
    const large = Math.abs(to - from) > Math.PI ? 1 : 0;
    return `A${rx} ${ry} 0 ${large} ${sweep} ${x} ${y}`;
  };
  const M = (p) => `M${p[0]} ${p[1]}`, L = (p) => `L${p[0]} ${p[1]}`;
  const pi = Math.PI;
  // --- body ---
  // outer wall (front visible: from a2 to pi)
  const wall = `${M(P(a2))}${arc(a2, pi)}${L(P(pi, 2 * H))}${arc(pi, a2, 2 * H, 0, 0, 0)}Z`;
  const midLine = `${M(P(pi, H))}${arc(pi, a2, H, 0, 0, 0)}`;
  // cut face along radius to a1 (faces viewer)
  const c = [cx, cy];
  const cutFace = `${M(c)}${L(P(a1))}${L(P(a1, 2 * H))}${L([cx, cy + 2 * H])}Z`;
  const cutMid = `${M([cx, cy + H])}${L(P(a1, H))}`;
  // top face
  const topFace = `${M(c)}${L(P(a2))}${arc(a2, a1 + 2 * pi)}Z`;
  // --- slice ---
  const bis = (a1 + a2) / 2;
  const sTop = (ox, oy) => `${M([cx + ox, cy + oy])}${L(P(a1, 0, ox, oy))}${arc(a1, a2, 0, ox, oy)}Z`;
  const sWall = (ox, oy) => `${M(P(0, 0, ox, oy))}${arc(0, a2, 0, ox, oy)}${L(P(a2, 2 * H, ox, oy))}${arc(a2, 0, 2 * H, ox, oy, 0)}Z`;
  const sWallMid = (ox, oy) => `${M(P(0, H, ox, oy))}${arc(0, a2, H, ox, oy)}`;
  const sFace = (ox, oy) => `${M([cx + ox, cy + oy])}${L(P(a2, 0, ox, oy))}${L(P(a2, 2 * H, ox, oy))}${L([cx + ox, cy + oy + 2 * H])}Z`;
  const sFaceMid = (ox, oy) => `${M([cx + ox, cy + oy + H])}${L(P(a2, H, ox, oy))}`;
  const so = [0, 0];
  const dx = f(Math.cos(bis) * 1), dy = f(Math.sin(bis) * 1);
  return `<g class="cake-body">
<path d="${wall}"/><path d="${cutFace}"/><path d="${topFace}"/><path d="${midLine}" fill="none"/><path d="${cutMid}" fill="none"/>
</g>
<g class="cake-slice" style="--sx:${dx};--sy:${dy}">
<path d="${sWall(...so)}"/><path d="${sFace(...so)}"/><path d="${sTop(...so)}"/><path d="${sWallMid(...so)}" fill="none"/><path d="${sFaceMid(...so)}" fill="none"/>
</g>`;
}
const cakeInner = cake();
const cakeSvg = (cls, label) => `<svg class="${cls}" viewBox="0 0 128 96" ${label ? `role="img" aria-label="${label}"` : 'aria-hidden="true"'}>${cakeInner}</svg>`;

// favicon (standalone, explicit colours)
const fav = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 96"><style>path{fill:#FBF8F1;stroke:#2A2A2A;stroke-width:5;stroke-linejoin:round;stroke-linecap:round}path[fill=none]{fill:none}.cake-slice{transform:translate(12px,8px)}</style>${cakeInner}</svg>`;
fs.writeFileSync(path.join(OUT, 'assets/cake.svg'), fav);

let html = fs.readFileSync(path.join(SCR, 'template.html'), 'utf8');
html = html
  .replace('<!--SUNBURST-->', sunburst)
  .replace('<!--TREEMAP-->', treemap)
  .replace('<!--SUNBURST_SMALL-->', sunburst.replace(/sb-mask/g, 'sb-mask-2').replace('id="sb-sweep"', '').replace(/sb-title/g, 'sb-title-2').replace('class="sunburst"', 'class="sunburst sunburst--view"'))
  .replace(/<!--CAKE:([^:>]+?)(?::([^>]*))?-->/g, (_, cls, label) => cakeSvg(cls, label));
fs.writeFileSync(path.join(OUT, 'index.html'), html);
console.log('ok', total, 'GB', html.length, 'bytes');
