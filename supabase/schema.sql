-- VOKSEL ONE Enterprise Advanced — PostgreSQL / Supabase
create extension if not exists pgcrypto;
create type public.app_role as enum ('super_admin','admin','sales','project_manager','procurement','customer');
create type public.lead_status as enum ('new','reviewing','quoted','approved','rejected','closed');
create type public.order_status as enum ('pending','confirmed','processing','shipped','completed','cancelled');
create type public.project_status as enum ('planning','quotation','approved','in_progress','on_hold','completed','cancelled');

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '',
 phone text,
 company_name text,
 role public.app_role not null default 'customer',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.products (
 id uuid primary key default gen_random_uuid(),
 sku text unique not null,
 name text not null,
 category text not null,
 description text,
 unit text not null default 'unit',
 price numeric(14,2) not null default 0 check(price>=0),
 stock numeric(14,2) not null default 0 check(stock>=0),
 min_stock numeric(14,2) not null default 0 check(min_stock>=0),
 is_active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.leads (
 id uuid primary key default gen_random_uuid(),
 customer_id uuid references auth.users(id) on delete set null,
 name text not null,
 email text,
 phone text not null,
 type text not null,
 message text not null,
 status public.lead_status not null default 'new',
 assigned_to uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.projects (
 id uuid primary key default gen_random_uuid(),
 project_code text unique not null,
 customer_id uuid references auth.users(id) on delete set null,
 lead_id uuid references public.leads(id) on delete set null,
 name text not null,
 location text,
 scope text,
 start_date date,
 target_end_date date,
 progress numeric(5,2) not null default 0 check(progress between 0 and 100),
 budget numeric(16,2) not null default 0 check(budget>=0),
 status public.project_status not null default 'planning',
 project_manager uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.project_updates (
 id uuid primary key default gen_random_uuid(),
 project_id uuid not null references public.projects(id) on delete cascade,
 title text not null,
 description text,
 progress numeric(5,2) check(progress between 0 and 100),
 attachment_url text,
 created_by uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now()
);
create table public.suppliers (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 contact_name text,
 email text,
 phone text,
 address text,
 created_at timestamptz not null default now()
);
create table public.inventory_movements (
 id uuid primary key default gen_random_uuid(),
 product_id uuid not null references public.products(id),
 movement_type text not null check(movement_type in ('in','out','adjustment')),
 quantity numeric(14,2) not null check(quantity>0),
 reference text,
 notes text,
 created_by uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now()
);
create table public.orders (
 id uuid primary key default gen_random_uuid(),
 order_number text unique not null,
 customer_id uuid references auth.users(id) on delete set null,
 status public.order_status not null default 'pending',
 subtotal numeric(16,2) not null default 0,
 tax numeric(16,2) not null default 0,
 total numeric(16,2) not null default 0,
 shipping_address text,
 notes text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.order_items (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete cascade,
 product_id uuid references public.products(id) on delete set null,
 product_name text not null,
 quantity numeric(14,2) not null check(quantity>0),
 unit text not null,
 unit_price numeric(14,2) not null check(unit_price>=0),
 line_total numeric(16,2) generated always as (quantity*unit_price) stored
);
create table public.invoices (
 id uuid primary key default gen_random_uuid(),
 invoice_number text unique not null,
 order_id uuid references public.orders(id) on delete set null,
 project_id uuid references public.projects(id) on delete set null,
 customer_id uuid references auth.users(id) on delete set null,
 issue_date date not null default current_date,
 due_date date,
 amount numeric(16,2) not null check(amount>=0),
 paid_amount numeric(16,2) not null default 0 check(paid_amount>=0),
 status text not null default 'unpaid' check(status in ('unpaid','partial','paid','overdue')),
 created_at timestamptz not null default now()
);
create table public.notifications (
 id uuid primary key default gen_random_uuid(),
 user_id uuid references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 link text,
 read_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.audit_logs (
 id uuid primary key default gen_random_uuid(),
 actor_id uuid references auth.users(id) on delete set null,
 action text not null,
 entity text not null,
 entity_id uuid,
 metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);

create or replace function public.current_app_role()
returns public.app_role language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() $$;
create or replace function public.has_staff_access()
returns boolean language sql stable security definer set search_path=public
as $$ select coalesce(public.current_app_role() in ('super_admin','admin','sales','project_manager','procurement'),false) $$;

alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.leads enable row level security;
alter table public.projects enable row level security;
alter table public.project_updates enable row level security;
alter table public.suppliers enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.invoices enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles read own or staff" on public.profiles for select to authenticated using(id=auth.uid() or public.has_staff_access());
create policy "profiles update own" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid() and role=public.current_app_role());
create policy "products public active read" on public.products for select to anon,authenticated using(is_active or public.has_staff_access());
create policy "products staff manage" on public.products for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "leads public submit" on public.leads for insert to anon,authenticated with check((customer_id is null or customer_id=auth.uid()) and status='new' and assigned_to is null);
create policy "leads staff read manage" on public.leads for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "projects customer or staff read" on public.projects for select to authenticated using(customer_id=auth.uid() or public.has_staff_access());
create policy "projects staff manage" on public.projects for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "project updates customer or staff read" on public.project_updates for select to authenticated using(exists(select 1 from public.projects p where p.id=project_id and (p.customer_id=auth.uid() or public.has_staff_access())));
create policy "project updates staff manage" on public.project_updates for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "suppliers staff only" on public.suppliers for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "inventory staff only" on public.inventory_movements for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "orders customer or staff read" on public.orders for select to authenticated using(customer_id=auth.uid() or public.has_staff_access());
create policy "orders customer create" on public.orders for insert to authenticated with check(customer_id=auth.uid() and status='pending');
create policy "orders staff update" on public.orders for update to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "order items customer or staff read" on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and (o.customer_id=auth.uid() or public.has_staff_access())));
create policy "order items customer create" on public.order_items for insert to authenticated with check(exists(select 1 from public.orders o where o.id=order_id and o.customer_id=auth.uid()));
create policy "invoices customer or staff read" on public.invoices for select to authenticated using(customer_id=auth.uid() or public.has_staff_access());
create policy "invoices staff manage" on public.invoices for all to authenticated using(public.has_staff_access()) with check(public.has_staff_access());
create policy "notifications own read" on public.notifications for select to authenticated using(user_id=auth.uid() or public.has_staff_access());
create policy "notifications own update" on public.notifications for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "audit staff read" on public.audit_logs for select to authenticated using(public.has_staff_access());
create policy "audit staff insert" on public.audit_logs for insert to authenticated with check(public.has_staff_access());

-- Create a profile automatically when a user registers. Role always defaults to customer.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$ begin insert into public.profiles(id,full_name,phone) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.raw_user_meta_data->>'phone'); return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- Demo catalog seed. Replace prices/stock with verified company data.
insert into public.products(sku,name,category,description,unit,price,stock,min_stock) values
('VO-STR-001','Semen Portland','Struktur','Material pengikat konstruksi','sak 50 kg',72000,120,20),
('VO-STR-002','Besi Beton','Struktur','Besi beton sesuai diameter spesifikasi','batang',89000,85,15),
('VO-STR-003','Bata Ringan','Struktur','Material dinding ringan','m3',680000,35,5),
('VO-FIN-001','Cat Interior','Finishing','Cat untuk pekerjaan interior','pail 20 kg',485000,24,5),
('VO-FIN-002','Keramik Lantai','Finishing','Material finishing lantai','dus',95000,70,10),
('VO-INS-001','Pipa PVC','Instalasi','Pipa untuk air dan drainase','batang',56000,90,15),
('VO-INS-002','Kabel NYM','Instalasi','Kabel instalasi listrik','roll',325000,18,4),
('VO-STR-004','Pasir Beton','Struktur','Agregat pekerjaan beton','m3',285000,40,8)
on conflict(sku) do nothing;

-- IMPORTANT: promote the first trusted account manually from Supabase SQL editor after registration:
-- update public.profiles set role='super_admin' where id=(select id from auth.users where email='ADMIN_EMAIL_ANDA');
