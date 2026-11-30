/* Estadísticas: lee la tabla "estadisticas" y genera gráficas (Chart.js) con interpretación y vista de tabla. */
EduSex.alListo(async ({ sb }) => {
  const { esc, numero, mensajeError } = EduSex;
  const cont = document.getElementById('graficas');
  const { data, error } = await sb.from('estadisticas').select('*').order('grupo').order('orden');
  if (error) { cont.innerHTML = `<div class="col-12"><div class="alert alert-danger">${esc(mensajeError(error))}</div></div>`; return; }

  const css = getComputedStyle(document.documentElement);
  const COLOR = { 'Villa Victoria': css.getPropertyValue('--series-1').trim(), 'Estado de México': css.getPropertyValue('--series-2').trim(), 'México': css.getPropertyValue('--series-3').trim() };
  const g = (k) => data.filter((d) => d.grupo === k);
  const val = (k, etiqueta) => (g(k).find((d) => d.etiqueta === etiqueta) || {}).valor;

  Chart.defaults.font.family = getComputedStyle(document.body).fontFamily;
  Chart.defaults.color = '#5f5a70';
  Chart.defaults.plugins.legend.labels.boxWidth = 12;

  // Indicadores destacados
  const t = (valor, etiqueta, fuente) => `<div class="col-6 col-lg-3"><div class="card card-es p-3 h-100 stat-tile"><div class="value">${valor}</div><div class="label">${etiqueta}</div><div class="source-note mt-1">${fuente}</div></div></div>`;
  document.getElementById('tiles').innerHTML =
    t(numero(val('pct_madres_adolescentes', 'Villa Victoria'), 1) + ' %', 'de los nacimientos en Villa Victoria fueron de madres menores de 20 años (2022)', 'INEGI, cálculo propio') +
    t(numero(g('vv_edad_madre').filter((d) => ['Menos de 15', '15 a 19'].includes(d.etiqueta)).reduce((a, d) => a + Number(d.valor), 0)), 'nacimientos de madres adolescentes residentes en Villa Victoria (2022)', 'INEGI, cálculo propio') +
    t(numero(val('tasa_10_17_entidades', 'Estado de México'), 1), 'nacimientos por cada mil mujeres de 10 a 17 años en el Estado de México (2025)', 'INEGI, ENR 2025') +
    t('Alto', 'grado de marginación de Villa Victoria (lugar 2 de 125 en el estado)', 'CONAPO 2020');

  const graficas = [];
  function tarjeta(id, titulo, filas, interpretacion, ancho = 'col-lg-6') {
    const f = filas[0] || {};
    const tabla = `<table class="table table-sm table-es mt-2 mb-0"><thead><tr><th>Concepto</th><th>Territorio</th><th>Año</th><th class="text-end">Valor</th></tr></thead><tbody>${
      filas.map((r) => `<tr><td>${esc(r.etiqueta)}</td><td>${esc(r.territorio)}</td><td>${r.anio}</td><td class="text-end">${numero(r.valor, Number(r.valor) % 1 ? 1 : 0)} ${esc(r.unidad)}</td></tr>`).join('')}</tbody></table>`;
    const notas = filas.filter((r) => r.nota).map((r) => `<li>${esc(r.etiqueta)}: ${esc(r.nota)}</li>`).join('');
    return `<div class="${ancho}"><section class="card card-es p-4 h-100" aria-labelledby="h-${id}">
      <h2 id="h-${id}" class="h6 mb-1">${esc(titulo)}</h2><p class="small text-muted mb-2">${esc(f.indicador || '')} · ${esc(f.unidad || '')}</p>
      <div class="chart-wrap"><canvas id="${id}" role="img" aria-label="${esc(titulo)}"></canvas></div>
      <div class="interpretation p-3 mt-3 small"><i class="bi bi-lightbulb me-1"></i><strong>Interpretación:</strong> ${interpretacion}</div>
      ${notas ? `<ul class="small text-muted mt-2 mb-0">${notas}</ul>` : ''}
      <button class="btn btn-link btn-sm px-0 mt-2" type="button" data-bs-toggle="collapse" data-bs-target="#tb-${id}" aria-expanded="false"><i class="bi bi-table me-1"></i>Ver tabla de datos</button>
      <div class="collapse" id="tb-${id}"><div class="table-responsive">${tabla}</div></div>
      <p class="source-note mt-2 mb-0">Fuente: ${[...new Map(filas.map((r) => [r.fuente_nombre, r.fuente_url])).entries()].map(([n, u]) => u ? `<a href="${esc(u)}" target="_blank" rel="noopener">${esc(n)}</a>` : esc(n)).join('; ')}</p>
    </section></div>`;
  }

  const barras = (id, labels, datasets, opts = {}) => graficas.push(() => new Chart(document.getElementById(id), {
    type: 'bar',
    data: { labels, datasets: datasets.map((d) => ({ borderRadius: 4, borderSkipped: 'start', maxBarThickness: 44, borderWidth: 0, ...d })) },
    options: { responsive: true, maintainAspectRatio: false, indexAxis: opts.horizontal ? 'y' : 'x',
      plugins: { legend: { display: datasets.length > 1, position: 'bottom' },
        tooltip: { callbacks: { label: (c) => `${c.dataset.label ? c.dataset.label + ': ' : ''}${numero(c.raw, opts.dec ?? 1)} ${opts.unidad || ''}` } } },
      scales: { [opts.horizontal ? 'x' : 'y']: { beginAtZero: true, grid: { color: '#eee' }, ticks: { callback: (v) => numero(v, 0) + (opts.sufijo || '') } },
        [opts.horizontal ? 'y' : 'x']: { grid: { display: false } } } }
  }));

  // Agrupadas por territorio (orden fijo de color)
  function porTerritorio(k) {
    const filas = g(k);
    const etiquetas = [...new Set(filas.map((r) => r.etiqueta))];
    const territorios = ['Villa Victoria', 'Estado de México', 'México'].filter((tt) => filas.some((r) => r.territorio === tt));
    return { etiquetas, datasets: territorios.map((tt) => ({ label: tt === 'México' ? 'Nacional' : tt, backgroundColor: COLOR[tt],
      data: etiquetas.map((e) => Number((filas.find((r) => r.territorio === tt && r.etiqueta === e) || {}).valor ?? NaN)) })) };
  }

  let html = '';
  const pct = g('pct_madres_adolescentes');
  html += tarjeta('c1', 'Nacimientos de madres adolescentes: comparación territorial (2022)', pct,
    `En Villa Victoria casi <strong>18 de cada 100</strong> nacimientos fueron de madres menores de 20 años, unos 3 puntos más que en el estado y el país. El municipio está por arriba del promedio, por eso la prevención local es prioritaria.`);
  barras('c1', pct.map((r) => r.etiqueta), [{ label: '% de nacimientos', data: pct.map((r) => Number(r.valor)), backgroundColor: pct.map((r) => COLOR[r.territorio]) }], { unidad: '%', sufijo: ' %' });

  const edad = g('vv_edad_madre');
  html += tarjeta('c2', 'Villa Victoria: nacimientos según edad de la madre (2022)', edad,
    `El grupo de 20 a 24 años concentra más nacimientos, pero el de <strong>15 a 19 años (433)</strong> es el cuarto más numeroso, mayor que el de 35 años o más. Se registraron 3 nacimientos de madres menores de 15 años.`);
  barras('c2', edad.map((r) => r.etiqueta), [{ label: 'Nacimientos', data: edad.map((r) => Number(r.valor)),
    backgroundColor: edad.map((r) => ['Menos de 15', '15 a 19'].includes(r.etiqueta) ? COLOR['Villa Victoria'] : '#c9c2dc') }], { dec: 0, unidad: 'nacimientos' });

  const esco = porTerritorio('escolaridad_madres_adol');
  html += tarjeta('c3', 'Escolaridad de las madres adolescentes (2022)', g('escolaridad_madres_adol'),
    `Sólo el <strong>10.6 %</strong> de las madres adolescentes de Villa Victoria tenía preparatoria, frente al 24.9 % estatal; y casi 1 de cada 3 tenía primaria o menos. La escolaridad es una variable socioeconómica muy relacionada con el embarazo temprano.`);
  barras('c3', esco.etiquetas, esco.datasets, { unidad: '%', sufijo: ' %' });

  const cony = porTerritorio('conyugal_madres_adol');
  html += tarjeta('c4', 'Situación conyugal de las madres adolescentes (2022)', g('conyugal_madres_adol'),
    `En Villa Victoria el <strong>83.3 %</strong> de las madres adolescentes vivía en unión libre al registrar a su bebé, más que en el estado (70.3 %) y el país (63.8 %).`);
  barras('c4', cony.etiquetas, cony.datasets, { unidad: '%', sufijo: ' %' });

  const tasa = g('tasa_10_17_entidades');
  html += tarjeta('c5', 'Tasa de nacimientos de madres de 10 a 17 años por entidad (2025)', tasa,
    `El Estado de México (8.1 por cada mil) está por debajo de la media nacional (9.6) y lejos de Chiapas (18.5). Ojo: es un dato <strong>estatal</strong>; no hay una tasa municipal publicada para Villa Victoria.`);
  barras('c5', tasa.map((r) => r.etiqueta), [{ label: 'Tasa por mil', data: tasa.map((r) => Number(r.valor)),
    backgroundColor: tasa.map((r) => r.territorio === 'Estado de México' ? COLOR['Estado de México'] : r.territorio === 'México' ? COLOR['México'] : '#c9c2dc') }], { horizontal: true, unidad: 'por mil' });

  const evo = g('evolucion_10_17');
  html += tarjeta('c6', 'Nacimientos de madres de 10 a 17 años: 2024 contra 2025', evo,
    `Entre 2024 y 2025 los nacimientos de madres menores de edad bajaron <strong>10.6 %</strong> en el Estado de México (de 11,002 a 9,833) y 4.7 % en el país. Es un avance, pero cada caso sigue siendo importante.`);
  const anios = ['2024', '2025'];
  barras('c6', anios, [
    { label: 'Estado de México', backgroundColor: COLOR['Estado de México'], data: anios.map((a) => Number((evo.find((r) => r.territorio === 'Estado de México' && String(r.anio) === a) || {}).valor)) }
  ], { dec: 0, unidad: 'nacimientos' });

  const nat = g('nacional_edad_madre');
  html += tarjeta('c7', 'México: nacimientos según edad de la madre (2025)', nat,
    `A nivel nacional, el <strong>12.2 %</strong> de los nacimientos registrados en 2025 fue de madres menores de 20 años (0.4 % menores de 15 y 11.8 % de 15 a 19).`);
  barras('c7', nat.map((r) => r.etiqueta), [{ label: '% de nacimientos', data: nat.map((r) => Number(r.valor)), backgroundColor: COLOR['México'] }], { unidad: '%', sufijo: ' %' });

  const tn = g('tasa_natalidad');
  html += tarjeta('c8', 'Tasa bruta de natalidad (2022)', tn,
    `Villa Victoria registró <strong>22 nacimientos por cada mil habitantes</strong>, casi el doble del promedio estatal (12.8): es uno de los cinco municipios con natalidad más alta del Estado de México.`);
  barras('c8', tn.map((r) => r.etiqueta), [{ label: 'Por cada mil habitantes', data: tn.map((r) => Number(r.valor)), backgroundColor: tn.map((r) => COLOR[r.territorio]) }], { unidad: 'por mil' });

  cont.innerHTML = html;
  graficas.forEach((fn) => fn());

  // Tabla socioeconómica
  const socio = g('vv_socioeconomico');
  document.getElementById('tabla-socio').innerHTML = `<thead><tr><th>Indicador</th><th>Año</th><th class="text-end">Valor</th><th>Fuente</th></tr></thead><tbody>${socio.map((r) => `
    <tr><td>${esc(r.indicador)}${r.nota ? `<br><small class="text-muted">${esc(r.nota)}</small>` : ''}</td><td>${r.anio}</td>
    <td class="text-end fw-bold">${numero(r.valor, Number(r.valor) % 1 ? 2 : 0)} ${esc(r.unidad)}</td>
    <td class="small">${r.fuente_url ? `<a href="${esc(r.fuente_url)}" target="_blank" rel="noopener">${esc(r.fuente_nombre)}</a>` : esc(r.fuente_nombre)}</td></tr>`).join('')}</tbody>`;
});
