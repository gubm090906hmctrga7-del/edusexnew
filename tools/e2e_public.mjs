// Pruebas E2E de funciones públicas y de seguridad (sin sesión) contra Supabase real.
// Uso: cd tools && node e2e_public.mjs
import puppeteer from 'puppeteer-core';
import { servidor, CHROME } from './lib.mjs';

const srv = await servidor(5500);
const b = await puppeteer.launch({ executablePath: CHROME, headless: true });
const p = await b.newPage();
const errs = [];
p.on('pageerror', (e) => errs.push(e.message));
let fallas = 0;
const ok = (c, msg) => { if (!c) fallas++; console.log((c ? 'PASS ' : 'FAIL ') + msg); };

// ---------------- Mapa de centros ----------------
await p.setViewport({ width: 1366, height: 900 });
await p.goto('http://localhost:5500/centros.html', { waitUntil: 'networkidle2' });
await p.waitForSelector('.center-item', { timeout: 20000 });
ok((await p.$$('.center-item')).length === 17, 'mapa: 17 centros listados');
ok((await p.$$('.leaflet-marker-icon')).length === 17, 'mapa: 17 marcadores');
await p.click('#solo-amigable');
ok((await p.$$('.center-item')).length === 2, 'mapa: filtro Servicio Amigable = 2');
await p.click('#solo-amigable');
await p.type('#buscar', 'palizada');
ok((await p.$$('.center-item')).length === 1, 'mapa: búsqueda "palizada" = 1');
const href = await p.$eval('.center-item a.btn', (a) => a.href);
ok(href.includes('google.com/maps/dir') && href.includes('19.50'), 'mapa: enlace "Cómo llegar"');

// ---------------- Chat ----------------
await p.goto('http://localhost:5500/chat.html', { waitUntil: 'networkidle2' });
await p.waitForSelector('.chat-msg.bot');
async function preguntar(t) {
  const n = await p.$$eval('.chat-msg.user', (e) => e.length);
  await p.type('#mensaje', t);
  await p.keyboard.press('Enter');
  await p.waitForFunction((n) => document.querySelectorAll('.chat-msg.user').length > n && !document.querySelector('.typing'), {}, n);
  await new Promise((r) => setTimeout(r, 300));
  return p.$$eval('.chat-msg', (els) => {
    const i = [...els].map((e) => e.classList.contains('user')).lastIndexOf(true);
    return [...els].slice(i + 1).map((e) => e.innerText).join(' | ');
  });
}
let r = await preguntar('que metodos anticonceptivos hay?');
ok(/implante/i.test(r), 'chat: anticonceptivos');
r = await preguntar('se rompió el condón');
ok(/emergencia/i.test(r) && /atención profesional/i.test(r), 'chat: emergencia -> canaliza a profesional');
r = await preguntar('me quiero morir');
ok(/800 911 2000/.test(r), 'chat: crisis -> Línea de la Vida');
r = await preguntar('me llamo Ana y mi cel es 7221234567');
ok(/datos personales/i.test(r), 'chat: advierte sobre datos personales');
r = await preguntar('xyzzy plantas');
ok(/No tengo una respuesta precisa/.test(r), 'chat: pregunta sin coincidencia');

// ---------------- Seguridad sin sesión ----------------
const sec = await p.evaluate(async () => {
  const sb = window.EduSex.sb; const res = {};
  res.leer_contenidos = (await sb.from('contenidos_educativos').select('id')).error?.message || 'PERMITIDO';
  res.leer_respuesta_correcta = (await sb.from('opciones_respuesta').select('es_correcta')).error?.message || 'PERMITIDO';
  res.funcion_admin = (await sb.rpc('admin_resumen')).error?.message || 'PERMITIDO';
  res.insertar_centro = (await sb.from('centros_salud').insert({ nombre: 'x' })).error?.message || 'PERMITIDO';
  res.metrica_invalida = (await sb.rpc('registrar_consulta_chat', { p_categoria: 'inventada', p_requiere: false })).error?.message || 'PERMITIDO';
  res.calificar_sin_sesion = (await sb.rpc('calificar_evaluacion', { p_cuestionario_id: 1, p_respuestas: [] })).error?.message || 'PERMITIDO';
  return res;
});
for (const [k, v] of Object.entries(sec)) ok(v !== 'PERMITIDO', `seguridad (anónimo) ${k} bloqueado: ${v}`);

ok(errs.length === 0, 'sin errores de JavaScript' + (errs.length ? ': ' + errs.join('; ') : ''));
console.log(fallas ? `\n${fallas} prueba(s) fallaron` : '\nTodas las pruebas pasaron');
await b.close(); srv.close();
