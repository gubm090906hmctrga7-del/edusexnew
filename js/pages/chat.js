/*
 * Chat de orientación anónimo — asistente basado en REGLAS (no usa inteligencia artificial).
 * - Compara la pregunta (sin acentos) con palabras clave de la tabla chat_respuestas.
 * - Si la categoría requiere atención profesional, muestra centros de salud y líneas de ayuda.
 * - No guarda el texto de la conversación: sólo registra la categoría de forma anónima.
 */
EduSex.alListo(async ({ sb }) => {
  const { esc, normalizar } = EduSex;
  const chat = document.getElementById('chat');
  const input = document.getElementById('mensaje');
  let base = [], centros = [];

  function burbuja(html, tipo = 'bot', extra = '') {
    const d = document.createElement('div');
    d.className = `chat-msg ${tipo} ${extra}`;
    d.innerHTML = html;
    chat.appendChild(d);
    chat.scrollTop = chat.scrollHeight;
    return d;
  }
  const bienvenida = () => burbuja('¡Hola! 👋 Soy el asistente de orientación de EducSex. Puedes preguntarme sobre anticonceptivos, prevención del embarazo, consentimiento, derechos o dónde recibir atención.\n\nNo escribas tu nombre ni datos personales. No doy diagnósticos médicos.');

  if (!sb) { burbuja('El chat no está conectado a la base de datos (configura js/config.js).'); return; }
  const [r1, r2] = await Promise.all([
    sb.from('chat_respuestas').select('categoria, palabras_clave, respuesta, requiere_profesional, prioridad').eq('activo', true).order('prioridad', { ascending: false }),
    sb.from('centros_salud').select('nombre, direccion, telefono, servicio_amigable').eq('activo', true).eq('servicio_amigable', true)
  ]);
  if (r1.error) { burbuja('No se pudo cargar la base de conocimiento del chat. Intenta más tarde.'); return; }
  base = r1.data; centros = r2.data || [];
  bienvenida();

  const temas = [['¿Qué métodos anticonceptivos hay?', 'métodos anticonceptivos'], ['Se rompió el condón', 'se rompió el condón'],
    ['¿Qué es el consentimiento?', 'consentimiento'], ['¿Dónde me atienden?', 'dónde hay un centro de salud'], ['Creo que estoy embarazada', 'creo que estoy embarazada']];
  document.getElementById('chips').innerHTML = temas.map(([t, q]) => `<button type="button" class="btn btn-sm btn-outline-primary chat-chip" data-q="${esc(q)}">${esc(t)}</button>`).join('');
  document.getElementById('chips').addEventListener('click', (e) => { const b = e.target.closest('[data-q]'); if (b) enviar(b.dataset.q); });

  function clasificar(texto) {
    const t = ' ' + normalizar(texto).replace(/[^a-z0-9ñ\s]/g, ' ').replace(/\s+/g, ' ') + ' ';
    let mejor = null;
    for (const r of base) {
      const coincidencias = r.palabras_clave.filter((k) => t.includes(normalizar(k))).length;
      if (!coincidencias) continue;
      const puntaje = r.prioridad * 100 + coincidencias;
      if (!mejor || puntaje > mejor.puntaje) mejor = { ...r, puntaje };
    }
    return mejor;
  }

  // Detecta datos personales para advertir (no se guardan de todas formas)
  const datosPersonales = (t) => /\b\d{10}\b|\b\d{3}[\s-]\d{3}[\s-]\d{4}\b|[^\s@]+@[^\s@]+\.[a-z]{2,}|\bme llamo\b|\bmi nombre es\b|\bvivo en (la )?calle\b/i.test(t);

  async function enviar(texto) {
    texto = texto.trim();
    if (!texto) { input.classList.add('is-invalid'); return; }
    input.classList.remove('is-invalid');
    burbuja(esc(texto), 'user');
    input.value = '';
    const escribiendo = burbuja('<span class="typing" aria-label="Escribiendo"><span></span><span></span><span></span></span>');
    await new Promise((r) => setTimeout(r, 500));
    escribiendo.remove();

    if (datosPersonales(texto)) {
      burbuja('🔒 Por tu seguridad, no compartas datos personales (nombre, teléfono, correo o dirección). Este chat no los necesita y no guarda tus mensajes.', 'bot');
    }
    const r = clasificar(texto);
    if (r) {
      burbuja(esc(r.respuesta), 'bot', r.requiere_profesional ? 'alert-pro' : '');
      if (r.requiere_profesional) {
        burbuja(`<strong><i class="bi bi-hospital me-1"></i>Te recomendamos atención profesional.</strong>\n` +
          centros.map((c) => `• ${esc(c.nombre)}: ${esc(c.direccion)}${c.telefono ? ` · Tel. <a href="tel:${esc(c.telefono.replace(/\D/g, ''))}">${esc(c.telefono)}</a>` : ''}`).join('\n') +
          `\n• Emergencias: <a href="tel:911">911</a> · Línea de la Vida (24 h): <a href="tel:8009112000">800 911 2000</a>\n<a href="centros.html">Ver mapa de centros de salud</a>`, 'bot', 'alert-pro');
      }
    } else {
      burbuja('No tengo una respuesta precisa para esa pregunta. Puedes intentar con otras palabras (por ejemplo: "anticonceptivos", "condón", "consentimiento", "ITS", "derechos") o consultar con personal de salud en un Servicio Amigable. <a href="centros.html">Ver centros de salud</a>.');
    }
    // Métrica anónima: sólo la categoría, nunca el texto
    sb.rpc('registrar_consulta_chat', { p_categoria: r ? r.categoria : 'sin_coincidencia', p_requiere: !!(r && r.requiere_profesional) }).then(() => {});
  }

  document.getElementById('form-chat').addEventListener('submit', (e) => { e.preventDefault(); enviar(input.value); });
  document.getElementById('btn-borrar').addEventListener('click', () => { chat.innerHTML = ''; bienvenida(); EduSex.toast('Conversación borrada de esta pantalla.', 'info'); });
});
