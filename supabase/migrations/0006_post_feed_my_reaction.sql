-- Doulapp — migración 0006: mi reacción en el feed (S3-04)
--
-- Requiere 0004 aplicada. Agrega `my_reaction` a la vista `post_feed`: la
-- reacción de quien consulta, o `null` si no reaccionó.
--
-- `reactions` solo deja leer las filas propias, y la vista mantiene
-- `security_invoker = true`, así que la subconsulta devuelve como máximo una
-- fila (la clave de `reactions` es `user_id` + `post_id`) y nunca expone las
-- reacciones de las demás. El total sigue saliendo de `post_reaction_count`,
-- que sí las cuenta todas.
--
-- Se puede ejecutar varias veces.

create or replace view public.post_feed
with (security_invoker = true)
as
select
  p.id,
  p.author_id,
  pr.display_name as author_name,
  pr.avatar_url   as author_avatar_url,
  p.post_type,
  p.body,
  p.visibility,
  p.status,
  p.created_at,
  p.updated_at,
  coalesce(
    (select jsonb_agg(
              jsonb_build_object('id', c.id, 'name', c.name, 'slug', c.slug)
              order by c.name)
       from public.post_categories pc
       join public.community_categories c on c.id = pc.category_id
      where pc.post_id = p.id),
    '[]'::jsonb
  ) as categories,
  coalesce(
    (select array_agg(pc.category_id)
       from public.post_categories pc
      where pc.post_id = p.id),
    '{}'::uuid[]
  ) as category_ids,
  public.post_reaction_count(p.id) as reaction_count,
  public.post_comment_count(p.id)  as comment_count,
  (select r.reaction_type
     from public.reactions r
    where r.post_id = p.id and r.user_id = auth.uid()) as my_reaction
from public.posts p
left join public.profiles pr on pr.id = p.author_id;

grant select on public.post_feed to authenticated;
