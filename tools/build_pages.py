# Genera las páginas HTML de módulos con el encabezado y pie comunes.
# Uso (desde la raíz del proyecto): python tools/build_pages.py
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CDN = {
    "chart": '<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>',
    "leaflet": '<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>',
}
HEAD = {"leaflet": '  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">\n'}


def header(titulo, texto):
    return (f'    <section class="page-header py-4 mb-4"><div class="container">'
            f'<h1 class="h2 mb-1">{titulo}</h1><p class="mb-0">{texto}</p></div></section>\n')


def page(archivo, titulo, pagina, auth, head, scripts, body):
    h = "".join(HEAD.get(x, "") for x in head)
    s = "".join(("  " + CDN[x] + "\n") if x in CDN else f'  <script src="{x}"></script>\n' for x in scripts)
    html = f'''<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{titulo} · EducSex Villa Victoria</title>
  <link rel="icon" href="img/logo-educsex.svg" type="image/svg+xml">
  <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800&family=Poppins:wght@600;700;800&display=swap" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
{h}  <link href="css/styles.css" rel="stylesheet">
</head>
<body data-page="{pagina}" data-auth="{auth}">
  <div id="app-header"></div>
  <main id="main" class="auth-guard">
{body}  </main>
  <div id="app-footer"></div>
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <script src="js/config.js"></script>
  <script src="js/app.js"></script>
{s}</body>
</html>
'''
    (ROOT / archivo).write_text(html, encoding="utf-8")
    print("ok", archivo)


SPIN = '<div class="text-center py-5"><div class="spinner-border text-primary" role="status"><span class="visually-hidden">Cargando…</span></div></div>'

page("estadisticas.html", "Estadísticas", "estadisticas", "user", [], ["chart", "js/pages/estadisticas.js"],
     header("Estadísticas de embarazo adolescente", "Datos oficiales del INEGI, CONAPO e IGECEM con comparaciones entre Villa Victoria, el Estado de México y el país.") + f'''    <div class="container">
      <div class="alert alert-info d-flex gap-2"><i class="bi bi-info-circle-fill mt-1"></i><div><strong>Nota metodológica.</strong> Las cifras de Villa Victoria por edad de la madre son un <em>cálculo propio</em> con los datos abiertos de natalidad 2022 del INEGI (último año publicado en ese formato), según la residencia habitual de la madre. Los datos de 2024 y 2025 sólo están publicados a nivel estatal y nacional: no se presentan datos estatales como si fueran municipales.</div></div>
      <div class="row g-3 mb-4" id="tiles"></div>
      <div class="row g-4" id="graficas">{SPIN}</div>
      <section class="card card-es p-4 mt-4"><h2 class="h5">Variables socioeconómicas y geográficas de Villa Victoria</h2><div class="table-responsive"><table class="table table-es mb-0" id="tabla-socio"></table></div></section>
    </div>
''')

page("mitos.html", "Mitos y realidades", "mitos", "user", [], ["js/pages/mitos.js"],
     header("Mitos y realidades", "Lee cada afirmación y decide: ¿mito o realidad? Recibirás la explicación al instante.") + f'''    <div class="container">
      <div class="card card-es p-3 mb-4 d-flex flex-row flex-wrap gap-3 align-items-center justify-content-between">
        <div><strong>Aciertos:</strong> <span id="puntaje">0</span> de <span id="respondidas">0</span> respondidas · <span id="total">0</span> afirmaciones</div>
        <div class="progress flex-grow-1" style="max-width:320px;height:10px" role="progressbar" aria-label="Avance"><div class="progress-bar bg-primary" id="barra" style="width:0%"></div></div>
        <button class="btn btn-outline-primary btn-sm" id="btn-reiniciar" type="button"><i class="bi bi-arrow-counterclockwise me-1"></i>Reiniciar</button>
      </div>
      <div class="row g-4" id="mitos">{SPIN}</div>
    </div>
''')

page("centros.html", "Centros de salud", "centros", "public", ["leaflet"], ["leaflet", "js/pages/centros.js"],
     header("Centros de salud en Villa Victoria", "Unidades de salud públicas con clave CLUES oficial. Confirma horarios por teléfono antes de acudir.") + '''    <div class="container">
      <div class="alert alert-warning d-flex gap-2 small"><i class="bi bi-exclamation-triangle-fill mt-1"></i><div>Fuentes: Secretaría de Salud (Directorio de Servicios Amigables 2018 y Plan Maestro de Infraestructura Física en Salud, feb. 2020). Los centros marcados como <strong>ubicación aproximada</strong> usan la coordenada de su localidad (INEGI) porque el domicilio exacto no está publicado. En emergencias llama al <a href="tel:911">911</a>.</div></div>
      <div class="row g-2 mb-3">
        <div class="col-md-5"><input type="search" class="form-control" id="buscar" placeholder="Buscar por nombre o localidad" aria-label="Buscar centro de salud"></div>
        <div class="col-md-4 d-flex align-items-center"><div class="form-check"><input class="form-check-input" type="checkbox" id="solo-amigable"><label class="form-check-label" for="solo-amigable">Sólo con Servicio Amigable para adolescentes</label></div></div>
        <div class="col-md-3"><button class="btn btn-secondary-es w-100" id="btn-ubicacion" type="button"><i class="bi bi-crosshair me-1"></i>Usar mi ubicación</button></div>
      </div>
      <div id="ubic-msg" class="small mb-2" role="status"></div>
      <div class="row g-3">
        <div class="col-lg-8"><div id="map" role="region" aria-label="Mapa de centros de salud"></div></div>
        <div class="col-lg-4"><div class="center-list d-grid gap-2" id="lista"></div></div>
      </div>
    </div>
''')

page("chat.html", "Chat anónimo", "chat", "public", [], ["js/pages/chat.js"],
     header("Chat de orientación anónimo", "Pregunta sin dar tu nombre. Es un asistente automático basado en reglas: no es inteligencia artificial ni personal médico, y no da diagnósticos.") + '''    <div class="container">
      <div class="row g-4">
        <div class="col-lg-8">
          <div class="card card-es overflow-hidden">
            <div class="chat-box p-3" id="chat" role="log" aria-live="polite" aria-label="Conversación"></div>
            <div class="p-3 border-top bg-white">
              <div class="d-flex flex-wrap gap-2 mb-2" id="chips"></div>
              <form id="form-chat" class="d-flex gap-2" autocomplete="off" novalidate>
                <label for="mensaje" class="visually-hidden">Escribe tu pregunta</label>
                <input id="mensaje" class="form-control" maxlength="400" placeholder="Escribe tu pregunta (sin tu nombre ni datos personales)">
                <button class="btn btn-primary" type="submit" aria-label="Enviar"><i class="bi bi-send-fill"></i></button>
              </form>
            </div>
          </div>
        </div>
        <div class="col-lg-4">
          <div class="card card-es p-4 mb-3"><h2 class="h6"><i class="bi bi-shield-lock me-1"></i>Tu privacidad</h2>
            <p class="small text-muted mb-2">No pedimos tu nombre. El texto de tus mensajes <strong>no se guarda</strong>: sólo se registra, de forma anónima, el tema general (por ejemplo "anticonceptivos") para estadísticas.</p>
            <button class="btn btn-outline-danger btn-sm" id="btn-borrar" type="button"><i class="bi bi-trash me-1"></i>Borrar conversación</button></div>
          <div class="help-strip p-4"><h2 class="h6">¿Es urgente?</h2><p class="mb-1">Emergencias: <a class="phone" href="tel:911">911</a></p><p class="mb-0">Línea de la Vida (24 h): <a class="phone" href="tel:8009112000">800 911 2000</a></p></div>
        </div>
      </div>
    </div>
''')

page("cuestionarios.html", "Cuestionarios", "cuestionarios", "user", [], ["js/pages/cuestionarios.js"],
     header("Cuestionarios", "Responde, obtén tu calificación automática y aprende con la explicación de cada respuesta.") +
     f'    <div class="container" id="vista">{SPIN}</div>\n')

page("resultados.html", "Mis resultados", "resultados", "user", [], ["chart", "js/pages/resultados.js"],
     header("Mis resultados", "Historial de tus evaluaciones con el detalle de cada respuesta.") + '''    <div class="container">
      <div class="card card-es p-4 mb-4"><h2 class="h5">Evolución de mis calificaciones</h2><div class="chart-wrap"><canvas id="grafica" role="img" aria-label="Gráfica del porcentaje de aciertos por intento"></canvas></div></div>
      <div class="card card-es p-4"><div class="table-responsive"><table class="table table-es align-middle mb-0"><thead><tr><th>Fecha</th><th>Cuestionario</th><th>Aciertos</th><th>Calificación</th><th class="text-end">Acciones</th></tr></thead><tbody id="tabla"><tr><td colspan="5" class="text-center py-4"><div class="spinner-border text-primary"></div></td></tr></tbody></table></div></div>
    </div>
    <div class="modal fade" id="modal-detalle" tabindex="-1" aria-labelledby="md-title" aria-hidden="true"><div class="modal-dialog modal-lg modal-dialog-scrollable"><div class="modal-content"><div class="modal-header"><h2 class="modal-title fs-5" id="md-title">Detalle</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div><div class="modal-body" id="md-body"></div></div></div></div>
''')

page("admin.html", "Administración", "admin", "admin", [], ["chart", "js/pages/admin.js"],
     header("Panel de administración", "Gestión de usuarios, contenidos, cuestionarios, estadísticas, centros de atención y chat.") + f'''    <div class="container">
      <ul class="nav nav-pills admin-nav gap-1 mb-4 flex-wrap" id="admin-tabs"></ul>
      <div id="admin-panel">{SPIN}</div>
    </div>
    <div class="modal fade" id="modal-form" tabindex="-1" aria-labelledby="mf-title" aria-hidden="true"><div class="modal-dialog modal-lg modal-dialog-scrollable"><div class="modal-content"><form id="mf-form" novalidate><div class="modal-header"><h2 class="modal-title fs-5" id="mf-title">Editar</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div><div class="modal-body" id="mf-body"></div><div class="modal-footer"><button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancelar</button><button type="submit" class="btn btn-primary" id="mf-guardar"><i class="bi bi-save me-1"></i>Guardar</button></div></form></div></div></div>
''')
