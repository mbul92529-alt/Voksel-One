-- VOKSEL ONE: sinkronisasi stok fisik lapangan ke Supabase
-- Jalankan setelah schema.sql utama.
-- Akun petugas harus dibuat melalui Supabase Auth, lalu role profil diubah menjadi field_worker.

alter type public.app_role add value if not exists 'field_worker';

create table if not exists public.stock_opname_physical (
  period text not null check (period ~ '^20[0-9]{2}-(0[1-9]|1[0-2])$'),
  material_code text not null,
  physical_qty numeric(14,2) not null check (physical_qty >= 0),
  submitted_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now(),
  primary key (period, material_code)
);

alter table public.stock_opname_physical enable row level security;

drop policy if exists "stock opname read staff and field" on public.stock_opname_physical;
create policy "stock opname read staff and field"
on public.stock_opname_physical
for select to authenticated
using (
  public.has_staff_access()
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role::text = 'field_worker'
  )
);

drop policy if exists "stock opname field submit" on public.stock_opname_physical;
create policy "stock opname field submit"
on public.stock_opname_physical
for insert to authenticated
with check (
  submitted_by = auth.uid()
  and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role::text = 'field_worker'
  )
);

drop policy if exists "stock opname field update own" on public.stock_opname_physical;
create policy "stock opname field update own"
on public.stock_opname_physical
for update to authenticated
using (
  submitted_by = auth.uid()
  and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role::text = 'field_worker'
  )
)
with check (
  submitted_by = auth.uid()
  and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role::text = 'field_worker'
  )
);

drop policy if exists "stock opname staff manage" on public.stock_opname_physical;
create policy "stock opname staff manage"
on public.stock_opname_physical
for all to authenticated
using (public.has_staff_access())
with check (public.has_staff_access());

create index if not exists stock_opname_physical_period_idx
on public.stock_opname_physical(period);
