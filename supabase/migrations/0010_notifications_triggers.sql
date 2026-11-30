-- Doulapp — migración 0010: triggers de notificaciones in-app (S3-12)
--
-- Requiere 0001 y 0004 aplicadas. Idempotente.
--   * Inserta avisos en `public.notifications` al comentar, responder o
--     reaccionar a una publicación (tipos `comment`, `reply` y `reaction`).
--   * Respeta `user_preferences.allow_notifications` (S2-02): si la
--     destinataria desactivó las notificaciones, no se genera el aviso.
--   * Nunca notifica sobre acciones propias ni de cuentas bloqueadas por la
--     destinataria.

create or replace function public.should_notify(p_recipient uuid, p_actor uuid)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select p_recipient is not null
     and p_recipient is distinct from p_actor
     and coalesce(
       (select up.allow_notifications
          from public.user_preferences up
         where up.user_id = p_recipient),
       true
     )
     and not exists (
       select 1
         from public.user_blocks b
        where b.blocker_id = p_recipient
          and b.blocked_id = p_actor
     );
$$;

create or replace function public.notify_on_comment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_post_author   uuid;
  v_parent_author uuid;
  v_actor_name    text;
  v_snippet       text;
begin
  if new.status <> 'published' then
    return new;
  end if;

  select p.author_id
    into v_post_author
    from public.posts p
   where p.id = new.post_id;

  select coalesce(nullif(btrim(pr.display_name), ''), 'Alguien de la comunidad')
    into v_actor_name
    from public.profiles pr
   where pr.id = new.author_id;

  v_actor_name := coalesce(v_actor_name, 'Alguien de la comunidad');
  v_snippet := left(btrim(new.body), 300);

  if new.parent_comment_id is not null then
    select c.author_id
      into v_parent_author
      from public.comments c
     where c.id = new.parent_comment_id;

    if public.should_notify(v_parent_author, new.author_id) then
      insert into public.notifications (
        recipient_id,
        actor_id,
        notification_type,
        post_id,
        comment_id,
        title,
        body
      ) values (
        v_parent_author,
        new.author_id,
        'reply',
        new.post_id,
        new.id,
        left(v_actor_name || ' respondió a tu comentario', 120),
        v_snippet
      );
    end if;
  end if;

  -- Evita duplicar el aviso si la autora de la publicación también es la del
  -- comentario al que se respondió.
  if v_post_author is distinct from v_parent_author
     and public.should_notify(v_post_author, new.author_id) then
    insert into public.notifications (
      recipient_id,
      actor_id,
      notification_type,
      post_id,
      comment_id,
      title,
      body
    ) values (
      v_post_author,
      new.author_id,
      'comment',
      new.post_id,
      new.id,
      left(v_actor_name || ' comentó tu publicación', 120),
      v_snippet
    );
  end if;

  return new;
end;
$$;

create or replace function public.notify_on_reaction()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_post_author uuid;
  v_actor_name  text;
  v_body        text;
begin
  select p.author_id
    into v_post_author
    from public.posts p
   where p.id = new.post_id;

  if not public.should_notify(v_post_author, new.user_id) then
    return new;
  end if;

  select coalesce(nullif(btrim(pr.display_name), ''), 'Alguien de la comunidad')
    into v_actor_name
    from public.profiles pr
   where pr.id = new.user_id;

  v_actor_name := coalesce(v_actor_name, 'Alguien de la comunidad');
  v_body := case new.reaction_type
    when 'support' then 'Te envió apoyo en tu publicación.'
    when 'thanks'  then 'Te agradeció por tu publicación.'
    when 'same'    then 'Se sintió identificada con tu publicación.'
    else 'Reaccionó a tu publicación.'
  end;

  insert into public.notifications (
    recipient_id,
    actor_id,
    notification_type,
    post_id,
    title,
    body
  ) values (
    v_post_author,
    new.user_id,
    'reaction',
    new.post_id,
    left(v_actor_name || ' reaccionó a tu publicación', 120),
    v_body
  );

  return new;
end;
$$;

-- Las funciones de trigger no se exponen como RPC.
revoke execute on function public.should_notify(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.notify_on_comment()         from public, anon, authenticated;
revoke execute on function public.notify_on_reaction()        from public, anon, authenticated;

drop trigger if exists comments_notify on public.comments;
create trigger comments_notify
  after insert on public.comments
  for each row execute function public.notify_on_comment();

drop trigger if exists reactions_notify on public.reactions;
create trigger reactions_notify
  after insert on public.reactions
  for each row execute function public.notify_on_reaction();
