-- Doulapp — migración 0009: imágenes en publicaciones (S3-11)
--
-- Requiere 0002, 0004 y 0006 aplicadas. Idempotente.
--   * Crea el bucket `post-media` en Storage: hasta 5 MB por archivo, solo
--     JPG o PNG.
--   * Lectura para usuarias autenticadas; escritura y borrado solo dentro de
--     la carpeta de la propietaria (`{auth.uid()}/...`).
--   * Expone `media` en la vista `post_feed` ordenado por posición para que
--     el feed y el detalle muestren las imágenes adjuntas.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'post-media',
  'post-media',
  true,
  5242880,
  array['image/jpeg', 'image/png']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "post-media: usuarias autenticadas leen" on storage.objects;
create policy "post-media: usuarias autenticadas leen"
  on storage.objects for select to authenticated
  using (bucket_id = 'post-media');

drop policy if exists "post-media: cada quien sube a su carpeta" on storage.objects;
create policy "post-media: cada quien sube a su carpeta"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'post-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "post-media: cada quien actualiza lo suyo" on storage.objects;
create policy "post-media: cada quien actualiza lo suyo"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'post-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'post-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "post-media: cada quien borra lo suyo" on storage.objects;
create policy "post-media: cada quien borra lo suyo"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'post-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Actualiza `post_feed` conservando `my_reaction` (0006) y agregando `media`.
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
    where r.post_id = p.id and r.user_id = auth.uid()) as my_reaction,
  coalesce(
    (select jsonb_agg(
              jsonb_build_object(
                'id', ma.id,
                'storage_key', ma.storage_key,
                'mime_type', ma.mime_type,
                'size_bytes', ma.size_bytes,
                'position', pm.position,
                'caption', pm.caption
              )
              order by pm.position, ma.created_at)
       from public.post_media pm
       join public.media_assets ma on ma.id = pm.media_id
      where pm.post_id = p.id),
    '[]'::jsonb
  ) as media
from public.posts p
left join public.profiles pr on pr.id = p.author_id;

grant select on public.post_feed to authenticated;
