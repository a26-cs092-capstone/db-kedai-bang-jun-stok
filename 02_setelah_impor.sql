create sequence seq_bahan start 70;
alter table bahan_baku alter column ingredient_id
  set default ('B' || lpad(nextval('seq_bahan')::text, 3, '0'));
create sequence seq_transaksi start 4801;
alter table transaksi_stok alter column transaction_id
  set default ('TX' || lpad(nextval('seq_transaksi')::text, 6, '0'));

create view v_stok_bahan with (security_invoker = true) as
select b.ingredient_id, b.ingredient_name, b.category, b.stock_unit, b.stok_minimum,
  coalesce(sum(case when t.transaction_type='MASUK' then t.quantity else -t.quantity end),0) as stok_saat_ini
from bahan_baku b left join transaksi_stok t using (ingredient_id)
group by b.ingredient_id;

create function cek_transaksi() returns trigger language plpgsql as $$
declare satuan text; stok numeric;
begin
  select stock_unit into satuan from bahan_baku where ingredient_id = new.ingredient_id for update;
  if new.unit <> satuan then raise exception 'Satuan harus %', satuan; end if;
  if new.transaction_type = 'KELUAR' then
    select stok_saat_ini into stok from v_stok_bahan where ingredient_id = new.ingredient_id;
    if new.quantity > stok then raise exception 'Stok tidak cukup, tersisa %', stok; end if;
  end if;
  return new;
end $$;
create trigger trg_cek_transaksi before insert on transaksi_stok
  for each row execute function cek_transaksi();
