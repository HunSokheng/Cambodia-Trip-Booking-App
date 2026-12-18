# ABA KHQR manual payment workflow

## Scope

This integration records a customer's ABA KHQR transaction reference. It does **not**
connect to ABA PayWay, initiate a bank transfer, inspect bank transactions, or
automatically verify payment. A booking stays payment-pending until an Owner/Admin
checks the transaction in the ABA Merchant App and approves it.

ABA states that the Merchant App has no setup or installation cost and that
payments made from ABA accounts are free of charge. Other payment rails and
PayWay API pricing/eligibility must be confirmed with ABA before enabling them.

## Customer flow

1. Customer signs in and requests a published trip.
2. The server calculates the booking total and saves a booking with payment status
   `unpaid`.
3. Customer pays using the merchant's official ABA KHQR/QR code outside the app.
4. Customer enters the bank transaction reference in the app.
5. The API records `payment_method=aba_khqr` and `payment_status=pending`.
6. Customer sees that payment is awaiting verification. The app must never mark
   payment as verified based on a client-side redirect or screenshot.

## Owner/Admin verification

1. Sign in using the account assigned the `owner` or `admin` role.
2. Open the admin bookings list and compare the transaction reference and amount
   against the successful transaction in ABA Merchant App.
3. Approve only after the bank transaction is visible and matches the booking.
4. Rejected references remain unverified and may be resubmitted by the customer.

The database records the verifier and verification timestamp. Do not ask customers
for ABA PINs, passwords, OTPs, or full banking credentials.

## Bootstrap the first Owner

Create and verify the owner's Supabase Auth account first. Then run the following
statement in the Supabase SQL Editor, replacing the email with the exact account
email. This operation is intentionally not exposed to the app:

```sql
insert into private.user_roles (user_id, role)
select id, 'owner'
from auth.users
where lower(email) = lower('OWNER_ACCOUNT_EMAIL')
on conflict (user_id) do update set role = excluded.role;
```

If the query inserts zero rows, the Auth account does not exist yet. Do not grant
Owner to an unverified or unknown account. Only an Owner should grant the Admin
role to another trusted staff account.

## Deployment order

1. Review and apply the core schema migration `20261218000100`.
2. Review and apply access/RPC migration `20261218000200`.
3. Apply `20261218000300_admin_aba_khqr_payments.sql`.
4. Bootstrap the first Owner as described above.
5. Configure the exact Flutter web origin in Render's `WEB_ORIGIN`.
6. Run database security tests and API tests before enabling customer traffic.

Never put a Supabase service-role/secret key, ABA Merchant credentials, PIN, or
PayWay secret in Flutter, Git, or public environment variables.
