-- ARCHIVO ÚNICO DE INSTALACIÓN = schema.sql + seed.sql (generado). Pegar completo en Supabase > SQL Editor > Run.
-- =====================================================================
--  EducSex Villa Victoria — Esquema de base de datos (Supabase / PostgreSQL)
--  Archivo: database/schema.sql
--
--  Ejecución: Supabase > SQL Editor > New query > pegar TODO el archivo > Run.
--  Después ejecutar database/seed.sql (contenido inicial).
--  El script es re-ejecutable: elimina y vuelve a crear los objetos del
--  esquema "public" que pertenecen al proyecto (NO toca auth.users).
--
--  Seguridad: todas las tablas tienen Row Level Security (RLS) activado.
--  Los permisos se validan en la base de datos, no sólo en JavaScript.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. Limpieza (permite volver a ejecutar el script)
-- ---------------------------------------------------------------------
drop trigger if exists on_auth_user_created on auth.users;

drop table if exists public.chat_metricas        cascade;
drop table if exists public.chat_respuestas      cascade;
drop table if exists public.respuestas           cascade;
drop table if exists public.evaluaciones         cascade;
drop table if exists public.opciones_respuesta   cascade;
drop table if exists public.preguntas            cascade;
drop table if exists public.cuestionarios        cascade;
drop table if exists public.estadisticas         cascade;
drop table if exists public.centros_salud        cascade;
drop table if exists public.mitos_realidades     cascade;
drop table if exists public.contenidos_educativos cascade;
drop table if exists public.perfiles             cascade;
drop table if exists public.roles                cascade;

drop function if exists public.handle_new_user() cascade;
drop function if exists public.set_updated_at() cascade;
drop function if exists public.proteger_perfil() cascade;
drop function if exists public.es_admin() cascade;
drop function if exists public.es_usuario_activo() cascade;
drop function if exists public.calificar_evaluacion(bigint, jsonb) cascade;
drop function if exists public.detalle_evaluacion(bigint) cascade;
drop function if exists public.admin_obtener_preguntas(bigint) cascade;
drop function if exists public.admin_listar_usuarios() cascade;
drop function if exists public.admin_resumen() cascade;
drop function if exists public.registrar_consulta_chat(text, boolean) cascade;

-- ---------------------------------------------------------------------
-- 1. Tablas
-- ---------------------------------------------------------------------

-- 1.1 Roles del sistema
create table public.roles (
  id          smallint    primary key,
  nombre      varchar(20) not null unique check (nombre in ('admin', 'usuario')),
  descripcion varchar(150) not null
);

-- 1.2 Perfiles (1:1 con auth.users). No se guarda el nombre real:
--     el usuario elige un alias para proteger su privacidad.
create table public.perfiles (
  id         uuid        primary key references auth.users (id) on delete cascade,
  alias      varchar(40) not null check (char_length(trim(alias)) between 3 and 40),
  rol_id     smallint    not null default 2 references public.roles (id),
  activo     boolean     not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index idx_perfiles_rol on public.perfiles (rol_id);

-- 1.3 Contenido educativo (sección normativa, derechos, impacto, etc.)
create table public.contenidos_educativos (
  id            bigint generated always as identity primary key,
  seccion       varchar(20)  not null check (seccion in ('normativa', 'derechos', 'impacto', 'prevencion', 'institucional')),
  titulo        varchar(150) not null,
  resumen       varchar(400) not null,
  cuerpo        text         not null,
  icono         varchar(40)  not null default 'bi-info-circle',
  fuente_nombre varchar(250),
  fuente_url    varchar(500) check (fuente_url is null or fuente_url ~* '^https?://'),
  orden         integer      not null default 0,
  publicado     boolean      not null default true,
  autor_id      uuid         references public.perfiles (id) on delete set null,
  created_at    timestamptz  not null default now(),
  updated_at    timestamptz  not null default now()
);
create index idx_contenidos_seccion on public.contenidos_educativos (seccion, orden);

-- 1.4 Mitos y realidades
create table public.mitos_realidades (
  id            bigint generated always as identity primary key,
  afirmacion    varchar(300) not null,
  es_mito       boolean      not null,
  explicacion   text         not null,
  fuente_nombre varchar(250),
  fuente_url    varchar(500) check (fuente_url is null or fuente_url ~* '^https?://'),
  orden         integer      not null default 0,
  publicado     boolean      not null default true,
  created_at    timestamptz  not null default now(),
  updated_at    timestamptz  not null default now()
);
create index idx_mitos_orden on public.mitos_realidades (orden);

-- 1.5 Centros de salud (establecimientos reales con CLUES oficial)
create table public.centros_salud (
  id                  bigint generated always as identity primary key,
  nombre              varchar(200) not null,
  clues               varchar(11)  unique check (clues is null or clues ~ '^[A-Z]{5}[0-9]{6}$'),
  tipo                varchar(120) not null,
  institucion         varchar(150) not null,
  direccion           varchar(300) not null,
  localidad           varchar(150) not null,
  codigo_postal       varchar(5)   check (codigo_postal is null or codigo_postal ~ '^[0-9]{5}$'),
  telefono            varchar(40),
  horario             varchar(200),
  servicios           text,
  servicio_amigable   boolean      not null default false,
  latitud             numeric(9,6) not null check (latitud between -90 and 90),
  longitud            numeric(9,6) not null check (longitud between -180 and 180),
  precision_ubicacion varchar(10)  not null default 'localidad' check (precision_ubicacion in ('exacta', 'localidad')),
  fuente_nombre       varchar(300) not null,
  fuente_url          varchar(500) check (fuente_url is null or fuente_url ~* '^https?://'),
  activo              boolean      not null default true,
  created_at          timestamptz  not null default now(),
  updated_at          timestamptz  not null default now()
);
create index idx_centros_localidad on public.centros_salud (localidad);

-- 1.6 Estadísticas (sólo datos de fuentes oficiales, con su fuente)
create table public.estadisticas (
  id            bigint generated always as identity primary key,
  grupo         varchar(40)   not null,           -- agrupa filas que forman una gráfica/tabla
  indicador     varchar(200)  not null,
  etiqueta      varchar(80)   not null,           -- texto corto para la gráfica
  ambito        varchar(10)   not null check (ambito in ('nacional', 'estatal', 'municipal')),
  territorio    varchar(100)  not null,
  anio          smallint      not null check (anio between 1990 and 2100),
  valor         numeric(14,2) not null,
  unidad        varchar(60)   not null,
  fuente_nombre varchar(300)  not null,
  fuente_url    varchar(500)  check (fuente_url is null or fuente_url ~* '^https?://'),
  nota          text,
  orden         integer       not null default 0,
  created_at    timestamptz   not null default now(),
  updated_at    timestamptz   not null default now()
);
create index idx_estadisticas_grupo on public.estadisticas (grupo, orden);

-- 1.7 Cuestionarios
create table public.cuestionarios (
  id          bigint generated always as identity primary key,
  titulo      varchar(150) not null,
  descripcion varchar(400) not null,
  tema        varchar(60)  not null,
  publicado   boolean      not null default true,
  creado_por  uuid         references public.perfiles (id) on delete set null,
  created_at  timestamptz  not null default now(),
  updated_at  timestamptz  not null default now()
);

-- 1.8 Preguntas de cada cuestionario
create table public.preguntas (
  id              bigint generated always as identity primary key,
  cuestionario_id bigint       not null references public.cuestionarios (id) on delete cascade,
  enunciado       varchar(400) not null,
  explicacion     text         not null,
  orden           integer      not null default 0,
  created_at      timestamptz  not null default now()
);
create index idx_preguntas_cuestionario on public.preguntas (cuestionario_id, orden);

-- 1.9 Opciones de respuesta (sólo una correcta por pregunta)
create table public.opciones_respuesta (
  id          bigint generated always as identity primary key,
  pregunta_id bigint       not null references public.preguntas (id) on delete cascade,
  texto       varchar(300) not null,
  es_correcta boolean      not null default false,
  orden       integer      not null default 0
);
create index idx_opciones_pregunta on public.opciones_respuesta (pregunta_id, orden);
create unique index uq_una_correcta_por_pregunta on public.opciones_respuesta (pregunta_id) where es_correcta;

-- 1.10 Evaluaciones (un intento de un usuario en un cuestionario)
create table public.evaluaciones (
  id              bigint generated always as identity primary key,
  usuario_id      uuid         not null references public.perfiles (id) on delete cascade,
  cuestionario_id bigint       not null references public.cuestionarios (id) on delete cascade,
  aciertos        integer      not null check (aciertos >= 0),
  total           integer      not null check (total > 0),
  porcentaje      numeric(5,2) not null check (porcentaje between 0 and 100),
  created_at      timestamptz  not null default now(),
  constraint ck_aciertos_total check (aciertos <= total)
);
create index idx_evaluaciones_usuario on public.evaluaciones (usuario_id, created_at desc);
create index idx_evaluaciones_cuestionario on public.evaluaciones (cuestionario_id);

-- 1.11 Respuestas de cada evaluación
create table public.respuestas (
  id            bigint generated always as identity primary key,
  evaluacion_id bigint  not null references public.evaluaciones (id) on delete cascade,
  pregunta_id   bigint  not null references public.preguntas (id) on delete cascade,
  opcion_id     bigint  references public.opciones_respuesta (id) on delete set null,
  es_correcta   boolean not null,
  constraint uq_respuesta_por_pregunta unique (evaluacion_id, pregunta_id)
);
create index idx_respuestas_evaluacion on public.respuestas (evaluacion_id);

-- 1.12 Base de conocimiento del chat de orientación (reglas, NO IA)
create table public.chat_respuestas (
  id                   bigint generated always as identity primary key,
  categoria            varchar(40)  not null unique,
  palabras_clave       text[]       not null check (cardinality(palabras_clave) > 0),
  respuesta            text         not null,
  requiere_profesional boolean      not null default false,
  prioridad            integer      not null default 0,  -- mayor = se evalúa primero
  activo               boolean      not null default true,
  created_at           timestamptz  not null default now(),
  updated_at           timestamptz  not null default now()
);

-- 1.13 Métricas anónimas del chat: SÓLO categoría y fecha.
--      Nunca se guarda el texto de la consulta ni quién la hizo.
create table public.chat_metricas (
  id                   bigint generated always as identity primary key,
  categoria            varchar(40) not null,
  requiere_profesional boolean     not null default false,
  created_at           timestamptz not null default now()
);
create index idx_chat_metricas_fecha on public.chat_metricas (created_at desc);

-- ---------------------------------------------------------------------
-- 2. Funciones auxiliares de seguridad
-- ---------------------------------------------------------------------

-- ¿El usuario autenticado es administrador activo?
create or replace function public.es_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.perfiles p
    join public.roles r on r.id = p.rol_id
    where p.id = auth.uid() and r.nombre = 'admin' and p.activo
  );
$$;

-- ¿El usuario autenticado tiene un perfil activo?
create or replace function public.es_usuario_activo()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.perfiles p where p.id = auth.uid() and p.activo);
$$;

-- ---------------------------------------------------------------------
-- 3. Triggers
-- ---------------------------------------------------------------------

-- 3.1 Mantener updated_at
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['perfiles','contenidos_educativos','mitos_realidades','centros_salud',
                           'estadisticas','cuestionarios','chat_respuestas']
  loop
    execute format('create trigger trg_%1$s_updated before update on public.%1$s
                    for each row execute function public.set_updated_at()', t);
  end loop;
end $$;

-- 3.2 Crear el perfil automáticamente al registrarse (Supabase Auth)
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare v_alias text;
begin
  v_alias := left(trim(coalesce(new.raw_user_meta_data ->> 'alias', '')), 40);
  if char_length(v_alias) < 3 then
    v_alias := 'usuario_' || left(new.id::text, 8);
  end if;
  insert into public.perfiles (id, alias, rol_id) values (new.id, v_alias, 2);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 3.3 Un usuario común NO puede cambiar su propio rol ni su estado.
--     (Desde el SQL Editor —sin sesión, auth.uid() nulo— sí se permite,
--      para poder nombrar al primer administrador.)
create or replace function public.proteger_perfil()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if auth.uid() is not null and not public.es_admin() then
    new.rol_id := old.rol_id;
    new.activo := old.activo;
  end if;
  -- Un administrador no puede quitarse a sí mismo el rol ni desactivarse
  if auth.uid() is not null and new.id = auth.uid() and public.es_admin()
     and (new.rol_id <> old.rol_id or new.activo = false) then
    raise exception 'No puedes quitarte el rol de administrador ni desactivar tu propia cuenta.';
  end if;
  return new;
end;
$$;

create trigger trg_proteger_perfil
  before update on public.perfiles
  for each row execute function public.proteger_perfil();

-- ---------------------------------------------------------------------
-- 4. Funciones RPC (lógica que debe ejecutarse en el servidor)
-- ---------------------------------------------------------------------

-- 4.1 Calificar un cuestionario. La respuesta correcta nunca se envía al
--     navegador antes de contestar: la calificación se hace aquí.
--     p_respuestas: [{"pregunta_id": 1, "opcion_id": 3}, ...]
create or replace function public.calificar_evaluacion(p_cuestionario_id bigint, p_respuestas jsonb)
returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_uid        uuid := auth.uid();
  v_total      int;
  v_contestadas int;
  v_aciertos   int;
  v_eval_id    bigint;
  v_porcentaje numeric(5,2);
  v_detalle    jsonb;
begin
  if v_uid is null or not public.es_usuario_activo() then
    raise exception 'Debes iniciar sesión con una cuenta activa para enviar el cuestionario.';
  end if;
  if not exists (select 1 from cuestionarios where id = p_cuestionario_id and publicado) then
    raise exception 'El cuestionario no existe o no está disponible.';
  end if;
  if jsonb_typeof(p_respuestas) <> 'array' then
    raise exception 'Formato de respuestas inválido.';
  end if;

  select count(*) into v_total from preguntas where cuestionario_id = p_cuestionario_id;

  -- Respuestas válidas: la opción pertenece a la pregunta y la pregunta al cuestionario
  drop table if exists _resp;
  create temporary table _resp on commit drop as
  select distinct on (p.id) p.id as pregunta_id, o.id as opcion_id, o.es_correcta
  from jsonb_to_recordset(p_respuestas) as r(pregunta_id bigint, opcion_id bigint)
  join preguntas p on p.id = r.pregunta_id and p.cuestionario_id = p_cuestionario_id
  join opciones_respuesta o on o.id = r.opcion_id and o.pregunta_id = p.id;

  select count(*), count(*) filter (where es_correcta) into v_contestadas, v_aciertos from _resp;

  if v_total = 0 or v_contestadas <> v_total then
    raise exception 'Debes contestar todas las preguntas (% de %).', v_contestadas, v_total;
  end if;

  v_porcentaje := round(v_aciertos * 100.0 / v_total, 2);

  insert into evaluaciones (usuario_id, cuestionario_id, aciertos, total, porcentaje)
  values (v_uid, p_cuestionario_id, v_aciertos, v_total, v_porcentaje)
  returning id into v_eval_id;

  insert into respuestas (evaluacion_id, pregunta_id, opcion_id, es_correcta)
  select v_eval_id, pregunta_id, opcion_id, es_correcta from _resp;

  v_detalle := public.detalle_evaluacion(v_eval_id) -> 'detalle';

  return jsonb_build_object(
    'evaluacion_id', v_eval_id,
    'aciertos', v_aciertos,
    'total', v_total,
    'porcentaje', v_porcentaje,
    'detalle', v_detalle
  );
end;
$$;

-- 4.2 Detalle de una evaluación (sólo su dueño o un administrador)
create or replace function public.detalle_evaluacion(p_evaluacion_id bigint)
returns jsonb
language plpgsql stable security definer set search_path = public
as $$
declare v_eval evaluaciones%rowtype;
begin
  select * into v_eval from evaluaciones where id = p_evaluacion_id;
  if not found then raise exception 'Evaluación no encontrada.'; end if;
  if v_eval.usuario_id <> auth.uid() and not public.es_admin() then
    raise exception 'No tienes permiso para ver esta evaluación.';
  end if;

  return jsonb_build_object(
    'evaluacion_id', v_eval.id,
    'cuestionario', (select titulo from cuestionarios where id = v_eval.cuestionario_id),
    'aciertos', v_eval.aciertos,
    'total', v_eval.total,
    'porcentaje', v_eval.porcentaje,
    'fecha', v_eval.created_at,
    'detalle', coalesce((
      select jsonb_agg(jsonb_build_object(
               'pregunta_id', p.id,
               'enunciado', p.enunciado,
               'explicacion', p.explicacion,
               'opcion_elegida', oe.texto,
               'opcion_correcta', oc.texto,
               'es_correcta', r.es_correcta) order by p.orden, p.id)
      from respuestas r
      join preguntas p on p.id = r.pregunta_id
      left join opciones_respuesta oe on oe.id = r.opcion_id
      left join opciones_respuesta oc on oc.pregunta_id = p.id and oc.es_correcta
      where r.evaluacion_id = v_eval.id), '[]'::jsonb)
  );
end;
$$;

-- 4.3 (Admin) Preguntas y opciones de un cuestionario, incluyendo la correcta
create or replace function public.admin_obtener_preguntas(p_cuestionario_id bigint)
returns jsonb
language plpgsql stable security definer set search_path = public
as $$
begin
  if not public.es_admin() then raise exception 'Acceso sólo para administradores.'; end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', p.id, 'enunciado', p.enunciado, 'explicacion', p.explicacion, 'orden', p.orden,
             'opciones', (select coalesce(jsonb_agg(jsonb_build_object(
                                 'id', o.id, 'texto', o.texto, 'es_correcta', o.es_correcta, 'orden', o.orden)
                                 order by o.orden, o.id), '[]'::jsonb)
                          from opciones_respuesta o where o.pregunta_id = p.id))
             order by p.orden, p.id)
    from preguntas p where p.cuestionario_id = p_cuestionario_id), '[]'::jsonb);
end;
$$;

-- 4.4 (Admin) Lista de usuarios con su correo (auth.users no es accesible
--     desde el navegador; esta función lo expone sólo a administradores)
create or replace function public.admin_listar_usuarios()
returns table (id uuid, alias varchar, email varchar, rol varchar, activo boolean,
               created_at timestamptz, ultimo_acceso timestamptz, evaluaciones bigint)
language plpgsql stable security definer set search_path = public
as $$
begin
  if not public.es_admin() then raise exception 'Acceso sólo para administradores.'; end if;
  return query
    select p.id, p.alias, u.email::varchar, r.nombre, p.activo, p.created_at, u.last_sign_in_at,
           (select count(*) from evaluaciones e where e.usuario_id = p.id)
    from perfiles p
    join auth.users u on u.id = p.id
    join roles r on r.id = p.rol_id
    order by p.created_at desc;
end;
$$;

-- 4.5 (Admin) Resumen de uso del sistema
create or replace function public.admin_resumen()
returns jsonb
language plpgsql stable security definer set search_path = public
as $$
begin
  if not public.es_admin() then raise exception 'Acceso sólo para administradores.'; end if;
  return jsonb_build_object(
    'usuarios',        (select count(*) from perfiles),
    'usuarios_activos',(select count(*) from perfiles where activo),
    'administradores', (select count(*) from perfiles p join roles r on r.id = p.rol_id where r.nombre = 'admin'),
    'evaluaciones',    (select count(*) from evaluaciones),
    'promedio_general',(select coalesce(round(avg(porcentaje), 1), 0) from evaluaciones),
    'contenidos',      (select count(*) from contenidos_educativos),
    'mitos',           (select count(*) from mitos_realidades),
    'centros',         (select count(*) from centros_salud where activo),
    'consultas_chat',  (select count(*) from chat_metricas),
    'consultas_chat_profesional', (select count(*) from chat_metricas where requiere_profesional),
    'por_cuestionario', coalesce((
        select jsonb_agg(jsonb_build_object('titulo', c.titulo, 'intentos', x.n, 'promedio', x.prom) order by c.id)
        from cuestionarios c
        left join lateral (select count(*) n, coalesce(round(avg(e.porcentaje), 1), 0) prom
                           from evaluaciones e where e.cuestionario_id = c.id) x on true), '[]'::jsonb),
    'chat_por_categoria', coalesce((
        select jsonb_agg(jsonb_build_object('categoria', categoria, 'total', n) order by n desc)
        from (select categoria, count(*) n from chat_metricas group by categoria) t), '[]'::jsonb)
  );
end;
$$;

-- 4.6 Registrar una consulta del chat de forma anónima (sólo categoría)
create or replace function public.registrar_consulta_chat(p_categoria text, p_requiere boolean)
returns void
language plpgsql security definer set search_path = public
as $$
begin
  if p_categoria is null or p_categoria !~ '^[a-z_]{2,40}$' then
    raise exception 'Categoría inválida.';
  end if;
  if p_categoria <> 'sin_coincidencia'
     and not exists (select 1 from chat_respuestas where categoria = p_categoria) then
    raise exception 'Categoría inexistente.';
  end if;
  insert into chat_metricas (categoria, requiere_profesional) values (p_categoria, coalesce(p_requiere, false));
end;
$$;

-- ---------------------------------------------------------------------
-- 5. Permisos (GRANT) — la RLS decide QUÉ filas; GRANT decide QUÉ columnas
-- ---------------------------------------------------------------------
-- Se parte de cero sólo en los objetos del proyecto (no afecta otras tablas)
revoke all on public.roles, public.perfiles, public.contenidos_educativos, public.mitos_realidades,
              public.centros_salud, public.estadisticas, public.cuestionarios, public.preguntas,
              public.opciones_respuesta, public.evaluaciones, public.respuestas,
              public.chat_respuestas, public.chat_metricas
  from anon, authenticated;
revoke execute on function public.es_admin(), public.es_usuario_activo(),
                           public.calificar_evaluacion(bigint, jsonb), public.detalle_evaluacion(bigint),
                           public.admin_obtener_preguntas(bigint), public.admin_listar_usuarios(),
                           public.admin_resumen(), public.registrar_consulta_chat(text, boolean),
                           public.handle_new_user(), public.proteger_perfil(), public.set_updated_at()
  from public, anon, authenticated;

grant usage on schema public to anon, authenticated;

grant select on public.roles to authenticated;
grant select, update on public.perfiles to authenticated;
grant select, insert, update, delete on public.contenidos_educativos to authenticated;
grant select, insert, update, delete on public.mitos_realidades to authenticated;
grant select on public.centros_salud to anon;
grant select, insert, update, delete on public.centros_salud to authenticated;
grant select, insert, update, delete on public.estadisticas to authenticated;
grant select, insert, update, delete on public.cuestionarios to authenticated;
grant select, insert, update, delete on public.preguntas to authenticated;
-- La columna es_correcta NO se puede leer directamente desde el navegador
grant select (id, pregunta_id, texto, orden) on public.opciones_respuesta to authenticated;
grant insert, update, delete on public.opciones_respuesta to authenticated;
grant select, delete on public.evaluaciones to authenticated;
grant select on public.respuestas to authenticated;
grant select on public.chat_respuestas to anon;
grant select, insert, update, delete on public.chat_respuestas to authenticated;
grant select on public.chat_metricas to authenticated;

grant execute on function public.es_admin() to anon, authenticated;
grant execute on function public.es_usuario_activo() to anon, authenticated;
grant execute on function public.calificar_evaluacion(bigint, jsonb) to authenticated;
grant execute on function public.detalle_evaluacion(bigint) to authenticated;
grant execute on function public.admin_obtener_preguntas(bigint) to authenticated;
grant execute on function public.admin_listar_usuarios() to authenticated;
grant execute on function public.admin_resumen() to authenticated;
grant execute on function public.registrar_consulta_chat(text, boolean) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 6. Row Level Security (RLS)
-- ---------------------------------------------------------------------
alter table public.roles                 enable row level security;
alter table public.perfiles              enable row level security;
alter table public.contenidos_educativos enable row level security;
alter table public.mitos_realidades      enable row level security;
alter table public.centros_salud         enable row level security;
alter table public.estadisticas          enable row level security;
alter table public.cuestionarios         enable row level security;
alter table public.preguntas             enable row level security;
alter table public.opciones_respuesta    enable row level security;
alter table public.evaluaciones          enable row level security;
alter table public.respuestas            enable row level security;
alter table public.chat_respuestas       enable row level security;
alter table public.chat_metricas         enable row level security;

-- roles
create policy roles_select on public.roles for select to authenticated using (true);

-- perfiles: cada quien ve y edita el suyo; el administrador ve y edita todos
create policy perfiles_select on public.perfiles for select to authenticated
  using (id = auth.uid() or public.es_admin());
create policy perfiles_update on public.perfiles for update to authenticated
  using (id = auth.uid() or public.es_admin())
  with check (id = auth.uid() or public.es_admin());

-- Contenido de consulta: usuarios activos leen lo publicado; admin gestiona todo
create policy contenidos_select on public.contenidos_educativos for select to authenticated
  using ((publicado and public.es_usuario_activo()) or public.es_admin());
create policy contenidos_admin_insert on public.contenidos_educativos for insert to authenticated with check (public.es_admin());
create policy contenidos_admin_update on public.contenidos_educativos for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy contenidos_admin_delete on public.contenidos_educativos for delete to authenticated using (public.es_admin());

create policy mitos_select on public.mitos_realidades for select to authenticated
  using ((publicado and public.es_usuario_activo()) or public.es_admin());
create policy mitos_admin_insert on public.mitos_realidades for insert to authenticated with check (public.es_admin());
create policy mitos_admin_update on public.mitos_realidades for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy mitos_admin_delete on public.mitos_realidades for delete to authenticated using (public.es_admin());

create policy estadisticas_select on public.estadisticas for select to authenticated
  using (public.es_usuario_activo());
create policy estadisticas_admin_insert on public.estadisticas for insert to authenticated with check (public.es_admin());
create policy estadisticas_admin_update on public.estadisticas for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy estadisticas_admin_delete on public.estadisticas for delete to authenticated using (public.es_admin());

-- Centros de salud: públicos (también sin sesión) porque son información de ayuda
create policy centros_select_publico on public.centros_salud for select to anon, authenticated
  using (activo or public.es_admin());
create policy centros_admin_insert on public.centros_salud for insert to authenticated with check (public.es_admin());
create policy centros_admin_update on public.centros_salud for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy centros_admin_delete on public.centros_salud for delete to authenticated using (public.es_admin());

-- Cuestionarios, preguntas y opciones
create policy cuestionarios_select on public.cuestionarios for select to authenticated
  using ((publicado and public.es_usuario_activo()) or public.es_admin());
create policy cuestionarios_admin_insert on public.cuestionarios for insert to authenticated with check (public.es_admin());
create policy cuestionarios_admin_update on public.cuestionarios for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy cuestionarios_admin_delete on public.cuestionarios for delete to authenticated using (public.es_admin());

create policy preguntas_select on public.preguntas for select to authenticated
  using (public.es_admin() or (public.es_usuario_activo() and exists (
           select 1 from public.cuestionarios c where c.id = cuestionario_id and c.publicado)));
create policy preguntas_admin_insert on public.preguntas for insert to authenticated with check (public.es_admin());
create policy preguntas_admin_update on public.preguntas for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy preguntas_admin_delete on public.preguntas for delete to authenticated using (public.es_admin());

create policy opciones_select on public.opciones_respuesta for select to authenticated
  using (public.es_admin() or (public.es_usuario_activo() and exists (
           select 1 from public.preguntas p join public.cuestionarios c on c.id = p.cuestionario_id
           where p.id = pregunta_id and c.publicado)));
create policy opciones_admin_insert on public.opciones_respuesta for insert to authenticated with check (public.es_admin());
create policy opciones_admin_update on public.opciones_respuesta for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy opciones_admin_delete on public.opciones_respuesta for delete to authenticated using (public.es_admin());

-- Evaluaciones y respuestas: cada quien ve las suyas; se crean sólo vía RPC
create policy evaluaciones_select on public.evaluaciones for select to authenticated
  using (usuario_id = auth.uid() or public.es_admin());
create policy evaluaciones_delete on public.evaluaciones for delete to authenticated
  using (usuario_id = auth.uid() or public.es_admin());

create policy respuestas_select on public.respuestas for select to authenticated
  using (public.es_admin() or exists (
           select 1 from public.evaluaciones e where e.id = evaluacion_id and e.usuario_id = auth.uid()));

-- Chat: la base de conocimiento es pública; métricas sólo para admin
create policy chat_resp_select on public.chat_respuestas for select to anon, authenticated
  using (activo or public.es_admin());
create policy chat_resp_admin_insert on public.chat_respuestas for insert to authenticated with check (public.es_admin());
create policy chat_resp_admin_update on public.chat_respuestas for update to authenticated using (public.es_admin()) with check (public.es_admin());
create policy chat_resp_admin_delete on public.chat_respuestas for delete to authenticated using (public.es_admin());

create policy chat_metricas_select on public.chat_metricas for select to authenticated using (public.es_admin());

-- ---------------------------------------------------------------------
-- 7. Datos base: roles
-- ---------------------------------------------------------------------
insert into public.roles (id, nombre, descripcion) values
  (1, 'admin',   'Administra usuarios, contenidos, cuestionarios, estadísticas y centros de atención'),
  (2, 'usuario', 'Consulta información, mitos y realidades, cuestionarios, estadísticas, chat y centros');

-- Perfiles para usuarios que ya existían antes de ejecutar este script
insert into public.perfiles (id, alias, rol_id)
select u.id,
       case when char_length(trim(coalesce(u.raw_user_meta_data ->> 'alias', ''))) >= 3
            then left(trim(u.raw_user_meta_data ->> 'alias'), 40)
            else 'usuario_' || left(u.id::text, 8) end,
       2
from auth.users u
on conflict (id) do nothing;

-- Fin de schema.sql

-- =====================================================================
--  EducSex Villa Victoria — Datos iniciales (seed)
--  Archivo: database/seed.sql   (ejecutar DESPUÉS de schema.sql)
--
--  Reglas de contenido:
--   * Todas las estadísticas provienen de fuentes oficiales (INEGI, CONAPO,
--     IGECEM, CONEVAL/Secretaría de Bienestar). Las cifras calculadas a partir
--     de microdatos del INEGI se identifican como "cálculo propio".
--   * Los centros de salud son establecimientos con Clave Única de
--     Establecimientos de Salud (CLUES) publicada por la Secretaría de Salud.
--   * No existe una colaboración formal confirmada entre este proyecto
--     escolar e IMSS-Bienestar u otra institución de salud.
-- =====================================================================

truncate public.chat_metricas, public.chat_respuestas, public.respuestas, public.evaluaciones,
         public.opciones_respuesta, public.preguntas, public.cuestionarios, public.estadisticas,
         public.centros_salud, public.mitos_realidades, public.contenidos_educativos
  restart identity cascade;

-- ---------------------------------------------------------------------
-- 1. Contenidos educativos
-- ---------------------------------------------------------------------
insert into public.contenidos_educativos (seccion, titulo, resumen, cuerpo, icono, fuente_nombre, fuente_url, orden) values

-- 1.1 Marco normativo
('normativa', 'Ley General de los Derechos de Niñas, Niños y Adolescentes',
 'La ley reconoce el derecho de las y los adolescentes a la protección de la salud, incluida la orientación sobre salud sexual y reproductiva.',
 $t$La Ley General de los Derechos de Niñas, Niños y Adolescentes (LGDNNA, 2014) establece que las autoridades deben garantizar el derecho a la protección de la salud de todas las personas menores de 18 años.

En su artículo 50, la ley obliga a las autoridades a:
- Establecer medidas para prevenir embarazos de niñas y adolescentes.
- Proporcionar asesoría y orientación sobre salud sexual y reproductiva.
- Asegurar atención médica respetuosa e integral durante el embarazo, el parto y el puerperio.

Además, la ley reconoce el derecho a la educación, a una vida libre de violencia, a la intimidad y a la participación. Un embarazo no debe ser motivo de discriminación ni de expulsión escolar.$t$,
 'bi-bank', 'Cámara de Diputados. Ley General de los Derechos de Niñas, Niños y Adolescentes (texto vigente)', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 1),

('normativa', 'NOM-047-SSA2-2015: atención a la salud de adolescentes',
 'Norma Oficial Mexicana que fija los criterios de atención integral a la salud de personas de 10 a 19 años, incluida la salud sexual y reproductiva.',
 $t$La NOM-047-SSA2-2015, "Para la atención a la salud del Grupo Etario de 10 a 19 años de edad", es obligatoria para las instituciones de salud públicas y privadas del país.

Puntos importantes para estudiantes:
- La atención debe ser respetuosa, sin discriminación y con perspectiva de género.
- Incluye la promoción de la salud, la prevención y la orientación-consejería en salud sexual y reproductiva.
- Se debe proteger la confidencialidad de la persona adolescente.
- Considera la detección de violencia, consumo de sustancias y problemas de salud mental.

Si acudes a una unidad de salud, tienes derecho a recibir información clara, adecuada a tu edad y sin juicios.$t$,
 'bi-clipboard2-pulse', 'Secretaría de Salud. NOM-047-SSA2-2015, publicada en el Diario Oficial de la Federación (DOF), 12/08/2015', 'https://www.dof.gob.mx/', 2),

('normativa', 'Estrategia Nacional para la Prevención del Embarazo en Adolescentes (ENAPEA)',
 'Política pública federal que coordina a instituciones para reducir el embarazo adolescente con enfoque de derechos.',
 $t$La ENAPEA se puso en marcha en 2015 y es coordinada por el Consejo Nacional de Población (CONAPO). Sus metas al año 2030 son:
- Erradicar los nacimientos en niñas menores de 15 años.
- Reducir a la mitad la tasa de fecundidad de las adolescentes de 15 a 19 años.

En cada entidad federativa funciona un Grupo Estatal para la Prevención del Embarazo en Adolescentes (GEPEA). En el Estado de México, el GEPEA publica informes anuales sobre las acciones realizadas.

La estrategia se basa en educación integral en sexualidad, acceso a servicios de salud amigables, oportunidades educativas y prevención de la violencia sexual.$t$,
 'bi-diagram-3', 'Consejo Nacional de Población (CONAPO) / GEPEA Estado de México. Informe 2021', 'https://www.gob.mx/cms/uploads/attachment/file/718625/GEPEA_ESTADO_DE_MEXICO_Informe_2021.pdf', 3),

('normativa', 'NOM-046-SSA2-2005: atención a la violencia sexual',
 'Toda persona que sufre violencia sexual tiene derecho a atención médica urgente, anticoncepción de emergencia y acompañamiento.',
 $t$La NOM-046-SSA2-2005, "Violencia familiar, sexual y contra las mujeres. Criterios para la prevención y atención", obliga a las instituciones de salud a:
- Brindar atención médica y psicológica inmediata a víctimas de violencia sexual.
- Ofrecer anticoncepción de emergencia y profilaxis para infecciones de transmisión sexual.
- Informar sobre sus derechos y canalizar a instancias de apoyo.

La violencia sexual nunca es culpa de quien la sufre. Si te ocurrió a ti o a alguien que conoces, llama al 911 o acude a la unidad de salud más cercana.$t$,
 'bi-shield-exclamation', 'Secretaría de Salud. NOM-046-SSA2-2005 (modificación publicada en el DOF en 2016)', 'https://www.dof.gob.mx/', 4),

-- 1.2 Derechos sexuales y reproductivos
('derechos', 'Tus derechos sexuales y reproductivos',
 'Derechos humanos relacionados con la sexualidad, reconocidos por la Constitución, las leyes y los tratados internacionales.',
 $t$Como adolescente tienes derecho a:
- Decidir de forma libre e informada sobre tu cuerpo y tu sexualidad.
- Ejercer y disfrutar tu sexualidad de manera placentera, segura y sin violencia, cuando tú lo decidas.
- Manifestar públicamente tus afectos y vivir sin discriminación por tu orientación sexual o identidad de género.
- Recibir educación integral en sexualidad, científica y laica.
- Recibir información veraz sobre métodos anticonceptivos y prevención de infecciones de transmisión sexual.
- Acceder a servicios de salud sexual y reproductiva gratuitos, confidenciales y de calidad.
- Decidir si tener o no hijas o hijos, cuántos y cuándo.
- La privacidad y a que se respete la confidencialidad de tu información.
- Participar en las decisiones y políticas que afectan a las juventudes.

Estos derechos se resumen en la Cartilla de Derechos Sexuales de Adolescentes y Jóvenes, difundida por instituciones públicas de México.$t$,
 'bi-heart', 'Cartilla de Derechos Sexuales de Adolescentes y Jóvenes (CNDH, CONAPRED, IMJUVE y otras instituciones)', null, 1),

('derechos', 'Consentimiento: sólo sí es sí',
 'El consentimiento es un acuerdo libre, informado, entusiasta, específico y que se puede retirar en cualquier momento.',
 $t$El consentimiento es la base de cualquier relación sana. Para que exista:
- Debe ser libre: sin presión, amenazas, chantaje ni miedo.
- Debe ser informado: ambas personas saben a qué dicen que sí.
- Es específico: aceptar una cosa no significa aceptar todo.
- Es reversible: puedes cambiar de opinión en cualquier momento, incluso si ya habías dicho que sí.
- No existe si la persona está dormida, inconsciente o bajo los efectos del alcohol o drogas.

El silencio o no decir "no" no es consentimiento. Tampoco lo es aceptar por miedo a perder a la pareja.

La ley protege especialmente a niñas, niños y adolescentes: un adulto que tiene actividad sexual con una persona menor de edad puede cometer un delito. Si alguien te presiona o te hace daño, busca ayuda: 911.$t$,
 'bi-hand-thumbs-up', 'NOM-046-SSA2-2005; Ley General de Acceso de las Mujeres a una Vida Libre de Violencia', null, 2),

('derechos', 'Prevención del embarazo adolescente',
 'Existen métodos anticonceptivos seguros y gratuitos en los servicios públicos de salud. Conocerlos te ayuda a decidir.',
 $t$Prevenir un embarazo no planeado empieza con información confiable:
- Postergar el inicio de la vida sexual es una opción válida y respetable.
- Si decides tener relaciones, usa condón en cada relación: es el único método que además protege contra la mayoría de las infecciones de transmisión sexual (ITS).
- La doble protección (condón + otro método) es la combinación más eficaz.
- Los métodos de larga duración, como el implante subdérmico y el DIU, son muy eficaces y pueden usarse en la adolescencia, según la Organización Mundial de la Salud.
- La anticoncepción de emergencia sirve sólo para casos de emergencia (por ejemplo, si el condón se rompió) y es más eficaz cuanto antes se tome.

En los Servicios Amigables de las unidades de salud públicas puedes recibir orientación y métodos anticonceptivos sin costo.$t$,
 'bi-shield-check', 'Organización Mundial de la Salud. Planificación familiar / métodos anticonceptivos (nota descriptiva)', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 3),

('derechos', 'Acceso a servicios de salud: los Servicios Amigables',
 'Espacios dentro de unidades de salud públicas para atender a adolescentes de forma gratuita, confidencial y sin juicios.',
 $t$Los Servicios Amigables para Adolescentes son espacios de la Secretaría de Salud donde personal capacitado brinda:
- Orientación y consejería en salud sexual y reproductiva.
- Métodos anticonceptivos, incluida la anticoncepción de emergencia.
- Información sobre prevención de ITS y VIH.
- Apoyo en temas de salud emocional, violencia y adicciones, con canalización cuando se requiere.

En Villa Victoria, el Directorio de Servicios Amigables 2018 de la Secretaría de Salud registra este servicio en el Hospital Municipal Guadalupe Victoria (cabecera municipal) y en el Centro de Salud de San Marcos de la Loma. Consulta el mapa de centros de salud para ver ubicación y contacto, y confirma horarios antes de acudir.$t$,
 'bi-hospital', 'Secretaría de Salud. Directorio de Servicios Amigables 2018, Estado de México', 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf', 4),

('derechos', '¿Cómo reconocer información confiable?',
 'No todo lo que circula en redes sociales es cierto. Aprende a revisar la fuente antes de creer o compartir.',
 $t$Antes de confiar en un consejo sobre sexualidad, pregúntate:
- ¿Quién lo publica? Prefiere instituciones de salud (Secretaría de Salud, IMSS, OMS) y personal de salud identificado.
- ¿Cita fuentes o estudios? Desconfía de "a mi prima le funcionó".
- ¿Promete resultados milagrosos o vende un producto?
- ¿Es reciente?

Si tienes dudas, acude a un Servicio Amigable o consulta con personal de salud. En este sitio cada contenido indica su fuente.$t$,
 'bi-search', 'Organización Mundial de la Salud', 'https://www.who.int/es', 5),

-- 1.3 Impacto del embarazo temprano
('impacto', 'Metas personales y proyecto de vida',
 'Un proyecto de vida es el plan que haces para lograr lo que quieres. Las decisiones sobre sexualidad forman parte de él.',
 $t$Pensar en tu proyecto de vida te ayuda a tomar decisiones conscientes:
- ¿Qué quieres estudiar? ¿En qué te gustaría trabajar?
- ¿Qué metas tienes para los próximos 5 años?
- ¿Qué apoyos y recursos necesitas para lograrlo?

Un embarazo no planeado en la adolescencia puede cambiar los tiempos de ese proyecto. Esto no significa que las metas se pierdan, pero sí que suele requerir más apoyo de la familia, la escuela y la comunidad.

Planear no es sólo evitar riesgos: es decidir con libertad cuándo y cómo quieres vivir cada etapa.$t$,
 'bi-signpost-split', 'CONAPO. Estrategia Nacional para la Prevención del Embarazo en Adolescentes', null, 1),

('impacto', 'Continuidad educativa',
 'Las adolescentes embarazadas y las madres y padres adolescentes tienen derecho a seguir estudiando.',
 $t$El derecho a la educación no se pierde por un embarazo. Ninguna escuela puede expulsar ni discriminar a una estudiante por estar embarazada.

Los datos muestran el reto: según el cálculo propio con microdatos del INEGI (natalidad 2022), sólo el 10.6 % de las madres adolescentes residentes en Villa Victoria contaba con preparatoria, frente al 24.9 % en el Estado de México.

Para continuar los estudios:
- Habla con orientación educativa o la dirección del plantel sobre opciones de horario y justificación de faltas médicas.
- Infórmate sobre becas para estudiantes de educación media superior.
- Apóyate en tu familia y en las redes comunitarias para el cuidado del bebé.$t$,
 'bi-mortarboard', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', 2),

('impacto', 'Desarrollo profesional',
 'Terminar el bachillerato y continuar con estudios técnicos o superiores amplía las oportunidades de empleo e ingreso.',
 $t$La escolaridad influye en las oportunidades laborales. En Villa Victoria, el 67.7 % de la población ocupada recibía ingresos de hasta dos salarios mínimos en 2020 (CONAPO).

Un embarazo temprano puede retrasar la formación profesional, sobre todo cuando no hay redes de apoyo. Por eso es importante:
- Conocer la oferta de carreras técnicas del CECyTEM y otras opciones.
- Planear tiempos: cuándo estudiar, cuándo trabajar, cuándo formar una familia.
- Saber que, si ya eres mamá o papá, también puedes seguir formándote.$t$,
 'bi-briefcase', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', 3),

('impacto', 'Bienestar socioemocional',
 'Un embarazo no planeado puede generar estrés, miedo o tristeza. Pedir ayuda es una señal de fortaleza.',
 $t$Es normal sentir confusión o miedo ante un embarazo no planeado. Algunas recomendaciones:
- Habla con una persona adulta de confianza.
- Acude a un Servicio Amigable: ahí también hay orientación psicológica o canalización.
- Evita aislarte y cuida tu descanso y alimentación.

Si sientes que no puedes más o piensas en hacerte daño, llama a la Línea de la Vida (800 911 2000, gratuita, las 24 horas) o al 911.$t$,
 'bi-emoji-smile', 'Secretaría de Salud. Línea de la Vida', null, 4),

('impacto', 'Responsabilidad compartida',
 'La prevención y la crianza son responsabilidad de ambas personas, no sólo de las mujeres.',
 $t$La responsabilidad sexual y reproductiva es compartida:
- Ambas personas deciden sobre el uso de métodos anticonceptivos.
- Los hombres adolescentes también pueden acudir a Servicios Amigables y obtener condones.
- Si ocurre un embarazo, la responsabilidad de cuidado y manutención corresponde a ambos progenitores.

Según el cálculo propio con microdatos del INEGI 2022, el 83.3 % de las madres adolescentes de Villa Victoria vivía en unión libre al momento del registro. Hablar de corresponsabilidad ayuda a construir relaciones más justas.$t$,
 'bi-people', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', 5),

('impacto', 'Redes de apoyo',
 'Familia, escuela, servicios de salud y comunidad forman la red que puede acompañarte.',
 $t$Una red de apoyo son las personas e instituciones a las que puedes acudir:
- Familia y amistades de confianza.
- Orientación educativa y docentes del plantel.
- Servicios Amigables y unidades de salud (consulta el mapa de este sitio).
- Línea de la Vida: 800 911 2000 (salud mental y adicciones, 24 horas).
- Emergencias: 911.

Identificar tu red antes de necesitarla te ayudará a actuar con calma.$t$,
 'bi-diagram-2', 'Secretaría de Salud', null, 6),

-- 1.4 Información institucional
('institucional', 'IMSS-Bienestar y los servicios de salud en el Estado de México',
 'Qué es IMSS-Bienestar, su relación con los servicios de salud del Estado de México y qué se sabe sobre Villa Victoria.',
 $t$IMSS-Bienestar es el organismo público que brinda servicios de salud gratuitos a personas sin seguridad social.

- El 10 de octubre de 2023 la gobernadora del Estado de México firmó, junto con otras entidades, el convenio de Cobertura Universal Gratuita en Servicios de Salud con el gobierno federal.
- En julio de 2025 se informó públicamente la integración de 20 unidades médicas del Estado de México (8 hospitales y 12 centros de salud) a IMSS-Bienestar. En las fuentes consultadas no aparece el Hospital Municipal Guadalupe Victoria de Villa Victoria entre ellas.

Por lo anterior, este proyecto NO afirma qué institución opera actualmente cada unidad de Villa Victoria: los registros oficiales disponibles (2018–2020) las identifican como unidades de la Secretaría de Salud del Estado de México (claves CLUES "MCSSA"). Antes de acudir, confirma el servicio por teléfono o en el sitio de IMSS-Bienestar.

Importante: EducSex Villa Victoria es un proyecto escolar y NO tiene un convenio de colaboración formal con IMSS-Bienestar ni con otra institución de salud.$t$,
 'bi-building', 'IMSS-Bienestar (sitio oficial); notas públicas del Gobierno del Estado de México (2023 y 2025)', 'https://www.imssbienestar.gob.mx/', 1),

('institucional', 'Hospital Municipal Guadalupe Victoria (Villa Victoria)',
 'Hospital integral comunitario de la cabecera municipal con Servicio Amigable para adolescentes registrado en el directorio oficial.',
 $t$Datos de fuentes oficiales:
- Nombre en el Plan Maestro de Infraestructura (2020): Hospital Guadalupe Victoria Bicentenario, tipología Hospital Integral (Comunitario).
- CLUES: MCSSA008320.
- Domicilio (Directorio de Servicios Amigables 2018): Av. Lázaro Cárdenas 25, col. Centro, Villa Victoria, C.P. 50960.
- Teléfono publicado: 726 251 6324.
- Servicio Amigable: turno matutino, de lunes a viernes, con métodos anticonceptivos disponibles (condón masculino y femenino, parche, implante, hormonales orales e inyectables, DIU y anticoncepción de emergencia), según el directorio 2018.

Los horarios y servicios pueden haber cambiado: confirma por teléfono antes de acudir.$t$,
 'bi-hospital', 'Secretaría de Salud: Directorio de Servicios Amigables 2018 y Plan Maestro de Infraestructura Física en Salud (febrero 2020)', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf', 2),

('institucional', 'Líneas de ayuda',
 'Teléfonos gratuitos para emergencias y apoyo emocional.',
 $t$- Emergencias (policía, ambulancia, violencia): 911.
- Línea de la Vida (salud mental, crisis emocional y adicciones): 800 911 2000, gratuita, las 24 horas.

Si estás en peligro inmediato, llama al 911.$t$,
 'bi-telephone', 'Secretaría de Salud; Sistema Nacional de Atención de Llamadas de Emergencia 911', null, 3),

('institucional', 'Sobre este proyecto',
 'EducSex Villa Victoria es un proyecto escolar de estudiantes del CECyTEM con fines educativos.',
 $t$Este sitio fue desarrollado por estudiantes del Colegio de Estudios Científicos y Tecnológicos del Estado de México (CECyTEM) como proyecto académico.

- No sustituye la consulta médica ni la orientación profesional.
- El chat de orientación es un asistente automático basado en reglas (no utiliza inteligencia artificial) y no realiza diagnósticos.
- Las estadísticas provienen de fuentes oficiales citadas en cada gráfica.$t$,
 'bi-mortarboard', 'Equipo EducSex Villa Victoria', null, 4);

-- ---------------------------------------------------------------------
-- 2. Mitos y realidades
-- ---------------------------------------------------------------------
insert into public.mitos_realidades (afirmacion, es_mito, explicacion, fuente_nombre, fuente_url, orden) values
('La primera vez que tienes relaciones sexuales no te puedes embarazar.', true,
 'Falso. Un embarazo puede ocurrir desde la primera relación sexual con penetración sin protección, siempre que haya ovulación. No existe ninguna protección "por ser la primera vez".',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 1),
('El retiro o "terminar afuera" es un método anticonceptivo seguro.', true,
 'Falso. El coito interrumpido es uno de los métodos menos eficaces: el líquido preeyaculatorio puede contener espermatozoides y el retiro a tiempo no siempre ocurre. Tampoco protege contra infecciones de transmisión sexual.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 2),
('El condón, usado correctamente en cada relación, protege contra el embarazo y la mayoría de las infecciones de transmisión sexual.', false,
 'Realidad. El condón masculino o femenino es el único método que ofrece doble protección. Debe usarse desde el inicio hasta el final de cada relación y revisar su fecha de caducidad.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 3),
('Usar dos condones al mismo tiempo protege más.', true,
 'Falso. Usar dos condones (o un condón masculino y uno femenino juntos) aumenta la fricción y la probabilidad de que se rompan. Se usa uno solo, de forma correcta.',
 'Secretaría de Salud', null, 4),
('La pastilla de anticoncepción de emergencia es abortiva.', true,
 'Falso. La anticoncepción de emergencia actúa principalmente impidiendo o retrasando la ovulación; no interrumpe un embarazo ya establecido. Es un método de respaldo, no de uso habitual.',
 'Organización Mundial de la Salud. Anticoncepción de emergencia', 'https://www.who.int/es/news-room/fact-sheets/detail/emergency-contraception', 5),
('La anticoncepción de emergencia es más eficaz cuanto antes se tome después de una relación sin protección.', false,
 'Realidad. Su eficacia disminuye con el paso del tiempo. Puede tomarse en los días siguientes a la relación (según el tipo de pastilla), pero entre más pronto, mejor. No debe usarse como método habitual.',
 'Organización Mundial de la Salud. Anticoncepción de emergencia', 'https://www.who.int/es/news-room/fact-sheets/detail/emergency-contraception', 6),
('Orinar o lavarse después de la relación sexual evita el embarazo.', true,
 'Falso. Los espermatozoides llegan al útero en muy poco tiempo; orinar o hacer lavados vaginales no los elimina y los lavados pueden causar infecciones.',
 'Secretaría de Salud', null, 7),
('Las y los adolescentes tienen derecho a recibir orientación sobre salud sexual en los servicios públicos de salud.', false,
 'Realidad. La Ley General de los Derechos de Niñas, Niños y Adolescentes y la NOM-047-SSA2-2015 reconocen el derecho a recibir orientación y consejería en salud sexual y reproductiva de forma confidencial.',
 'LGDNNA, art. 50; NOM-047-SSA2-2015', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 8),
('El implante subdérmico y el DIU pueden ser usados por adolescentes.', false,
 'Realidad. Según los criterios médicos de la OMS, la edad por sí sola no es una razón para no usar métodos de larga duración. Son muy eficaces y reversibles. La elección debe hacerse con orientación de personal de salud.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 9),
('Hablar de sexualidad con las y los jóvenes hace que inicien su vida sexual antes.', true,
 'Falso. La evidencia internacional muestra que la educación integral en sexualidad no adelanta el inicio de las relaciones sexuales; ayuda a tomar decisiones más informadas y seguras.',
 'UNESCO. Orientaciones técnicas internacionales sobre educación en sexualidad', null, 10),
('Un embarazo en la adolescencia implica mayores riesgos para la salud de la madre y del bebé.', false,
 'Realidad. La OMS señala que las complicaciones del embarazo y el parto se encuentran entre las principales causas de muerte de adolescentes de 15 a 19 años en el mundo, y los bebés de madres adolescentes enfrentan mayores riesgos.',
 'Organización Mundial de la Salud. Embarazo en la adolescencia', 'https://www.who.int/es/news-room/fact-sheets/detail/adolescent-pregnancy', 11),
('Si aceptas tener relaciones por miedo a que tu pareja te deje, eso es consentimiento.', true,
 'Falso. El consentimiento debe ser libre. Si hay presión, chantaje, amenazas o miedo, no hay consentimiento real. Nadie tiene derecho a presionarte.',
 'NOM-046-SSA2-2005', null, 12),
('El consentimiento se puede retirar en cualquier momento, aunque antes se haya dicho que sí.', false,
 'Realidad. Una persona puede cambiar de opinión en cualquier momento y la otra debe detenerse. Aceptar una vez no obliga a aceptar siempre.',
 'NOM-046-SSA2-2005', null, 13),
('Una estudiante embarazada debe dejar la escuela.', true,
 'Falso. El embarazo no es motivo para abandonar ni ser expulsada de la escuela. El derecho a la educación está protegido por la Constitución y la LGDNNA.',
 'Ley General de los Derechos de Niñas, Niños y Adolescentes', 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LGDNNA.pdf', 14),
('Las pastillas anticonceptivas causan infertilidad permanente.', true,
 'Falso. Al suspender las pastillas, la fertilidad regresa. Ningún método hormonal temporal causa infertilidad permanente.',
 'Organización Mundial de la Salud', 'https://www.who.int/es/news-room/fact-sheets/detail/family-planning-contraception', 15),
('Durante la menstruación no existe ninguna posibilidad de embarazo.', true,
 'Falso. La probabilidad es menor, pero existe: los ciclos pueden ser irregulares y los espermatozoides pueden sobrevivir varios días en el cuerpo.',
 'Secretaría de Salud', null, 16);

-- ---------------------------------------------------------------------
-- 3. Centros de salud reales de Villa Victoria (CLUES oficiales)
--    precision_ubicacion = 'exacta'  -> punto del establecimiento (OpenStreetMap)
--    precision_ubicacion = 'localidad' -> coordenada de la localidad (INEGI);
--                                         el domicilio exacto no está publicado.
-- ---------------------------------------------------------------------
insert into public.centros_salud (nombre, clues, tipo, institucion, direccion, localidad, codigo_postal, telefono, horario, servicios, servicio_amigable, latitud, longitud, precision_ubicacion, fuente_nombre, fuente_url) values
('Hospital Municipal Guadalupe Victoria (Bicentenario)', 'MCSSA008320', 'Hospital Integral (Comunitario)',
 'Secretaría de Salud del Estado de México (según registros 2018–2020)',
 'Av. Lázaro Cárdenas 25, col. Centro', 'Villa Victoria (cabecera municipal)', '50960', '726 251 6324',
 'Servicio Amigable: turno matutino, lunes a viernes (directorio 2018). Confirmar horarios por teléfono.',
 'Hospital comunitario. Servicio Amigable para adolescentes con orientación y métodos anticonceptivos: condón masculino y femenino, parche, implante subdérmico, hormonal oral e inyectable, DIU, DIU medicado y anticoncepción de emergencia (directorio 2018).',
 true, 19.440889, -99.996017, 'exacta',
 'Secretaría de Salud: Directorio de Servicios Amigables 2018 (Edo. Méx.) y Plan Maestro de Infraestructura (feb. 2020); ubicación: OpenStreetMap',
 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf'),
('Centro de Salud San Marcos de la Loma', 'MCSSA008443', 'Centro de Salud Rural de 2 núcleos básicos',
 'Secretaría de Salud del Estado de México (según registros 2018–2020)',
 'Domicilio conocido, San Marcos de la Loma', 'San Marcos de la Loma', null, null,
 'Servicio Amigable: turno matutino, lunes a viernes (directorio 2018).',
 'Consulta de primer nivel. Servicio Amigable para adolescentes con orientación y métodos anticonceptivos (condón, parche, implante, hormonales, DIU y anticoncepción de emergencia, según directorio 2018).',
 true, 19.501261, -99.959225, 'localidad',
 'Secretaría de Salud: Directorio de Servicios Amigables 2018 y PMI (feb. 2020); coordenadas de la localidad: INEGI',
 'https://www.gob.mx/cms/uploads/attachment/file/461463/Edo._M_xico.pdf'),
('Centro de Salud Casas Coloradas', 'MCSSA008332', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Casas Coloradas (domicilio no publicado en la fuente)', 'Casas Coloradas', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.472296, -100.054965, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Los Cedros', 'MCSSA008344', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Los Cedros (domicilio no publicado en la fuente)', 'Los Cedros', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.502275, -99.985624, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Dolores Vaquerías', 'MCSSA008356', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Dolores Vaquerías (domicilio no publicado en la fuente)', 'Dolores Vaquerías', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.413123, -100.047426, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud El Hospital', 'MCSSA008361', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad El Hospital (San Antonio el Hospital) (domicilio no publicado en la fuente)', 'El Hospital (San Antonio el Hospital)', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.422762, -99.901259, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas de la localidad Ejido el Hospital: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Luis la Manzana', 'MCSSA008385', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Luis la Manzana (domicilio no publicado en la fuente)', 'San Luis la Manzana', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.335201, -99.938150, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Palizada', 'MCSSA008390', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Palizada (domicilio no publicado en la fuente)', 'Palizada', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.504648, -100.101545, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Agustín Canohillas', 'MCSSA008414', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Agustín Canohillas Segunda Sección (domicilio no publicado en la fuente)', 'San Agustín Canohillas Segunda Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.360613, -100.017438, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Diego Suchitepec', 'MCSSA008426', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Diego Suchitepec (domicilio no publicado en la fuente)', 'San Diego Suchitepec', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.527318, -100.027559, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Luis el Alto', 'MCSSA008431', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Luis el Alto (domicilio no publicado en la fuente)', 'San Luis el Alto', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.301470, -99.923917, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Santiago del Monte', 'MCSSA008455', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Santiago del Monte (domicilio no publicado en la fuente)', 'Santiago del Monte', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.400384, -99.945487, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Sitio Ejido', 'MCSSA008460', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Sitio Ejido (Lomas de Guadalupe) (domicilio no publicado en la fuente)', 'Sitio Ejido', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.456431, -99.902706, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Turcio', 'MCSSA008472', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Turcio Segunda Sección (domicilio no publicado en la fuente)', 'Turcio Segunda Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.366422, -99.960743, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud Centro del Cerrillo', 'MCSSA008496', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad Centro del Cerrillo (domicilio no publicado en la fuente)', 'Centro del Cerrillo', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.543931, -99.967437, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Agustín Altamirano', 'MCSSA008501', 'Centro de Salud Rural de 2 núcleos básicos', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Agustín Altamirano Primera Sección (domicilio no publicado en la fuente)', 'San Agustín Altamirano Primera Sección', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.379237, -99.973023, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf'),
('Centro de Salud San Antonio del Rincón', 'MCSSA008513', 'Centro de Salud Rural de 1 núcleo básico', 'Secretaría de Salud del Estado de México (según PMI 2020)',
 'Localidad San Antonio del Rincón (domicilio no publicado en la fuente)', 'San Antonio del Rincón', null, null, null,
 'Atención médica de primer nivel. Servicios específicos no verificados: confirmar en la unidad.', false,
 19.548132, -100.000869, 'localidad', 'Secretaría de Salud. Plan Maestro de Infraestructura Física en Salud (feb. 2020); coordenadas: INEGI', 'https://www.gob.mx/cms/uploads/attachment/file/545479/mex.pdf');

-- ---------------------------------------------------------------------
-- 4. Estadísticas (fuentes oficiales)
-- ---------------------------------------------------------------------
-- Fuentes:
--  F1 = INEGI. Estadísticas de natalidad 2022, conjunto de datos abiertos. Cálculo propio por
--       residencia habitual de la madre; nacimientos registrados en 2022.
--  F2 = INEGI. Estadística de Nacimientos Registrados (ENR) 2025. Reporte de resultados 38/26 (25/09/2026).
--  F3 = INEGI. Estadística de Nacimientos Registrados (ENR) 2024. Reporte de resultados.
--  F4 = CONAPO. Índice de marginación por municipio 2020.
--  F5 = IGECEM. Boletín de Estadísticas Vitales 2023 (datos de 2022).
--  F6 = Data México (Secretaría de Economía) con datos del Censo 2020 (INEGI) y CONEVAL 2020.
insert into public.estadisticas (grupo, indicador, etiqueta, ambito, territorio, anio, valor, unidad, fuente_nombre, fuente_url, nota, orden) values
-- Porcentaje de nacimientos de madres adolescentes (comparación territorial)
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 17.90, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '436 de 2,436 nacimientos registrados en 2022 cuya madre residía en Villa Victoria (3 de madres menores de 15 años y 433 de 15 a 19 años).', 1),
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Estado de México', 'estatal', 'Estado de México', 2022, 14.91, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '32,856 de 220,353 nacimientos registrados de madres residentes en el Estado de México.', 2),
('pct_madres_adolescentes', 'Porcentaje de nacimientos registrados de madres menores de 20 años', 'Nacional', 'nacional', 'México', 2022, 14.11, '% de nacimientos',
 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/',
 '266,957 de 1,891,388 nacimientos registrados en 2022.', 3),

-- Nacimientos en Villa Victoria por edad de la madre (2022)
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', 'Menos de 15', 'municipal', 'Villa Victoria', 2022, 3, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '15 a 19', 'municipal', 'Villa Victoria', 2022, 433, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '20 a 24', 'municipal', 'Villa Victoria', 2022, 733, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '25 a 29', 'municipal', 'Villa Victoria', 2022, 620, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '30 a 34', 'municipal', 'Villa Victoria', 2022, 432, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '35 a 39', 'municipal', 'Villa Victoria', 2022, 163, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', '40 y más', 'municipal', 'Villa Victoria', 2022, 45, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('vv_edad_madre', 'Nacimientos registrados por edad de la madre — Villa Victoria', 'No especificada', 'municipal', 'Villa Victoria', 2022, 7, 'nacimientos', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),

-- Escolaridad de las madres adolescentes (variable socioeconómica)
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Primaria o menos', 'municipal', 'Villa Victoria', 2022, 32.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Secundaria', 'municipal', 'Villa Victoria', 2022, 56.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Preparatoria', 'municipal', 'Villa Victoria', 2022, 10.6, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Profesional', 'municipal', 'Villa Victoria', 2022, 0.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Primaria o menos', 'estatal', 'Estado de México', 2022, 18.6, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Secundaria', 'estatal', 'Estado de México', 2022, 54.5, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Preparatoria', 'estatal', 'Estado de México', 2022, 24.9, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('escolaridad_madres_adol', 'Escolaridad de madres adolescentes (menores de 20 años)', 'Profesional', 'estatal', 'Estado de México', 2022, 0.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),

-- Situación conyugal de las madres adolescentes
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'municipal', 'Villa Victoria', 2022, 83.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 1),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'municipal', 'Villa Victoria', 2022, 15.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'municipal', 'Villa Victoria', 2022, 0.7, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'estatal', 'Estado de México', 2022, 70.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 4),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'estatal', 'Estado de México', 2022, 22.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 5),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'estatal', 'Estado de México', 2022, 3.3, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 6),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Unión libre', 'nacional', 'México', 2022, 63.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 7),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Soltera', 'nacional', 'México', 2022, 20.7, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 8),
('conyugal_madres_adol', 'Situación conyugal de madres adolescentes al registrar el nacimiento', 'Casada', 'nacional', 'México', 2022, 4.4, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 9),

-- Madres adolescentes con segundo hijo o más
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 15.1, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', '66 de 436 nacimientos de madres adolescentes.', 1),
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Estado de México', 'estatal', 'Estado de México', 2022, 15.8, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 2),
('segundo_hijo_adol', 'Madres adolescentes cuyo registro corresponde a su segundo parto o posterior', 'Nacional', 'nacional', 'México', 2022, 16.2, '% de madres adolescentes', 'INEGI. Estadísticas de natalidad 2022, datos abiertos (cálculo propio)', 'https://www.inegi.org.mx/programas/natalidad/', null, 3),

-- Tasa de nacimientos de madres de 10 a 17 años por entidad (2025)
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Chiapas', 'estatal', 'Chiapas', 2025, 18.5, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad con la tasa más alta.', 1),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Oaxaca', 'estatal', 'Oaxaca', 2025, 12.5, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 2),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Puebla', 'estatal', 'Puebla', 2025, 12.2, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 3),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Nacional', 'nacional', 'México', 2025, 9.6, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 4),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Estado de México', 'estatal', 'Estado de México', 2025, 8.1, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad de registro. 9,833 nacimientos de madres de 10 a 17 años.', 5),
('tasa_10_17_entidades', 'Tasa de nacimientos registrados de madres de 10 a 17 años por cada mil mujeres de esa edad', 'Ciudad de México', 'estatal', 'Ciudad de México', 2025, 4.2, 'por cada mil', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Entidad con la tasa más baja.', 6),

-- Evolución 2024–2025 (madres de 10 a 17 años)
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Estado de México 2024', 'estatal', 'Estado de México', 2024, 11002, 'nacimientos', 'INEGI. ENR 2024, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2025/enr/enr2024_RR.pdf', 'Tasa: 9.1 por cada mil mujeres de 10 a 17 años.', 1),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Estado de México 2025', 'estatal', 'Estado de México', 2025, 9833, 'nacimientos', 'INEGI. ENR 2025, tabla 4 del anexo', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Tasa: 8.1 por cada mil mujeres de 10 a 17 años. 557 de madres de 10 a 14 años.', 2),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Nacional 2024', 'nacional', 'México', 2024, 89527, 'nacimientos', 'INEGI. ENR 2024', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2025/enr/enr2024_RR.pdf', 'Tasa: 10.1 por cada mil.', 3),
('evolucion_10_17', 'Nacimientos registrados de madres de 10 a 17 años', 'Nacional 2025', 'nacional', 'México', 2025, 85357, 'nacimientos', 'INEGI. ENR 2025', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Tasa: 9.6 por cada mil. 5,876 de madres de 10 a 14 años.', 4),

-- Distribución nacional por edad de la madre (2025)
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', 'Menor de 15', 'nacional', 'México', 2025, 0.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 1),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '15 a 19', 'nacional', 'México', 2025, 11.8, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 2),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '20 a 24', 'nacional', 'México', 2025, 22.3, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 3),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '25 a 29', 'nacional', 'México', 2025, 21.9, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 4),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '30 a 34', 'nacional', 'México', 2025, 17.0, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 5),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '35 a 39', 'nacional', 'México', 2025, 8.8, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 6),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', '40 a 49', 'nacional', 'México', 2025, 2.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', 'Suma de 40 a 44 (2.2 %) y 45 a 49 (0.2 %).', 7),
('nacional_edad_madre', 'Nacimientos registrados según edad de la madre — Nacional', 'No especificada', 'nacional', 'México', 2025, 15.4, '% de nacimientos', 'INEGI. ENR 2025, gráfica 10', 'https://www.inegi.org.mx/contenidos/saladeprensa/boletines/2026/enr/ENR2025_RR.pdf', null, 8),

-- Tasa bruta de natalidad (2022)
('tasa_natalidad', 'Tasa bruta de natalidad (nacimientos por cada mil habitantes)', 'Villa Victoria', 'municipal', 'Villa Victoria', 2022, 22.0, 'por cada mil habitantes', 'IGECEM. Boletín de Estadísticas Vitales 2023 (datos 2022)', 'https://igecem.edomex.gob.mx/sites/igecem.edomex.gob.mx/files/files/ArchivosPDF/Productos-Estadisticos/Indole-Demografica/BOLETIN-ESTADISTICAS-VITALES/Bolet%C3%ADn%20de%20Estadisticas%20Vitales%202023.pdf', 'Entre las cinco tasas más altas del estado. 2,380 nacimientos registrados en el municipio.', 1),
('tasa_natalidad', 'Tasa bruta de natalidad (nacimientos por cada mil habitantes)', 'Estado de México', 'estatal', 'Estado de México', 2022, 12.8, 'por cada mil habitantes', 'IGECEM. Boletín de Estadísticas Vitales 2023 (datos 2022)', 'https://igecem.edomex.gob.mx/sites/igecem.edomex.gob.mx/files/files/ArchivosPDF/Productos-Estadisticos/Indole-Demografica/BOLETIN-ESTADISTICAS-VITALES/Bolet%C3%ADn%20de%20Estadisticas%20Vitales%202023.pdf', '217,862 nacimientos registrados en la entidad.', 2),

-- Variables socioeconómicas y geográficas de Villa Victoria
('vv_socioeconomico', 'Población total', 'Población', 'municipal', 'Villa Victoria', 2020, 108196, 'habitantes', 'INEGI. Censo de Población y Vivienda 2020 (vía CONAPO / Data México)', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', '55,057 mujeres y 53,139 hombres.', 1),
('vv_socioeconomico', 'Índice de marginación (grado ALTO; lugar 2 de 125 municipios del estado)', 'Índice de marginación', 'municipal', 'Villa Victoria', 2020, 50.42, 'índice (grado Alto)', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', 'Lugar 395 en el contexto nacional.', 2),
('vv_socioeconomico', 'Población que vive en localidades de menos de 5,000 habitantes', 'Población rural', 'municipal', 'Villa Victoria', 2020, 100, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 3),
('vv_socioeconomico', 'Población de 15 años o más sin educación básica', 'Sin educación básica', 'municipal', 'Villa Victoria', 2020, 55.25, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 4),
('vv_socioeconomico', 'Población de 15 años o más analfabeta', 'Analfabetismo', 'municipal', 'Villa Victoria', 2020, 11.06, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 5),
('vv_socioeconomico', 'Población ocupada con ingresos de hasta 2 salarios mínimos', 'Ingresos bajos', 'municipal', 'Villa Victoria', 2020, 67.73, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 6),
('vv_socioeconomico', 'Viviendas particulares con hacinamiento', 'Hacinamiento', 'municipal', 'Villa Victoria', 2020, 34.58, '%', 'CONAPO. Índice de marginación por municipio 2020', 'https://www.gob.mx/conapo/documentos/indices-de-marginacion-2020-284372', null, 7),
('vv_socioeconomico', 'Población en pobreza extrema', 'Pobreza extrema', 'municipal', 'Villa Victoria', 2020, 23.7, '%', 'Data México con datos de CONEVAL 2020', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', 'Población en pobreza moderada: 48.2 %.', 8),
('vv_socioeconomico', 'Población de 3 años o más que habla alguna lengua indígena', 'Lengua indígena', 'municipal', 'Villa Victoria', 2020, 2.01, '%', 'INEGI. Censo 2020 (vía Data México)', 'https://www.economia.gob.mx/datamexico/es/profile/geo/villa-victoria', 'Principalmente mazahua (2,017 personas).', 9);

-- ---------------------------------------------------------------------
-- 5. Cuestionarios, preguntas y opciones
-- ---------------------------------------------------------------------
insert into public.cuestionarios (titulo, descripcion, tema) values
('Prevención del embarazo adolescente', 'Comprueba lo que sabes sobre métodos anticonceptivos, doble protección y anticoncepción de emergencia.', 'Prevención'),
('Derechos sexuales y consentimiento', 'Evalúa tus conocimientos sobre derechos sexuales y reproductivos, consentimiento y acceso a servicios de salud.', 'Derechos'),
('Proyecto de vida, impacto y redes de apoyo', 'Reflexiona sobre el impacto del embarazo temprano, la continuidad educativa y las redes de apoyo en Villa Victoria.', 'Impacto');

-- Función auxiliar temporal para cargar preguntas con sus opciones
create or replace function pg_temp.agregar_pregunta(p_cuest bigint, p_orden int, p_enunciado text, p_explicacion text,
                                                    p_opciones text[], p_correcta int)
returns void language plpgsql as $$
declare v_id bigint; i int;
begin
  insert into public.preguntas (cuestionario_id, enunciado, explicacion, orden)
  values (p_cuest, p_enunciado, p_explicacion, p_orden) returning id into v_id;
  for i in 1 .. array_length(p_opciones, 1) loop
    insert into public.opciones_respuesta (pregunta_id, texto, es_correcta, orden)
    values (v_id, p_opciones[i], i = p_correcta, i);
  end loop;
end $$;

-- Cuestionario 1: Prevención
select pg_temp.agregar_pregunta(1, 1, '¿Cuál es el único método que protege al mismo tiempo contra el embarazo y la mayoría de las infecciones de transmisión sexual?',
  'El condón (masculino o femenino) es el único método con doble protección. Por eso se recomienda usarlo siempre, incluso junto con otro método.',
  array['Las pastillas anticonceptivas', 'El condón', 'El implante subdérmico', 'El retiro o coito interrumpido'], 2);
select pg_temp.agregar_pregunta(1, 2, '¿Es posible un embarazo en la primera relación sexual sin protección?',
  'Sí. El embarazo puede ocurrir desde la primera relación con penetración si hay ovulación. No hay protección por ser "la primera vez".',
  array['No, nunca', 'Sólo si la mujer es mayor de 18 años', 'Sí, puede ocurrir', 'Sólo si hay menstruación'], 3);
select pg_temp.agregar_pregunta(1, 3, '¿Cómo actúa principalmente la anticoncepción de emergencia?',
  'Actúa sobre todo impidiendo o retrasando la ovulación. No interrumpe un embarazo ya establecido y es más eficaz cuanto antes se tome.',
  array['Interrumpe un embarazo ya establecido', 'Impide o retrasa la ovulación', 'Protege contra el VIH', 'Funciona como método de uso diario'], 2);
select pg_temp.agregar_pregunta(1, 4, '¿Qué ocurre si se usan dos condones al mismo tiempo?',
  'Aumenta la fricción y el riesgo de ruptura. Lo correcto es usar un solo condón, bien colocado, desde el inicio hasta el final.',
  array['Protegen el doble', 'Aumenta el riesgo de que se rompan', 'Es la recomendación médica', 'No hay ninguna diferencia'], 2);
select pg_temp.agregar_pregunta(1, 5, '¿Qué es la "doble protección"?',
  'Es usar condón junto con otro método anticonceptivo (por ejemplo implante o pastillas) para reducir al mínimo el riesgo de embarazo y de ITS.',
  array['Usar condón más otro método anticonceptivo', 'Usar dos condones', 'Tomar dos pastillas de emergencia', 'Orinar después de la relación'], 1);
select pg_temp.agregar_pregunta(1, 6, '¿Dónde pueden las y los adolescentes de Villa Victoria obtener orientación y métodos anticonceptivos gratuitos?',
  'En los Servicios Amigables de la Secretaría de Salud. El directorio oficial 2018 los ubica en el Hospital Municipal Guadalupe Victoria y en el Centro de Salud San Marcos de la Loma.',
  array['Sólo en farmacias privadas', 'En los Servicios Amigables de las unidades de salud públicas', 'Sólo con permiso escrito de un juez', 'En ningún lugar'], 2);

-- Cuestionario 2: Derechos y consentimiento
select pg_temp.agregar_pregunta(2, 1, '¿Cuál de las siguientes situaciones SÍ es consentimiento?',
  'El consentimiento debe ser libre, informado y entusiasta. Si hay presión, miedo o alcohol, no hay consentimiento válido.',
  array['Aceptar por miedo a que la pareja se enoje', 'Un "sí" libre y claro de ambas personas', 'No decir nada', 'Aceptar después de beber alcohol en exceso'], 2);
select pg_temp.agregar_pregunta(2, 2, '¿Se puede retirar el consentimiento después de haber dicho que sí?',
  'Sí. El consentimiento es reversible: cualquier persona puede cambiar de opinión en cualquier momento y la otra debe detenerse.',
  array['No, una vez que se acepta ya no se puede cambiar', 'Sí, en cualquier momento', 'Sólo si hay un testigo', 'Sólo si la pareja está de acuerdo'], 2);
select pg_temp.agregar_pregunta(2, 3, '¿Qué ley mexicana obliga a las autoridades a prevenir el embarazo de niñas y adolescentes y a brindar orientación sobre salud sexual?',
  'La Ley General de los Derechos de Niñas, Niños y Adolescentes (artículo 50) incluye estas obligaciones.',
  array['Ley Federal del Trabajo', 'Ley General de los Derechos de Niñas, Niños y Adolescentes', 'Código de Comercio', 'Ley de Tránsito'], 2);
select pg_temp.agregar_pregunta(2, 4, '¿Qué Norma Oficial Mexicana regula la atención a la salud de personas de 10 a 19 años?',
  'La NOM-047-SSA2-2015 establece los criterios de atención integral a la salud del grupo de 10 a 19 años.',
  array['NOM-047-SSA2-2015', 'NOM-001-SEDE-2012', 'NOM-035-STPS-2018', 'NOM-051-SCFI-2010'], 1);
select pg_temp.agregar_pregunta(2, 5, 'Una estudiante queda embarazada. Según sus derechos, ¿qué debe pasar con sus estudios?',
  'Tiene derecho a continuar sus estudios sin discriminación. Ninguna escuela puede expulsarla por estar embarazada.',
  array['Debe dejar la escuela', 'Puede continuar estudiando sin discriminación', 'Sólo puede estudiar en línea', 'Necesita permiso del municipio'], 2);
select pg_temp.agregar_pregunta(2, 6, 'Si alguien sufre violencia sexual, ¿qué derecho le garantiza la NOM-046-SSA2-2005?',
  'Atención médica y psicológica inmediata, anticoncepción de emergencia y profilaxis de ITS, además de orientación sobre sus derechos.',
  array['Ninguno, debe esperar una cita', 'Atención médica urgente y anticoncepción de emergencia', 'Sólo atención si presenta una denuncia', 'Atención sólo con un tutor presente'], 2);

-- Cuestionario 3: Impacto, proyecto de vida y redes de apoyo
select pg_temp.agregar_pregunta(3, 1, 'Según el cálculo con microdatos del INEGI (2022), ¿qué porcentaje de los nacimientos de madres residentes en Villa Victoria fue de madres menores de 20 años?',
  'Fue 17.9 % (436 de 2,436), por arriba del promedio estatal (14.9 %) y nacional (14.1 %).',
  array['5.2 %', '17.9 %', '45.0 %', '1.0 %'], 2);
select pg_temp.agregar_pregunta(3, 2, '¿Qué grado de marginación tiene Villa Victoria según CONAPO (2020)?',
  'Grado Alto; ocupa el lugar 2 de los 125 municipios del Estado de México. La marginación es una de las variables socioeconómicas asociadas al embarazo adolescente.',
  array['Muy bajo', 'Bajo', 'Medio', 'Alto'], 4);
select pg_temp.agregar_pregunta(3, 3, '¿Qué es un proyecto de vida?',
  'Es el plan personal con metas (estudio, trabajo, familia) y los pasos para lograrlas. Ayuda a tomar decisiones conscientes sobre la sexualidad.',
  array['Un trámite escolar obligatorio', 'El plan personal de metas y los pasos para lograrlas', 'Un documento del registro civil', 'Una materia optativa'], 2);
select pg_temp.agregar_pregunta(3, 4, '¿Qué número puedes llamar las 24 horas, gratis, si atraviesas una crisis emocional?',
  'La Línea de la Vida, 800 911 2000, atiende las 24 horas temas de salud mental y adicciones. En emergencias, llama al 911.',
  array['800 911 2000 (Línea de la Vida)', '01 800 000 0000', '070', '123'], 1);
select pg_temp.agregar_pregunta(3, 5, '¿Quién es responsable de la prevención del embarazo y de la crianza?',
  'La responsabilidad es compartida entre ambas personas. Los hombres adolescentes también pueden acudir a Servicios Amigables.',
  array['Sólo la mujer', 'Sólo la familia de la mujer', 'Ambas personas de forma compartida', 'Sólo la escuela'], 3);
select pg_temp.agregar_pregunta(3, 6, '¿Cuál de estos elementos forma parte de una red de apoyo?',
  'Una red de apoyo incluye familia y amistades de confianza, la escuela (orientación educativa), servicios de salud y líneas de ayuda.',
  array['Orientación educativa del plantel', 'Desconocidos en redes sociales', 'Anuncios publicitarios', 'Ninguno'], 1);

-- ---------------------------------------------------------------------
-- 6. Base de conocimiento del chat de orientación (asistente por reglas)
--    Las palabras clave se comparan sin acentos y en minúsculas.
-- ---------------------------------------------------------------------
insert into public.chat_respuestas (categoria, palabras_clave, respuesta, requiere_profesional, prioridad) values
('crisis_emocional', array['suicid','matarme','quitarme la vida','no quiero vivir','hacerme dano','cortarme','me quiero morir','ya no puedo mas'],
 'Lo que sientes es importante y no tienes que enfrentarlo a solas. Por favor, comunícate AHORA con la Línea de la Vida: 800 911 2000 (gratuita, las 24 horas). Si estás en peligro inmediato, llama al 911 o pide a una persona adulta de confianza que te acompañe a urgencias del hospital más cercano.',
 true, 100),
('violencia_abuso', array['abuso','abusaron','violacion','violaron','me obligo','me obligaron','me forzo','me toco sin','acoso','me golpea','violencia','me amenaza'],
 'Lamento mucho lo que estás viviendo. Nada de esto es tu culpa. Si estás en peligro, llama al 911. Si ocurrió una agresión sexual, acude cuanto antes a una unidad de salud: la NOM-046 te garantiza atención médica urgente, anticoncepción de emergencia y prevención de infecciones. También puedes hablar con orientación educativa o una persona adulta de confianza.',
 true, 90),
('sintomas_medicos', array['me duele','dolor','sangrado','sangro','flujo','comezon','ardor','fiebre','llaga','sintoma','granos'],
 'No puedo dar diagnósticos médicos. Esos síntomas deben revisarse con personal de salud. Acude a un Servicio Amigable o a la unidad de salud más cercana; la consulta es confidencial. Si el dolor o sangrado es intenso, ve a urgencias o llama al 911.',
 true, 80),
('posible_embarazo', array['embarazada','embarazo','retraso','no me baja','atraso','prueba de embarazo','voy a ser mama','voy a ser papa','estoy esperando'],
 'Si crees que podría haber un embarazo, lo más importante es confirmarlo y recibir orientación sin juicios. Puedes hacer una prueba de embarazo (se recomienda a partir del primer día de retraso) y acudir a un Servicio Amigable o centro de salud, donde te orientarán sobre tus opciones y tu salud. Hablar con una persona adulta de confianza también puede ayudarte. Tienes derecho a seguir estudiando.',
 true, 70),
('anticoncepcion_emergencia', array['pastilla del dia siguiente','emergencia','se rompio el condon','se rompio','sin proteccion','sin condon','no nos cuidamos'],
 'La anticoncepción de emergencia puede usarse después de una relación sin protección o si el condón se rompió. Es más eficaz cuanto antes se tome. Actúa impidiendo o retrasando la ovulación; no es abortiva. En los Servicios Amigables te la pueden proporcionar sin costo. Recuerda que no protege contra infecciones de transmisión sexual.',
 true, 60),
('its_vih', array['its','ets','vih','sida','infeccion','herpes','papiloma','vph','sifilis','gonorrea','clamidia'],
 'Las infecciones de transmisión sexual (ITS) se previenen usando condón en cada relación. Muchas no presentan síntomas, por eso es importante hacerse pruebas si hubo riesgo. En las unidades de salud públicas puedes recibir orientación y pruebas de forma confidencial.',
 false, 50),
('consentimiento', array['consentimiento','presion','presiona','no quiero','obligar','insiste','chantaje'],
 'Nadie tiene derecho a presionarte. El consentimiento debe ser libre, informado y lo puedes retirar en cualquier momento. Si alguien te chantajea o insiste después de un "no", eso no es amor ni respeto. Habla con alguien de confianza; si te sientes en peligro, llama al 911.',
 false, 45),
('anticonceptivos', array['anticonceptivo','metodo','metodos','pastilla','pastillas','implante','diu','inyeccion','parche','cuidarme','cuidarnos'],
 'Existen varios métodos anticonceptivos seguros: condón (masculino y femenino), pastillas, inyecciones, parche, implante subdérmico y DIU. Los de larga duración (implante y DIU) son muy eficaces y pueden usarse en la adolescencia. La mejor opción es la "doble protección": condón + otro método. En un Servicio Amigable te ayudan a elegir, gratis y de forma confidencial.',
 false, 40),
('condon', array['condon','condones','preservativo'],
 'El condón es el único método que protege contra el embarazo y la mayoría de las ITS. Revisa la fecha de caducidad, ábrelo con los dedos (no con los dientes), colócalo desde el inicio y usa uno solo. Puedes obtener condones gratis en los Servicios Amigables y centros de salud.',
 false, 35),
('centros_salud', array['donde','centro de salud','clinica','hospital','servicio amigable','doctor','doctora','medico','consulta','atender'],
 'En Villa Victoria, el directorio oficial registra Servicio Amigable para adolescentes en el Hospital Municipal Guadalupe Victoria (Av. Lázaro Cárdenas 25, Centro; tel. 726 251 6324) y en el Centro de Salud San Marcos de la Loma. Hay además centros de salud rurales en varias localidades. Consulta el mapa "Centros de salud" de este sitio para ver cómo llegar.',
 false, 30),
('derechos', array['derecho','derechos','ley','confidencial','me pueden negar','necesito permiso','mis papas tienen que'],
 'Tienes derecho a recibir información y orientación sobre salud sexual y reproductiva de forma confidencial y sin discriminación (Ley General de los Derechos de Niñas, Niños y Adolescentes y NOM-047-SSA2-2015). Revisa la sección "Derechos" de este sitio para conocerlos todos.',
 false, 25),
('escuela_proyecto', array['escuela','estudiar','estudios','dejar la escuela','proyecto de vida','beca','carrera','trabajo'],
 'Un embarazo no te quita el derecho a estudiar. Habla con orientación educativa de tu plantel sobre opciones y becas. Pensar en tu proyecto de vida te ayuda a decidir cuándo y cómo quieres vivir cada etapa. Revisa la sección "Impacto" para más información.',
 false, 20),
('familia', array['papas','padres','mama','papa','familia','contarle','decirle'],
 'Hablar con tu familia puede dar miedo, pero suele ser un apoyo importante. Elige un momento tranquilo, piensa qué quieres decir y, si lo necesitas, pide a otra persona adulta de confianza (docente, orientador u orientadora) que te acompañe.',
 false, 15),
('primera_vez', array['primera vez','virgen','virginidad','estoy listo','estoy lista','cuando empezar'],
 'No hay una edad "correcta": la decisión de iniciar tu vida sexual es tuya y debe ser libre, sin presiones. Pregúntate si es lo que realmente quieres, si confías en la otra persona y si cuentan con protección (condón). Esperar también es una decisión válida.',
 false, 12),
('menstruacion', array['menstruacion','regla','periodo','ciclo','ovulacion','dias fertiles'],
 'El ciclo menstrual puede ser irregular, sobre todo en la adolescencia. Calcular "días seguros" no es un método confiable para evitar un embarazo. Si tienes dudas sobre tu ciclo o dolores fuertes, consulta en una unidad de salud.',
 false, 10),
('pareja', array['novio','novia','pareja','celos','celoso','celosa','revisa mi celular'],
 'Una relación sana se basa en respeto, confianza y libertad. Los celos excesivos, revisar tu celular o controlar con quién hablas son señales de violencia. Si te sientes incómodo o incómoda, habla con alguien de confianza.',
 false, 8),
('privacidad', array['anonimo','anonima','guardan','privacidad','me van a ver','datos'],
 'Este chat no te pide tu nombre y no guarda el texto de tus mensajes: sólo se registra, de forma anónima, el tema general de la consulta para fines estadísticos. Evita escribir datos personales como tu nombre, dirección o teléfono.',
 false, 5),
('saludo', array['hola','buenas','buen dia','buenos dias','buenas tardes','buenas noches','que tal','hey'],
 '¡Hola! Soy el asistente de orientación de EducSex Villa Victoria. Puedes preguntarme sobre métodos anticonceptivos, prevención del embarazo, consentimiento, derechos o dónde recibir atención. No necesitas dar tu nombre.',
 false, 1),
('despedida', array['gracias','adios','bye','hasta luego','nos vemos'],
 '¡Gracias por escribir! Recuerda que puedes acudir a un Servicio Amigable cuando lo necesites. En emergencias: 911. Línea de la Vida: 800 911 2000.',
 false, 0);

-- Fin de seed.sql
