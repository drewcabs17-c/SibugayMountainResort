-- Sibugay Mountain Resort & EcoLodge — bookings table + security
-- Run this whole file once in Supabase Dashboard → SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.bookings (
  id            uuid primary key default gen_random_uuid(),
  ref           text not null unique check (char_length(ref) between 4 and 32),
  status        text not null default 'Pending'
                check (status in ('Pending','Confirmed','Completed','Cancelled')),
  booking_type  text not null check (booking_type in ('Entrance','Cottage','Ecolodge','Function Room','Private Event')),
  unit_name     text not null default '' check (char_length(unit_name) <= 80),
  quantity      integer not null default 1 check (quantity between 1 and 20),
  booking_date  date not null,
  checkout_date date,
  arrival_time  time,
  guests        text not null default '' check (char_length(guests) <= 200),
  extras        text not null default '' check (char_length(extras) <= 300),
  total         numeric(12,2) not null default 0 check (total >= 0 and total <= 1000000),
  guest_name    text not null check (char_length(guest_name) between 1 and 120),
  guest_phone   text not null check (char_length(guest_phone) between 7 and 30),
  notes         text not null default '' check (char_length(notes) <= 300),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (checkout_date is null or checkout_date > booking_date)
);

create index if not exists bookings_date_idx   on public.bookings (booking_date);
create index if not exists bookings_status_idx on public.bookings (status);

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists bookings_touch on public.bookings;
create trigger bookings_touch
  before update on public.bookings
  for each row execute function public.touch_updated_at();

alter table public.bookings enable row level security;

-- Guests (anon) may only CREATE a Pending request. They cannot read,
-- change, or delete any booking, so guest names/phones stay private.
drop policy if exists "guests can create pending bookings" on public.bookings;
create policy "guests can create pending bookings"
  on public.bookings for insert
  to anon
  with check (
    status = 'Pending'
    and booking_date >= (now() at time zone 'Asia/Manila')::date - 1
    and booking_date <= (now() at time zone 'Asia/Manila')::date + 366
  );

-- Staff = signed-in users whose app_metadata role is 'staff'
-- (set with supabase/staff-role.sql after creating the staff user).
drop policy if exists "staff can read bookings" on public.bookings;
create policy "staff can read bookings"
  on public.bookings for select
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'staff');

drop policy if exists "staff can update bookings" on public.bookings;
create policy "staff can update bookings"
  on public.bookings for update
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'staff')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'staff');

drop policy if exists "staff can delete bookings" on public.bookings;
create policy "staff can delete bookings"
  on public.bookings for delete
  to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'staff');

-- Availability clash check for guests: returns ONLY a count, no guest details.
create or replace function public.check_availability(
  p_booking_type text,
  p_unit_name    text,
  p_date         date,
  p_checkout     date default null
)
returns integer
language sql
security definer
set search_path = public
as $$
  select count(*)::integer
  from public.bookings b
  where b.status in ('Pending','Confirmed')
    and b.booking_type = p_booking_type
    and coalesce(b.unit_name,'') = coalesce(p_unit_name,'')
    and case
          when p_checkout is not null then
            b.booking_date < p_checkout
            and coalesce(b.checkout_date, b.booking_date + 1) > p_date
          else
            b.booking_date = p_date
        end;
$$;

revoke all on function public.check_availability(text, text, date, date) from public;
grant execute on function public.check_availability(text, text, date, date) to anon, authenticated;

-- Table privileges (Row Level Security above still decides which rows each role can touch)
grant usage on schema public to anon, authenticated;
grant insert on public.bookings to anon;
grant select, update, delete on public.bookings to authenticated;
