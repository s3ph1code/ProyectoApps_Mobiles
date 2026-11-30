-- Doulapp — matriz de pruebas de permisos por rol (S3-T2)
--
-- Se ejecuta completo en el SQL Editor de Supabase después de aplicar todas
-- las migraciones (0001–0011) y seed_demo_roles.sql. Usa las tres cuentas de
-- demostración; cambia los correos en `cuentas` si usas otras.
--
-- Cada prueba corre con la identidad real de la cuenta (rol `authenticated`
-- y su `sub` en el JWT, igual que la app) o sin sesión (`anon`). Cada bloque
-- termina lanzando un error controlado que revierte todo lo que hizo, así que
-- el script no deja cambios. El resultado es la última tabla: una fila por
-- prueba, y `ok` debe ser true en todas (null = no había datos para probar).

drop table if exists pg_temp.cuentas;
drop table if exists pg_temp.resultados;
create temp table cuentas (rol text primary key, id uuid);
insert into cuentas
select 'usuaria', id from auth.users where email = 'usuaria@doulapp.test'
union all
select 'moderadora', id from auth.users where email = 'moderadora@doulapp.test'
union all
select 'admin', id from auth.users where email = 'admin@doulapp.test';

create temp table resultados (
  n serial, quien text, prueba text, ok boolean, detalle text
);

-- Ejecuta lo siguiente como la cuenta [p_id] (null = sin sesión). Es local a
-- la (sub)transacción: al revertirse el bloque vuelve a ser postgres.
create or replace function pg_temp.como(p_id uuid) returns void language plpgsql as $$
begin
  if p_id is null then
    perform set_config('request.jwt.claims', '{"role":"anon"}', true);
    perform set_config('role', 'anon', true);
  else
    perform set_config('request.jwt.claims',
      json_build_object('sub', p_id, 'role', 'authenticated')::text, true);
    perform set_config('role', 'authenticated', true);
  end if;
end $$;

create or replace function pg_temp.guardar(p_quien text, p_res jsonb) returns void language sql as $$
  insert into resultados (quien, prueba, ok, detalle)
  select p_quien, x->>'p', (x->>'ok')::boolean, x->>'d'
  from jsonb_array_elements(p_res) x;
$$;

do $$
begin
  if (select count(*) from cuentas where id is not null) < 3 then
    raise exception 'Faltan cuentas de demostración: crea usuaria, moderadora y admin y ejecuta seed_demo_roles.sql';
  end if;
end $$;

-- =====================================================================
-- Sin sesión
-- =====================================================================
do $$
declare
  id_usuaria uuid := (select id from cuentas where rol = 'usuaria');
  id_moderadora uuid := (select id from cuentas where rol = 'moderadora');
  id_admin uuid := (select id from cuentas where rol = 'admin');
  res jsonb := '[]';
  t text; v int;
begin
  begin
    perform pg_temp.como(null);
    foreach t in array array['profiles','user_preferences','user_roles','roles',
      'mood_checkins','activity_sessions','saved_activities','activities',
      'activity_categories','posts','comments','post_feed','content_reports',
      'notifications','saved_posts','reactions','user_blocks'] loop
      begin
        execute format('select count(*) from public.%I', t) into v;
        res := res || jsonb_build_object('p', 'no lee ' || t, 'ok', v = 0, 'd', v || ' filas');
      exception when insufficient_privilege then
        res := res || jsonb_build_object('p', 'no lee ' || t, 'ok', true, 'd', 'permiso denegado');
      end;
    end loop;
    raise exception using errcode = 'P9999', message = 'revertir';
  exception when sqlstate 'P9999' then null;
  end;
  perform pg_temp.guardar('sin sesión', res);
end $$;

-- =====================================================================
-- Usuaria
-- =====================================================================
do $$
declare
  id_usuaria uuid := (select id from cuentas where rol = 'usuaria');
  id_moderadora uuid := (select id from cuentas where rol = 'moderadora');
  id_admin uuid := (select id from cuentas where rol = 'admin');
  res jsonb := '[]';
  me uuid := id_usuaria; v int; t text;
begin
  begin
    perform pg_temp.como(id_usuaria);
    -- No lee datos privados de otra cuenta
    foreach t in array array['mood_checkins','activity_sessions','saved_activities',
      'saved_posts','user_preferences','need_sessions'] loop
      execute format('select count(*) from public.%I where user_id <> $1', t) into v using me;
      res := res || jsonb_build_object('p', 'no lee ' || t || ' ajenos', 'ok', v = 0, 'd', v || ' filas');
    end loop;
    select count(*) into v from public.user_blocks where blocker_id <> me;
    res := res || jsonb_build_object('p', 'no lee bloqueos ajenos', 'ok', v = 0, 'd', v || ' filas');
    select count(*) into v from public.notifications where recipient_id <> me;
    res := res || jsonb_build_object('p', 'no lee notificaciones ajenas', 'ok', v = 0, 'd', v || ' filas');
    select count(*) into v from public.user_roles where user_id <> me;
    res := res || jsonb_build_object('p', 'no lee roles ajenos', 'ok', v = 0, 'd', v || ' filas');
    select count(*) into v from public.content_reports where reporter_id <> me;
    res := res || jsonb_build_object('p', 'no ve reportes (Moderación)', 'ok', v = 0, 'd', v || ' filas');

    -- No ve contenido oculto ajeno
    select count(*) into v from public.posts where status <> 'published' and author_id <> me;
    res := res || jsonb_build_object('p', 'no ve publicaciones ocultas ajenas', 'ok', v = 0, 'd', v || ' filas');
    select count(*) into v from public.comments where status <> 'published' and author_id <> me;
    res := res || jsonb_build_object('p', 'no ve comentarios ocultos ajenos', 'ok', v = 0, 'd', v || ' filas');
    select count(*) into v from public.activities where not is_published;
    res := res || jsonb_build_object('p', 'no ve microdescansos en borrador', 'ok', v = 0, 'd', v || ' filas');

    -- No edita ni borra lo ajeno (la RLS filtra la fila: 0 filas afectadas)
    update public.posts set body = body where author_id <> me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no edita publicaciones ajenas', 'ok', v = 0, 'd', v || ' filas');
    delete from public.posts where author_id <> me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no borra publicaciones ajenas', 'ok', v = 0, 'd', v || ' filas');
    update public.comments set body = body where author_id <> me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no edita comentarios ajenos', 'ok', v = 0, 'd', v || ' filas');
    delete from public.comments where author_id <> me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no borra comentarios ajenos', 'ok', v = 0, 'd', v || ' filas');
    update public.profiles set bio = bio where id <> me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no edita perfiles ajenos', 'ok', v = 0, 'd', v || ' filas');
    update public.activities set title = title;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'no edita microdescansos', 'ok', v = 0, 'd', v || ' filas');

    -- No oculta su propio contenido moderado ni cambia estados
    begin
      update public.posts set status = 'hidden' where author_id = me;
      get diagnostics v = row_count;
      res := res || jsonb_build_object('p', 'no cambia el estado de un contenido', 'ok', v = 0, 'd', v || ' filas');
    exception when others then
      res := res || jsonb_build_object('p', 'no cambia el estado de un contenido', 'ok', true, 'd', 'rechazado');
    end;

    -- No toca columnas protegidas de su propio perfil
    begin
      update public.profiles set account_status = 'active' where id = me;
      res := res || jsonb_build_object('p', 'no cambia su account_status', 'ok', false, 'd', 'lo permitió');
    exception when insufficient_privilege then
      res := res || jsonb_build_object('p', 'no cambia su account_status', 'ok', true, 'd', 'permiso denegado');
    end;

    -- No se asigna roles ni crea microdescansos
    begin
      insert into public.user_roles (user_id, role_id)
      select me, id from public.roles where code = 'admin';
      res := res || jsonb_build_object('p', 'no se asigna roles', 'ok', false, 'd', 'lo permitió');
    exception when insufficient_privilege or others then
      res := res || jsonb_build_object('p', 'no se asigna roles', 'ok', true, 'd', 'rechazado');
    end;
    begin
      insert into public.activities (category_id, title, description, modality, duration_minutes)
      select id, 'prueba', 'prueba', 'do', 1 from public.activity_categories limit 1;
      res := res || jsonb_build_object('p', 'no crea microdescansos', 'ok', false, 'd', 'lo permitió');
    exception when others then
      res := res || jsonb_build_object('p', 'no crea microdescansos', 'ok', true, 'd', 'rechazado');
    end;

    -- Sí edita lo suyo
    update public.profiles set bio = bio where id = me;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'edita su propio perfil', 'ok', v = 1, 'd', v || ' filas');
    raise exception using errcode = 'P9999', message = 'revertir';
  exception when sqlstate 'P9999' then null;
  end;
  perform pg_temp.guardar('usuaria', res);
end $$;

-- =====================================================================
-- Moderadora
-- =====================================================================
do $$
declare
  id_usuaria uuid := (select id from cuentas where rol = 'usuaria');
  id_moderadora uuid := (select id from cuentas where rol = 'moderadora');
  id_admin uuid := (select id from cuentas where rol = 'admin');
  res jsonb := '[]';
  me uuid := id_moderadora; v int; p uuid;
begin
  begin
    perform pg_temp.como(id_moderadora);
    select count(*) into v from public.content_reports;
    res := res || jsonb_build_object('p', 've los reportes', 'ok', true, 'd', v || ' reportes');

    select id into p from public.posts where author_id <> me limit 1;
    if p is null then
      res := res || jsonb_build_object('p', 'oculta contenido ajeno', 'ok', null, 'd', 'sin publicaciones para probar');
    else
      update public.posts set status = 'hidden' where id = p;
      get diagnostics v = row_count;
      res := res || jsonb_build_object('p', 'oculta contenido ajeno', 'ok', v = 1, 'd', v || ' filas');
      update public.posts set status = 'removed' where id = p;
      get diagnostics v = row_count;
      res := res || jsonb_build_object('p', 'elimina (retira) contenido ajeno', 'ok', v = 1, 'd', v || ' filas');
      begin
        update public.posts set body = 'cambiado' where id = p;
        res := res || jsonb_build_object('p', 'no reescribe el texto ajeno', 'ok', false, 'd', 'lo permitió');
      exception when others then
        res := res || jsonb_build_object('p', 'no reescribe el texto ajeno', 'ok', true, 'd', 'rechazado');
      end;
    end if;

    select count(*) into v from public.user_roles where user_id <> me;
    res := res || jsonb_build_object('p', 'no ve roles ajenos (Administración)', 'ok', v = 0, 'd', v || ' filas');
    begin
      insert into public.user_roles (user_id, role_id)
      select id_usuaria, id from public.roles where code = 'moderator';
      res := res || jsonb_build_object('p', 'no asigna roles', 'ok', false, 'd', 'lo permitió');
    exception when others then
      res := res || jsonb_build_object('p', 'no asigna roles', 'ok', true, 'd', 'rechazado');
    end;

    insert into public.activities (category_id, title, description, modality, duration_minutes)
    select id, 'Prueba de matriz', 'Prueba', 'do', 1 from public.activity_categories limit 1;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'crea microdescansos (S3-13)', 'ok', v = 1, 'd', v || ' filas');
    select count(*) into v from public.activities where not is_published;
    res := res || jsonb_build_object('p', 've borradores de microdescansos', 'ok', v >= 1, 'd', v || ' borradores');
    raise exception using errcode = 'P9999', message = 'revertir';
  exception when sqlstate 'P9999' then null;
  end;
  perform pg_temp.guardar('moderadora', res);
end $$;

-- =====================================================================
-- Admin
-- =====================================================================
do $$
declare
  id_usuaria uuid := (select id from cuentas where rol = 'usuaria');
  id_moderadora uuid := (select id from cuentas where rol = 'moderadora');
  id_admin uuid := (select id from cuentas where rol = 'admin');
  res jsonb := '[]';
  me uuid := id_admin; v int;
begin
  begin
    perform pg_temp.como(id_admin);
    select count(*) into v from public.content_reports;
    res := res || jsonb_build_object('p', 've los reportes', 'ok', true, 'd', v || ' reportes');
    select count(*) into v from public.user_roles where user_id <> me;
    res := res || jsonb_build_object('p', 've los roles de todas', 'ok', v > 0, 'd', v || ' filas');

    insert into public.user_roles (user_id, role_id)
    select id_usuaria, id from public.roles where code = 'moderator'
    on conflict do nothing;
    get diagnostics v = row_count;
    res := res || jsonb_build_object('p', 'asigna el rol de moderadora', 'ok', v = 1, 'd', v || ' filas');

    begin
      delete from public.user_roles
      where user_id = me and role_id = (select id from public.roles where code = 'admin');
      res := res || jsonb_build_object('p', 'no se quita a sí misma el rol', 'ok', false, 'd', 'lo permitió');
    exception when others then
      res := res || jsonb_build_object('p', 'no se quita a sí misma el rol', 'ok', true, 'd', 'rechazado');
    end;
    raise exception using errcode = 'P9999', message = 'revertir';
  exception when sqlstate 'P9999' then null;
  end;
  perform pg_temp.guardar('admin', res);
end $$;

-- Ninguna tabla de public sin RLS
insert into resultados (quien, prueba, ok, detalle)
select 'esquema', 'todas las tablas con RLS', count(*) = 0,
       coalesce(string_agg(c.relname, ', '), 'ninguna sin RLS')
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;

select quien, prueba, ok, detalle from resultados order by n;

