# EducSex Villa Victoria

Sitio web interactivo de orientación sobre la prevención del embarazo adolescente en Villa Victoria, Estado de México.
Proyecto escolar de estudiantes del CECyTEM.

**Tecnologías:** HTML5 · CSS3 · JavaScript · Bootstrap 5 · Supabase (Auth + PostgreSQL + RLS) · Chart.js · Leaflet/OpenStreetMap · GitHub Pages.

## Módulos

| Módulo | Página | Acceso |
|---|---|---|
| Inicio | `index.html` | Público |
| Registro, inicio de sesión, recuperación y nueva contraseña | `registro.html`, `login.html`, `recuperar.html`, `restablecer.html` | Público |
| Panel de usuario (resumen y perfil) | `dashboard.html` | Usuario |
| Sección normativa e institucional (marco legal, impacto, IMSS-Bienestar) | `normativa.html` | Usuario |
| Derechos sexuales y reproductivos | `derechos.html` | Usuario |
| Estadísticas con gráficas (INEGI, CONAPO, IGECEM) | `estadisticas.html` | Usuario |
| Mitos y realidades | `mitos.html` | Usuario |
| Cuestionarios con calificación automática | `cuestionarios.html` | Usuario |
| Historial de resultados | `resultados.html` | Usuario |
| Mapa de centros de salud (CLUES oficiales) | `centros.html` | Público |
| Chat de orientación anónimo (por reglas, **no es IA**) | `chat.html` | Público |
| Panel de administración | `admin.html` | Administrador |

## Estructura

```
├── *.html              Páginas del sitio
├── css/styles.css      Identidad visual
├── js/config.js        URL y clave pública de Supabase (editar)
├── js/app.js           Núcleo: cliente Supabase, sesión, roles, navegación, utilidades
├── js/pages/*.js       Lógica de cada página
├── img/                Logotipos (CECyTEM, Gobierno del Estado de México, EducSex)
├── database/
│   ├── schema.sql      Tablas, restricciones, índices, funciones, triggers y políticas RLS
│   ├── seed.sql        Contenido inicial con fuentes oficiales
│   └── crear_admin.sql Nombrar al primer administrador
└── tools/              Herramientas de desarrollo (pruebas); no se despliegan
```

## Instalación y configuración

1. **Crear el proyecto en Supabase** (https://supabase.com → New project).
2. **Base de datos:** en *SQL Editor* ejecutar, en orden, `database/schema.sql` y después `database/seed.sql`.
3. **Autenticación:** en *Authentication → URL Configuration*:
   - *Site URL*: la URL donde se publique el sitio (por ejemplo `https://USUARIO.github.io/EducSex-Villa-Victoria/`).
   - *Redirect URLs*: agregar `…/login.html` y `…/restablecer.html` (y `http://localhost:5500/*` para pruebas locales).
   - Opcional para demostraciones en clase: *Authentication → Providers → Email → Confirm email* desactivado. Si se deja activado, cada usuario debe confirmar su correo (el servicio de correo gratuito de Supabase tiene un límite bajo de envíos por hora).
4. **Conectar el frontend:** en *Project Settings → API* copiar la *Project URL* y la clave pública *anon/publishable* en `js/config.js`.
   ⚠️ **Nunca** colocar la clave `service_role`/`secret` ni la contraseña de la base de datos en el frontend.
5. **Primer administrador:** registrarse en `registro.html`, editar el correo en `database/crear_admin.sql` y ejecutarlo en el SQL Editor.

## Ejecución local

Cualquier servidor estático sirve (no abrir con `file://`):

```bash
# opción 1 (Python)
python -m http.server 5500
# opción 2 (VS Code) extensión "Live Server"
```

Abrir `http://localhost:5500/`.

## Despliegue (GitHub Pages)

1. Subir el repositorio a GitHub.
2. *Settings → Pages → Source: Deploy from a branch → main / (root)*.
3. Agregar la URL publicada en Supabase (*Site URL* y *Redirect URLs*).

## Seguridad

- Row Level Security activo en todas las tablas; los permisos de administrador se validan en PostgreSQL (`es_admin()`), no sólo ocultando botones.
- Un usuario no puede cambiar su propio rol (trigger `proteger_perfil`).
- La respuesta correcta de los cuestionarios no se envía al navegador: la columna `es_correcta` no es legible por el rol `authenticated` y la calificación se hace con la función `calificar_evaluacion`.
- El chat no guarda el texto de las conversaciones; sólo una categoría anónima (`chat_metricas`).
- No se solicita el nombre real: el registro usa un alias.

## Fuentes de datos

- INEGI: Estadísticas de natalidad 2022 (datos abiertos, cálculo propio por residencia de la madre); Estadística de Nacimientos Registrados 2024 y 2025.
- CONAPO: Índice de marginación por municipio 2020.
- IGECEM: Boletín de Estadísticas Vitales 2023.
- Secretaría de Salud: Directorio de Servicios Amigables 2018 (Edo. Méx.) y Plan Maestro de Infraestructura Física en Salud (feb. 2020) — CLUES de los centros.
- INEGI: Catálogo de localidades (coordenadas); OpenStreetMap (ubicación del hospital y mapa base).

> Proyecto escolar sin convenio formal con IMSS-Bienestar ni otra institución de salud. No sustituye la atención médica.
