/* Mapa de centros de salud (Leaflet + OpenStreetMap). Datos desde la tabla centros_salud (lectura pública). */
EduSex.alListo(async ({ sb }) => {
  const { esc, normalizar, mensajeError } = EduSex;
  const lista = document.getElementById('lista');
  const map = L.map('map', { scrollWheelZoom: false }).setView([19.44, -99.99], 11);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 18, attribution: '&copy; colaboradores de <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
  }).addTo(map);

  if (!sb) { lista.innerHTML = '<div class="alert alert-warning">Configura Supabase en js/config.js.</div>'; return; }
  const { data, error } = await sb.from('centros_salud').select('*').eq('activo', true).order('servicio_amigable', { ascending: false }).order('nombre');
  if (error) { lista.innerHTML = `<div class="alert alert-danger">${esc(mensajeError(error))}</div>`; return; }

  let miPos = null;
  const icono = (amigable) => L.divIcon({ className: '', iconSize: [30, 30], iconAnchor: [15, 30], popupAnchor: [0, -28],
    html: `<div style="width:30px;height:30px;border-radius:50% 50% 50% 0;transform:rotate(-45deg);background:${amigable ? '#5b2ca8' : '#0d7f82'};border:3px solid #fff;box-shadow:0 2px 6px rgba(0,0,0,.35)"></div>` });

  const comoLlegar = (c) => `https://www.google.com/maps/dir/?api=1&destination=${c.latitud},${c.longitud}${miPos ? `&origin=${miPos[0]},${miPos[1]}` : ''}`;
  const osm = (c) => `https://www.openstreetmap.org/directions?route=${miPos ? `${miPos[0]}%2C${miPos[1]}` : ''}%3B${c.latitud}%2C${c.longitud}`;
  const distancia = (a, b) => { const R = 6371, r = (x) => x * Math.PI / 180; const dLa = r(b[0] - a[0]), dLo = r(b[1] - a[1]);
    const h = Math.sin(dLa / 2) ** 2 + Math.cos(r(a[0])) * Math.cos(r(b[0])) * Math.sin(dLo / 2) ** 2; return 2 * R * Math.asin(Math.sqrt(h)); };

  const popup = (c) => `<strong>${esc(c.nombre)}</strong><br><small>${esc(c.tipo)} · CLUES ${esc(c.clues || '—')}</small><br>
    ${esc(c.direccion)}<br>${c.telefono ? `<i class="bi bi-telephone"></i> <a href="tel:${esc(c.telefono.replace(/\D/g, ''))}">${esc(c.telefono)}</a><br>` : ''}
    ${c.servicio_amigable ? '<span class="badge bg-primary my-1">Servicio Amigable</span><br>' : ''}
    ${c.precision_ubicacion === 'localidad' ? '<small class="text-muted">Ubicación aproximada (centro de la localidad)</small><br>' : ''}
    <a href="${comoLlegar(c)}" target="_blank" rel="noopener">Cómo llegar (Google Maps)</a> · <a href="${osm(c)}" target="_blank" rel="noopener">OpenStreetMap</a>`;

  const marcadores = new Map();
  data.forEach((c) => {
    const m = L.marker([c.latitud, c.longitud], { icon: icono(c.servicio_amigable), title: c.nombre, alt: c.nombre }).addTo(map).bindPopup(popup(c));
    marcadores.set(c.id, m);
  });
  map.fitBounds(L.latLngBounds(data.map((c) => [c.latitud, c.longitud])).pad(0.1));

  function render() {
    const q = normalizar(document.getElementById('buscar').value);
    const soloAm = document.getElementById('solo-amigable').checked;
    let filas = data.filter((c) => (!soloAm || c.servicio_amigable) && (!q || normalizar(c.nombre + ' ' + c.localidad).includes(q)));
    if (miPos) filas = filas.map((c) => ({ ...c, km: distancia(miPos, [c.latitud, c.longitud]) })).sort((a, b) => a.km - b.km);
    data.forEach((c) => { const m = marcadores.get(c.id); const vis = filas.some((f) => f.id === c.id); if (vis && !map.hasLayer(m)) m.addTo(map); if (!vis && map.hasLayer(m)) map.removeLayer(m); });
    lista.innerHTML = filas.length ? filas.map((c) => `
      <div class="card card-es center-item p-3" tabindex="0" role="button" data-id="${c.id}" aria-label="Ver ${esc(c.nombre)} en el mapa">
        <div class="d-flex justify-content-between gap-2"><h2 class="h6 mb-1">${esc(c.nombre)}</h2>${c.km != null ? `<span class="badge text-bg-light border">${c.km.toFixed(1)} km</span>` : ''}</div>
        <div class="small text-muted">${esc(c.tipo)} · ${esc(c.localidad)}</div>
        ${c.servicio_amigable ? '<span class="badge bg-primary align-self-start mt-1">Servicio Amigable para adolescentes</span>' : ''}
        ${c.telefono ? `<div class="small mt-1"><i class="bi bi-telephone me-1"></i>${esc(c.telefono)}</div>` : ''}
        ${c.horario ? `<div class="small mt-1"><i class="bi bi-clock me-1"></i>${esc(c.horario)}</div>` : ''}
        <details class="small mt-1"><summary>Servicios y fuente</summary>${esc(c.servicios || 'No verificado')}<br><span class="text-muted">Fuente: ${c.fuente_url ? `<a href="${esc(c.fuente_url)}" target="_blank" rel="noopener">${esc(c.fuente_nombre)}</a>` : esc(c.fuente_nombre)}</span></details>
        <a class="btn btn-sm btn-outline-primary mt-2" href="${comoLlegar(c)}" target="_blank" rel="noopener"><i class="bi bi-sign-turn-right me-1"></i>Cómo llegar</a>
      </div>`).join('') : '<p class="text-muted">No hay centros que coincidan con la búsqueda.</p>';
  }

  lista.addEventListener('click', (e) => {
    if (e.target.closest('a, summary')) return;
    const item = e.target.closest('[data-id]'); if (!item) return;
    const c = data.find((x) => String(x.id) === item.dataset.id);
    map.setView([c.latitud, c.longitud], 15); marcadores.get(c.id).openPopup();
    document.querySelectorAll('.center-item').forEach((x) => x.classList.toggle('active', x === item));
    if (window.innerWidth < 992) document.getElementById('map').scrollIntoView({ behavior: 'smooth' });
  });
  lista.addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.target.matches('[data-id]')) e.target.click(); });
  document.getElementById('buscar').addEventListener('input', render);
  document.getElementById('solo-amigable').addEventListener('change', render);

  const msg = document.getElementById('ubic-msg');
  document.getElementById('btn-ubicacion').addEventListener('click', () => {
    if (!navigator.geolocation) { msg.textContent = 'Tu navegador no permite obtener la ubicación.'; return; }
    msg.textContent = 'Obteniendo tu ubicación… (no se guarda ni se envía a ningún servidor)';
    navigator.geolocation.getCurrentPosition((p) => {
      miPos = [p.coords.latitude, p.coords.longitude];
      L.circleMarker(miPos, { radius: 9, color: '#e8505b', fillOpacity: 0.8 }).addTo(map).bindPopup('Tu ubicación').openPopup();
      map.setView(miPos, 12);
      msg.textContent = 'Lista ordenada por distancia en línea recta desde tu ubicación.';
      data.forEach((c) => marcadores.get(c.id).setPopupContent(popup(c)));
      render();
    }, () => { msg.textContent = 'No se pudo obtener tu ubicación (permiso denegado o sin señal).'; }, { enableHighAccuracy: true, timeout: 10000 });
  });

  render();
});
