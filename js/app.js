/*
 * EducSex Villa Victoria — Núcleo compartido
 *  - Cliente de Supabase
 *  - Sesión, perfil y rol del usuario
 *  - Protección de páginas privadas (la validación real ocurre en Supabase con RLS)
 *  - Encabezado, navegación y pie de página comunes
 *  - Utilidades: escape de HTML, avisos (toasts), confirmaciones, formato de texto
 */
(function () {
  'use strict';

  const cfg = window.EDUCSEX_CONFIG || {};
  const configurado = !!cfg.SUPABASE_URL && !/TU-PROYECTO/.test(cfg.SUPABASE_URL) &&
                      !!cfg.SUPABASE_ANON_KEY && !/TU-CLAVE/.test(cfg.SUPABASE_ANON_KEY);

  const sb = (configurado && window.supabase)
    ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY, {
        auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
      })
    : null;

  // ------------------------------------------------------------------
  // Utilidades
  // ------------------------------------------------------------------
  const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

  /** Quita acentos y pasa a minúsculas (para búsquedas y el chat). */
  const normalizar = (t) => String(t ?? '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '');

  /** Convierte texto plano (párrafos y viñetas "- ") a HTML seguro. */
  function formatearTexto(texto) {
    const bloques = String(texto ?? '').split(/\n\s*\n/);
    return bloques.map((b) => {
      const lineas = b.split('\n').map((l) => l.trim()).filter(Boolean);
      if (!lineas.length) return '';
      if (lineas.every((l) => l.startsWith('- '))) {
        return '<ul>' + lineas.map((l) => `<li>${esc(l.slice(2))}</li>`).join('') + '</ul>';
      }
      const parrafos = [];
      let lista = [];
      lineas.forEach((l) => {
        if (l.startsWith('- ')) { lista.push(`<li>${esc(l.slice(2))}</li>`); }
        else {
          if (lista.length) { parrafos.push('<ul>' + lista.join('') + '</ul>'); lista = []; }
          parrafos.push(`<p>${esc(l)}</p>`);
        }
      });
      if (lista.length) parrafos.push('<ul>' + lista.join('') + '</ul>');
      return parrafos.join('');
    }).join('');
  }

  function fuenteHTML(nombre, url) {
    if (!nombre && !url) return '';
    const n = esc(nombre || 'Fuente');
    return `<p class="source-note mb-0"><i class="bi bi-journal-text me-1"></i>Fuente: ${
      url ? `<a href="${esc(url)}" target="_blank" rel="noopener">${n}</a>` : n}</p>`;
  }

  function fecha(iso, conHora = true) {
    if (!iso) return '—';
    const d = new Date(iso);
    return d.toLocaleDateString('es-MX', { day: '2-digit', month: 'short', year: 'numeric' }) +
      (conHora ? ' ' + d.toLocaleTimeString('es-MX', { hour: '2-digit', minute: '2-digit' }) : '');
  }

  const numero = (n, dec = 0) => Number(n).toLocaleString('es-MX', { minimumFractionDigits: dec, maximumFractionDigits: dec });

  function toast(mensaje, tipo = 'success') {
    let cont = document.getElementById('toast-container');
    if (!cont) {
      cont = document.createElement('div');
      cont.id = 'toast-container';
      cont.className = 'toast-container position-fixed bottom-0 end-0 p-3';
      document.body.appendChild(cont);
    }
    const iconos = { success: 'check-circle-fill', danger: 'exclamation-octagon-fill', warning: 'exclamation-triangle-fill', info: 'info-circle-fill' };
    const el = document.createElement('div');
    el.className = `toast align-items-center text-bg-${tipo} border-0`;
    el.setAttribute('role', tipo === 'danger' ? 'alert' : 'status');
    el.setAttribute('aria-live', 'assertive');
    el.innerHTML = `<div class="d-flex"><div class="toast-body"><i class="bi bi-${iconos[tipo] || iconos.info} me-2"></i>${esc(mensaje)}</div>
      <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Cerrar"></button></div>`;
    cont.appendChild(el);
    const t = new bootstrap.Toast(el, { delay: tipo === 'danger' ? 7000 : 4000 });
    el.addEventListener('hidden.bs.toast', () => el.remove());
    t.show();
  }

  /** Ventana de confirmación (Bootstrap modal). Devuelve Promise<boolean>. */
  function confirmar(mensaje, { titulo = 'Confirmar acción', boton = 'Aceptar', tipo = 'primary' } = {}) {
    return new Promise((resolve) => {
      const wrap = document.createElement('div');
      wrap.innerHTML = `<div class="modal fade" tabindex="-1" aria-labelledby="cfm-title" aria-modal="true" role="dialog">
        <div class="modal-dialog modal-dialog-centered"><div class="modal-content" style="border-radius:1rem">
          <div class="modal-header"><h2 class="modal-title fs-5" id="cfm-title"><i class="bi bi-question-circle me-2"></i>${esc(titulo)}</h2>
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div>
          <div class="modal-body">${esc(mensaje)}</div>
          <div class="modal-footer"><button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancelar</button>
            <button type="button" class="btn btn-${tipo}" data-ok>${esc(boton)}</button></div>
        </div></div></div>`;
      const modalEl = wrap.firstElementChild;
      document.body.appendChild(modalEl);
      const modal = new bootstrap.Modal(modalEl);
      let ok = false;
      modalEl.querySelector('[data-ok]').addEventListener('click', () => { ok = true; modal.hide(); });
      modalEl.addEventListener('hidden.bs.modal', () => { modalEl.remove(); resolve(ok); });
      modal.show();
    });
  }

  /** Traduce errores comunes de Supabase a mensajes claros en español. */
  function mensajeError(error) {
    const m = (error && (error.message || error.error_description || String(error))) || 'Error desconocido';
    const mapa = [
      [/Invalid login credentials/i, 'Correo o contraseña incorrectos.'],
      [/Email not confirmed/i, 'Debes confirmar tu correo antes de iniciar sesión. Revisa tu bandeja de entrada.'],
      [/User already registered|already been registered/i, 'Ya existe una cuenta con ese correo.'],
      [/Password should be at least/i, 'La contraseña es demasiado corta.'],
      [/rate limit|too many requests|For security purposes/i, 'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.'],
      [/Failed to fetch|NetworkError|Load failed/i, 'No hay conexión con el servidor. Revisa tu conexión a internet.'],
      [/JWT expired/i, 'Tu sesión expiró. Vuelve a iniciar sesión.'],
      [/row-level security|permission denied/i, 'No tienes permiso para realizar esta acción.'],
      [/New password should be different/i, 'La nueva contraseña debe ser diferente de la anterior.'],
      [/invalid.*email|Unable to validate email/i, 'El correo electrónico no es válido.']
    ];
    for (const [re, txt] of mapa) if (re.test(m)) return txt;
    return m;
  }

  // ------------------------------------------------------------------
  // Sesión y perfil
  // ------------------------------------------------------------------
  let perfilCache = null;

  async function obtenerSesion() {
    if (!sb) return null;
    const { data } = await sb.auth.getSession();
    return data.session;
  }

  async function obtenerPerfil(forzar = false) {
    if (!sb) return null;
    if (perfilCache && !forzar) return perfilCache;
    const sesion = await obtenerSesion();
    if (!sesion) return null;
    const { data, error } = await sb.from('perfiles')
      .select('id, alias, activo, rol_id, created_at, roles(nombre)')
      .eq('id', sesion.user.id).maybeSingle();
    if (error || !data) return null;
    perfilCache = { ...data, rol: data.roles?.nombre || 'usuario', email: sesion.user.email };
    return perfilCache;
  }

  async function cerrarSesion() {
    if (sb) await sb.auth.signOut();
    perfilCache = null;
    window.location.href = 'index.html';
  }

  /** Ruta de destino segura después de iniciar sesión (sólo páginas locales). */
  function destinoSeguro(next, perfil) {
    if (next && /^[a-z_-]+\.html(\?[\w=&-]*)?$/i.test(next) && !/^(login|registro|recuperar|restablecer)\.html/.test(next)) return next;
    return perfil && perfil.rol === 'admin' ? 'admin.html' : 'dashboard.html';
  }

  // ------------------------------------------------------------------
  // Diseño común: encabezado institucional, navegación y pie
  // ------------------------------------------------------------------
  function navItem(href, icono, texto, pagina) {
    const activo = document.body.dataset.page === pagina;
    return `<li class="nav-item"><a class="nav-link${activo ? ' active' : ''}" ${activo ? 'aria-current="page"' : ''} href="${href}">
      <i class="bi ${icono} me-1"></i>${texto}</a></li>`;
  }

  function renderEncabezado(perfil) {
    const cont = document.getElementById('app-header');
    if (!cont) return;
    const pag = document.body.dataset.page;
    const info = ['normativa', 'derechos', 'estadisticas'].includes(pag);
    let menu = navItem('index.html', 'bi-house', 'Inicio', 'inicio');
    if (perfil) {
      menu += navItem('dashboard.html', 'bi-grid', 'Mi panel', 'dashboard');
      menu += `<li class="nav-item dropdown">
        <a class="nav-link dropdown-toggle${info ? ' active' : ''}" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="bi bi-book me-1"></i>Información</a>
        <ul class="dropdown-menu">
          <li><a class="dropdown-item" href="normativa.html"><i class="bi bi-bank me-2"></i>Normativa e institucional</a></li>
          <li><a class="dropdown-item" href="derechos.html"><i class="bi bi-heart me-2"></i>Derechos sexuales y reproductivos</a></li>
          <li><a class="dropdown-item" href="estadisticas.html"><i class="bi bi-bar-chart me-2"></i>Estadísticas</a></li>
        </ul></li>`;
      menu += navItem('mitos.html', 'bi-lightbulb', 'Mitos y realidades', 'mitos');
      menu += navItem('cuestionarios.html', 'bi-ui-checks', 'Cuestionarios', 'cuestionarios');
    }
    menu += navItem('centros.html', 'bi-geo-alt', 'Centros de salud', 'centros');
    menu += navItem('chat.html', 'bi-chat-heart', 'Chat anónimo', 'chat');
    if (perfil && perfil.rol === 'admin') menu += navItem('admin.html', 'bi-shield-lock', 'Administración', 'admin');

    const cuenta = perfil
      ? `<li class="nav-item dropdown">
          <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
            <i class="bi bi-person-circle me-1"></i><span id="nav-alias">${esc(perfil.alias)}</span></a>
          <ul class="dropdown-menu dropdown-menu-end">
            <li><span class="dropdown-item-text small text-muted">${perfil.rol === 'admin' ? 'Administrador' : 'Usuario'}</span></li>
            <li><a class="dropdown-item" href="dashboard.html"><i class="bi bi-grid me-2"></i>Mi panel</a></li>
            <li><a class="dropdown-item" href="resultados.html"><i class="bi bi-clipboard-data me-2"></i>Mis resultados</a></li>
            <li><hr class="dropdown-divider"></li>
            <li><button class="dropdown-item text-danger" type="button" id="btn-logout"><i class="bi bi-box-arrow-right me-2"></i>Cerrar sesión</button></li>
          </ul></li>`
      : `<li class="nav-item"><a class="nav-link${pag === 'login' ? ' active' : ''}" href="login.html"><i class="bi bi-box-arrow-in-right me-1"></i>Iniciar sesión</a></li>
         <li class="nav-item"><a class="btn btn-light btn-sm ms-lg-2 mt-2 mt-lg-0 fw-bold text-primary" href="registro.html">Registrarse</a></li>`;

    cont.innerHTML = `
      <a class="visually-hidden-focusable position-absolute top-0 start-0 m-2 btn btn-light" href="#main">Saltar al contenido</a>
      ${configurado ? '' : `<div class="config-warning py-2 px-3 text-center"><i class="bi bi-exclamation-triangle me-1"></i>
        <strong>Falta configurar Supabase.</strong> Edita <code>js/config.js</code> con la URL y la clave pública de tu proyecto (ver README).</div>`}
      <div class="inst-bar py-2">
        <div class="container d-flex align-items-center justify-content-between gap-3">
          <div class="d-flex align-items-center gap-3">
            <img class="logo-gob" src="img/logo-gobierno-edomex.svg" alt="Gobierno del Estado de México">
          </div>
          <div class="d-flex align-items-center gap-2">
            <div class="inst-text text-end d-none d-md-block">Colegio de Estudios Científicos<br>y Tecnológicos del Estado de México</div>
            <img class="logo-cecytem" src="img/logo-cecytem.png" alt="CECyTEM, Colegio de Estudios Científicos y Tecnológicos del Estado de México">
          </div>
        </div>
      </div>
      <nav class="navbar navbar-expand-lg navbar-es sticky-top shadow-sm" aria-label="Navegación principal">
        <div class="container">
          <a class="navbar-brand" href="index.html"><img class="brand-mark" src="img/logo-educsex.svg" alt="">EducSex <span class="fw-normal d-none d-sm-inline">Villa Victoria</span></a>
          <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#nav-main" aria-controls="nav-main" aria-expanded="false" aria-label="Abrir menú">
            <span class="navbar-toggler-icon"></span></button>
          <div class="collapse navbar-collapse" id="nav-main">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">${menu}</ul>
            <ul class="navbar-nav ms-lg-2 align-items-lg-center">${cuenta}</ul>
          </div>
        </div>
      </nav>`;
    const btn = document.getElementById('btn-logout');
    if (btn) btn.addEventListener('click', async () => {
      if (await confirmar('¿Deseas cerrar tu sesión?', { titulo: 'Cerrar sesión', boton: 'Cerrar sesión', tipo: 'danger' })) cerrarSesion();
    });
  }

  function renderPie() {
    const cont = document.getElementById('app-footer');
    if (!cont) return;
    cont.innerHTML = `
      <footer class="footer-es mt-5 pt-5 pb-4">
        <div class="container">
          <div class="row g-4">
            <div class="col-md-5">
              <div class="d-flex align-items-center gap-2 mb-2"><img src="img/logo-educsex.svg" alt="" width="36" height="36">
                <span class="fs-5 fw-bold text-white">EducSex Villa Victoria</span></div>
              <p class="small mb-2">Proyecto escolar de orientación sobre salud sexual y prevención del embarazo adolescente,
                desarrollado por estudiantes del CECyTEM. No sustituye la atención médica profesional.</p>
            </div>
            <div class="col-6 col-md-3">
              <h2 class="h6 text-white">Explora</h2>
              <ul class="list-unstyled small mb-0">
                <li><a href="centros.html">Centros de salud</a></li>
                <li><a href="chat.html">Chat anónimo</a></li>
                <li><a href="login.html">Iniciar sesión</a></li>
                <li><a href="registro.html">Crear cuenta</a></li>
              </ul>
            </div>
            <div class="col-6 col-md-4">
              <h2 class="h6 text-white">¿Necesitas ayuda ahora?</h2>
              <p class="small mb-1"><i class="bi bi-telephone-fill me-1"></i>Emergencias: <a href="tel:911"><strong>911</strong></a></p>
              <p class="small mb-1"><i class="bi bi-heart-pulse-fill me-1"></i>Línea de la Vida (24 h): <a href="tel:8009112000"><strong>800 911 2000</strong></a></p>
            </div>
          </div>
          <hr class="border-secondary">
          <p class="small mb-0 text-center">© ${new Date().getFullYear()} EducSex Villa Victoria · CECyTEM · Información con fuentes oficiales citadas en cada sección.</p>
        </div>
      </footer>`;
  }

  // ------------------------------------------------------------------
  // Arranque de cada página
  // ------------------------------------------------------------------
  const listeners = [];
  let estadoListo = null;

  function alListo(fn) {
    if (estadoListo) fn(estadoListo); else listeners.push(fn);
  }

  async function iniciar() {
    const acceso = document.body.dataset.auth || 'public'; // public | guest | user | admin
    const main = document.getElementById('main');
    let perfil = null;

    if (sb) {
      try { perfil = await obtenerPerfil(); } catch (e) { perfil = null; }
    }

    // Cuenta desactivada por un administrador
    if (perfil && !perfil.activo) {
      await sb.auth.signOut();
      perfil = null;
      if (acceso === 'user' || acceso === 'admin') {
        window.location.replace('login.html?motivo=inactivo');
        return;
      }
    }

    if (acceso === 'user' || acceso === 'admin') {
      if (!perfil) {
        const actual = location.pathname.split('/').pop() + location.search;
        window.location.replace('login.html?next=' + encodeURIComponent(actual));
        return;
      }
      if (acceso === 'admin' && perfil.rol !== 'admin') {
        window.location.replace('dashboard.html?motivo=sin-permiso');
        return;
      }
    }
    if (acceso === 'guest' && perfil && document.body.dataset.page !== 'restablecer') {
      window.location.replace(destinoSeguro(new URLSearchParams(location.search).get('next'), perfil));
      return;
    }

    renderEncabezado(perfil);
    renderPie();
    if (main) main.classList.add('auth-ok');

    estadoListo = { perfil, sb, configurado };
    listeners.splice(0).forEach((fn) => { try { fn(estadoListo); } catch (e) { console.error(e); } });

    // Si la sesión se cierra en otra pestaña, salir de páginas privadas
    if (sb) sb.auth.onAuthStateChange((evento) => {
      if (evento === 'SIGNED_OUT' && (acceso === 'user' || acceso === 'admin')) window.location.replace('login.html');
    });
  }

  window.EduSex = {
    sb, configurado, esc, normalizar, formatearTexto, fuenteHTML, fecha, numero, toast, confirmar,
    mensajeError, obtenerSesion, obtenerPerfil, cerrarSesion, destinoSeguro, alListo,
    actualizarAliasNav: (alias) => { const el = document.getElementById('nav-alias'); if (el) el.textContent = alias; }
  };

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar);
  else iniciar();
})();
