create table if not exists public.investment_plans (
  id uuid primary key default gen_random_uuid(), name text not null, phone_model text not null, image_url text,
  principal_kz bigint not null check (principal_kz > 0), duration_days integer not null check (duration_days between 1 and 365),
  revenue_basis text not null, legal_approved boolean not null default false, active boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.investment_positions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete restrict,
  plan_id uuid not null references public.investment_plans(id) on delete restrict, principal_kz bigint not null check (principal_kz > 0),
  started_at timestamptz, ends_at timestamptz, status text not null default 'awaiting_legal_approval' check (status in ('awaiting_legal_approval','active','completed','cancelled')),
  realized_earnings_kz bigint not null default 0 check (realized_earnings_kz >= 0), created_at timestamptz not null default now(),
  check ((started_at is null and ends_at is null) or (started_at is not null and ends_at > started_at))
);
create table if not exists public.investment_earnings (
  id uuid primary key default gen_random_uuid(), position_id uuid not null references public.investment_positions(id) on delete restrict,
  user_id uuid not null references auth.users(id) on delete restrict, source_sale_id uuid not null references public.commercial_sales(id) on delete restrict,
  amount_kz bigint not null check (amount_kz > 0), status text not null default 'verified_unpaid' check (status in ('verified_unpaid','paid','reversed')),
  created_at timestamptz not null default now(), paid_at timestamptz, unique(position_id, source_sale_id)
);
create index if not exists investment_positions_user_created_idx on public.investment_positions(user_id, created_at desc);
create index if not exists investment_earnings_user_created_idx on public.investment_earnings(user_id, created_at desc);
alter table public.investment_plans enable row level security;
alter table public.investment_positions enable row level security;
alter table public.investment_earnings enable row level security;
drop policy if exists investment_plans_public_approved_read on public.investment_plans;
create policy investment_plans_public_approved_read on public.investment_plans for select to anon, authenticated using (active=true and legal_approved=true);
drop policy if exists investment_plans_admin_manage on public.investment_plans;
create policy investment_plans_admin_manage on public.investment_plans for all to authenticated using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin')) with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
drop policy if exists investment_positions_owner_read on public.investment_positions;
create policy investment_positions_owner_read on public.investment_positions for select to authenticated using (user_id=auth.uid());
drop policy if exists investment_positions_admin_read on public.investment_positions;
create policy investment_positions_admin_read on public.investment_positions for all to authenticated using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin')) with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
drop policy if exists investment_earnings_owner_read on public.investment_earnings;
create policy investment_earnings_owner_read on public.investment_earnings for select to authenticated using (user_id=auth.uid());
drop policy if exists investment_earnings_admin_read on public.investment_earnings;
create policy investment_earnings_admin_read on public.investment_earnings for all to authenticated using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin')) with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
comment on table public.investment_plans is 'Catálogo fechado até aprovação legal e operacional.';
comment on table public.investment_positions is 'Registos sem subscrição pública ou débito de carteira nesta fase.';
comment on table public.investment_earnings is 'Só registos de rendimento suportados por vendas comerciais verificadas.';