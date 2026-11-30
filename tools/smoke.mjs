import puppeteer from 'puppeteer-core';
import http from 'http'; import fs from 'fs'; import path from 'path';
const root = path.resolve('..');
const types = { '.html':'text/html; charset=utf-8', '.js':'text/javascript', '.css':'text/css', '.svg':'image/svg+xml', '.png':'image/png' };
const srv = http.createServer((q, r) => { const p = path.join(root, decodeURIComponent(q.url.split('?')[0]) === '/' ? 'index.html' : decodeURIComponent(q.url.split('?')[0]));
  fs.readFile(p, (e, d) => { if (e) { r.writeHead(404); r.end(); return; } r.writeHead(200, { 'Content-Type': types[path.extname(p)] || 'application/octet-stream' }); r.end(d); }); }).listen(5501);
const b = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: true });
const pages = ['index','login','registro','recuperar','restablecer','centros','chat','dashboard','normativa','derechos','estadisticas','mitos','cuestionarios','resultados','admin'];
for (const pg of pages) {
  const p = await b.newPage(); const errs = [];
  p.on('pageerror', e => errs.push('PAGEERR ' + e.message));
  p.on('console', m => { if (m.type() === 'error') errs.push('CONSOLE ' + m.text()); });
  await p.goto(`http://localhost:5501/${pg}.html`, { waitUntil: 'networkidle2', timeout: 30000 }).catch(e => errs.push('NAV ' + e.message));
  await new Promise(r => setTimeout(r, 600));
  const url = p.url().replace('http://localhost:5501/', '');
  const vis = await p.evaluate(() => document.getElementById('main')?.classList.contains('auth-ok'));
  console.log(pg.padEnd(14), '->', url.padEnd(40), 'visible:', vis, errs.length ? '\n   ' + errs.join('\n   ') : '');
  await p.close();
}
await b.close(); srv.close();
