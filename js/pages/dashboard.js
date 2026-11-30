/* Panel de usuario: resumen de evaluaciones y edición del alias. */
EduSex.alListo(async ({ perfil, sb }) => {
  const { esc, fecha, toast, mensajeError, actualizarAliasNav } = EduSex;

  document.getElementById('saludo-alias').textContent = perfil.alias;
  document.getElementById('p-email').textContent = perfil.email;
  document.getElementById('p-rol').textContent = perfil.rol === 'admin' ? 'Administrador' : 'Usuario';
  document.getElementById('p-fecha').textContent = fecha(perfil.created_at, false);
  const inputAlias = document.getElementById('alias');
  inputAlias.value = perfil.alias;

  if (new URLSearchParams(location.search).get('motivo') === 'sin-permiso') {
    document.getElementById('aviso').innerHTML = `<div class="alert alert-warning"><i class="bi bi-shield-exclamation me-2"></i>
      No tienes permisos de administrador para acceder a esa sección.</div>`;
  }

  // Resumen de evaluaciones (RLS: sólo devuelve las del usuario)
  const { data: evals, error } = await sb.from('evaluaciones')
    .select('id, aciertos, total, porcentaje, created_at, cuestionarios(titulo)')
    .eq('usuario_id', perfil.id)
    .order('created_at', { ascending: false });

  const cont = document.getElementById('ultimos');
  if (error) { cont.innerHTML = `<div class="alert alert-danger mb-0">${esc(mensajeError(error))}</div>`; return; }

  document.getElementById('r-intentos').textContent = evals.length;
  if (evals.length) {
    const prom = evals.reduce((a, e) => a + Number(e.porcentaje), 0) / evals.length;
    document.getElementById('r-promedio').textContent = prom.toFixed(1) + ' %';
    document.getElementById('r-mejor').textContent = Math.max(...evals.map((e) => Number(e.porcentaje))).toFixed(0) + ' %';
    document.getElementById('r-ultimo').textContent = fecha(evals[0].created_at, false);
    cont.innerHTML = `<div class="list-group list-group-flush">${evals.slice(0, 5).map((e) => `
      <a class="list-group-item list-group-item-action d-flex justify-content-between align-items-center px-0" href="resultados.html?id=${e.id}">
        <span><strong>${esc(e.cuestionarios?.titulo || 'Cuestionario')}</strong><br><small class="text-muted">${fecha(e.created_at)}</small></span>
        <span class="badge rounded-pill ${Number(e.porcentaje) >= 70 ? 'text-bg-success' : 'text-bg-warning'} fs-6">${Number(e.porcentaje).toFixed(0)} %</span>
      </a>`).join('')}</div>`;
  } else {
    cont.innerHTML = `<div class="text-center py-3"><i class="bi bi-ui-checks fs-1 text-muted"></i>
      <p class="text-muted mb-3">Aún no has contestado ningún cuestionario.</p>
      <a href="cuestionarios.html" class="btn btn-primary">Contestar mi primer cuestionario</a></div>`;
  }

  // Edición del alias (RLS permite actualizar sólo el propio perfil)
  document.getElementById('form-perfil').addEventListener('submit', async (e) => {
    e.preventDefault();
    const alias = inputAlias.value.trim().replace(/\s+/g, ' ');
    const valido = /^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ0-9_. -]{3,40}$/.test(alias);
    inputAlias.classList.toggle('is-invalid', !valido);
    if (!valido) return;
    const btn = document.getElementById('btn-alias');
    btn.disabled = true;
    const { error: err } = await sb.from('perfiles').update({ alias }).eq('id', perfil.id);
    btn.disabled = false;
    if (err) { toast(mensajeError(err), 'danger'); return; }
    perfil.alias = alias;
    document.getElementById('saludo-alias').textContent = alias;
    actualizarAliasNav(alias);
    toast('Alias actualizado.');
  });
});
