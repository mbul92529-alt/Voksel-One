-- VOKSEL ONE tahap 1: sinkronisasi stok fisik tanpa akun/login.
-- PERINGATAN: akses anon memungkinkan siapa pun yang mengetahui project URL
-- dan anon key membaca/mengubah data opname. Gunakan hanya untuk uji coba.
create table if not exists public.stock_opname_physical (
  period text not null check (period ~ '^20[0-9]{2}-(0[1-9]|1[0-2])$'),
  material_code text not null,
  material_name text not null default '',
  physical_qty numeric(14,2) not null check (physical_qty >= 0),
  updated_at timestamptz not null default now(),
  primary key (period, material_code)
);
alter table public.stock_opname_physical enable row level security;
drop policy if exists "stock opname read staff and field" on public.stock_opname_physical;
drop policy if exists "stock opname field submit" on public.stock_opname_physical;
drop policy if exists "stock opname field update own" on public.stock_opname_physical;
drop policy if exists "stock opname staff manage" on public.stock_opname_physical;
drop policy if exists "stock opname public read" on public.stock_opname_physical;
drop policy if exists "stock opname public write" on public.stock_opname_physical;
create policy "stock opname public read" on public.stock_opname_physical for select to anon, authenticated using (true);
create policy "stock opname public write" on public.stock_opname_physical for all to anon, authenticated using (true) with check (true);
grant select, insert, update, delete on public.stock_opname_physical to anon, authenticated;
