create index if not exists user_roles_granted_by_idx
  on private.user_roles (granted_by)
  where granted_by is not null;

create index if not exists booking_requests_payment_verified_by_idx
  on public.booking_requests (payment_verified_by)
  where payment_verified_by is not null;
