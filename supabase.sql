-- Cuentas Claras: pega todo esto en Supabase > SQL Editor > New query, y toca "Run".
-- Crea dos tablas y hace que cada persona solo pueda ver y cambiar sus propios datos.

create table if not exists public.items (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table if not exists public.receipt_images (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  data text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);

alter table public.items enable row level security;
alter table public.receipt_images enable row level security;

drop policy if exists "solo mis datos" on public.items;
create policy "solo mis datos" on public.items
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "solo mis fotos" on public.receipt_images;
create policy "solo mis fotos" on public.receipt_images
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke all on public.items, public.receipt_images from anon;
grant select, insert, update, delete on public.items, public.receipt_images to authenticated;
