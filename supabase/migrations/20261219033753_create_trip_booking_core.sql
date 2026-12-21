-- Cambodia Trip Booking App
-- Initial application schema. This migration is intended for LOCAL development first.
-- Do not apply to a remote project until reviewed and explicitly approved.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 120),
  phone text not null default '' check (char_length(phone) <= 32),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.destinations (
  id text primary key,
  name text not null check (char_length(name) between 1 and 160),
  khmer_name text not null default '' check (char_length(khmer_name) <= 160),
  province text not null check (char_length(province) between 1 and 100),
  category text not null check (category in ('temples', 'beaches', 'nature', 'city', 'culture')),
  tagline text not null default '' check (char_length(tagline) <= 240),
  description text not null default '',
  image_asset text not null default '',
  best_time_to_visit text not null default '',
  suggested_stay text not null default '',
  getting_there text not null default '',
  entry_info text not null default '',
  highlights jsonb not null default '[]'::jsonb check (jsonb_typeof(highlights) = 'array'),
  travel_tips jsonb not null default '[]'::jsonb check (jsonb_typeof(travel_tips) = 'array'),
  is_featured boolean not null default false,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.trips (
  id text primary key,
  destination_id text not null references public.destinations (id) on delete restrict,
  title text not null check (char_length(title) between 1 and 180),
  summary text not null default '',
  image_asset text not null default '',
  price_per_person numeric(10, 2) not null check (price_per_person >= 0),
  currency text not null default 'USD' check (currency in ('USD', 'KHR')),
  duration_label text not null default '',
  duration_days integer not null check (duration_days between 1 and 365),
  departure_point text not null default '',
  departure_time text not null default '',
  departure_weekdays smallint[] not null default '{}'::smallint[]
    check (
      cardinality(departure_weekdays) <= 7
      and departure_weekdays <@ array[1,2,3,4,5,6,7]::smallint[]
    ),
  max_group_size integer not null check (max_group_size between 1 and 100),
  host_name text not null default '',
  host_bio text not null default '',
  languages jsonb not null default '[]'::jsonb check (jsonb_typeof(languages) = 'array'),
  included jsonb not null default '[]'::jsonb check (jsonb_typeof(included) = 'array'),
  not_included jsonb not null default '[]'::jsonb check (jsonb_typeof(not_included) = 'array'),
  itinerary jsonb not null default '[]'::jsonb check (jsonb_typeof(itinerary) = 'array'),
  is_popular boolean not null default false,
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.booking_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete restrict,
  trip_id text not null references public.trips (id) on delete restrict,
  departure_date date not null,
  travellers integer not null check (travellers between 1 and 100),
  unit_price_snapshot numeric(10, 2) not null check (unit_price_snapshot >= 0),
  currency text not null default 'USD' check (currency in ('USD', 'KHR')),
  contact_full_name text not null check (char_length(contact_full_name) between 1 and 120),
  contact_email text not null check (char_length(contact_email) between 3 and 254),
  contact_phone text not null check (char_length(contact_phone) between 3 and 32),
  special_requests text not null default '' check (char_length(special_requests) <= 2000),
  status text not null default 'requested' check (status in ('requested', 'cancelled')),
  payment_status text not null default 'unpaid' check (payment_status = 'unpaid'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  destination_id text references public.destinations (id) on delete cascade,
  trip_id text references public.trips (id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint favorites_exactly_one_target check (
    (destination_id is not null and trip_id is null)
    or (destination_id is null and trip_id is not null)
  )
);

create unique index favorites_user_destination_unique
  on public.favorites (user_id, destination_id)
  where destination_id is not null;

create unique index favorites_user_trip_unique
  on public.favorites (user_id, trip_id)
  where trip_id is not null;

create index destinations_published_category_idx
  on public.destinations (category, province)
  where is_published = true;

create index trips_published_destination_idx
  on public.trips (destination_id, price_per_person)
  where status = 'published';

create index booking_requests_user_created_idx
  on public.booking_requests (user_id, created_at desc);

create index booking_requests_trip_date_idx
  on public.booking_requests (trip_id, departure_date);

create index favorites_user_created_idx
  on public.favorites (user_id, created_at desc);

-- Enable RLS on every table in the exposed public schema.
alter table public.profiles enable row level security;
alter table public.destinations enable row level security;
alter table public.trips enable row level security;
alter table public.booking_requests enable row level security;
alter table public.favorites enable row level security;

-- Profiles: each signed-in user can read and maintain only their own profile.
create policy "Profiles are readable by their owner"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "Users can create their own profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id);

create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Public catalogue reads are limited to explicitly published records.
create policy "Published destinations are public"
  on public.destinations for select
  to anon, authenticated
  using (is_published = true);

create policy "Published trips are public"
  on public.trips for select
  to anon, authenticated
  using (status = 'published');

-- Booking creation/cancellation will be handled by a validated Edge Function.
-- Clients can only read their own booking requests; no direct client writes.
create policy "Users can read their own booking requests"
  on public.booking_requests for select
  to authenticated
  using ((select auth.uid()) = user_id);

-- Users can manage only their own favourites.
create policy "Users can read their own favorites"
  on public.favorites for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can add their own favorites"
  on public.favorites for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can remove their own favorites"
  on public.favorites for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- Explicit table grants complement RLS. No anonymous profile/booking access.
revoke all on public.profiles, public.booking_requests, public.favorites from anon;
revoke insert, update, delete on public.destinations, public.trips from anon, authenticated;

grant select on public.destinations, public.trips to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.booking_requests to authenticated;
grant select, insert, delete on public.favorites to authenticated;

-- Trusted server-side functions may perform validated booking/catalogue writes.
-- Never expose the service_role key in Flutter or any other public client.
grant all on public.profiles, public.destinations, public.trips,
  public.booking_requests, public.favorites to service_role;

comment on table public.destinations is
  'Destination catalogue. Only is_published rows are visible to app clients.';
comment on table public.trips is
  'Operator-managed trip catalogue. Only published trips are visible to app clients.';
comment on table public.booking_requests is
  'Real booking requests; writes must go through a server-side Edge Function. Payment remains unpaid until a real provider is integrated.';
comment on column public.trips.status is
  'Draft by default to prevent sample or unreviewed listings from appearing publicly.';
