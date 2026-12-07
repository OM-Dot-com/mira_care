-- Types
create type user_role as enum ('family', 'companion', 'admin');
create type booking_status as enum
  ('requested','confirmed','assigned','in_progress','completed','cancelled');

-- Tables
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  role user_role not null default 'family',
  full_name text,
  phone text,
  created_at timestamptz not null default now()
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.profiles(id),
  companion_id uuid references public.profiles(id),
  service text not null,
  start_time timestamptz not null,
  end_time timestamptz not null,
  status booking_status not null default 'requested',
  created_at timestamptz not null default now(),
  check (end_time > start_time)
);

-- Row Level Security
alter table public.profiles enable row level security;
alter table public.bookings enable row level security;

create policy "read own profile" on public.profiles
  for select to authenticated using (auth.uid() = id);

create policy "update own profile" on public.profiles
  for update to authenticated using (auth.uid() = id);

create policy "read own bookings" on public.bookings
  for select to authenticated
  using (auth.uid() = family_id or auth.uid() = companion_id);

create policy "create own bookings" on public.bookings
  for insert to authenticated with check (auth.uid() = family_id);

-- Grants (auto-grant is off, so these are required)
grant usage on schema public to authenticated;

grant select on public.profiles to authenticated;
-- users may edit only these columns, never role
grant update (full_name, phone) on public.profiles to authenticated;

grant select on public.bookings to authenticated;
-- users may set only these columns; status and companion are set by admins
grant insert (family_id, service, start_time, end_time)
  on public.bookings to authenticated;

-- Auto-create a profile at sign-up (always as 'family')
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, role)
  values (new.id, 'family');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();