/*
 * Panel de administración. Todas las operaciones están protegidas en Supabase con
 * políticas RLS (sólo rol admin) y funciones que validan es_admin().
 */
EduSex.alListo(async ({ perfil, sb }) => {
  const { esc, fecha, numero, toast, confirmar, mensajeError } = EduSex;
  const panel = document.getElementById('admin-panel');
  const tabs = document.getElementById('admin-tabs');
  const modalEl = document.getElementById('modal-form');
  const modal = new bootstrap.Modal(modalEl);
  const spinner = '<div class="text-center py-5"><div class="spinner-border text-primary" role="status"></div></div>';

  // ---------------- Definición de tablas administrables (CRUD genérico) ----------------
  const SECCIONES = [['normativa', 'Normativa'], ['derechos', 'Derechos'], ['impacto', 'Impacto'], ['prevencion', 'Prevención'], ['institucional', 'Institucional']];
  const CRUD = {
    contenidos: { tabla: 'contenidos_educativos', titulo: 'Contenido educativo', orden: ['seccion', 'orden'],
      columnas: [['seccion', 'Sección'], ['titulo', 'Título'], ['orden', 'Orden'], ['publicado', 'Publicado']],
      campos: [
        { n: 'seccion', l: 'Sección', t: 'select', op: SECCIONES, req: true },
        { n: 'titulo', l: 'Título', req: true, max: 150 },
        { n: 'resumen', l: 'Resumen', t: 'textarea', req: true, max: 400, rows: 2 },
        { n: 'cuerpo', l: 'Contenido (párrafos separados por una línea en blanco; viñetas con "- ")', t: 'textarea', req: true, rows: 8 },
        { n: 'icono', l: 'Ícono (Bootstrap Icons, ej. bi-heart)', max: 40, def: 'bi-info-circle' },
        { n: 'fuente_nombre', l: 'Fuente', max: 250 }, { n: 'fuente_url', l: 'URL de la fuente', t: 'url', max: 500 },
        { n: 'orden', l: 'Orden', t: 'number', def: 0 }, { n: 'publicado', l: 'Publicado', t: 'bool', def: true }] },
    mitos: { tabla: 'mitos_realidades', titulo: 'Mito o realidad', orden: ['orden'],
      columnas: [['afirmacion', 'Afirmación'], ['es_mito', 'Es mito'], ['orden', 'Orden'], ['publicado', 'Publicado']],
      campos: [
        { n: 'afirmacion', l: 'Afirmación', t: 'textarea', req: true, max: 300, rows: 2 },
        { n: 'es_mito', l: 'Es un MITO (desmarcado = realidad)', t: 'bool', def: true },
        { n: 'explicacion', l: 'Explicación', t: 'textarea', req: true, rows: 4 },
        { n: 'fuente_nombre', l: 'Fuente', max: 250 }, { n: 'fuente_url', l: 'URL de la fuente', t: 'url', max: 500 },
        { n: 'orden', l: 'Orden', t: 'number', def: 0 }, { n: 'publicado', l: 'Publicado', t: 'bool', def: true }] },
    estadisticas: { tabla: 'estadisticas', titulo: 'Dato estadístico', orden: ['grupo', 'orden'],
      columnas: [['grupo', 'Grupo'], ['etiqueta', 'Etiqueta'], ['territorio', 'Territorio'], ['anio', 'Año'], ['valor', 'Valor'], ['unidad', 'Unidad']],
      campos: [
        { n: 'grupo', l: 'Grupo (identifica la gráfica)', req: true, max: 40 }, { n: 'indicador', l: 'Indicador', req: true, max: 200 },
        { n: 'etiqueta', l: 'Etiqueta corta', req: true, max: 80 },
        { n: 'ambito', l: 'Ámbito', t: 'select', op: [['municipal', 'Municipal'], ['estatal', 'Estatal'], ['nacional', 'Nacional']], req: true },
        { n: 'territorio', l: 'Territorio', req: true, max: 100 }, { n: 'anio', l: 'Año', t: 'number', req: true },
        { n: 'valor', l: 'Valor', t: 'number', req: true, step: 'any' }, { n: 'unidad', l: 'Unidad', req: true, max: 60 },
        { n: 'fuente_nombre', l: 'Fuente oficial', req: true, max: 300 }, { n: 'fuente_url', l: 'URL de la fuente', t: 'url', max: 500 },
        { n: 'nota', l: 'Nota', t: 'textarea', rows: 2 }, { n: 'orden', l: 'Orden', t: 'number', def: 0 }] },
    centros: { tabla: 'centros_salud', titulo: 'Centro de atención', orden: ['nombre'],
      columnas: [['nombre', 'Nombre'], ['clues', 'CLUES'], ['localidad', 'Localidad'], ['servicio_amigable', 'S. Amigable'], ['activo', 'Activo']],
      campos: [
        { n: 'nombre', l: 'Nombre', req: true, max: 200 }, { n: 'clues', l: 'CLUES (ej. MCSSA008320)', max: 11 },
        { n: 'tipo', l: 'Tipo', req: true, max: 120 }, { n: 'institucion', l: 'Institución', req: true, max: 150 },
        { n: 'direccion', l: 'Dirección', req: true, max: 300 }, { n: 'localidad', l: 'Localidad', req: true, max: 150 },
        { n: 'codigo_postal', l: 'Código postal', max: 5 }, { n: 'telefono', l: 'Teléfono', max: 40 }, { n: 'horario', l: 'Horario', max: 200 },
        { n: 'servicios', l: 'Servicios (verificados)', t: 'textarea', rows: 3 }, { n: 'servicio_amigable', l: 'Tiene Servicio Amigable', t: 'bool', def: false },
        { n: 'latitud', l: 'Latitud', t: 'number', req: true, step: 'any' }, { n: 'longitud', l: 'Longitud', t: 'number', req: true, step: 'any' },
        { n: 'precision_ubicacion', l: 'Precisión de la ubicación', t: 'select', op: [['exacta', 'Exacta'], ['localidad', 'Centro de la localidad']], req: true },
        { n: 'fuente_nombre', l: 'Fuente oficial', req: true, max: 300 }, { n: 'fuente_url', l: 'URL de la fuente', t: 'url', max: 500 },
        { n: 'activo', l: 'Activo', t: 'bool', def: true }] },
    chat: { tabla: 'chat_respuestas', titulo: 'Respuesta del chat', orden: ['prioridad'], desc: true,
      columnas: [['categoria', 'Categoría'], ['palabras_clave', 'Palabras clave'], ['requiere_profesional', 'Canaliza a profesional'], ['prioridad', 'Prioridad'], ['activo', 'Activo']],
      campos: [
        { n: 'categoria', l: 'Categoría (minúsculas y guion bajo)', req: true, max: 40, pat: '^[a-z_]{2,40}$' },
        { n: 'palabras_clave', l: 'Palabras clave (separadas por coma, sin acentos)', t: 'array', req: true },
        { n: 'respuesta', l: 'Respuesta', t: 'textarea', req: true, rows: 4 },
        { n: 'requiere_profesional', l: 'Requiere atención profesional (muestra centros y líneas de ayuda)', t: 'bool', def: false },
        { n: 'prioridad', l: 'Prioridad (mayor se evalúa primero)', t: 'number', def: 0 }, { n: 'activo', l: 'Activo', t: 'bool', def: true }] },
    cuestionarios: { tabla: 'cuestionarios', titulo: 'Cuestionario', orden: ['id'],
      columnas: [['titulo', 'Título'], ['tema', 'Tema'], ['publicado', 'Publicado']],
      campos: [{ n: 'titulo', l: 'Título', req: true, max: 150 }, { n: 'descripcion', l: 'Descripción', t: 'textarea', req: true, max: 400, rows: 2 },
        { n: 'tema', l: 'Tema', req: true, max: 60 }, { n: 'publicado', l: 'Publicado', t: 'bool', def: true }] }
  };

  const PESTANAS = [['resumen', 'bi-speedometer2', 'Resumen'], ['usuarios', 'bi-people', 'Usuarios'], ['contenidos', 'bi-journal-text', 'Contenidos'],
    ['mitos', 'bi-lightbulb', 'Mitos'], ['cuestionarios', 'bi-ui-checks', 'Cuestionarios'], ['estadisticas', 'bi-bar-chart', 'Estadísticas'],
    ['centros', 'bi-hospital', 'Centros'], ['chat', 'bi-chat-dots', 'Chat']];
  tabs.innerHTML = PESTANAS.map(([k, i, t]) => `<li class="nav-item"><button class="nav-link" type="button" data-tab="${k}"><i class="bi ${i} me-1"></i>${t}</button></li>`).join('');
  tabs.addEventListener('click', (e) => { const b = e.target.closest('[data-tab]'); if (b) abrirPestana(b.dataset.tab); });

  function abrirPestana(k) {
    tabs.querySelectorAll('.nav-link').forEach((b) => b.classList.toggle('active', b.dataset.tab === k));
    history.replaceState(null, '', '#' + k);
    panel.onclick = null;
    if (k === 'resumen') return resumen();
    if (k === 'usuarios') return usuarios();
    return tablaCrud(k);
  }

  // ---------------------------- Resumen ----------------------------
  let chartResumen = null;
  async function resumen() {
    panel.innerHTML = spinner;
    const { data: r, error } = await sb.rpc('admin_resumen');
    if (error) { panel.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }
    const tile = (v, l, i) => `<div class="col-6 col-lg-3"><div class="card card-es p-3 h-100 stat-tile"><div class="label"><i class="bi ${i} me-1"></i>${l}</div><div class="value">${v}</div></div></div>`;
    panel.innerHTML = `<div class="row g-3 mb-4">
      ${tile(r.usuarios, 'Usuarios registrados', 'bi-people')}${tile(r.administradores, 'Administradores', 'bi-shield-lock')}
      ${tile(r.evaluaciones, 'Evaluaciones realizadas', 'bi-ui-checks')}${tile(numero(r.promedio_general, 1) + ' %', 'Promedio general', 'bi-graph-up')}
      ${tile(r.contenidos, 'Contenidos', 'bi-journal-text')}${tile(r.mitos, 'Mitos y realidades', 'bi-lightbulb')}
      ${tile(r.centros, 'Centros activos', 'bi-hospital')}${tile(`${r.consultas_chat} <small class="fs-6 text-muted">(${r.consultas_chat_profesional} canalizadas)</small>`, 'Consultas al chat', 'bi-chat-dots')}</div>
      <div class="row g-4"><div class="col-lg-7"><div class="card card-es p-4 h-100"><h2 class="h6">Promedio de aciertos por cuestionario</h2><div class="chart-wrap"><canvas id="ch-cuest" role="img" aria-label="Promedio de aciertos por cuestionario"></canvas></div>
        <table class="table table-sm table-es mt-3 mb-0"><thead><tr><th>Cuestionario</th><th class="text-end">Intentos</th><th class="text-end">Promedio</th></tr></thead><tbody>${r.por_cuestionario.map((c) => `<tr><td>${esc(c.titulo)}</td><td class="text-end">${c.intentos}</td><td class="text-end">${numero(c.promedio, 1)} %</td></tr>`).join('')}</tbody></table></div></div>
      <div class="col-lg-5"><div class="card card-es p-4 h-100"><h2 class="h6">Temas consultados en el chat (anónimo)</h2>
        ${r.chat_por_categoria.length ? `<table class="table table-sm table-es mb-0"><thead><tr><th>Categoría</th><th class="text-end">Consultas</th></tr></thead><tbody>${r.chat_por_categoria.map((c) => `<tr><td>${esc(c.categoria)}</td><td class="text-end">${c.total}</td></tr>`).join('')}</tbody></table>` : '<p class="text-muted mb-0">Aún no hay consultas.</p>'}
        <p class="small text-muted mt-2 mb-0">Sólo se registra la categoría; nunca el texto ni la identidad.</p></div></div></div>`;
    if (chartResumen) chartResumen.destroy();
    chartResumen = new Chart(document.getElementById('ch-cuest'), { type: 'bar',
      data: { labels: r.por_cuestionario.map((c) => c.titulo), datasets: [{ label: 'Promedio %', data: r.por_cuestionario.map((c) => Number(c.promedio)), backgroundColor: '#257de0', borderRadius: 4, maxBarThickness: 44 }] },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { y: { min: 0, max: 100, ticks: { callback: (v) => v + ' %' } }, x: { grid: { display: false } } } } });
  }

  // ---------------------------- Usuarios ----------------------------
  async function usuarios() {
    panel.innerHTML = spinner;
    const { data, error } = await sb.rpc('admin_listar_usuarios');
    if (error) { panel.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }
    panel.innerHTML = `<div class="card card-es p-4"><div class="d-flex flex-wrap justify-content-between gap-2 mb-3"><h2 class="h5 mb-0">Usuarios (${data.length})</h2>
      <input type="search" class="form-control" style="max-width:280px" id="buscar-u" placeholder="Buscar alias o correo" aria-label="Buscar usuario"></div>
      <div class="table-responsive"><table class="table table-es align-middle mb-0"><thead><tr><th>Alias</th><th>Correo</th><th>Rol</th><th>Estado</th><th>Registro</th><th>Último acceso</th><th class="text-end">Evaluaciones</th></tr></thead>
      <tbody id="tb-u">${data.map((u) => `<tr data-buscar="${esc((u.alias + ' ' + u.email).toLowerCase())}">
        <td class="fw-bold">${esc(u.alias)}${u.id === perfil.id ? ' <span class="badge text-bg-light border">tú</span>' : ''}</td><td class="small">${esc(u.email)}</td>
        <td><select class="form-select form-select-sm" data-rol="${u.id}" aria-label="Rol de ${esc(u.alias)}" ${u.id === perfil.id ? 'disabled' : ''}>
          <option value="2" ${u.rol === 'usuario' ? 'selected' : ''}>Usuario</option><option value="1" ${u.rol === 'admin' ? 'selected' : ''}>Administrador</option></select></td>
        <td><div class="form-check form-switch mb-0"><input class="form-check-input" type="checkbox" role="switch" data-activo="${u.id}" ${u.activo ? 'checked' : ''} ${u.id === perfil.id ? 'disabled' : ''} aria-label="Cuenta activa">
          <span class="small">${u.activo ? 'Activo' : 'Inactivo'}</span></div></td>
        <td class="small">${fecha(u.created_at, false)}</td><td class="small">${fecha(u.ultimo_acceso)}</td><td class="text-end">${u.evaluaciones}</td></tr>`).join('')}</tbody></table></div></div>`;
    document.getElementById('buscar-u').addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase();
      document.querySelectorAll('#tb-u tr').forEach((tr) => { tr.hidden = !tr.dataset.buscar.includes(q); });
    });
    panel.querySelectorAll('[data-rol]').forEach((s) => s.addEventListener('change', async () => {
      const etiqueta = s.value === '1' ? 'Administrador' : 'Usuario';
      if (!(await confirmar(`¿Cambiar el rol de este usuario a "${etiqueta}"?`, { titulo: 'Cambiar rol', boton: 'Cambiar' }))) { usuarios(); return; }
      const { error: err } = await sb.from('perfiles').update({ rol_id: Number(s.value) }).eq('id', s.dataset.rol);
      if (err) toast(mensajeError(err), 'danger'); else toast('Rol actualizado.');
      usuarios();
    }));
    panel.querySelectorAll('[data-activo]').forEach((c) => c.addEventListener('change', async () => {
      if (!(await confirmar(c.checked ? '¿Reactivar esta cuenta?' : '¿Desactivar esta cuenta? La persona no podrá acceder a las secciones privadas.', { titulo: 'Estado de la cuenta', boton: 'Confirmar', tipo: c.checked ? 'primary' : 'danger' }))) { usuarios(); return; }
      const { error: err } = await sb.from('perfiles').update({ activo: c.checked }).eq('id', c.dataset.activo);
      if (err) toast(mensajeError(err), 'danger'); else toast('Estado actualizado.');
      usuarios();
    }));
  }

  // ---------------------------- CRUD genérico ----------------------------
  const celda = (v) => typeof v === 'boolean' ? (v ? '<i class="bi bi-check-circle-fill text-success" aria-label="Sí"></i>' : '<i class="bi bi-dash-circle text-muted" aria-label="No"></i>')
    : Array.isArray(v) ? `<span class="small">${esc(v.join(', '))}</span>` : `<span class="truncate-2">${esc(v ?? '—')}</span>`;

  async function tablaCrud(k) {
    const def = CRUD[k];
    panel.innerHTML = spinner;
    let q = sb.from(def.tabla).select('*');
    def.orden.forEach((o) => { q = q.order(o, { ascending: !def.desc }); });
    const { data, error } = await q;
    if (error) { panel.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }
    panel.innerHTML = `<div class="card card-es p-4"><div class="d-flex flex-wrap justify-content-between gap-2 mb-3">
      <h2 class="h5 mb-0">${esc(def.titulo)}s (${data.length})</h2>
      <div class="d-flex gap-2"><input type="search" class="form-control" style="max-width:240px" id="buscar-c" placeholder="Buscar" aria-label="Buscar">
      <button class="btn btn-primary text-nowrap" type="button" data-nuevo><i class="bi bi-plus-lg me-1"></i>Agregar</button></div></div>
      <div class="table-responsive"><table class="table table-es align-middle mb-0"><thead><tr>${def.columnas.map(([, l]) => `<th>${l}</th>`).join('')}<th class="text-end">Acciones</th></tr></thead>
      <tbody id="tb-c">${data.map((r) => `<tr data-buscar="${esc(JSON.stringify(r).toLowerCase())}">${def.columnas.map(([c]) => `<td>${celda(r[c])}</td>`).join('')}
        <td class="text-end text-nowrap">${k === 'cuestionarios' ? `<button class="btn btn-sm btn-outline-secondary" type="button" data-preguntas="${r.id}"><i class="bi bi-list-check me-1"></i>Preguntas</button> ` : ''}
          <button class="btn btn-sm btn-outline-primary" type="button" data-editar="${r.id}" aria-label="Editar"><i class="bi bi-pencil"></i></button>
          <button class="btn btn-sm btn-outline-danger" type="button" data-eliminar="${r.id}" aria-label="Eliminar"><i class="bi bi-trash"></i></button></td></tr>`).join('')}</tbody></table></div></div>`;
    document.getElementById('buscar-c').addEventListener('input', (e) => {
      const t = e.target.value.toLowerCase(); document.querySelectorAll('#tb-c tr').forEach((tr) => { tr.hidden = !tr.dataset.buscar.includes(t); });
    });
    panel.onclick = async (e) => {
      if (e.target.closest('[data-nuevo]')) return formulario(k, null);
      const ed = e.target.closest('[data-editar]'); if (ed) return formulario(k, data.find((r) => String(r.id) === ed.dataset.editar));
      const pr = e.target.closest('[data-preguntas]'); if (pr) return editorPreguntas(data.find((r) => String(r.id) === pr.dataset.preguntas));
      const el = e.target.closest('[data-eliminar]');
      if (el && await confirmar('¿Eliminar este registro? Esta acción no se puede deshacer.', { titulo: 'Eliminar', boton: 'Eliminar', tipo: 'danger' })) {
        const { error: err } = await sb.from(def.tabla).delete().eq('id', el.dataset.eliminar);
        if (err) toast(mensajeError(err), 'danger'); else { toast('Registro eliminado.'); tablaCrud(k); }
      }
    };
  }

  function campoHTML(c, v) {
    const id = 'f-' + c.n, req = c.req ? 'required' : '', val = v ?? c.def ?? '';
    const lab = `<label class="form-label" for="${id}">${esc(c.l)}${c.req ? ' <span class="text-danger">*</span>' : ''}</label>`;
    const fb = `<div class="invalid-feedback">${c.t === 'url' ? 'Escribe una URL válida que empiece con http:// o https://' : 'Este campo es obligatorio o no es válido.'}</div>`;
    if (c.t === 'bool') return `<div class="form-check form-switch mb-3"><input class="form-check-input" type="checkbox" role="switch" id="${id}" name="${c.n}" ${val === true ? 'checked' : ''}><label class="form-check-label" for="${id}">${esc(c.l)}</label></div>`;
    if (c.t === 'select') return `<div class="mb-3">${lab}<select class="form-select" id="${id}" name="${c.n}" ${req}>${c.op.map(([o, t]) => `<option value="${o}" ${o === val ? 'selected' : ''}>${esc(t)}</option>`).join('')}</select>${fb}</div>`;
    if (c.t === 'textarea') return `<div class="mb-3">${lab}<textarea class="form-control" id="${id}" name="${c.n}" rows="${c.rows || 3}" ${req} ${c.max ? `maxlength="${c.max}"` : ''}>${esc(val)}</textarea>${fb}</div>`;
    if (c.t === 'array') return `<div class="mb-3">${lab}<input class="form-control" id="${id}" name="${c.n}" ${req} value="${esc(Array.isArray(val) ? val.join(', ') : val)}">${fb}</div>`;
    return `<div class="mb-3">${lab}<input class="form-control" id="${id}" name="${c.n}" type="${c.t === 'number' ? 'number' : c.t === 'url' ? 'url' : 'text'}" ${c.step ? `step="${c.step}"` : ''} ${req} ${c.max ? `maxlength="${c.max}"` : ''} ${c.pat ? `pattern="${c.pat}"` : ''} value="${esc(val)}">${fb}</div>`;
  }

  let guardar = null;
  document.getElementById('mf-form').addEventListener('submit', async (e) => { e.preventDefault(); if (guardar) await guardar(); });

  function formulario(k, reg) {
    const def = CRUD[k];
    document.getElementById('mf-title').textContent = (reg ? 'Editar ' : 'Agregar ') + def.titulo.toLowerCase();
    document.getElementById('mf-body').innerHTML = def.campos.map((c) => campoHTML(c, reg ? reg[c.n] : undefined)).join('');
    guardar = async () => {
      const form = document.getElementById('mf-form');
      const fila = {}; let ok = true;
      def.campos.forEach((c) => {
        const el = form.elements[c.n];
        let v = c.t === 'bool' ? el.checked : el.value.trim();
        if (c.t === 'number') v = v === '' ? null : Number(v);
        if (c.t === 'array') v = v.split(',').map((x) => x.trim()).filter(Boolean);
        if (c.t !== 'bool' && c.t !== 'number' && c.t !== 'array' && v === '') v = null;
        let valido = el.checkValidity();
        if (c.req && (v === null || (Array.isArray(v) && !v.length))) valido = false;
        if (c.t === 'url' && v && !/^https?:\/\//i.test(v)) valido = false;
        if (c.t !== 'bool') el.classList.toggle('is-invalid', !valido);
        ok = ok && valido; fila[c.n] = v;
      });
      if (!ok) { toast('Revisa los campos marcados.', 'warning'); return; }
      if (k === 'contenidos' && !reg) fila.autor_id = perfil.id;
      if (k === 'cuestionarios' && !reg) fila.creado_por = perfil.id;
      const res = reg ? await sb.from(def.tabla).update(fila).eq('id', reg.id) : await sb.from(def.tabla).insert(fila);
      if (res.error) { toast(mensajeError(res.error), 'danger'); return; }
      modal.hide(); toast('Cambios guardados.'); tablaCrud(k);
    };
    modal.show();
  }

  // ------------------- Editor de preguntas y opciones -------------------
  async function editorPreguntas(cuest) {
    panel.onclick = null;
    panel.innerHTML = spinner;
    const { data: preguntas, error } = await sb.rpc('admin_obtener_preguntas', { p_cuestionario_id: cuest.id });
    if (error) { panel.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }
    panel.innerHTML = `<button class="btn btn-link px-0" type="button" id="volver-c"><i class="bi bi-arrow-left me-1"></i>Cuestionarios</button>
      <div class="card card-es p-4"><div class="d-flex justify-content-between flex-wrap gap-2 mb-3"><h2 class="h5 mb-0">Preguntas de “${esc(cuest.titulo)}” (${preguntas.length})</h2>
      <button class="btn btn-primary" type="button" id="nueva-p"><i class="bi bi-plus-lg me-1"></i>Agregar pregunta</button></div>
      ${preguntas.map((p, i) => `<div class="border rounded-3 p-3 mb-2"><div class="d-flex justify-content-between gap-2"><strong>${i + 1}. ${esc(p.enunciado)}</strong>
        <span class="text-nowrap"><button class="btn btn-sm btn-outline-primary" type="button" data-ep="${p.id}" aria-label="Editar pregunta"><i class="bi bi-pencil"></i></button>
        <button class="btn btn-sm btn-outline-danger" type="button" data-bp="${p.id}" aria-label="Eliminar pregunta"><i class="bi bi-trash"></i></button></span></div>
        <ul class="small mb-1 mt-2">${p.opciones.map((o) => `<li class="${o.es_correcta ? 'text-success fw-bold' : ''}">${esc(o.texto)}${o.es_correcta ? ' ✓ (correcta)' : ''}</li>`).join('')}</ul>
        <div class="small text-muted">${esc(p.explicacion)}</div></div>`).join('') || '<p class="text-muted">Sin preguntas.</p>'}</div>`;
    document.getElementById('volver-c').onclick = () => tablaCrud('cuestionarios');
    document.getElementById('nueva-p').onclick = () => formPregunta(cuest, null, preguntas.length + 1);
    panel.querySelectorAll('[data-ep]').forEach((b) => { b.onclick = () => formPregunta(cuest, preguntas.find((p) => String(p.id) === b.dataset.ep)); });
    panel.querySelectorAll('[data-bp]').forEach((b) => { b.onclick = async () => {
      if (!(await confirmar('¿Eliminar esta pregunta y sus opciones?', { titulo: 'Eliminar pregunta', boton: 'Eliminar', tipo: 'danger' }))) return;
      const { error: err } = await sb.from('preguntas').delete().eq('id', b.dataset.bp);
      if (err) toast(mensajeError(err), 'danger'); else { toast('Pregunta eliminada.'); editorPreguntas(cuest); }
    }; });
  }

  function formPregunta(cuest, p, orden) {
    const ops = p ? p.opciones : [{}, {}, {}, {}];
    document.getElementById('mf-title').textContent = p ? 'Editar pregunta' : 'Nueva pregunta';
    document.getElementById('mf-body').innerHTML = `
      <div class="mb-3"><label class="form-label" for="pq-enun">Enunciado *</label><textarea class="form-control" id="pq-enun" rows="2" maxlength="400" required>${esc(p?.enunciado || '')}</textarea><div class="invalid-feedback">Obligatorio.</div></div>
      <div class="mb-3"><label class="form-label" for="pq-exp">Explicación de la respuesta correcta *</label><textarea class="form-control" id="pq-exp" rows="3" required>${esc(p?.explicacion || '')}</textarea><div class="invalid-feedback">Obligatorio.</div></div>
      <div class="mb-3"><label class="form-label" for="pq-orden">Orden</label><input type="number" class="form-control" id="pq-orden" value="${p?.orden ?? orden}"></div>
      <fieldset><legend class="form-label fs-6">Opciones (marca la correcta) *</legend>
      ${[0, 1, 2, 3].map((i) => `<div class="input-group mb-2"><div class="input-group-text"><input class="form-check-input mt-0" type="radio" name="pq-ok" value="${i}" ${ops[i]?.es_correcta ? 'checked' : ''} aria-label="Opción ${i + 1} es la correcta"></div>
        <input class="form-control" id="pq-op${i}" maxlength="300" placeholder="Opción ${i + 1}${i > 1 ? ' (opcional)' : ''}" value="${esc(ops[i]?.texto || '')}"></div>`).join('')}</fieldset>`;
    guardar = async () => {
      const enun = document.getElementById('pq-enun'), exp = document.getElementById('pq-exp');
      const textos = [0, 1, 2, 3].map((i) => document.getElementById('pq-op' + i).value.trim());
      const ok = document.querySelector('input[name="pq-ok"]:checked');
      enun.classList.toggle('is-invalid', !enun.value.trim()); exp.classList.toggle('is-invalid', !exp.value.trim());
      if (!enun.value.trim() || !exp.value.trim()) return;
      if (textos.filter(Boolean).length < 2) { toast('Escribe al menos dos opciones.', 'warning'); return; }
      if (!ok || !textos[Number(ok.value)]) { toast('Marca cuál opción (con texto) es la correcta.', 'warning'); return; }
      const fila = { enunciado: enun.value.trim(), explicacion: exp.value.trim(), orden: Number(document.getElementById('pq-orden').value) || 0 };
      let preguntaId = p?.id;
      if (p) { const r = await sb.from('preguntas').update(fila).eq('id', p.id); if (r.error) { toast(mensajeError(r.error), 'danger'); return; } }
      else {
        const r = await sb.from('preguntas').insert({ ...fila, cuestionario_id: cuest.id }).select('id').single();
        if (r.error) { toast(mensajeError(r.error), 'danger'); return; }
        preguntaId = r.data.id;
      }
      // Reemplazar las opciones (las respuestas históricas conservan su registro con opcion_id nulo)
      const del = await sb.from('opciones_respuesta').delete().eq('pregunta_id', preguntaId);
      if (del.error) { toast(mensajeError(del.error), 'danger'); return; }
      const nuevas = textos.map((t, i) => ({ pregunta_id: preguntaId, texto: t, es_correcta: i === Number(ok.value), orden: i + 1 })).filter((o) => o.texto);
      const ins = await sb.from('opciones_respuesta').insert(nuevas);
      if (ins.error) { toast(mensajeError(ins.error), 'danger'); return; }
      modal.hide(); toast('Pregunta guardada.'); editorPreguntas(cuest);
    };
    modal.show();
  }

  const inicial = location.hash.slice(1);
  abrirPestana(PESTANAS.some(([k]) => k === inicial) ? inicial : 'resumen');
});
