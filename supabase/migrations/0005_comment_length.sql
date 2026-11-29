-- Doulapp — migración 0005: largo de los comentarios (S3-03)
--
-- Requiere 0004 aplicada. La app no deja enviar un comentario vacío ni de más
-- de 1000 caracteres; esta restricción pone el mismo límite en la base, para
-- que nada que entre por otro camino quede fuera de lo que la app sabe
-- mostrar.
--
-- Se puede ejecutar varias veces: comprueba antes si la restricción existe.

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'comments_body_length') then
    alter table public.comments
      add constraint comments_body_length
      check (char_length(btrim(body)) between 1 and 1000);
  end if;
end;
$$;
