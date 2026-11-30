-- Doulapp — migración 0011: revisión de seguridad y permisos por rol (S3-T2)
--
-- Requiere 0001–0010 aplicadas. Idempotente: se puede ejecutar más de una vez.
--
-- Hallazgos de la revisión y lo que corrige esta migración:
--
--   1. Sin sesión no se lee ninguna tabla. Las políticas de 0001 sobre
--      profiles, user_preferences y user_roles no decían `to authenticated` y
--      quedaban evaluándose también para `anon` (no devolvían filas, pero
--      dependían de que auth.uid() fuera nulo). El catálogo `roles` era
--      legible sin sesión. Ahora todas son solo para `authenticated` y `anon`
--      pierde los privilegios sobre las tablas, vistas y secuencias de
--      `public` (registro, inicio de sesión y recuperación van por Supabase
--      Auth y no las necesitan).
--
--   2. Una usuaria podía cambiar columnas de su propio perfil que no le
--      corresponden: `account_status` (reactivarse estando suspendida),
--      `deleted_at` o `created_at`. La política de update es por fila, así
--      que se restringe por columna: solo display_name, avatar_url y bio.
--
--   3. Igual en user_preferences (solo las preferencias, no user_id ni
--      updated_at) y en notifications (solo marcarlas como leídas; el título
--      y el texto los escriben los triggers de 0010).
--
-- `updated_at` lo sigue poniendo el trigger touch_updated_at: los permisos
-- por columna solo se revisan sobre las columnas del UPDATE que envía el
-- cliente.

-- ---------------------------------------------------------------------
-- 1. Nada para quien no inició sesión
-- ---------------------------------------------------------------------

drop policy if exists "perfiles visibles segun preferencia" on public.profiles;
create policy "perfiles visibles segun preferencia"
  on public.profiles for select to authenticated
  using (deleted_at is null and public.profile_is_visible(id));

drop policy if exists "cada quien edita su perfil" on public.profiles;
create policy "cada quien edita su perfil"
  on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "cada quien lee sus preferencias" on public.user_preferences;
create policy "cada quien lee sus preferencias"
  on public.user_preferences for select to authenticated
  using (user_id = auth.uid());

drop policy if exists "cada quien edita sus preferencias" on public.user_preferences;
create policy "cada quien edita sus preferencias"
  on public.user_preferences for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "cada quien lee sus roles" on public.user_roles;
create policy "cada quien lee sus roles"
  on public.user_roles for select to authenticated
  using (user_id = auth.uid());

drop policy if exists "catalogo de roles es de solo lectura" on public.roles;
create policy "catalogo de roles es de solo lectura"
  on public.roles for select to authenticated
  using (true);

revoke all on all tables    in schema public from anon;
revoke all on all sequences in schema public from anon;
alter default privileges in schema public revoke all on tables    from anon;
alter default privileges in schema public revoke all on sequences from anon;

-- ---------------------------------------------------------------------
-- 2 y 3. Cada quien edita solo las columnas que le corresponden
-- ---------------------------------------------------------------------

revoke update on public.profiles from authenticated;
grant update (display_name, avatar_url, bio) on public.profiles to authenticated;

revoke update on public.user_preferences from authenticated;
grant update (profile_visibility, allow_notifications, wellbeing_reminders, language_code)
  on public.user_preferences to authenticated;

revoke update on public.notifications from authenticated;
grant update (is_read, read_at) on public.notifications to authenticated;

-- ---------------------------------------------------------------------
-- Comprobación: ninguna tabla de public queda sin RLS (debe devolver 0 filas)
-- ---------------------------------------------------------------------

select c.relname as tabla_sin_rls
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
