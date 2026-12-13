-- AMATIS GOLD - Supabase schema
-- Run this whole script in Supabase SQL Editor.
-- Uses authenticated-user ownership and Row Level Security.
create extension if not exists pgcrypto;

create table if not exists public.customers (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null,
 phone text,
 code text,
 created_at timestamptz not null default now()
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null,
 category text not null default 'مصنوعات طلا',
 karat numeric(6,2) not null default 18,
 code text,
 note text,
 created_at timestamptz not null default now()
);
create table if not exists public.invoices (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 invoice_no text generated always as ('AG-' || upper(substr(replace(id::text,'-',''),1,10))) stored,
 type text not null check(type in ('purchase','sale')),
 direction text not null check(direction in ('in','out')),
 customer_id uuid references public.customers(id) on delete set null,
 invoice_date text not null,
 description text not null,
 weight numeric(14,3) not null check(weight > 0),
 karat numeric(6,2) not null default 18,
 total_amount numeric(18,0) not null default 0 check(total_amount >= 0),
 wage numeric(18,0) not null default 0 check(wage >= 0),
 note text,
 created_at timestamptz not null default now(),
 check ((type='purchase' and direction='in') or (type='sale' and direction='out'))
);
create index if not exists customers_owner_idx on public.customers(owner_id);
create index if not exists products_owner_idx on public.products(owner_id);
create index if not exists invoices_owner_idx on public.invoices(owner_id);
alter table public.customers enable row level security;
alter table public.products enable row level security;
alter table public.invoices enable row level security;
drop policy if exists "owner customers" on public.customers;
create policy "owner customers" on public.customers for all to authenticated using (owner_id=auth.uid()) with check (owner_id=auth.uid());
drop policy if exists "owner products" on public.products;
create policy "owner products" on public.products for all to authenticated using (owner_id=auth.uid()) with check (owner_id=auth.uid());
drop policy if exists "owner invoices" on public.invoices;
create policy "owner invoices" on public.invoices for all to authenticated using (owner_id=auth.uid()) with check (owner_id=auth.uid());
grant usage on schema public to authenticated;
grant select,insert,update,delete on public.customers, public.products, public.invoices to authenticated;
