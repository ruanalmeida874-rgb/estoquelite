
-- EstoqueLite - Schema Postgres (Supabase/Neon compatível)
-- Execute no painel SQL do seu provedor (ex.: Supabase -> SQL Editor)

-- Extensões úteis (uma delas fornecerá uuid)
create extension if not exists "pgcrypto";
create extension if not exists "uuid-ossp";

-- TABELAS --------------------------------------------------------
create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null unique,
  password_hash text not null,
  plan text not null default 'free' check (plan in ('free','premium')),
  role text not null default 'owner' check (role in ('owner','staff')),
  stripe_customer_id text,
  created_at timestamptz not null default now()
);

create table if not exists products (
  id bigserial primary key,
  user_id uuid not null references users(id) on delete cascade,
  name text not null,
  code text,
  description text,
  cost_price numeric(12,2) not null default 0,
  sale_price numeric(12,2) not null default 0,
  qty integer not null default 0,
  low_stock_threshold integer not null default 5,
  image_url text,
  created_at timestamptz not null default now()
);

create index if not exists idx_products_user on products(user_id);
create index if not exists idx_products_name on products(name);

create table if not exists movements (
  id bigserial primary key,
  user_id uuid not null references users(id) on delete cascade,
  product_id bigint not null references products(id) on delete cascade,
  type text not null check (type in ('in','out')),
  quantity integer not null check (quantity > 0),
  reason text,
  created_at timestamptz not null default now()
);

create index if not exists idx_movements_user on movements(user_id);
create index if not exists idx_movements_product on movements(product_id);
create index if not exists idx_movements_created_at on movements(created_at);

create table if not exists subscriptions (
  id bigserial primary key,
  user_id uuid not null unique references users(id) on delete cascade,
  provider text default 'stripe',
  plan text not null default 'free',
  status text not null default 'inactive',
  current_period_end timestamptz,
  customer_id text,
  price_id text,
  created_at timestamptz not null default now()
);

-- VIEW: produtos em baixo estoque
create or replace view low_stock_products as
select p.*
from products p
where p.qty <= p.low_stock_threshold;

-- RELATÓRIOS -------------------------------------------
-- Total em estoque por produto (custo e potencial venda)
create or replace view products_value as
select
  p.id,
  p.user_id,
  p.name,
  p.qty,
  (p.qty * p.cost_price)::numeric(14,2) as total_cost_value,
  (p.qty * p.sale_price)::numeric(14,2) as total_sale_value
from products p;

-- Usuário demo opcional (remova em produção)
-- insert into users (name,email,password_hash,plan) values ('Demo','demo@demo.com','changeme-hash','free');
