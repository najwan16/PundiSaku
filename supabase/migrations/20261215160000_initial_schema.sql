-- PundiSaku initial schema
-- Run this migration in the Supabase SQL Editor or with Supabase CLI.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  constraint categories_name_not_blank check (length(trim(name)) > 0),
  constraint categories_user_name_unique unique (user_id, name)
);

create table if not exists public.receipt_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  image_path text,
  extracted_text text,
  extracted_amount numeric(14, 2),
  extracted_date date,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint receipt_scans_status_check check (
    status in ('pending', 'confirmed', 'failed')
  ),
  constraint receipt_scans_amount_check check (
    extracted_amount is null or extracted_amount > 0
  )
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  receipt_scan_id uuid references public.receipt_scans(id) on delete set null,
  type text not null,
  amount numeric(14, 2) not null,
  description text,
  transaction_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint transactions_type_check check (type in ('income', 'expense')),
  constraint transactions_amount_check check (amount > 0)
);

create table if not exists public.transaction_items (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id) on delete cascade,
  item_name text not null,
  quantity numeric(10, 2) not null default 1,
  unit_price numeric(14, 2) not null,
  total_amount numeric(14, 2) generated always as (quantity * unit_price) stored,
  created_at timestamptz not null default now(),
  constraint transaction_items_name_not_blank check (length(trim(item_name)) > 0),
  constraint transaction_items_quantity_check check (quantity > 0),
  constraint transaction_items_unit_price_check check (unit_price >= 0)
);

create table if not exists public.split_assignments (
  id uuid primary key default gen_random_uuid(),
  transaction_item_id uuid not null references public.transaction_items(id) on delete cascade,
  participant_label text not null,
  assigned_amount numeric(14, 2) not null,
  created_at timestamptz not null default now(),
  constraint split_assignments_label_not_blank check (length(trim(participant_label)) > 0),
  constraint split_assignments_amount_check check (assigned_amount > 0)
);

create index if not exists categories_user_id_idx
  on public.categories(user_id);
create unique index if not exists categories_global_name_unique
  on public.categories(name)
  where user_id is null;
create index if not exists receipt_scans_user_date_idx
  on public.receipt_scans(user_id, created_at desc);
create index if not exists transactions_user_date_idx
  on public.transactions(user_id, transaction_date desc);
create index if not exists transactions_category_idx
  on public.transactions(category_id);
create index if not exists transaction_items_transaction_idx
  on public.transaction_items(transaction_id);
create index if not exists split_assignments_item_idx
  on public.split_assignments(transaction_item_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists receipt_scans_set_updated_at on public.receipt_scans;
create trigger receipt_scans_set_updated_at
before update on public.receipt_scans
for each row execute function public.set_updated_at();

drop trigger if exists transactions_set_updated_at on public.transactions;
create trigger transactions_set_updated_at
before update on public.transactions
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, new.raw_user_meta_data ->> 'username')
  on conflict (id) do update
    set username = coalesce(excluded.username, profiles.username);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.receipt_scans enable row level security;
alter table public.transactions enable row level security;
alter table public.transaction_items enable row level security;
alter table public.split_assignments enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own
on public.profiles for select
to authenticated
using (id = auth.uid());

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own
on public.profiles for insert
to authenticated
with check (id = auth.uid());

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own
on public.profiles for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists categories_select_visible on public.categories;
create policy categories_select_visible
on public.categories for select
to authenticated
using (user_id is null or user_id = auth.uid());

drop policy if exists categories_insert_own on public.categories;
create policy categories_insert_own
on public.categories for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists categories_update_own on public.categories;
create policy categories_update_own
on public.categories for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists categories_delete_own on public.categories;
create policy categories_delete_own
on public.categories for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists receipt_scans_own on public.receipt_scans;
create policy receipt_scans_own
on public.receipt_scans for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists transactions_own on public.transactions;
create policy transactions_own
on public.transactions for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists transaction_items_own on public.transaction_items;
create policy transaction_items_own
on public.transaction_items for all
to authenticated
using (
  exists (
    select 1
    from public.transactions t
    where t.id = transaction_items.transaction_id
      and t.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from public.transactions t
    where t.id = transaction_items.transaction_id
      and t.user_id = auth.uid()
  )
);

drop policy if exists split_assignments_own on public.split_assignments;
create policy split_assignments_own
on public.split_assignments for all
to authenticated
using (
  exists (
    select 1
    from public.transaction_items ti
    join public.transactions t on t.id = ti.transaction_id
    where ti.id = split_assignments.transaction_item_id
      and t.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from public.transaction_items ti
    join public.transactions t on t.id = ti.transaction_id
    where ti.id = split_assignments.transaction_item_id
      and t.user_id = auth.uid()
  )
);

insert into public.categories (user_id, name)
values
  (null, 'Makanan'),
  (null, 'Transportasi'),
  (null, 'Kesehatan'),
  (null, 'Belanja'),
  (null, 'Uang Jajan')
on conflict do nothing;
