-- Agri Manager: Supabase schema for a private single-user account.
-- Run in Supabase SQL Editor after creating a project.
-- Uses Supabase Auth. Every row is owned by the signed-in user.

create extension if not exists pgcrypto;

create table if not exists public.crops (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  variety text,
  location text,
  plant_count integer,
  planting_date date not null,
  target_harvest_days integer,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.inventory (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  category text,
  quantity numeric not null default 0,
  unit text not null,
  purchase_cost numeric not null default 0,
  expiry_date date,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  inventory_id uuid references public.inventory(id) on delete set null,
  movement_type text not null check (movement_type in ('stock_in','usage','adjustment')),
  quantity numeric not null,
  unit text not null,
  related_crop_id uuid references public.crops(id) on delete set null,
  activity_date date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  crop_id uuid references public.crops(id) on delete set null,
  title text not null,
  activity_type text,
  activity_date date not null,
  product_and_dose text,
  notes text,
  completed boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.financial_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  entry_type text not null check (entry_type in ('expense','income')),
  entry_date date not null,
  category text,
  amount numeric not null check (amount >= 0),
  crop_id uuid references public.crops(id) on delete set null,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.harvests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  crop_id uuid references public.crops(id) on delete set null,
  harvest_date date not null,
  weight_kg numeric not null check (weight_kg >= 0),
  sales_amount numeric not null default 0 check (sales_amount >= 0),
  grade_and_notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.crop_photos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  crop_id uuid references public.crops(id) on delete cascade,
  photo_path text not null,
  photo_date date not null default current_date,
  caption text,
  created_at timestamptz not null default now()
);

-- Enable row-level security and restrict each table to its owner.
do $$
declare t text;
begin
  foreach t in array array[
    'crops','inventory','inventory_movements','activities',
    'financial_entries','harvests','crop_photos'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create policy %I on public.%I for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid())',
      t || '_owner_only', t
    );
  end loop;
end $$;

-- Private photo bucket. The application should upload files under:
-- <auth.uid()>/<crop-id>/<filename>
insert into storage.buckets (id, name, public)
values ('crop-photos', 'crop-photos', false)
on conflict (id) do nothing;

create policy "crop_photos_owner_read" on storage.objects
for select to authenticated
using (bucket_id = 'crop-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "crop_photos_owner_insert" on storage.objects
for insert to authenticated
with check (bucket_id = 'crop-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "crop_photos_owner_update" on storage.objects
for update to authenticated
using (bucket_id = 'crop-photos' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'crop-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "crop_photos_owner_delete" on storage.objects
for delete to authenticated
using (bucket_id = 'crop-photos' and (storage.foldername(name))[1] = auth.uid()::text);
