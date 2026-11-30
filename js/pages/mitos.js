/* Mitos y realidades: el usuario elige "Mito" o "Realidad" y recibe retroalimentación inmediata. */
EduSex.alListo(async ({ sb }) => {
  const { esc, fuenteHTML, mensajeError } = EduSex;
  const cont = document.getElementById('mitos');
  const { data, error } = await sb.from('mitos_realidades')
    .select('id, afirmacion, es_mito, explicacion, fuente_nombre, fuente_url').eq('publicado', true).order('orden');
  if (error) { cont.innerHTML = `<div class="col-12"><div class="alert alert-danger">${esc(mensajeError(error))}</div></div>`; return; }

  let respuestas = {};
  const total = data.length;
  document.getElementById('total').textContent = total;

  function actualizar() {
    const r = Object.values(respuestas);
    document.getElementById('respondidas').textContent = r.length;
    document.getElementById('puntaje').textContent = r.filter(Boolean).length;
    document.getElementById('barra').style.width = (total ? r.length / total * 100 : 0) + '%';
    if (r.length === total && total) {
      const ok = r.filter(Boolean).length;
      EduSex.toast(`¡Terminaste! Acertaste ${ok} de ${total} (${Math.round(ok / total * 100)} %).`, ok / total >= 0.7 ? 'success' : 'info');
    }
  }

  function render() {
    cont.innerHTML = data.map((m, i) => `
      <div class="col-md-6"><article class="card card-es myth-card p-4 h-100" id="m-${m.id}" aria-labelledby="ma-${m.id}">
        <span class="badge text-bg-light border align-self-start mb-2">Afirmación ${i + 1}</span>
        <p class="statement" id="ma-${m.id}">“${esc(m.afirmacion)}”</p>
        <div class="d-flex gap-2 mt-auto" role="group" aria-label="Responder">
          <button class="btn btn-outline-danger flex-fill" type="button" data-id="${m.id}" data-r="mito"><i class="bi bi-x-octagon me-1"></i>Mito</button>
          <button class="btn btn-outline-success flex-fill" type="button" data-id="${m.id}" data-r="realidad"><i class="bi bi-check2-circle me-1"></i>Realidad</button>
        </div>
        <div class="myth-feedback mt-3" aria-live="polite"></div>
      </article></div>`).join('');
  }

  cont.addEventListener('click', (e) => {
    const b = e.target.closest('button[data-id]');
    if (!b) return;
    const m = data.find((x) => String(x.id) === b.dataset.id);
    if (m.id in respuestas) return;
    const eligioMito = b.dataset.r === 'mito';
    const correcto = eligioMito === m.es_mito;
    respuestas[m.id] = correcto;
    const card = document.getElementById('m-' + m.id);
    card.classList.add(correcto ? 'answered-ok' : 'answered-bad');
    card.querySelectorAll('button').forEach((x) => { x.disabled = true; });
    card.querySelector('.myth-feedback').innerHTML = `
      <div class="p-3 rounded-3 ${correcto ? 'bg-success-subtle' : 'bg-danger-subtle'}">
        <p class="fw-bold mb-1"><i class="bi ${correcto ? 'bi-emoji-smile' : 'bi-emoji-frown'} me-1"></i>${correcto ? '¡Correcto!' : 'Incorrecto.'}
          Es <span class="badge ${m.es_mito ? 'tag-mito' : 'tag-realidad'}">${m.es_mito ? 'MITO' : 'REALIDAD'}</span></p>
        <p class="mb-2 small">${esc(m.explicacion)}</p>${fuenteHTML(m.fuente_nombre, m.fuente_url)}</div>`;
    actualizar();
  });

  document.getElementById('btn-reiniciar').addEventListener('click', () => { respuestas = {}; render(); actualizar(); window.scrollTo({ top: 0, behavior: 'smooth' }); });
  render(); actualizar();
});
