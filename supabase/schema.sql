-- Clean It Wiki Operativa - Supabase schema
-- Ejecutar completo en Supabase SQL Editor antes de crear el primer usuario.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique,
  full_name text,
  role text not null default 'admin' check (role in ('super_admin', 'admin')),
  status text not null default 'pending' check (status in ('pending', 'approved', 'suspended')),
  approved boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.manual_sections (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  icon text,
  summary text,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.manual_steps (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.manual_sections(id) on delete cascade,
  title text not null,
  body text not null default '',
  bullets jsonb not null default '[]'::jsonb,
  warnings jsonb not null default '[]'::jsonb,
  checklist jsonb not null default '[]'::jsonb,
  sort_order integer not null default 0,
  is_critical boolean not null default false,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_manual_sections_sort on public.manual_sections(sort_order);
create index if not exists idx_manual_steps_section_sort on public.manual_steps(section_id, sort_order);

alter table public.profiles enable row level security;
alter table public.manual_sections enable row level security;
alter table public.manual_steps enable row level security;

-- Funciones auxiliares. SECURITY DEFINER evita recursión de RLS al consultar profiles.
create or replace function public.is_approved_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role in ('admin', 'super_admin')
      and (p.approved = true or p.status = 'approved')
  );
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'super_admin'
      and (p.approved = true or p.status = 'approved')
  );
$$;

grant execute on function public.is_approved_admin() to authenticated, anon;
grant execute on function public.is_super_admin() to authenticated, anon;

-- Crea perfil automáticamente. El primer usuario creado queda como super_admin aprobado.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  first_profile boolean;
begin
  select not exists (select 1 from public.profiles) into first_profile;

  insert into public.profiles (id, email, full_name, role, status, approved)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    case when first_profile then 'super_admin' else 'admin' end,
    case when first_profile then 'approved' else 'pending' end,
    first_profile
  )
  on conflict (id) do update set
    email = excluded.email,
    full_name = coalesce(public.profiles.full_name, excluded.full_name),
    updated_at = now();

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Mantiene status y approved alineados hacia adelante.
create or replace function public.normalize_profile_approval()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.role = 'super_admin' then
    new.status := 'approved';
    new.approved := true;
  elsif new.status = 'approved' and new.role = 'admin' then
    new.approved := true;
  elsif new.approved = true and new.role = 'admin' then
    new.status := 'approved';
  elsif new.status in ('pending', 'suspended') then
    new.approved := false;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists normalize_profile_approval_before_write on public.profiles;
create trigger normalize_profile_approval_before_write
  before insert or update on public.profiles
  for each row execute procedure public.normalize_profile_approval();

-- Limpiar políticas previas si se re-ejecuta el SQL.
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
drop policy if exists "profiles_update_super_admin" on public.profiles;
drop policy if exists "sections_read_public_or_admin" on public.manual_sections;
drop policy if exists "sections_insert_admin" on public.manual_sections;
drop policy if exists "sections_update_admin" on public.manual_sections;
drop policy if exists "sections_delete_admin" on public.manual_sections;
drop policy if exists "steps_read_public_or_admin" on public.manual_steps;
drop policy if exists "steps_insert_admin" on public.manual_steps;
drop policy if exists "steps_update_admin" on public.manual_steps;
drop policy if exists "steps_delete_admin" on public.manual_steps;

-- Profiles: cada usuario ve su perfil; admins aprobados ven perfiles; solo super_admin modifica aprobaciones.
create policy "profiles_select_own_or_admin"
on public.profiles
for select
using (id = auth.uid() or public.is_approved_admin());

create policy "profiles_update_super_admin"
on public.profiles
for update
using (public.is_super_admin())
with check (public.is_super_admin());

-- Manual: lectura pública de contenido publicado; admins aprobados ven y editan todo.
create policy "sections_read_public_or_admin"
on public.manual_sections
for select
using (is_published = true or public.is_approved_admin());

create policy "sections_insert_admin"
on public.manual_sections
for insert
to authenticated
with check (public.is_approved_admin());

create policy "sections_update_admin"
on public.manual_sections
for update
to authenticated
using (public.is_approved_admin())
with check (public.is_approved_admin());

create policy "sections_delete_admin"
on public.manual_sections
for delete
to authenticated
using (public.is_approved_admin());

create policy "steps_read_public_or_admin"
on public.manual_steps
for select
using (is_published = true or public.is_approved_admin());

create policy "steps_insert_admin"
on public.manual_steps
for insert
to authenticated
with check (public.is_approved_admin());

create policy "steps_update_admin"
on public.manual_steps
for update
to authenticated
using (public.is_approved_admin())
with check (public.is_approved_admin());

create policy "steps_delete_admin"
on public.manual_steps
for delete
to authenticated
using (public.is_approved_admin());

-- Si ejecutaste este SQL después de crear usuarios y nadie quedó como super_admin,
-- corré manualmente, reemplazando el email:
-- update public.profiles set role = 'super_admin', status = 'approved', approved = true where email = 'tu-email@empresa.com';

-- V2 - permisos explícitos para proyectos Supabase con grants restrictivos.
grant usage on schema public to anon, authenticated;
grant select on public.manual_sections to anon, authenticated;
grant select on public.manual_steps to anon, authenticated;
grant select on public.profiles to authenticated;
grant insert, update, delete on public.manual_sections to authenticated;
grant insert, update, delete on public.manual_steps to authenticated;
grant update on public.profiles to authenticated;
