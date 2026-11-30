/*
 * Cuestionarios: lista, resolución, validación y calificación automática.
 * La respuesta correcta NO se descarga al navegador: la calificación se hace en
 * Supabase con la función calificar_evaluacion(), que guarda el resultado.
 */
EduSex.alListo(async ({ perfil, sb }) => {
  const { esc, mensajeError, toast, confirmar } = EduSex;
  const vista = document.getElementById('vista');
  const spinner = '<div class="text-center py-5"><div class="spinner-border text-primary" role="status"><span class="visually-hidden">Cargando…</span></div></div>';

  async function listar() {
    history.replaceState(null, '', 'cuestionarios.html');
    vista.innerHTML = spinner;
    const [c, e] = await Promise.all([
      sb.from('cuestionarios').select('id, titulo, descripcion, tema, preguntas(count)').eq('publicado', true).order('id'),
      sb.from('evaluaciones').select('cuestionario_id, porcentaje').eq('usuario_id', perfil.id)
    ]);
    if (c.error) { vista.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(c.error))}</div>`; return; }
    const mejor = {};
    (e.data || []).forEach((x) => { mejor[x.cuestionario_id] = Math.max(mejor[x.cuestionario_id] ?? 0, Number(x.porcentaje)); });
    const iconos = ['bi-shield-check', 'bi-heart', 'bi-signpost-split'];
    vista.innerHTML = c.data.length ? `<div class="row g-4">${c.data.map((q, i) => `
      <div class="col-md-6 col-lg-4"><div class="card card-es p-4 h-100">
        <span class="icon-bubble ib-primary mb-3"><i class="bi ${iconos[i % 3]}"></i></span>
        <span class="badge text-bg-light border align-self-start mb-2">${esc(q.tema)}</span>
        <h2 class="h5">${esc(q.titulo)}</h2><p class="text-muted">${esc(q.descripcion)}</p>
        <p class="small mb-3"><i class="bi bi-list-ol me-1"></i>${q.preguntas[0]?.count ?? 0} preguntas
          ${q.id in mejor ? ` · <span class="text-success fw-bold">Tu mejor resultado: ${mejor[q.id].toFixed(0)} %</span>` : ''}</p>
        <button class="btn btn-primary mt-auto" type="button" data-abrir="${q.id}">${q.id in mejor ? '<i class="bi bi-arrow-repeat me-1"></i>Volver a intentar' : '<i class="bi bi-play-fill me-1"></i>Comenzar'}</button>
      </div></div>`).join('')}</div>` : '<p class="text-muted">No hay cuestionarios disponibles.</p>';
  }

  async function abrir(id) {
    history.replaceState(null, '', 'cuestionarios.html?id=' + id);
    vista.innerHTML = spinner;
    const { data: q, error } = await sb.from('cuestionarios')
      .select('id, titulo, descripcion, preguntas(id, enunciado, orden, opciones_respuesta(id, texto, orden))')
      .eq('id', id).maybeSingle();
    if (error || !q) { vista.innerHTML = `<div class="alert alert-danger">${error ? esc(mensajeError(error)) : 'Cuestionario no encontrado.'}</div>`; return; }
    const preguntas = q.preguntas.sort((a, b) => a.orden - b.orden);
    preguntas.forEach((p) => p.opciones_respuesta.sort((a, b) => a.orden - b.orden));

    vista.innerHTML = `
      <button class="btn btn-link px-0 mb-2" type="button" data-volver><i class="bi bi-arrow-left me-1"></i>Todos los cuestionarios</button>
      <h2 class="h3">${esc(q.titulo)}</h2><p class="text-muted">${esc(q.descripcion)}</p>
      <div class="card card-es p-3 mb-4 sticky-top" style="top:72px;z-index:5">
        <div class="d-flex justify-content-between small mb-1"><span>Progreso</span><span id="prog-txt">0 de ${preguntas.length}</span></div>
        <div class="progress" style="height:10px" role="progressbar" aria-label="Preguntas contestadas"><div class="progress-bar bg-primary" id="prog" style="width:0%"></div></div>
      </div>
      <form id="form-quiz" novalidate>
        ${preguntas.map((p, i) => `
          <fieldset class="card card-es p-4 mb-3 question-card" id="q-${p.id}">
            <legend class="h6 mb-3 float-none w-auto"><span class="badge bg-primary me-2">${i + 1}</span>${esc(p.enunciado)}</legend>
            <div class="d-grid gap-2">${p.opciones_respuesta.map((o) => `
              <div class="position-relative"><input class="option-input" type="radio" name="p-${p.id}" id="o-${o.id}" value="${o.id}">
                <label class="option-label" for="o-${o.id}">${esc(o.texto)}</label></div>`).join('')}</div>
            <div class="text-danger small mt-2 d-none" data-falta><i class="bi bi-exclamation-circle me-1"></i>Selecciona una respuesta.</div>
          </fieldset>`).join('')}
        <div class="d-flex gap-2 justify-content-end"><button type="button" class="btn btn-light" data-volver>Cancelar</button>
          <button type="submit" class="btn btn-primary btn-lg" id="btn-enviar"><i class="bi bi-send-check me-1"></i>Enviar respuestas</button></div>
      </form>`;

    const form = document.getElementById('form-quiz');
    const contestadas = () => preguntas.filter((p) => form.querySelector(`input[name="p-${p.id}"]:checked`));
    form.addEventListener('change', (ev) => {
      const n = contestadas().length;
      document.getElementById('prog').style.width = (n / preguntas.length * 100) + '%';
      document.getElementById('prog-txt').textContent = `${n} de ${preguntas.length}`;
      const fs = ev.target.closest('fieldset');
      fs.classList.remove('missing'); fs.querySelector('[data-falta]').classList.add('d-none');
    });

    form.addEventListener('submit', async (ev) => {
      ev.preventDefault();
      // Validación: todas las preguntas deben tener respuesta
      const faltan = preguntas.filter((p) => !form.querySelector(`input[name="p-${p.id}"]:checked`));
      faltan.forEach((p) => { const fs = document.getElementById('q-' + p.id); fs.classList.add('missing'); fs.querySelector('[data-falta]').classList.remove('d-none'); });
      if (faltan.length) {
        toast(`Te falta${faltan.length > 1 ? 'n' : ''} ${faltan.length} pregunta${faltan.length > 1 ? 's' : ''} por contestar.`, 'warning');
        document.getElementById('q-' + faltan[0].id).scrollIntoView({ behavior: 'smooth', block: 'center' });
        return;
      }
      if (!(await confirmar('¿Enviar tus respuestas para calificar?', { titulo: 'Enviar cuestionario', boton: 'Enviar' }))) return;
      const btn = document.getElementById('btn-enviar');
      btn.disabled = true; btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Calificando…';
      const respuestas = preguntas.map((p) => ({ pregunta_id: p.id, opcion_id: Number(form.querySelector(`input[name="p-${p.id}"]:checked`).value) }));
      const { data: r, error: err } = await sb.rpc('calificar_evaluacion', { p_cuestionario_id: q.id, p_respuestas: respuestas });
      if (err) { btn.disabled = false; btn.innerHTML = '<i class="bi bi-send-check me-1"></i>Enviar respuestas'; toast(mensajeError(err), 'danger'); return; }
      mostrarResultado(q, r);
    });
  }

  function mostrarResultado(q, r) {
    const p = Number(r.porcentaje);
    const msg = p >= 90 ? '¡Excelente! Dominas el tema.' : p >= 70 ? '¡Muy bien! Repasa las explicaciones para reforzar.' : p >= 50 ? 'Vas por buen camino. Revisa las explicaciones y vuelve a intentarlo.' : 'Te recomendamos repasar la información del sitio e intentarlo de nuevo.';
    vista.innerHTML = `
      <div class="card card-es p-4 mb-4 text-center">
        <h2 class="h4 mb-3">Resultado: ${esc(q.titulo)}</h2>
        <div class="d-flex justify-content-center mb-3"><div class="score-ring" style="--p:${p}"><span class="fs-2 fw-bold">${p.toFixed(0)} %</span><span class="small text-muted">${r.aciertos} de ${r.total}</span></div></div>
        <p class="lead mb-3">${msg}</p>
        <div class="d-flex flex-wrap gap-2 justify-content-center">
          <button class="btn btn-primary" type="button" data-abrir="${q.id}"><i class="bi bi-arrow-repeat me-1"></i>Volver a realizar</button>
          <a class="btn btn-outline-primary" href="resultados.html"><i class="bi bi-clipboard-data me-1"></i>Ver mis resultados</a>
          <button class="btn btn-light" type="button" data-volver>Otros cuestionarios</button></div>
      </div>
      <h3 class="h5 mb-3">Retroalimentación por pregunta</h3>
      ${r.detalle.map((d, i) => `
        <div class="card card-es p-4 mb-3 ${d.es_correcta ? 'feedback-ok' : 'feedback-bad'}">
          <p class="fw-bold mb-2">${i + 1}. ${esc(d.enunciado)}</p>
          <p class="mb-1"><i class="bi ${d.es_correcta ? 'bi-check-circle-fill text-success' : 'bi-x-circle-fill text-danger'} me-1"></i>Tu respuesta: ${esc(d.opcion_elegida)}</p>
          ${d.es_correcta ? '' : `<p class="mb-1"><i class="bi bi-check-circle text-success me-1"></i>Respuesta correcta: <strong>${esc(d.opcion_correcta)}</strong></p>`}
          <p class="small text-muted mb-0 mt-2"><i class="bi bi-lightbulb me-1"></i>${esc(d.explicacion)}</p>
        </div>`).join('')}`;
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  vista.addEventListener('click', (e) => {
    const a = e.target.closest('[data-abrir]'); if (a) { abrir(a.dataset.abrir); return; }
    if (e.target.closest('[data-volver]')) listar();
  });

  const id = new URLSearchParams(location.search).get('id');
  if (id && /^\d+$/.test(id)) abrir(id); else listar();
});
