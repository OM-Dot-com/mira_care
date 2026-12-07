-- Description: Add family_make_payment RPC function for family users to pay for their bookings.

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
begin
  select total_amount, family_id into v_amount, v_family_id
  from public.bookings
  where id = p_booking_id;

  if v_family_id is null or v_family_id != auth.uid() then
    raise exception 'Access denied or booking not found';
  end if;

  update public.bookings
  set payment_status = 'paid'
  where id = p_booking_id;

  insert into public.payments (booking_id, amount, method, status, reference)
  values (p_booking_id, coalesce(v_amount, 0), trim(p_method), 'paid', nullif(trim(p_reference), ''));

  insert into public.notifications (user_id, title, body)
  values (
    v_family_id,
    'Payment Successful',
    'Your payment for the visit has been successfully processed.'
  );

  insert into public.audit_logs (user_id, action, entity, entity_id)
  values (auth.uid(), 'FAMILY_PAYMENT', 'bookings', p_booking_id::text);
end;
$$;

grant execute on function public.family_make_payment(uuid, text, text) to authenticated;
