insert into storage.buckets (id, name)
values ('payment-proofs', 'payment-proofs')
on conflict (id) do nothing;

create table if not exists public.payment_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  customer_name text not null,
  customer_email text not null,
  customer_phone text not null,
  upi_transaction_id text,
  note text,
  amount numeric(10,2) not null,
  currency text not null default 'INR',
  cart_items jsonb not null,
  screenshot_path text not null,
  screenshot_filename text not null,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

alter table public.payment_submissions
  add column if not exists admin_note text,
  add column if not exists reviewed_at timestamptz,
  add column if not exists reviewed_by uuid references auth.users(id) on delete set null;

create table if not exists public.admin_users (
  admin_email text primary key,
  created_at timestamptz not null default now()
);

alter table public.payment_submissions enable row level security;
alter table public.admin_users enable row level security;

drop policy if exists "users can insert own payment submissions" on public.payment_submissions;
create policy "users can insert own payment submissions"
on public.payment_submissions
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "users can view own payment submissions" on public.payment_submissions;
create policy "users can view own payment submissions"
on public.payment_submissions
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "admins can view all payment submissions" on public.payment_submissions;
create policy "admins can view all payment submissions"
on public.payment_submissions
for select
to authenticated
using (
  exists (
    select 1
    from public.admin_users admin_user
    where lower(admin_user.admin_email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "admins can update payment submissions" on public.payment_submissions;
create policy "admins can update payment submissions"
on public.payment_submissions
for update
to authenticated
using (
  exists (
    select 1
    from public.admin_users admin_user
    where lower(admin_user.admin_email) = lower(auth.jwt() ->> 'email')
  )
)
with check (
  exists (
    select 1
    from public.admin_users admin_user
    where lower(admin_user.admin_email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "admins can view own admin row" on public.admin_users;
create policy "admins can view own admin row"
on public.admin_users
for select
to authenticated
using (lower(admin_email) = lower(auth.jwt() ->> 'email'));

drop policy if exists "authenticated users can upload payment proofs" on storage.objects;
create policy "authenticated users can upload payment proofs"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'payment-proofs'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "users can view own payment proofs" on storage.objects;
create policy "users can view own payment proofs"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'payment-proofs'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "admins can view all payment proofs" on storage.objects;
create policy "admins can view all payment proofs"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'payment-proofs'
  and exists (
    select 1
    from public.admin_users admin_user
    where lower(admin_user.admin_email) = lower(auth.jwt() ->> 'email')
  )
);

insert into public.admin_users (admin_email)
values ('your-admin@email.com')
on conflict (admin_email) do nothing;
