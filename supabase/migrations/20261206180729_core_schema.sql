-- Migration: 20261206180729_core_schema.sql
-- Description: Core database foundation for Mitra Care app (Services, Companions, Documents, Visits, Updates, Reviews, Payments, Audit Logs, Notifications, Storage & RPCs)

-- Helper Functions for Auth & Roles
create or replace function public.current_role()
returns public.user_role
language sql
stable
security definer set search_path = ''
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer set search_path = ''
as $$
  select coalesce(public.current_role() = 'admin'::public.user_role, false);
$$;

grant execute on function public.current_role() to authenticated;
grant execute on function public.is_admin() to authenticated;

-- New Enum Types
create type public.companion_verification_status as enum ('pending', 'approved', 'rejected');
create type public.doc_type as enum ('id_proof', 'police_verification', 'photo');
create type public.doc_status as enum ('submitted', 'approved', 'rejected');
create type public.payment_status as enum ('unpaid', 'paid', 'refunded');

-- 1. Services Table
create table public.services (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (length(trim(name)) > 0),
  description text,
  price_per_hour numeric(10, 2) not null check (price_per_hour >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Seed initial 5 services with placeholder prices
insert into public.services (name, description, price_per_hour, active)
values
  ('Hospital visit', 'Accompaniment to outpatient appointments, medical tests, and hospital visits', 350.00, true),
  ('Home companionship', 'In-home company, conversations, reading, and engaging activities', 250.00, true),
  ('Social outings', 'Accompanying to parks, temples, family gatherings, and social events', 300.00, true),
  ('Daily errands', 'Assistance with grocery shopping, pharmacy runs, and banking errands', 250.00, true),
  ('Technology assistance', 'Helping seniors operate smartphones, video calls, TV, and mobile apps', 300.00, true);

-- 2. Companions Table
create table public.companions (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  bio text check (length(bio) <= 2000),
  skills text[] not null default '{}',
  city text check (length(city) <= 100),
  languages text[] not null default '{}',
  verification_status public.companion_verification_status not null default 'pending',
  rating_avg numeric(3, 2) not null default 0 check (rating_avg >= 0 and rating_avg <= 5),
  rating_count integer not null default 0 check (rating_count >= 0),
  available boolean not null default true,
  created_at timestamptz not null default now()
);

-- 3. Companion Documents Table
create table public.companion_documents (
  id uuid primary key default gen_random_uuid(),
  companion_id uuid not null references public.profiles(id) on delete cascade,
  doc_type public.doc_type not null,
  storage_path text not null check (length(trim(storage_path)) > 0),
  status public.doc_status not null default 'submitted',
  reviewed_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

-- 4. Alter Bookings Table
alter table public.bookings
  add column service_id uuid references public.services(id),
  add column address text check (length(address) <= 300),
  add column notes text check (length(notes) <= 1000),
  add column total_amount numeric(10, 2) check (total_amount >= 0),
  add column payment_status public.payment_status not null default 'unpaid';

-- 5. Visits Table
create table public.visits (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete cascade,
  check_in_at timestamptz,
  check_out_at timestamptz,
  notes text check (length(notes) <= 2000),
  photo_paths text[] not null default '{}',
  created_at timestamptz not null default now()
);

-- 6. Visit Updates Table
create table public.visit_updates (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  message text not null check (length(trim(message)) > 0 and length(message) <= 1000),
  photo_path text,
  created_at timestamptz not null default now()
);

-- 7. Reviews Table
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete cascade,
  family_id uuid not null references public.profiles(id),
  companion_id uuid not null references public.profiles(id),
  rating integer not null check (rating >= 1 and rating <= 5),
  comment text check (length(comment) <= 1000),
  created_at timestamptz not null default now()
);

-- 8. Payments Table
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  amount numeric(10, 2) not null check (amount >= 0),
  method text not null check (length(trim(method)) > 0),
  status text not null check (length(trim(status)) > 0),
  reference text,
  created_at timestamptz not null default now()
);

-- 9. Audit Logs Table
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id),
  action text not null,
  entity text not null,
  entity_id text,
  created_at timestamptz not null default now()
);

-- 10. Notifications Table
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null check (length(trim(title)) > 0),
  body text not null check (length(trim(body)) > 0),
  read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Enable RLS on all tables
alter table public.services enable row level security;
alter table public.companions enable row level security;
alter table public.companion_documents enable row level security;
alter table public.visits enable row level security;
alter table public.visit_updates enable row level security;
alter table public.reviews enable row level security;
alter table public.payments enable row level security;
alter table public.audit_logs enable row level security;
alter table public.notifications enable row level security;

-- Additional Policy on Profiles: Allow reading companion profiles when approved or admin
create policy "read approved companion profiles" on public.profiles
  for select to authenticated
  using (
    public.is_admin()
    or auth.uid() = id
    or exists (
      select 1 from public.companions c
      where c.user_id = profiles.id and c.verification_status = 'approved'
    )
  );

-- Policies & Grants for Services
grant select on public.services to authenticated;

create policy "authenticated read services" on public.services
  for select to authenticated using (true);

-- Policies & Grants for Companions
grant select, insert, update on public.companions to authenticated;

create policy "read companion info" on public.companions
  for select to authenticated
  using (
    public.is_admin()
    or auth.uid() = user_id
    or verification_status = 'approved'
  );

create policy "insert own companion profile" on public.companions
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "update own companion profile" on public.companions
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Policies & Grants for Companion Documents
grant select, insert, update on public.companion_documents to authenticated;

create policy "read companion docs" on public.companion_documents
  for select to authenticated
  using (public.is_admin() or auth.uid() = companion_id);

create policy "insert companion docs" on public.companion_documents
  for insert to authenticated
  with check (auth.uid() = companion_id);

create policy "update companion docs" on public.companion_documents
  for update to authenticated
  using (auth.uid() = companion_id)
  with check (auth.uid() = companion_id);

-- Policies & Grants for Visits
grant select on public.visits to authenticated;

create policy "read visits" on public.visits
  for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.bookings b
      where b.id = visits.booking_id
      and (b.family_id = auth.uid() or b.companion_id = auth.uid())
    )
  );

-- Policies & Grants for Visit Updates
grant select on public.visit_updates to authenticated;

create policy "read visit updates" on public.visit_updates
  for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.bookings b
      where b.id = visit_updates.booking_id
      and (b.family_id = auth.uid() or b.companion_id = auth.uid())
    )
  );

-- Policies & Grants for Reviews
grant select on public.reviews to authenticated;

create policy "read reviews" on public.reviews
  for select to authenticated
  using (
    public.is_admin()
    or auth.uid() = family_id
    or auth.uid() = companion_id
    or exists (
      select 1 from public.companions c
      where c.user_id = reviews.companion_id and c.verification_status = 'approved'
    )
  );

-- Policies & Grants for Payments
grant select on public.payments to authenticated;

create policy "read payments" on public.payments
  for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.bookings b
      where b.id = payments.booking_id and b.family_id = auth.uid()
    )
  );

-- Policies & Grants for Audit Logs
grant select on public.audit_logs to authenticated;

create policy "admin read audit logs" on public.audit_logs
  for select to authenticated using (public.is_admin());

-- Policies & Grants for Notifications
grant select, update on public.notifications to authenticated;

create policy "read own notifications" on public.notifications
  for select to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "update own notifications" on public.notifications
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- RPC Functions (SECURITY DEFINER, validated inputs)

-- 1. Create Booking (Family)
create or replace function public.create_booking(
  p_service_id uuid,
  p_start_time timestamptz,
  p_end_time timestamptz,
  p_address text,
  p_notes text default null
)
returns uuid
language plpgsql
security definer set search_path = ''
as $$
declare
  v_user_id uuid;
  v_service_name text;
  v_price numeric(10, 2);
  v_hours numeric;
  v_total numeric(10, 2);
  v_booking_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required';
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

  select name, price_per_hour into v_service_name, v_price
  from public.services
  where id = p_service_id and active = true;

  if v_service_name is null then
    raise exception 'Selected service is invalid or inactive';
  end if;

  v_hours := extract(epoch from (p_end_time - p_start_time)) / 3600.0;
  v_total := round((v_price * v_hours)::numeric, 2);

  insert into public.bookings (
    family_id,
    service_id,
    service,
    start_time,
    end_time,
    address,
    notes,
    total_amount,
    status,
    payment_status
  ) values (
    v_user_id,
    p_service_id,
    v_service_name,
    p_start_time,
    p_end_time,
    trim(p_address),
    nullif(trim(p_notes), ''),
    v_total,
    'requested',
    'unpaid'
  )
  returning id into v_booking_id;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_user_id, 'CREATE', 'bookings', v_booking_id::text);

  return v_booking_id;
end;
$$;

-- 2. Admin Set Companion Status
create or replace function public.admin_set_companion_status(
  p_companion_id uuid,
  p_status public.companion_verification_status
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  update public.companions
  set verification_status = p_status
  where user_id = p_companion_id;

  if not found then
    raise exception 'Companion profile not found';
  end if;

  insert into public.notifications (user_id, title, body)
  values (
    p_companion_id,
    'Companion Verification Status',
    'Your companion account verification status is now: ' || p_status::text
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'SET_STATUS_' || upper(p_status::text), 'companions', p_companion_id::text);
end;
$$;

-- 3. Admin Assign Companion
create or replace function public.admin_assign_companion(
  p_booking_id uuid,
  p_companion_id uuid
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_family_id uuid;
  v_status public.companion_verification_status;
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  select verification_status into v_status
  from public.companions
  where user_id = p_companion_id;

  if v_status is null or v_status <> 'approved' then
    raise exception 'Selected companion is not approved';
  end if;

  select family_id into v_family_id
  from public.bookings
  where id = p_booking_id;

  if v_family_id is null then
    raise exception 'Booking not found';
  end if;

  update public.bookings
  set companion_id = p_companion_id, status = 'assigned'
  where id = p_booking_id;

  -- Notify Family
  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Companion Assigned',
    'A verified companion has been assigned to your booking.'
  );

  -- Notify Companion
  insert into public.notifications (user_id, title, body)
  values (
    p_companion_id,
    'New Shift Assigned',
    'You have been assigned to a new companionship visit.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'ASSIGN_COMPANION', 'bookings', p_booking_id::text);
end;
$$;

-- 4. Admin Set Booking Status
create or replace function public.admin_set_booking_status(
  p_booking_id uuid,
  p_status public.booking_status
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_family_id uuid;
  v_companion_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  select family_id, companion_id into v_family_id, v_companion_id
  from public.bookings
  where id = p_booking_id;

  if v_family_id is null then
    raise exception 'Booking not found';
  end if;

  update public.bookings
  set status = p_status
  where id = p_booking_id;

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Booking Status Updated',
    'Your booking status has been updated to: ' || replace(p_status::text, '_', ' ')
  );

  if v_companion_id is not null then
    insert into public.notifications (user_id, title, body)
    values (
      v_companion_id,
      'Booking Status Updated',
      'Assigned booking status has been updated to: ' || replace(p_status::text, '_', ' ')
    );
  end if;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'SET_STATUS_' || upper(p_status::text), 'bookings', p_booking_id::text);
end;
$$;

-- 5. Admin Mark Paid
create or replace function public.admin_mark_paid(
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
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  select total_amount, family_id into v_amount, v_family_id
  from public.bookings
  where id = p_booking_id;

  if v_family_id is null then
    raise exception 'Booking not found';
  end if;

  update public.bookings
  set payment_status = 'paid'
  where id = p_booking_id;

  insert into public.payments (booking_id, amount, method, status, reference)
  values (p_booking_id, coalesce(v_amount, 0), trim(p_method), 'paid', nullif(trim(p_reference), ''));

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Payment Confirmed',
    'Your visit booking payment has been marked as paid.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'MARK_PAID', 'bookings', p_booking_id::text);
end;
$$;

-- 6. Admin Update Service
create or replace function public.admin_update_service(
  p_id uuid,
  p_price_per_hour numeric,
  p_active boolean
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Access denied: Admin role required';
  end if;

  if p_price_per_hour < 0 then
    raise exception 'Price per hour cannot be negative';
  end if;

  update public.services
  set price_per_hour = p_price_per_hour, active = p_active
  where id = p_id;

  if not found then
    raise exception 'Service not found';
  end if;

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'UPDATE_SERVICE', 'services', p_id::text);
end;
$$;

-- 7. Companion Check-In
create or replace function public.companion_check_in(
  p_booking_id uuid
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

  if v_status <> 'assigned' and v_status <> 'confirmed' then
    raise exception 'Cannot check in from current booking status';
  end if;

  update public.bookings
  set status = 'in_progress'
  where id = p_booking_id;

  insert into public.visits (booking_id, check_in_at)
  values (p_booking_id, now())
  on conflict (booking_id) do update
  set check_in_at = now();

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Companion Checked In',
    'Your companion has arrived and checked in for the visit.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_companion_id, 'CHECK_IN', 'bookings', p_booking_id::text);
end;
$$;

-- 8. Companion Check-Out
create or replace function public.companion_check_out(
  p_booking_id uuid,
  p_notes text default null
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

  if v_status <> 'in_progress' then
    raise exception 'Booking is not currently in progress';
  end if;

  update public.bookings
  set status = 'completed'
  where id = p_booking_id;

  update public.visits
  set check_out_at = now(), notes = coalesce(trim(p_notes), notes)
  where booking_id = p_booking_id;

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Visit Completed',
    'Your companion visit has been completed. Visit notes are available.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_companion_id, 'CHECK_OUT', 'bookings', p_booking_id::text);
end;
$$;

-- 9. Companion Post Update
create or replace function public.companion_post_update(
  p_booking_id uuid,
  p_message text,
  p_photo_path text default null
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

  if p_message is null or length(trim(p_message)) = 0 or length(p_message) > 1000 then
    raise exception 'Valid update message is required (max 1000 characters)';
  end if;

  select family_id, status into v_family_id, v_status
  from public.bookings
  where id = p_booking_id and companion_id = v_companion_id;

  if v_family_id is null then
    raise exception 'Booking not found or not assigned to you';
  end if;

  if v_status <> 'in_progress' and v_status <> 'completed' then
    raise exception 'Updates can only be posted during active or completed visits';
  end if;

  insert into public.visit_updates (booking_id, author_id, message, photo_path)
  values (p_booking_id, v_companion_id, trim(p_message), nullif(trim(p_photo_path), ''));

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Live Visit Update',
    trim(p_message)
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_companion_id, 'POST_UPDATE', 'bookings', p_booking_id::text);
end;
$$;

-- 10. Family Cancel Booking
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

  if v_status <> 'requested' and v_status <> 'confirmed' then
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

-- 11. Family Submit Review
create or replace function public.family_submit_review(
  p_booking_id uuid,
  p_rating integer,
  p_comment text default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
declare
  v_family_id uuid;
  v_companion_id uuid;
  v_status public.booking_status;
  v_count integer;
  v_avg numeric(10, 4);
begin
  v_family_id := auth.uid();
  if v_family_id is null then
    raise exception 'Authentication required';
  end if;

  if p_rating < 1 or p_rating > 5 then
    raise exception 'Rating must be between 1 and 5 stars';
  end if;

  select companion_id, status into v_companion_id, v_status
  from public.bookings
  where id = p_booking_id and family_id = v_family_id;

  if v_status is null then
    raise exception 'Booking not found';
  end if;

  if v_status <> 'completed' then
    raise exception 'Reviews can only be submitted for completed visits';
  end if;

  if v_companion_id is null then
    raise exception 'No companion was assigned to this booking';
  end if;

  insert into public.reviews (booking_id, family_id, companion_id, rating, comment)
  values (p_booking_id, v_family_id, v_companion_id, p_rating, nullif(trim(p_comment), ''));

  -- Recompute companion rating statistics
  select count(*), coalesce(avg(rating), 0) into v_count, v_avg
  from public.reviews
  where companion_id = v_companion_id;

  update public.companions
  set rating_count = v_count, rating_avg = round(v_avg::numeric, 2)
  where user_id = v_companion_id;

  insert into public.notifications (user_id, title, body)
  values (
    v_companion_id,
    'New Visit Review',
    'A family member left a ' || p_rating::text || '-star review for your visit.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (v_family_id, 'SUBMIT_REVIEW', 'bookings', p_booking_id::text);
end;
$$;

-- 12. Mark Notification Read
create or replace function public.mark_notification_read(
  p_id uuid
)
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
  where id = p_id and user_id = auth.uid();
end;
$$;

-- Grant EXECUTE permissions on RPC functions to authenticated role
grant execute on function public.create_booking to authenticated;
grant execute on function public.admin_set_companion_status to authenticated;
grant execute on function public.admin_assign_companion to authenticated;
grant execute on function public.admin_set_booking_status to authenticated;
grant execute on function public.admin_mark_paid to authenticated;
grant execute on function public.admin_update_service to authenticated;
grant execute on function public.companion_check_in to authenticated;
grant execute on function public.companion_check_out to authenticated;
grant execute on function public.companion_post_update to authenticated;
grant execute on function public.family_cancel_booking to authenticated;
grant execute on function public.family_submit_review to authenticated;
grant execute on function public.mark_notification_read to authenticated;

-- Enable Realtime for live visit status, family updates, and notifications
begin;
  drop publication if exists supabase_realtime;
  create publication supabase_realtime;
commit;

alter publication supabase_realtime add table public.bookings;
alter publication supabase_realtime add table public.visit_updates;
alter publication supabase_realtime add table public.notifications;

-- Private Storage Buckets: companion-docs and visit-photos
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('companion-docs', 'companion-docs', false, 5242880, array['image/jpeg','image/png','image/webp','application/pdf']),
  ('visit-photos', 'visit-photos', false, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Storage RLS Policies for companion-docs
create policy "Companions upload own docs" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'companion-docs'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Companions and Admins read companion docs" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'companion-docs'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or public.is_admin()
    )
  );

-- Storage RLS Policies for visit-photos
create policy "Companions upload visit photos" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'visit-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Authenticated users read relevant visit photos" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'visit-photos'
    and (
      public.is_admin()
      or (storage.foldername(name))[1] = auth.uid()::text
      or exists (
        select 1 from public.bookings b
        where b.family_id = auth.uid()
      )
    )
  );
