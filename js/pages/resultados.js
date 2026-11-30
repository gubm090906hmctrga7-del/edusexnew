/* Historial de evaluaciones del usuario, gráfica de evolución y detalle de cada intento. */
EduSex.alListo(async ({ perfil, sb }) => {
  const { esc, fecha, mensajeError, toast, confirmar } = EduSex;
  const tbody = document.getElementById('tabla');
  const modal = new bootstrap.Modal(document.getElementById('modal-detalle'));
  let chart = null;

  async function cargar() {
    const { data, error } = await sb.from('evaluaciones')
      .select('id, aciertos, total, porcentaje, created_at, cuestionarios(titulo)')
      .eq('usuario_id', perfil.id).order('created_at', { ascending: false });
    if (error) { tbody.innerHTML = `<tr><td colspan="5"><div class="alert alert-danger mb-0">${esc(mensajeError(error))}</div></td></tr>`; return; }
    tbody.innerHTML = data.length ? data.map((e) => `
      <tr><td>${fecha(e.created_at)}</td><td>${esc(e.cuestionarios?.titulo || '—')}</td><td>${e.aciertos} / ${e.total}</td>
        <td><span class="badge rounded-pill ${Number(e.porcentaje) >= 70 ? 'text-bg-success' : 'text-bg-warning'}">${Number(e.porcentaje).toFixed(0)} %</span></td>
        <td class="text-end text-nowrap"><button class="btn btn-sm btn-outline-primary" type="button" data-ver="${e.id}"><i class="bi bi-eye me-1"></i>Ver detalle</button>
          <button class="btn btn-sm btn-outline-danger" type="button" data-borrar="${e.id}" aria-label="Eliminar intento"><i class="bi bi-trash"></i></button></td></tr>`).join('')
      : '<tr><td colspan="5" class="text-center text-muted py-4">Aún no tienes resultados. <a href="cuestionarios.html">Contesta un cuestionario</a>.</td></tr>';

    const orden = [...data].reverse();
    if (chart) chart.destroy();
    chart = new Chart(document.getElementById('grafica'), {
      type: 'line',
      data: { labels: orden.map((e, i) => `Intento ${i + 1}`), datasets: [{ label: '% de aciertos', data: orden.map((e) => Number(e.porcentaje)),
        borderColor: '#257de0', backgroundColor: '#257de0', borderWidth: 2, pointRadius: 5, tension: 0.2 }] },
      options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false },
        tooltip: { callbacks: { title: (c) => orden[c[0].dataIndex].cuestionarios?.titulo || '', label: (c) => `${c.raw.toFixed(0)} % · ${fecha(orden[c.dataIndex].created_at)}` } } },
        scales: { y: { min: 0, max: 100, ticks: { callback: (v) => v + ' %' }, grid: { color: '#eee' } }, x: { grid: { display: false } } } }
    });
    return data;
  }

  async function verDetalle(id) {
    document.getElementById('md-body').innerHTML = '<div class="text-center py-4"><div class="spinner-border text-primary"></div></div>';
    modal.show();
    const { data: d, error } = await sb.rpc('detalle_evaluacion', { p_evaluacion_id: Number(id) });
    if (error) { document.getElementById('md-body').innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }
    document.getElementById('md-title').textContent = d.cuestionario;
    document.getElementById('md-body').innerHTML = `<p><strong>${Number(d.porcentaje).toFixed(0)} %</strong> · ${d.aciertos} de ${d.total} aciertos · ${fecha(d.fecha)}</p>` +
      d.detalle.map((x, i) => `<div class="card p-3 mb-2 ${x.es_correcta ? 'feedback-ok' : 'feedback-bad'}"><p class="fw-bold mb-1">${i + 1}. ${esc(x.enunciado)}</p>
        <p class="mb-1 small">Tu respuesta: ${esc(x.opcion_elegida || '—')} ${x.es_correcta ? '<i class="bi bi-check-circle-fill text-success"></i>' : '<i class="bi bi-x-circle-fill text-danger"></i>'}</p>
        ${x.es_correcta ? '' : `<p class="mb-1 small">Correcta: <strong>${esc(x.opcion_correcta)}</strong></p>`}<p class="small text-muted mb-0">${esc(x.explicacion)}</p></div>`).join('');
  }

  tbody.addEventListener('click', async (e) => {
    const v = e.target.closest('[data-ver]'); if (v) { verDetalle(v.dataset.ver); return; }
    const b = e.target.closest('[data-borrar]');
    if (b && await confirmar('¿Eliminar este intento de tu historial? Esta acción no se puede deshacer.', { titulo: 'Eliminar intento', boton: 'Eliminar', tipo: 'danger' })) {
      const { error } = await sb.from('evaluaciones').delete().eq('id', b.dataset.borrar);
      if (error) toast(mensajeError(error), 'danger'); else { toast('Intento eliminado.'); cargar(); }
    }
  });

  await cargar();
  const id = new URLSearchParams(location.search).get('id');
  if (id && /^\d+$/.test(id)) verDetalle(id);
});
