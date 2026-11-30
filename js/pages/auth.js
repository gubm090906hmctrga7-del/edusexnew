/*
 * Autenticación con Supabase Auth: inicio de sesión, registro,
 * recuperación y restablecimiento de contraseña. Incluye validación de formularios.
 */
(function () {
  'use strict';
  const { sb, esc, mensajeError, destinoSeguro, obtenerPerfil, toast } = window.EduSex;
  const pagina = document.body.dataset.page;
  const alerta = document.getElementById('form-alert');
  const btn = document.getElementById('btn-submit');

  const RE_EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  const RE_ALIAS = /^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ0-9_. -]{3,40}$/;
  const passwordValida = (p) => p.length >= 8 && p.length <= 72 && /[A-Za-z]/.test(p) && /\d/.test(p);

  function mostrarAlerta(tipo, html) {
    alerta.innerHTML = `<div class="alert alert-${tipo} d-flex gap-2 align-items-start">
      <i class="bi bi-${tipo === 'success' ? 'check-circle' : tipo === 'info' ? 'info-circle' : 'exclamation-triangle'}-fill mt-1"></i><div>${html}</div></div>`;
    alerta.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }

  function marcar(input, valido) {
    input.classList.toggle('is-invalid', !valido);
    input.classList.toggle('is-valid', valido);
    return valido;
  }

  function ocupado(si, texto) {
    if (!btn) return;
    if (si) { btn.dataset.html = btn.innerHTML; btn.disabled = true;
      btn.innerHTML = `<span class="spinner-border spinner-border-sm me-2" aria-hidden="true"></span>${texto}`; }
    else { btn.disabled = false; if (btn.dataset.html) btn.innerHTML = btn.dataset.html; }
  }

  function sinConfig() {
    if (sb) return false;
    mostrarAlerta('warning', 'El sitio aún no está conectado a Supabase. Configura <code>js/config.js</code>.');
    return true;
  }

  // Mostrar / ocultar contraseña
  document.querySelectorAll('[data-toggle-password]').forEach((b) => {
    b.addEventListener('click', () => {
      const input = document.getElementById(b.dataset.togglePassword);
      const ver = input.type === 'password';
      input.type = ver ? 'text' : 'password';
      b.innerHTML = `<i class="bi bi-eye${ver ? '-slash' : ''}"></i>`;
      b.setAttribute('aria-label', ver ? 'Ocultar contraseña' : 'Mostrar contraseña');
    });
  });

  // Medidor de seguridad de la contraseña
  const medidor = document.getElementById('pwd-meter');
  const pwd = document.getElementById('password');
  if (medidor && pwd) {
    pwd.addEventListener('input', () => {
      const p = pwd.value;
      let s = 0;
      if (p.length >= 8) s++; if (p.length >= 12) s++;
      if (/[a-z]/.test(p) && /[A-Z]/.test(p)) s++; if (/\d/.test(p)) s++; if (/[^A-Za-z0-9]/.test(p)) s++;
      const colores = ['#e8505b', '#e8505b', '#f6b93b', '#f6b93b', '#1f9d55', '#1f9d55'];
      medidor.style.width = (s / 5 * 100) + '%';
      medidor.style.background = colores[s];
    });
  }

  // Mensajes según parámetros de la URL
  const params = new URLSearchParams(location.search);
  if (pagina === 'login') {
    if (params.get('motivo') === 'inactivo') mostrarAlerta('warning', 'Tu cuenta fue desactivada por la administración. Si crees que es un error, contacta a tu docente.');
    else if (params.get('next')) mostrarAlerta('info', 'Inicia sesión para acceder a esa sección.');
    else if (params.get('registro') === 'ok') mostrarAlerta('success', 'Cuenta creada. Ya puedes iniciar sesión.');
    else if (params.get('cambio') === 'ok') mostrarAlerta('success', 'Contraseña actualizada. Inicia sesión con tu nueva contraseña.');
  }

  // ------------------------- Inicio de sesión -------------------------
  const fLogin = document.getElementById('form-login');
  if (fLogin) fLogin.addEventListener('submit', async (e) => {
    e.preventDefault();
    alerta.innerHTML = '';
    const email = fLogin.email.value.trim();
    const password = fLogin.password.value;
    const ok = [marcar(fLogin.email, RE_EMAIL.test(email)), marcar(fLogin.password, password.length >= 8)].every(Boolean);
    if (!ok || sinConfig()) return;
    ocupado(true, 'Verificando…');
    const { error } = await sb.auth.signInWithPassword({ email, password });
    if (error) { ocupado(false); mostrarAlerta('danger', esc(mensajeError(error))); return; }
    const perfil = await obtenerPerfil(true);
    if (!perfil) { ocupado(false); mostrarAlerta('danger', 'No se encontró tu perfil. Verifica que la base de datos esté configurada (schema.sql).'); return; }
    if (!perfil.activo) {
      await sb.auth.signOut(); ocupado(false);
      mostrarAlerta('warning', 'Tu cuenta está desactivada. Contacta a la administración.'); return;
    }
    toast(`¡Hola, ${perfil.alias}!`);
    window.location.href = destinoSeguro(params.get('next'), perfil);
  });

  // ----------------------------- Registro -----------------------------
  const fReg = document.getElementById('form-registro');
  if (fReg) fReg.addEventListener('submit', async (e) => {
    e.preventDefault();
    alerta.innerHTML = '';
    const alias = fReg.alias.value.trim().replace(/\s+/g, ' ');
    const email = fReg.email.value.trim().toLowerCase();
    const p1 = fReg.password.value, p2 = fReg.password2.value;
    const ok = [
      marcar(fReg.alias, RE_ALIAS.test(alias)),
      marcar(fReg.email, RE_EMAIL.test(email)),
      marcar(fReg.password, passwordValida(p1)),
      marcar(fReg.password2, p2.length > 0 && p1 === p2),
      marcar(fReg.acepto, fReg.acepto.checked)
    ].every(Boolean);
    if (!ok) { mostrarAlerta('danger', 'Revisa los campos marcados en rojo.'); return; }
    if (sinConfig()) return;
    ocupado(true, 'Creando cuenta…');
    const redirect = new URL('login.html?registro=ok', location.href).href;
    const { data, error } = await sb.auth.signUp({ email, password: p1, options: { data: { alias }, emailRedirectTo: redirect } });
    ocupado(false);
    if (error) { mostrarAlerta('danger', esc(mensajeError(error))); return; }
    // Supabase no revela si el correo ya existe cuando la confirmación está activa (identities vacío)
    if (data.user && Array.isArray(data.user.identities) && data.user.identities.length === 0) {
      mostrarAlerta('warning', 'Ya existe una cuenta con ese correo. <a href="login.html">Inicia sesión</a> o <a href="recuperar.html">recupera tu contraseña</a>.');
      return;
    }
    fReg.reset();
    fReg.querySelectorAll('.is-valid').forEach((i) => i.classList.remove('is-valid'));
    if (data.session) {
      toast('Cuenta creada correctamente.');
      window.location.href = 'dashboard.html';
    } else {
      mostrarAlerta('success', `<strong>¡Cuenta creada!</strong> Enviamos un enlace de confirmación a <strong>${esc(email)}</strong>.
        Ábrelo para activar tu cuenta y después <a href="login.html">inicia sesión</a>. Revisa también la carpeta de spam.`);
    }
  });

  // --------------------------- Recuperación ---------------------------
  const fRec = document.getElementById('form-recuperar');
  if (fRec) fRec.addEventListener('submit', async (e) => {
    e.preventDefault();
    alerta.innerHTML = '';
    const email = fRec.email.value.trim().toLowerCase();
    if (!marcar(fRec.email, RE_EMAIL.test(email)) || sinConfig()) return;
    ocupado(true, 'Enviando…');
    const { error } = await sb.auth.resetPasswordForEmail(email, { redirectTo: new URL('restablecer.html', location.href).href });
    ocupado(false);
    if (error) { mostrarAlerta('danger', esc(mensajeError(error))); return; }
    // Mismo mensaje exista o no la cuenta (no revela qué correos están registrados)
    mostrarAlerta('success', `Si existe una cuenta con <strong>${esc(email)}</strong>, recibirás un enlace para crear una nueva contraseña. El enlace caduca en 1 hora.`);
    fRec.reset(); fRec.email.classList.remove('is-valid');
  });

  // --------------------------- Restablecer ---------------------------
  const fRes = document.getElementById('form-restablecer');
  if (fRes) {
    // Si el enlace venía con error (caducado o inválido) Supabase lo indica en la URL
    const hash = new URLSearchParams(location.hash.slice(1));
    if (hash.get('error_description')) {
      mostrarAlerta('danger', `El enlace no es válido o ya caducó (${esc(hash.get('error_description'))}). <a href="recuperar.html">Solicita uno nuevo</a>.`);
      fRes.querySelectorAll('input, button').forEach((el) => { el.disabled = true; });
    }

    fRes.addEventListener('submit', async (e) => {
      e.preventDefault();
      alerta.innerHTML = '';
      const p1 = fRes.password.value, p2 = fRes.password2.value;
      const ok = [marcar(fRes.password, passwordValida(p1)), marcar(fRes.password2, p2.length > 0 && p1 === p2)].every(Boolean);
      if (!ok || sinConfig()) return;
      const { data } = await sb.auth.getSession();
      if (!data.session) {
        mostrarAlerta('danger', 'Abre esta página desde el enlace que recibiste por correo. <a href="recuperar.html">Solicitar enlace</a>.');
        return;
      }
      ocupado(true, 'Guardando…');
      const { error } = await sb.auth.updateUser({ password: p1 });
      ocupado(false);
      if (error) { mostrarAlerta('danger', esc(mensajeError(error))); return; }
      await sb.auth.signOut();
      window.location.href = 'login.html?cambio=ok';
    });
  }
})();
