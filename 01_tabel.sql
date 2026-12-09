create table bahan_baku (
  ingredient_id text primary key,
  ingredient_name text not null unique,
  category text,
  stock_unit text not null,
  source_status text default 'APP',
  notes text,
  stok_minimum numeric(12,3) check (stok_minimum >= 0),
  is_aktif boolean not null default true
);
create table transaksi_stok (
  transaction_id text primary key,
  transaction_date date not null default ((now() at time zone 'Asia/Makassar')::date),
  ingredient_id text not null references bahan_baku,
  transaction_type text not null check (transaction_type in ('MASUK','KELUAR')),
  quantity numeric(12,3) not null check (quantity > 0),
  unit text not null,
  reason text not null check (reason in ('STOK_AWAL','PEMBELIAN','TERPAKAI','RUSAK')),
  data_source text default 'APP',
  is_synthetic boolean not null default false,
  assumption_id text
);
alter table bahan_baku enable row level security;
alter table transaksi_stok enable row level security;
