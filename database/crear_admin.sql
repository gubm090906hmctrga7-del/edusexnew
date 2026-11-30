-- Convierte en ADMINISTRADOR a un usuario ya registrado.
-- 1) Regístrate primero en el sitio (registro.html) con tu correo.
-- 2) Cambia el correo de abajo y ejecuta este script en Supabase > SQL Editor.
update public.perfiles
set rol_id = (select id from public.roles where nombre = 'admin')
where id = (select id from auth.users where email = 'CORREO-DEL-ADMIN@ejemplo.com');

-- Verificación
select p.alias, u.email, r.nombre as rol
from public.perfiles p join auth.users u on u.id = p.id join public.roles r on r.id = p.rol_id
order by r.id, p.created_at;
