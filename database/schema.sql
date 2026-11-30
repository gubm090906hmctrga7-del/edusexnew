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
