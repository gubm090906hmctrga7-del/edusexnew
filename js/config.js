/*
 * EducSex Villa Victoria — Configuración de conexión a Supabase
 *
 * 1. En Supabase abre: Project Settings > API (o "Connect").
 * 2. Copia la "Project URL" en SUPABASE_URL.
 * 3. Copia la clave pública "anon / publishable" en SUPABASE_ANON_KEY.
 *
 * La clave anon es PÚBLICA por diseño: la seguridad la garantizan las políticas
 * RLS definidas en database/schema.sql.
 * NUNCA coloques aquí la clave "service_role" / "secret" ni la contraseña de la base de datos.
 */
window.EDUCSEX_CONFIG = {
  SUPABASE_URL: 'https://pgvmqbwnnvoyragfcvrm.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_kpVxE7d2Gd0COQ2sChKF7w_znen4AIP'
};
