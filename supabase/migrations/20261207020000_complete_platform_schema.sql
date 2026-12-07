-- Migration: 20261207020000_complete_platform_schema.sql
-- Description: Complete schema, security hardening, senior profiles, addresses,
--              companion availability, complaints, visit stages, review moderation,
--              and role-safe onboarding for Mitra Care.

-- ============================================================================
-- 1. PROFILE ENHANCEMENTS & SUSPENSION SUPPORT
-- ============================================================================
alter table public.profiles
  add column if not exists avatar_url text,
  add column if not exists is_suspended boolean not null default false,
  add column if not exists updated_at timestamptz not null default now();

-- Re-assert column-level update grants so users can never alter role or is_suspended
revoke update on public.profiles from authenticated;
grant update (full_name, phone, avatar_url) on public.profiles to authenticated;

-- Allow users to update their own non-privileged profile fields only when not suspended
drop policy if exists "update own profile" on public.profiles;
create policy "update own profile" on public.profiles
  for update to authenticated
  using (auth.uid() = id and not is_suspended)
  with check (auth.uid() = id);

-- Allow assigned companions to read the family profile for their active/assigned bookings
create policy "companions read assigned family profiles" on public.profiles
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.family_id = profiles.id
        and b.companion_id = auth.uid()
        and b.status in ('confirmed', 'assigned', 'in_progress', 'completed')
    )
  );

-- Update handle_new_user so registration can safely request 'family' or 'companion'
-- (NEVER 'admin'), and companions always start with verification_status = 'pending'.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
declare
  v_intended_role text;
  v_role public.user_role;
  v_full_name text;
  v_phone text;
begin
  v_intended_role := lower(coalesce(new.raw_user_meta_data ->> 'intended_role', 'family'));
  if v_intended_role = 'companion' then
    v_role := 'companion'::public.user_role;
  else
    v_role := 'family'::public.user_role;
  end if;

  v_full_name := nullif(trim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), '');
  v_phone := nullif(trim(coalesce(new.raw_user_meta_data ->> 'phone', '')), '');

  insert into public.profiles (id, role, full_name, phone)
  values (new.id, v_role, v_full_name, v_phone)
  on conflict (id) do nothing;

  if v_role = 'companion'::public.user_role then
    insert into public.companions (user_id, verification_status, available)
    values (new.id, 'pending', false)
    on conflict (user_id) do nothing;
  end if;

  return new;
end;
$$;

-- ============================================================================
-- 2. SENIOR PROFILES & SAVED ADDRESSES
-- ============================================================================
create table if not exists public.senior_profiles (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.profiles(id) on delete cascade,
  full_name text not null check (length(trim(full_name)) >= 2 and length(full_name) <= 120),
  age integer not null check (age >= 18 and age <= 120),
  phone text check (length(phone) <= 25),
  address text check (length(address) <= 300),
  special_preferences text check (length(special_preferences) <= 1000),
  emergency_contact_name text check (length(emergency_contact_name) <= 120),
  emergency_contact_phone text check (length(emergency_contact_phone) <= 25),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_senior_profiles_family_id
  on public.senior_profiles(family_id);

alter table public.senior_profiles enable row level security;
grant select, insert, update, delete on public.senior_profiles to authenticated;

create policy "family manage own senior profiles" on public.senior_profiles
  for all to authenticated
  using (auth.uid() = family_id or public.is_admin())
  with check (auth.uid() = family_id or public.is_admin());

create table if not exists public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  label text not null check (length(trim(label)) > 0 and length(label) <= 60),
  address_line text not null check (length(trim(address_line)) > 0 and length(address_line) <= 300),
  city text check (length(city) <= 100),
  pincode text check (length(pincode) <= 15),
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_addresses_user_id on public.addresses(user_id);

alter table public.addresses enable row level security;
grant select, insert, update, delete on public.addresses to authenticated;

create policy "users manage own addresses" on public.addresses
  for all to authenticated
  using (auth.uid() = user_id or public.is_admin())
  with check (auth.uid() = user_id or public.is_admin());

-- ============================================================================
-- 3. COMPANIONS HARDENING & AVAILABILITY SCHEDULE
-- ============================================================================
alter table public.companions
  add column if not exists experience_years integer not null default 0 check (experience_years >= 0 and experience_years <= 60),
  add column if not exists service_categories text[] not null default '{}',
  add column if not exists completed_visits_count integer not null default 0 check (completed_visits_count >= 0),
  add column if not exists photo_url text;

-- Prevent companions from self-approving verification_status or inflating ratings/counts
revoke insert, update on public.companions from authenticated;
grant insert (user_id, bio, skills, city, languages, available, experience_years, service_categories, photo_url)
  on public.companions to authenticated;
grant update (bio, skills, city, languages, available, experience_years, service_categories, photo_url)
  on public.companions to authenticated;

create or replace function public.guard_companion_privileged_fields()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    if tg_op = 'INSERT' then
      new.verification_status := 'pending';
      new.rating_avg := 0;
      new.rating_count := 0;
      new.completed_visits_count := 0;
    elsif tg_op = 'UPDATE' then
      new.verification_status := old.verification_status;
      new.rating_avg := old.rating_avg;
      new.rating_count := old.rating_count;
      new.completed_visits_count := old.completed_visits_count;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_companion_fields on public.companions;
create trigger trg_guard_companion_fields
  before insert or update on public.companions
  for each row execute function public.guard_companion_privileged_fields();

-- Prevent companions from self-approving their verification documents
revoke update on public.companion_documents from authenticated;
grant update (storage_path) on public.companion_documents to authenticated;

create table if not exists public.companion_availability (
  id uuid primary key default gen_random_uuid(),
  companion_id uuid not null references public.profiles(id) on delete cascade,
  day_of_week integer not null check (day_of_week between 0 and 6),
  start_time time not null,
  end_time time not null,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  check (end_time > start_time),
  unique (companion_id, day_of_week, start_time, end_time)
);

create index if not exists idx_companion_availability_companion
  on public.companion_availability(companion_id);

alter table public.companion_availability enable row level security;
grant select, insert, update, delete on public.companion_availability to authenticated;

create policy "read companion availability" on public.companion_availability
  for select to authenticated
  using (
    public.is_admin()
    or auth.uid() = companion_id
    or exists (
      select 1 from public.companions c
      where c.user_id = companion_availability.companion_id
        and c.verification_status = 'approved'
    )
  );

create policy "companions manage own availability" on public.companion_availability
  for insert to authenticated
  with check (auth.uid() = companion_id);

create policy "companions update own availability" on public.companion_availability
  for update to authenticated
  using (auth.uid() = companion_id)
  with check (auth.uid() = companion_id);

create policy "companions delete own availability" on public.companion_availability
  for delete to authenticated
  using (auth.uid() = companion_id);

-- ============================================================================
-- 4. BOOKINGS, VISIT STAGES, PAYMENTS & REVIEWS ENHANCEMENTS
-- ============================================================================
alter table public.bookings
  add column if not exists booking_code text unique,
  add column if not exists senior_name text check (length(senior_name) <= 120),
  add column if not exists senior_age integer check (senior_age is null or (senior_age >= 18 and senior_age <= 120)),
  add column if not exists senior_phone text check (length(senior_phone) <= 25),
  add column if not exists special_preferences text check (length(special_preferences) <= 1000),
  add column if not exists emergency_contact text check (length(emergency_contact) <= 150),
  add column if not exists visit_stage text check (visit_stage is null or visit_stage in ('accepted', 'on_the_way', 'arrived', 'visit_started', 'visit_completed')),
  add column if not exists rescheduled_at timestamptz;

create index if not exists idx_bookings_family_id on public.bookings(family_id);
create index if not exists idx_bookings_companion_id on public.bookings(companion_id);
create index if not exists idx_bookings_status on public.bookings(status);

-- Backfill booking_code for any existing rows
update public.bookings
set booking_code = 'MC-' || upper(substr(replace(id::text, '-', ''), 1, 8))
where booking_code is null;

alter table public.payments
  add column if not exists provider text not null default 'demo',
  add column if not exists order_id text,
  add column if not exists refund_status text not null default 'none' check (refund_status in ('none', 'requested', 'processed')),
  add column if not exists is_demo boolean not null default true;

alter table public.reviews
  add column if not exists is_hidden boolean not null default false;

-- ============================================================================
-- 5. COMPLAINTS TABLE
-- ============================================================================
create table if not exists public.complaints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  booking_id uuid references public.bookings(id) on delete set null,
  subject text not null check (length(trim(subject)) > 0 and length(subject) <= 150),
  description text not null check (length(trim(description)) > 0 and length(description) <= 2000),
  status text not null default 'open' check (status in ('open', 'in_review', 'resolved', 'dismissed')),
  admin_notes text check (length(admin_notes) <= 1000),
  resolved_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_complaints_user_id on public.complaints(user_id);
create index if not exists idx_complaints_status on public.complaints(status);

alter table public.complaints enable row level security;
grant select, insert on public.complaints to authenticated;

create policy "read own or admin complaints" on public.complaints
  for select to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "create own complaints" on public.complaints
  for insert to authenticated
  with check (auth.uid() = user_id);

-- ============================================================================
-- 6. UPDATED & NEW SECURE RPC FUNCTIONS
-- ============================================================================

-- Updated create_booking with optional senior citizen & companion selection params
drop function if exists public.create_booking(uuid, timestamptz, timestamptz, text, text);
create or replace function public.create_booking(
  p_service_id uuid,
  p_start_time timestamptz,
  p_end_time timestamptz,
  p_address text,
  p_notes text default null,
  p_senior_name text default null,
  p_senior_age integer default null,
  p_senior_phone text default null,
  p_special_preferences text default null,
  p_emergency_contact text default null,
  p_companion_id uuid default null
)
returns uuid
language plpgsql
security definer set search_path = ''
as $$
declare
  v_user_id uuid;
  v_suspended boolean;
  v_service_name text;
  v_price numeric(10, 2);
  v_hours numeric;
  v_total numeric(10, 2);
  v_booking_id uuid;
  v_booking_code text;
  v_initial_status public.booking_status;
  v_comp_verified public.companion_verification_status;
  v_comp_available boolean;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select is_suspended into v_suspended from public.profiles where id = v_user_id;
  if coalesce(v_suspended, false) then
    raise exception 'Your account is currently suspended. Contact support.';
  end if;

  if p_end_time <= p_start_time then
    raise exception 'End time must be after start time';
  end if;

  if p_start_time < (now() - interval '5 minutes') then
    raise exception 'Start time cannot be in the past';
  end if;

  if p_address is null or length(trim(p_address)) = 0 or length(p_address) > 300 then
    raise exception 'Valid address is required (max 300 characters)';
  end if;

  if p_notes is not null and length(p_notes) > 1000 then
    raise exception 'Notes cannot exceed 1000 characters';
  end if;

  if p_senior_age is not null and (p_senior_age < 18 or p_senior_age > 120) then
    raise exception 'Senior age must be between 18 and 120';
  end if;

  select name, price_per_hour into v_service_name, v_price
  from public.services
  where id = p_service_id and active = true;

  if v_service_name is null then
    raise exception 'Selected service is invalid or inactive';
  end if;

  v_initial_status := 'requested';
  if p_companion_id is not null then
    select verification_status, available into v_comp_verified, v_comp_available
    from public.companions
    where user_id = p_companion_id;

    if v_comp_verified is null or v_comp_verified <> 'approved' then
      raise exception 'Selected companion is not approved for bookings';
    end if;
    if not coalesce(v_comp_available, false) then
      raise exception 'Selected companion is currently unavailable';
    end if;
    v_initial_status := 'assigned';
  end if;

  v_hours := extract(epoch from (p_end_time - p_start_time)) / 3600.0;
  v_total := round((v_price * v_hours)::numeric, 2);
  v_booking_id := gen_random_uuid();
  v_booking_code := 'MC-' || upper(substr(replace(v_booking_id::text, '-', ''), 1, 8));

  insert into public.bookings (
    id,
    booking_code,
    family_id,
    companion_id,
    service_id,
    service,
    start_time,
    end_time,
    address,
    notes,
    senior_name,
    senior_age,
    senior_phone,
    special_preferences,
    emergency_contact,
    total_amount,
    status,
    payment_status
  ) values (
    v_booking_id,
    v_booking_code,
    v_user_id,
    p_companion_id,
    p_service_id,
    v_service_name,
    p_start_time,
    p_end_time,
    trim(p_address),
    nullif(trim(p_notes), ''),
    nullif(trim(p_senior_name), ''),
    p_senior_age,
    nullif(trim(p_senior_phone), ''),
    nullif(trim(p_special_preferences), ''),
    nullif(trim(p_emergency_contact), ''),
    v_total,
    v_initial_status,
    'unpaid'
  );

  insert into public.notifications (user_id, title, body)
  values (
    v_user_id,
    'Booking Received (' || v_booking_code || ')',
    'Your booking request for ' || v_service_name || ' has been created.'
  );

  if p_companion_id is not null then
    insert into public.notifications (user_id, title, body)
    values (
      p_companion_id,
      'New Booking Request (' || v_booking_code || ')',
      'A family requested you for a ' || v_service_name || ' visit. Please review and respond.'
    );
  end if;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_user_id, 'CREATE', 'bookings', v_booking_id::text);

  return v_booking_id;
end;
$$;

-- Family Reschedule Booking
create or replace function public.family_reschedule_booking(
  p_booking_id uuid,
  p_start_time timestamptz,
  p_end_time timestamptz
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_family_id uuid;
  v_companion_id uuid;
  v_service_id uuid;
  v_status public.booking_status;
  v_price numeric(10, 2);
  v_hours numeric;
  v_total numeric(10, 2);
begin
  v_family_id := auth.uid();
  if v_family_id is null then
    raise exception 'Authentication required';
  end if;

  if p_end_time <= p_start_time then
    raise exception 'End time must be after start time';
  end if;

  if p_start_time < (now() - interval '5 minutes') then
    raise exception 'Start time cannot be in the past';
  end if;

  select companion_id, service_id, status, total_amount
  into v_companion_id, v_service_id, v_status, v_total
  from public.bookings
  where id = p_booking_id and family_id = v_family_id;

  if v_status is null then
    raise exception 'Booking not found';
  end if;

  if v_status not in ('requested', 'confirmed', 'assigned') then
    raise exception 'Booking cannot be rescheduled at this stage';
  end if;

  if v_service_id is not null then
    select price_per_hour into v_price from public.services where id = v_service_id;
    if v_price is not null then
      v_hours := extract(epoch from (p_end_time - p_start_time)) / 3600.0;
      v_total := round((v_price * v_hours)::numeric, 2);
    end if;
  end if;

  update public.bookings
  set start_time = p_start_time,
      end_time = p_end_time,
      total_amount = v_total,
      rescheduled_at = now()
  where id = p_booking_id;

  if v_companion_id is not null then
    insert into public.notifications (user_id, title, body)
    values (
      v_companion_id,
      'Visit Rescheduled',
      'A family has rescheduled an upcoming visit assigned to you.'
    );
  end if;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_family_id, 'RESCHEDULE_BOOKING', 'bookings', p_booking_id::text);
end;
$$;

-- Allow family to cancel requested, confirmed, or assigned bookings before visit starts
create or replace function public.family_cancel_booking(
  p_booking_id uuid
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_family_id uuid;
  v_companion_id uuid;
  v_status public.booking_status;
begin
  v_family_id := auth.uid();
  if v_family_id is null then
    raise exception 'Authentication required';
  end if;

  select companion_id, status into v_companion_id, v_status
  from public.bookings
  where id = p_booking_id and family_id = v_family_id;

  if v_status is null then
    raise exception 'Booking not found';
  end if;

  if v_status not in ('requested', 'confirmed', 'assigned') then
    raise exception 'Booking cannot be cancelled at this stage';
  end if;

  update public.bookings
  set status = 'cancelled'
  where id = p_booking_id;

  if v_companion_id is not null then
    insert into public.notifications (user_id, title, body)
    values (
      v_companion_id,
      'Booking Cancelled',
      'A visit assigned to you has been cancelled by the family.'
    );
  end if;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_family_id, 'CANCEL_BOOKING', 'bookings', p_booking_id::text);
end;
$$;

-- Companion Accept / Reject Assigned Booking Request
create or replace function public.companion_respond_booking(
  p_booking_id uuid,
  p_accept boolean,
  p_reason text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_companion_id uuid;
  v_family_id uuid;
  v_status public.booking_status;
begin
  v_companion_id := auth.uid();
  if v_companion_id is null then
    raise exception 'Authentication required';
  end if;

  select family_id, status into v_family_id, v_status
  from public.bookings
  where id = p_booking_id and companion_id = v_companion_id;

  if v_family_id is null then
    raise exception 'Booking not found or not assigned to you';
  end if;

  if v_status not in ('assigned', 'requested') then
    raise exception 'This booking cannot be responded to in its current state';
  end if;

  if p_accept then
    update public.bookings
    set status = 'confirmed',
        visit_stage = 'accepted'
    where id = p_booking_id;

    insert into public.notifications (user_id, title, body)
    values (
      v_family_id,
      'Companion Accepted Booking',
      'Your assigned companion has accepted the visit.'
    );

    insert into public.audit_logs (user_id, action, entity, entity_id)
    values (v_companion_id, 'COMPANION_ACCEPT', 'bookings', p_booking_id::text);
  else
    update public.bookings
    set companion_id = null,
        status = 'requested',
        visit_stage = null
    where id = p_booking_id;

    insert into public.notifications (user_id, title, body)
    values (
      v_family_id,
      'Companion Reassignment Needed',
      'The companion could not take this slot. Our team is reassigning another verified companion.'
    );

    insert into public.audit_logs (user_id, action, entity, entity_id)
    values (v_companion_id, 'COMPANION_REJECT', 'bookings', p_booking_id::text);
  end if;
end;
$$;

-- Companion Granular Visit Stage Update
create or replace function public.companion_update_visit_stage(
  p_booking_id uuid,
  p_stage text,
  p_note text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_companion_id uuid;
  v_family_id uuid;
  v_status public.booking_status;
  v_title text;
  v_msg text;
begin
  v_companion_id := auth.uid();
  if v_companion_id is null then
    raise exception 'Authentication required';
  end if;

  if p_stage not in ('accepted', 'on_the_way', 'arrived', 'visit_started', 'visit_completed') then
    raise exception 'Invalid visit stage';
  end if;

  select family_id, status into v_family_id, v_status
  from public.bookings
  where id = p_booking_id and companion_id = v_companion_id;

  if v_family_id is null then
    raise exception 'Booking not found or not assigned to you';
  end if;

  if v_status in ('cancelled', 'completed') then
    raise exception 'Cannot update stage for a closed booking';
  end if;

  if p_stage = 'accepted' then
    update public.bookings set status = 'confirmed', visit_stage = p_stage where id = p_booking_id;
    v_title := 'Visit Accepted';
    v_msg := 'Companion accepted the upcoming visit.';
  elsif p_stage = 'on_the_way' then
    update public.bookings set status = 'confirmed', visit_stage = p_stage where id = p_booking_id;
    v_title := 'Companion On the Way';
    v_msg := 'Your companion is on the way to the visit location.';
  elsif p_stage = 'arrived' then
    update public.bookings set visit_stage = p_stage where id = p_booking_id;
    v_title := 'Companion Arrived';
    v_msg := 'Your companion has arrived at the visit location.';
  elsif p_stage = 'visit_started' then
    update public.bookings set status = 'in_progress', visit_stage = p_stage where id = p_booking_id;
    insert into public.visits (booking_id, check_in_at)
    values (p_booking_id, now())
    on conflict (booking_id) do update set check_in_at = coalesce(public.visits.check_in_at, now());
    v_title := 'Visit Started';
    v_msg := 'Your companion has started the visit.';
  elsif p_stage = 'visit_completed' then
    update public.bookings set status = 'completed', visit_stage = p_stage where id = p_booking_id;
    insert into public.visits (booking_id, check_out_at, notes)
    values (p_booking_id, now(), nullif(trim(p_note), ''))
    on conflict (booking_id) do update
      set check_out_at = now(),
          notes = coalesce(nullif(trim(p_note), ''), public.visits.notes);
    update public.companions
    set completed_visits_count = completed_visits_count + 1
    where user_id = v_companion_id;
    v_title := 'Visit Completed';
    v_msg := 'Your companion visit has been completed.';
  end if;

  insert into public.visit_updates (booking_id, author_id, message)
  values (
    p_booking_id,
    v_companion_id,
    coalesce(nullif(trim(p_note), ''), v_msg)
  );

  insert into public.notifications (user_id, title, body)
  values (v_family_id, v_title, coalesce(nullif(trim(p_note), ''), v_msg));

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_companion_id, 'STAGE_' || upper(p_stage), 'bookings', p_booking_id::text);
end;
$$;

-- Companion Request/Apply Role (prevents self-promotion to admin; starts as pending)
create or replace function public.companion_submit_application(
  p_bio text,
  p_city text,
  p_languages text[],
  p_skills text[],
  p_experience_years integer default 0,
  p_service_categories text[] default '{}',
  p_photo_url text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_user_id uuid;
  v_role public.user_role;
  v_admin record;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select role into v_role from public.profiles where id = v_user_id;
  if v_role = 'admin'::public.user_role then
    raise exception 'Admins cannot convert to companion via onboarding';
  end if;

  if v_role = 'family'::public.user_role then
    update public.profiles set role = 'companion'::public.user_role where id = v_user_id;
  end if;

  insert into public.companions (
    user_id, bio, city, languages, skills, experience_years,
    service_categories, photo_url, verification_status, available
  ) values (
    v_user_id, trim(p_bio), trim(p_city), p_languages, p_skills,
    greatest(0, coalesce(p_experience_years, 0)),
    coalesce(p_service_categories, '{}'),
    nullif(trim(p_photo_url), ''),
    'pending',
    false
  )
  on conflict (user_id) do update set
    bio = excluded.bio,
    city = excluded.city,
    languages = excluded.languages,
    skills = excluded.skills,
    experience_years = excluded.experience_years,
    service_categories = excluded.service_categories,
    photo_url = coalesce(excluded.photo_url, public.companions.photo_url);

  for v_admin in select id from public.profiles where role = 'admin'::public.user_role loop
    insert into public.notifications (user_id, title, body)
    values (
      v_admin.id,
      'Companion Verification Pending',
      'A companion profile has been submitted or updated for verification review.'
    );
  end loop;
end;
$$;

-- Submit Complaint (User) + Notify Admins
create or replace function public.submit_complaint(
  p_subject text,
  p_description text,
  p_booking_id uuid default null
)
returns uuid
language plpgsql
security definer set search_path = ''
as $$
declare
  v_user_id uuid;
  v_id uuid;
  v_admin record;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_subject is null or length(trim(p_subject)) = 0 then
    raise exception 'Subject is required';
  end if;

  if p_description is null or length(trim(p_description)) = 0 then
    raise exception 'Description is required';
  end if;

  insert into public.complaints (user_id, booking_id, subject, description)
  values (v_user_id, p_booking_id, trim(p_subject), trim(p_description))
  returning id into v_id;

  for v_admin in select id from public.profiles where role = 'admin'::public.user_role loop
    insert into public.notifications (user_id, title, body)
    values (
      v_admin.id,
      'New Support Complaint',
      'New complaint submitted: ' || left(trim(p_subject), 80)
    );
  end loop;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_user_id, 'CREATE_COMPLAINT', 'complaints', v_id::text);

  return v_id;
end;
$$;

-- Admin Toggle User Suspension
create or replace function public.admin_toggle_user_suspension(
  p_user_id uuid,
  p_suspended boolean
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  if p_user_id = auth.uid() then
    raise exception 'Cannot suspend your own admin account';
  end if;

  update public.profiles
  set is_suspended = p_suspended,
      updated_at = now()
  where id = p_user_id;

  if not found then
    raise exception 'User not found';
  end if;

  insert into public.notifications (user_id, title, body)
  values (
    p_user_id,
    case when p_suspended then 'Account Suspended' else 'Account Reactivated' end,
    case when p_suspended
      then 'Your account has been suspended by an administrator. Please contact support.'
      else 'Your account access has been restored.'
    end
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), case when p_suspended then 'SUSPEND_USER' else 'UNSUSPEND_USER' end, 'profiles', p_user_id::text);
end;
$$;

-- Admin Moderate Review & Recalculate Companion Rating
create or replace function public.admin_moderate_review(
  p_review_id uuid,
  p_hidden boolean
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_companion_id uuid;
  v_count integer;
  v_avg numeric(10, 4);
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  update public.reviews
  set is_hidden = p_hidden
  where id = p_review_id
  returning companion_id into v_companion_id;

  if v_companion_id is null then
    raise exception 'Review not found';
  end if;

  select count(*), coalesce(avg(rating), 0) into v_count, v_avg
  from public.reviews
  where companion_id = v_companion_id and not is_hidden;

  update public.companions
  set rating_count = v_count, rating_avg = round(v_avg::numeric, 2)
  where user_id = v_companion_id;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), case when p_hidden then 'HIDE_REVIEW' else 'UNHIDE_REVIEW' end, 'reviews', p_review_id::text);
end;
$$;

-- Admin Update Complaint
create or replace function public.admin_update_complaint(
  p_complaint_id uuid,
  p_status text,
  p_admin_notes text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_user_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  if p_status not in ('open', 'in_review', 'resolved', 'dismissed') then
    raise exception 'Invalid complaint status';
  end if;

  update public.complaints
  set status = p_status,
      admin_notes = coalesce(nullif(trim(p_admin_notes), ''), admin_notes),
      resolved_by = case when p_status in ('resolved', 'dismissed') then auth.uid() else resolved_by end,
      updated_at = now()
  where id = p_complaint_id
  returning user_id into v_user_id;

  if v_user_id is null then
    raise exception 'Complaint not found';
  end if;

  insert into public.notifications (user_id, title, body)
  values (
    v_user_id,
    'Support Ticket Updated',
    'Your support complaint status is now: ' || replace(p_status, '_', ' ')
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'UPDATE_COMPLAINT_' || upper(p_status), 'complaints', p_complaint_id::text);
end;
$$;

-- Admin Send Notification
create or replace function public.admin_send_notification(
  p_user_id uuid,
  p_title text,
  p_body text
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  if p_title is null or length(trim(p_title)) = 0 or p_body is null or length(trim(p_body)) = 0 then
    raise exception 'Title and message body are required';
  end if;

  insert into public.notifications (user_id, title, body)
  values (p_user_id, trim(p_title), trim(p_body));

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'SEND_NOTIFICATION', 'notifications', p_user_id::text);
end;
$$;

-- Update family_make_payment to explicitly record demo mode vs live provider
create or replace function public.family_make_payment(
  p_booking_id uuid,
  p_method text,
  p_reference text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_amount numeric(10, 2);
  v_family_id uuid;
  v_payment_status public.payment_status;
begin
  select total_amount, family_id, payment_status
  into v_amount, v_family_id, v_payment_status
  from public.bookings
  where id = p_booking_id;

  if v_family_id is null or v_family_id <> auth.uid() then
    raise exception 'Access denied or booking not found';
  end if;

  if v_payment_status = 'paid'::public.payment_status then
    raise exception 'Booking is already paid';
  end if;

  update public.bookings
  set payment_status = 'paid'
  where id = p_booking_id;

  insert into public.payments (booking_id, amount, method, status, reference, provider, is_demo)
  values (
    p_booking_id,
    coalesce(v_amount, 0),
    trim(p_method),
    'paid',
    nullif(trim(p_reference), ''),
    'razorpay_demo',
    true
  );

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Demo Payment Recorded',
    'A demo checkout record was saved for your visit booking.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'DEMO_PAYMENT', 'bookings', p_booking_id::text);
end;
$$;

-- Mark all notifications read for current user
create or replace function public.mark_all_notifications_read()
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  update public.notifications
  set read = true
  where user_id = auth.uid() and not read;
end;
$$;

grant execute on function public.create_booking(uuid, timestamptz, timestamptz, text, text, text, integer, text, text, text, uuid) to authenticated;
grant execute on function public.family_reschedule_booking(uuid, timestamptz, timestamptz) to authenticated;
grant execute on function public.companion_respond_booking(uuid, boolean, text) to authenticated;
grant execute on function public.companion_update_visit_stage(uuid, text, text) to authenticated;
grant execute on function public.companion_submit_application(text, text, text[], text[], integer, text[], text) to authenticated;
grant execute on function public.submit_complaint(text, text, uuid) to authenticated;
grant execute on function public.admin_toggle_user_suspension(uuid, boolean) to authenticated;
grant execute on function public.admin_moderate_review(uuid, boolean) to authenticated;
grant execute on function public.admin_update_complaint(uuid, text, text) to authenticated;
grant execute on function public.admin_send_notification(uuid, text, text) to authenticated;
grant execute on function public.mark_all_notifications_read() to authenticated;

-- ============================================================================
-- 7. STORAGE BUCKET: profile-images
-- ============================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'profile-images',
  'profile-images',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update set
  public = true,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public read profile images" on storage.objects;
create policy "Public read profile images" on storage.objects
  for select to public
  using (bucket_id = 'profile-images');

drop policy if exists "Users upload own profile image" on storage.objects;
create policy "Users upload own profile image" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users update own profile image" on storage.objects;
create policy "Users update own profile image" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
