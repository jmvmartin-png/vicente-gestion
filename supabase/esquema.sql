-- Vicente Gestión · esquema de Supabase (proyecto vicente-gestion, región eu-west-3)
-- Aplicado con migraciones el 27/11/2026. Sin datos ni contraseñas.
create table public.autorizados (email text primary key, nombre text, creado timestamptz not null default now());
alter table public.autorizados enable row level security;
create policy "ver mi autorizacion" on public.autorizados for select to authenticated
  using (lower(email) = lower(coalesce(auth.jwt()->>'email','')));

create schema privado;
create function privado.es_autorizado() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.autorizados a where lower(a.email) = lower(coalesce(auth.jwt()->>'email','')));
$$;

-- Cada registro de la app, con la empresa a la que pertenece (acr, vis, aut)
create table public.registros (
  empresa text not null check (empresa in ('acr','vis','aut')),
  coleccion text not null, id text not null, datos jsonb not null,
  updated_at timestamptz not null default now(), updated_by uuid default auth.uid(),
  primary key (empresa, coleccion, id));
alter table public.registros enable row level security;
alter table public.registros replica identity full;
-- Políticas: solo usuarios de la tabla autorizados leen, crean, editan y borran
-- Auditoría: tabla public.auditoria con trigger privado.auditar_registro()
-- Tiempo real: publicación supabase_realtime sobre public.registros
