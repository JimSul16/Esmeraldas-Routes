-- Esquema de Esmeraldas Explorer v1.1 en Supabase.
-- Ejecutar completo en el SQL Editor del proyecto (una sola vez).
-- Cada usuario solo puede leer y escribir sus propios datos (RLS).

-- 1. Perfiles ---------------------------------------------------------------
create table if not exists public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null check (char_length(nombre) between 2 and 40),
  numero_pasaporte text not null unique,
  creado timestamptz not null default now()
);

alter table public.perfiles enable row level security;

create policy "perfil propio: leer" on public.perfiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "perfil propio: actualizar" on public.perfiles
  for update to authenticated using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Al registrarse se crea el perfil con un numero de pasaporte tipo ESM-4F2A91.
create or replace function public.crear_perfil()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.perfiles (id, nombre, numero_pasaporte)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'nombre'), ''), 'Viajero'),
    'ESM-' || upper(substr(replace(new.id::text, '-', ''), 1, 6))
  );
  return new;
end;
$$;

drop trigger if exists al_registrarse on auth.users;
create trigger al_registrarse
  after insert on auth.users
  for each row execute function public.crear_perfil();

-- 2. Visitas ----------------------------------------------------------------
create table if not exists public.visitas (
  id uuid primary key default gen_random_uuid(),
  usuario_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  lugar_id text not null,
  fecha timestamptz not null,
  lat double precision not null,
  lng double precision not null,
  precision_m double precision not null,
  distancia_m double precision not null,
  modo_demo boolean not null default false,
  nota text check (char_length(nota) <= 200),
  foto_ruta text,
  -- Evita duplicados al sincronizar la misma visita dos veces.
  unique (usuario_id, lugar_id, fecha)
);

create index if not exists visitas_usuario on public.visitas (usuario_id);

alter table public.visitas enable row level security;

create policy "visitas propias: leer" on public.visitas
  for select to authenticated using ((select auth.uid()) = usuario_id);
create policy "visitas propias: crear" on public.visitas
  for insert to authenticated with check ((select auth.uid()) = usuario_id);
create policy "visitas propias: borrar" on public.visitas
  for delete to authenticated using ((select auth.uid()) = usuario_id);

-- 3. Fotos (Storage) --------------------------------------------------------
-- Bucket privado; cada usuario escribe en la carpeta <su uid>/.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos-visitas', 'fotos-visitas', false, 1048576, array['image/jpeg'])
on conflict (id) do nothing;

create policy "fotos propias: leer" on storage.objects
  for select to authenticated using (
    bucket_id = 'fotos-visitas'
    and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "fotos propias: subir" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'fotos-visitas'
    and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "fotos propias: borrar" on storage.objects
  for delete to authenticated using (
    bucket_id = 'fotos-visitas'
    and (storage.foldername(name))[1] = (select auth.uid())::text);

-- 4. Borrar mi cuenta -------------------------------------------------------
-- Borra al usuario que llama; perfiles y visitas caen en cascada.
-- Las fotos se borran desde la app antes de llamar a esta funcion.
create or replace function public.borrar_mi_cuenta()
returns void
language sql
security definer set search_path = ''
as $$
  delete from auth.users where id = (select auth.uid());
$$;

revoke execute on function public.borrar_mi_cuenta() from public, anon;
grant execute on function public.borrar_mi_cuenta() to authenticated;
