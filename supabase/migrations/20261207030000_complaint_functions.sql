-- Migration: Add complaints table and submit_complaint RPC function for user support complaints

create table if not exists public.complaints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  booking_id uuid references public.bookings(id) on delete set null,
  subject text not null,
  description text not null,
  status text not null default 'open',
  created_at timestamptz not null default now()
);

alter table public.complaints enable row level security;

create policy "users read own complaints" on public.complaints
  for select to authenticated using (auth.uid() = user_id or public.is_admin());

create or replace function public.submit_complaint(
  p_subject text,
  p_description text,
  p_booking_id uuid default null
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.complaints (user_id, booking_id, subject, description)
  values (
    auth.uid(),
    p_booking_id,
    trim(p_subject),
    trim(p_description)
  );

  insert into public.notifications (user_id, title, body)
  values (
    auth.uid(),
    'Support Complaint Registered',
    'Your support complaint has been received. Our team will contact you shortly.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'SUBMIT_COMPLAINT', 'complaints', auth.uid()::text);
end;
$$;

grant execute on function public.submit_complaint(text, text, uuid) to authenticated;
grant select on public.complaints to authenticated;
