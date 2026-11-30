/* Carga y muestra contenidos educativos desde Supabase según la sección indicada en data-seccion. */
EduSex.alListo(async ({ sb }) => {
  const { esc, formatearTexto, fuenteHTML, mensajeError } = EduSex;
  const contenedores = [...document.querySelectorAll('[data-seccion]')];
  const secciones = contenedores.map((c) => c.dataset.seccion);
  contenedores.forEach((c) => { c.innerHTML = '<div class="col-12 text-center py-4"><div class="spinner-border text-primary" role="status"><span class="visually-hidden">Cargando…</span></div></div>'; });

  const { data, error } = await sb.from('contenidos_educativos')
    .select('id, seccion, titulo, resumen, cuerpo, icono, fuente_nombre, fuente_url, orden')
    .in('seccion', secciones).eq('publicado', true).order('orden');

  if (error) {
    contenedores.forEach((c) => { c.innerHTML = `<div class="col-12"><div class="alert alert-danger">${esc(mensajeError(error))}</div></div>`; });
    return;
  }

  const colores = ['ib-primary', 'ib-secondary', 'ib-accent', 'ib-yellow'];
  contenedores.forEach((c) => {
    const items = data.filter((d) => d.seccion === c.dataset.seccion);
    if (!items.length) { c.innerHTML = c.dataset.seccion === 'prevencion' ? '' : '<div class="col-12"><p class="text-muted">No hay contenidos publicados en esta sección.</p></div>'; return; }
    c.innerHTML = items.map((d, i) => {
      const icono = /^bi-[a-z0-9-]+$/.test(d.icono) ? d.icono : 'bi-info-circle';
      return `
      <div class="col-lg-6">
        <article class="card card-es p-4 h-100" aria-labelledby="ct-${d.id}">
          <div class="d-flex gap-3 align-items-start mb-2">
            <span class="icon-bubble ${colores[i % colores.length]}"><i class="bi ${icono}"></i></span>
            <div><h3 id="ct-${d.id}" class="h5 mb-1">${esc(d.titulo)}</h3><p class="text-muted mb-0">${esc(d.resumen)}</p></div>
          </div>
          <div class="collapse" id="cb-${d.id}"><div class="content-body mt-3">${formatearTexto(d.cuerpo)}</div>${fuenteHTML(d.fuente_nombre, d.fuente_url)}</div>
          <button class="btn btn-link px-0 mt-auto align-self-start fw-bold" type="button" data-bs-toggle="collapse" data-bs-target="#cb-${d.id}" aria-expanded="false" aria-controls="cb-${d.id}">
            <span class="txt">Leer más</span> <i class="bi bi-chevron-down"></i></button>
        </article>
      </div>`;
    }).join('');
  });

  // Cambiar el texto del botón al expandir/contraer
  document.querySelectorAll('.collapse').forEach((col) => {
    const btn = document.querySelector(`[data-bs-target="#${col.id}"]`);
    if (!btn) return;
    col.addEventListener('shown.bs.collapse', () => { btn.querySelector('.txt').textContent = 'Leer menos'; btn.querySelector('i').className = 'bi bi-chevron-up'; });
    col.addEventListener('hidden.bs.collapse', () => { btn.querySelector('.txt').textContent = 'Leer más'; btn.querySelector('i').className = 'bi bi-chevron-down'; });
  });
});
