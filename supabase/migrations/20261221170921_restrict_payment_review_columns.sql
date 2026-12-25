-- Restrict direct customer updates to payment-submission fields only.
-- Admin payment verification runs through a server-privileged RPC that checks
-- the caller's role before updating verification metadata.

create or replace function public.admin_review_payment(
  p_booking_id uuid,
  p_approved boolean,
  p_note text default ''
)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  result public.booking_requests;
  clean_note text := coalesce(btrim(p_note), '');
begin
  if not (select private.is_admin()) then
    raise exception 'Admin access required' using errcode = '42501';
  end if;
  if p_approved is null or char_length(clean_note) > 500 then
    raise exception 'Invalid payment review' using errcode = '22023';
  end if;

  update public.booking_requests
  set payment_status = case when p_approved then 'verified' else 'rejected' end,
      payment_verified_at = case when p_approved then now() else null end,
      payment_verified_by = case when p_approved then (select auth.uid()) else null end,
      payment_review_note = clean_note,
      updated_at = now()
  where id = p_booking_id
    and status = 'requested'
    and payment_status = 'pending'
  returning * into strict result;

  return result;
end;
$$;

revoke all on function public.admin_review_payment(uuid, boolean, text)
  from public, anon;
grant execute on function public.admin_review_payment(uuid, boolean, text)
  to authenticated;

-- Authenticated customers may submit references, but cannot set review metadata
-- or booking status directly. Admin verification is restricted to the RPC above.
revoke update (
  status,
  payment_verified_at,
  payment_verified_by,
  payment_review_note
) on public.booking_requests from authenticated;
