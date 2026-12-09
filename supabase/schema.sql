-- Desa Niaga 1.0. Instalasi satu BUM Desa per proyek Supabase.
-- Tidak mengubah tabel proyek lain. Jalankan seluruh file sekaligus.
begin;
create table if not exists public.bumdes_profiles(
 id uuid primary key references auth.users(id) on delete cascade,
 name text not null check(length(trim(name)) between 1 and 100),
 email text not null,
 role text not null check(role in ('admin','director','finance','operator','supervisor')),
 active boolean not null default true
);
create table if not exists public.bumdes_workspace(id integer primary key check(id=1),payload jsonb not null,version integer not null default 1);
create table if not exists public.bumdes_audit(id bigint generated always as identity primary key,actor_id uuid,actor_name text not null,action text not null,created_at timestamptz not null default now());
create or replace function public.bumdes_role() returns text language sql stable security definer set search_path=pg_catalog,public as $$select role from public.bumdes_profiles where id=auth.uid() and active$$;
revoke all on function public.bumdes_role() from public;grant execute on function public.bumdes_role() to authenticated;
alter table public.bumdes_profiles enable row level security;
alter table public.bumdes_workspace enable row level security;
alter table public.bumdes_audit enable row level security;
drop policy if exists bumdes_profile_read on public.bumdes_profiles;
create policy bumdes_profile_read on public.bumdes_profiles for select to authenticated using(id=auth.uid() or public.bumdes_role()='admin');
drop policy if exists bumdes_workspace_read on public.bumdes_workspace;
create policy bumdes_workspace_read on public.bumdes_workspace for select to authenticated using(public.bumdes_role() is not null);
drop policy if exists bumdes_audit_read on public.bumdes_audit;
create policy bumdes_audit_read on public.bumdes_audit for select to authenticated using(public.bumdes_role() is not null);
revoke all on public.bumdes_profiles,public.bumdes_workspace,public.bumdes_audit from anon,authenticated;
grant select on public.bumdes_profiles,public.bumdes_workspace,public.bumdes_audit to authenticated;
create or replace function public.bumdes_integer(v jsonb,lo numeric,hi numeric) returns numeric language plpgsql immutable set search_path=pg_catalog,public as $$
declare n numeric;begin
 if v is null or jsonb_typeof(v)<>'number' then raise exception 'Nilai harus angka.';end if;n:=v::text::numeric;
 if n<>trunc(n) or n<lo or n>hi then raise exception 'Angka di luar batas atau bukan bilangan bulat internal.';end if;return n;
end$$;
create or replace function public.bumdes_day(v text) returns date language plpgsql immutable set search_path=pg_catalog,public as $$
declare d date;begin if v is null or v!~'^\d{4}-\d{2}-\d{2}$' then raise exception 'Format tanggal tidak valid.';end if;d:=v::date;if to_char(d,'YYYY-MM-DD')<>v then raise exception 'Tanggal tidak valid.';end if;return d;end$$;
create or replace function public.bumdes_text(o jsonb,k text,required boolean default true) returns void language plpgsql immutable set search_path=pg_catalog,public as $$
begin if jsonb_typeof(o->k) is distinct from 'string' or length(o->>k)>6000 or (required and length(trim(o->>k))=0) then raise exception 'Teks wajib/tidak valid: %',k;end if;end$$;
revoke all on function public.bumdes_integer(jsonb,numeric,numeric),public.bumdes_day(text),public.bumdes_text(jsonb,text,boolean) from public;
create or replace function public.bumdes_validate(p jsonb) returns void language plpgsql set search_path=pg_catalog,public as $$
declare k text;r jsonb;j jsonb;l jsonb;m jsonb;prod jsonb;d numeric;c numeric;v numeric;debits numeric:=0;cashnet numeric;hascash boolean;ac text;quantity numeric;stock_value numeric;cost numeric;settlement text;expected jsonb;lastday date;ledgerstock numeric;
begin
 if jsonb_typeof(p) is distinct from 'object' or octet_length(p::text)>10000000 then raise exception 'Workspace tidak valid atau melebihi 10 MB.';end if;
 if (select array_agg(key order by key) from jsonb_object_keys(p) key)<>array['assets','closedThrough','company','contacts','documents','journals','meetings','movements','plans','products','units'] then raise exception 'Struktur workspace tidak sesuai versi 1.';end if;
 foreach k in array array['units','contacts','products','movements','assets','journals','plans','documents','meetings'] loop
  if jsonb_typeof(p->k) is distinct from 'array' or jsonb_array_length(p->k)>10000 then raise exception 'Daftar % tidak valid.',k;end if;
  if (select count(*) from jsonb_array_elements(p->k))<>(select count(distinct value->>'id') from jsonb_array_elements(p->k)) then raise exception 'ID ganda pada %.',k;end if;
  for r in select value from jsonb_array_elements(p->k) loop
   if coalesce(r->>'id','')!~'^[A-Za-z0-9_-]{1,80}$' then raise exception 'ID tidak valid.';end if;
  end loop;
 end loop;
 if jsonb_typeof(p->'company') is distinct from 'object' then raise exception 'Profil tidak valid.';end if;
 perform public.bumdes_text(p->'company','name');perform public.bumdes_text(p->'company','village');
 perform public.bumdes_text(p,'closedThrough',false);
 if p->>'closedThrough'<>'' then perform public.bumdes_day(p->>'closedThrough');if (p->>'closedThrough')::date>(now() at time zone 'Asia/Jakarta')::date then raise exception 'Tanggal kunci di masa depan.';end if;end if;
 if not exists(select 1 from jsonb_array_elements(p->'units') where value->>'id'='pusat') then raise exception 'Unit pusat wajib tersedia.';end if;
 for r in select value from jsonb_array_elements(p->'units') loop
  perform public.bumdes_text(r,'name');perform public.bumdes_text(r,'manager');perform public.bumdes_text(r,'sector');
  if coalesce(r->>'status','') not in ('active','inactive') then raise exception 'Status unit tidak valid.';end if;
 end loop;
 for r in select value from jsonb_array_elements(p->'contacts') loop
  perform public.bumdes_text(r,'name');if coalesce(r->>'type','') not in ('customer','supplier','both') then raise exception 'Jenis mitra tidak valid.';end if;
 end loop;
 foreach k in array array['products','assets','plans'] loop
 for r in select value from jsonb_array_elements(p->k) loop
  perform public.bumdes_text(r,'name');if not exists(select 1 from jsonb_array_elements(p->'units') where value->>'id'=r->>'unitId') then raise exception 'Unit referensi tidak ada.';end if;
 end loop;end loop;
 for r in select value from jsonb_array_elements(p->'products') loop
  perform public.bumdes_text(r,'sku');perform public.bumdes_text(r,'unit');perform public.bumdes_integer(r->'minimum',0,1000000000000);perform public.bumdes_integer(r->'sellPrice',0,100000000000000);
 end loop;
 if (select count(*) from jsonb_array_elements(p->'products'))<>(select count(distinct lower(trim(value->>'sku'))) from jsonb_array_elements(p->'products')) then raise exception 'SKU harus unik.';end if;
 for r in select value from jsonb_array_elements(p->'assets') loop
  perform public.bumdes_text(r,'code');perform public.bumdes_text(r,'location');perform public.bumdes_text(r,'condition');perform public.bumdes_text(r,'reference');if public.bumdes_day(r->>'date')>(now() at time zone 'Asia/Jakarta')::date then raise exception 'Tanggal aset di masa depan.';end if;
  v:=public.bumdes_integer(r->'cost',1,100000000000000);perform public.bumdes_integer(r->'residual',0,v);perform public.bumdes_integer(r->'life',1,1200);
 end loop;
 if (select count(*) from jsonb_array_elements(p->'assets'))<>(select count(distinct lower(trim(value->>'code'))) from jsonb_array_elements(p->'assets')) then raise exception 'Kode aset harus unik.';end if;
 for r in select value from jsonb_array_elements(p->'plans') loop
  perform public.bumdes_text(r,'target');perform public.bumdes_integer(r->'year',2000,2100);perform public.bumdes_integer(r->'budget',0,100000000000000);perform public.bumdes_integer(r->'progress',0,100);
  if coalesce(r->>'status','') not in ('draft','approved') then raise exception 'Status program tidak valid.';end if;if r->>'status'='approved' then perform public.bumdes_text(r,'decision');end if;
 end loop;
 for r in select value from jsonb_array_elements(p->'documents') loop
  perform public.bumdes_text(r,'name');perform public.bumdes_text(r,'category');perform public.bumdes_text(r,'number');perform public.bumdes_day(r->>'date');
  if coalesce(r->>'expiry','')<>'' and public.bumdes_day(r->>'expiry')<public.bumdes_day(r->>'date') then raise exception 'Masa berlaku dokumen tidak valid.';end if;
  if coalesce(r->>'url','')<>'' and r->>'url'!~'^https://[^\s]+$' then raise exception 'Tautan dokumen harus HTTPS.';end if;
 end loop;
 for r in select value from jsonb_array_elements(p->'meetings') loop
  perform public.bumdes_text(r,'name');perform public.bumdes_text(r,'reference');perform public.bumdes_text(r,'participants');perform public.bumdes_text(r,'decision');perform public.bumdes_text(r,'followup');perform public.bumdes_day(r->>'date');
  if coalesce(r->>'status','') not in ('open','done') then raise exception 'Status agenda tidak valid.';end if;
 end loop;
 if (select count(*) from jsonb_array_elements(p->'journals'))<>(select count(distinct lower(trim(value->>'reference'))) from jsonb_array_elements(p->'journals')) then raise exception 'Nomor bukti jurnal harus unik.';end if;
 for j in select value from jsonb_array_elements(p->'journals') loop
  perform public.bumdes_text(j,'reference');perform public.bumdes_text(j,'description');
  if public.bumdes_day(j->>'date')>(now() at time zone 'Asia/Jakarta')::date then raise exception 'Transaksi tidak boleh di masa depan.';end if;
  if coalesce(j->>'due','')<>'' then perform public.bumdes_day(j->>'due');end if;
  if not exists(select 1 from jsonb_array_elements(p->'units') where value->>'id'=j->>'unitId') then raise exception 'Unit jurnal tidak ada.';end if;
  if coalesce(j->>'status','') not in ('draft','posted') or coalesce(j->>'source','') not in ('manual','stock') or coalesce(j->>'flow','') not in ('operating','investing','financing','transfer','noncash') then raise exception 'Status/sumber/arus jurnal tidak valid.';end if;
  if jsonb_typeof(j->'lines') is distinct from 'array' or jsonb_array_length(j->'lines') not between 2 and 100 then raise exception 'Jurnal harus memiliki 2–100 baris.';end if;
  d:=0;c:=0;cashnet:=0;hascash:=false;
  for l in select value from jsonb_array_elements(j->'lines') loop
   ac:=l->>'account';if ac is null or ac not in ('110','111','120','130','140','149','210','220','230','310','311','320','410','420','510','520','530','540','550') then raise exception 'Akun tidak valid.';end if;
   d:=d+public.bumdes_integer(l->'debit',0,100000000000000);c:=c+public.bumdes_integer(l->'credit',0,100000000000000);
   if ((l->>'debit')::numeric=0)=((l->>'credit')::numeric=0) then raise exception 'Baris hanya memiliki satu sisi positif.';end if;
   if ac='130' and j->>'source'<>'stock' then raise exception 'Persediaan hanya melalui mutasi produk.';end if;
   if ac in ('120','210') and not exists(select 1 from jsonb_array_elements(p->'contacts') where value->>'id'=j->>'partnerId') then raise exception 'Piutang/utang memerlukan mitra.';end if;
   if ac in ('110','111') then hascash:=true;cashnet:=cashnet+(l->>'debit')::numeric-(l->>'credit')::numeric;end if;
  end loop;
  if d<>c or d=0 or d>100000000000000 then raise exception 'Jurnal tidak seimbang atau melewati batas.';end if;debits:=debits+d;
  if not hascash and j->>'flow'<>'noncash' or hascash and cashnet=0 and j->>'flow'<>'transfer' or cashnet<>0 and j->>'flow' not in ('operating','investing','financing') then raise exception 'Klasifikasi arus kas tidak konsisten.';end if;
  if j->>'source'='stock' and not exists(select 1 from jsonb_array_elements(p->'movements') where value->>'id'=j->>'id') then raise exception 'Jurnal stok tanpa mutasi.';end if;
  if coalesce(j->>'reversalOf','')<>'' then
   select x.value into r from jsonb_array_elements(p->'journals') x where x.value->>'id'=j->>'reversalOf' and x.value->>'status'='posted' and x.value->>'source'='manual' and not x.value?'reversalOf';
   if r is null or j->>'source'<>'manual' or j->>'status'<>'posted' or j->>'unitId'<>r->>'unitId' or coalesce(j->>'partnerId','')<>coalesce(r->>'partnerId','') or j->>'flow'<>r->>'flow' then raise exception 'Referensi pembalik tidak valid.';end if;
   select jsonb_agg(jsonb_build_object('account',x->>'account','debit',x->'credit','credit',x->'debit')) into expected from jsonb_array_elements(r->'lines') x;
   if j->'lines'<>expected then raise exception 'Nilai pembalik harus persis kebalikan jurnal asli.';end if;
   if (select count(*) from jsonb_array_elements(p->'journals') x where x->>'reversalOf'=j->>'reversalOf')>1 then raise exception 'Jurnal sudah dibalik.';end if;
  end if;
 end loop;
 if debits>1000000000000000 then raise exception 'Akumulasi jurnal melebihi batas workspace Rp10 triliun.';end if;
 -- Recompute moving-average stock independently from browser and match atomic journals.
 for prod in select x from jsonb_array_elements(p->'products') x loop
  quantity:=0;stock_value:=0;lastday:='0001-01-01'::date;
  for m in select x from jsonb_array_elements(p->'movements') x where x->>'productId'=prod->>'id' loop
   if public.bumdes_day(m->>'date')<lastday then raise exception 'Mutasi harus berurutan menurut tanggal produk.';end if;lastday:=public.bumdes_day(m->>'date');
   perform public.bumdes_text(m,'reference');
   v:=public.bumdes_integer(m->'quantity',1,1000000000000);cost:=public.bumdes_integer(m->'cost',1,100000000000000);settlement:=m->>'settlement';
   if coalesce(m->>'kind','')='in' then
    if settlement is null or settlement not in ('110','111','210') then raise exception 'Pelunasan pembelian tidak valid.';end if;
    quantity:=quantity+v;stock_value:=stock_value+cost;
    expected:=jsonb_build_array(jsonb_build_object('account','130','debit',cost,'credit',0),jsonb_build_object('account',settlement,'debit',0,'credit',cost));
   elsif m->>'kind'='sale' then
    if v>quantity or quantity=0 or settlement is null or settlement not in ('110','111','120') then raise exception 'Stok kurang/pelunasan penjualan tidak valid.';end if;
    if cost<>(case when v=quantity then stock_value else round(stock_value*v/quantity) end) then raise exception 'HPP tidak sesuai rata-rata bergerak.';end if;
    d:=public.bumdes_integer(m->'revenue',1,100000000000000);quantity:=quantity-v;stock_value:=stock_value-cost;
    expected:=jsonb_build_array(jsonb_build_object('account',settlement,'debit',d,'credit',0),jsonb_build_object('account','410','debit',0,'credit',d),jsonb_build_object('account','510','debit',cost,'credit',0),jsonb_build_object('account','130','debit',0,'credit',cost));
   else raise exception 'Jenis mutasi tidak valid.';end if;
   select x into j from jsonb_array_elements(p->'journals') x where x->>'id'=m->>'id';
   if j is null or j->>'source'<>'stock' or j->>'status'<>'posted' or j->>'unitId'<>prod->>'unitId' or j->>'date'<>m->>'date' or j->>'reference' is distinct from m->>'reference' or coalesce(j->>'partnerId','')<>coalesce(m->>'partnerId','') or j->'lines'<>expected then raise exception 'Mutasi dan jurnal wajib cocok dan dibukukan bersama.';end if;
  end loop;
 end loop;
 for m in select x from jsonb_array_elements(p->'movements') x loop
  if not exists(select 1 from jsonb_array_elements(p->'products') x where x->>'id'=m->>'productId') then raise exception 'Produk mutasi tidak ada.';end if;
 end loop;
end$$;
revoke all on function public.bumdes_validate(jsonb) from public;
create or replace function public.bumdes_save(p_version integer,p_payload jsonb,p_action text) returns public.bumdes_workspace language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor public.bumdes_profiles;w public.bumdes_workspace;old jsonb;r jsonb;n jsonb;k text;j jsonb;
begin
 select * into actor from public.bumdes_profiles where id=auth.uid() and active;
 if actor.id is null or actor.role='supervisor' then raise exception 'Tidak memiliki akses tulis.';end if;
 select * into w from public.bumdes_workspace where id=1 for update;
 if p_version is distinct from w.version then raise exception 'Data berubah di perangkat lain. Perbarui data lalu ulangi perubahan Anda.';end if;
 if p_action is null or length(trim(p_action)) not between 1 and 1000 then raise exception 'Keterangan audit wajib.';end if;
 old:=w.payload;
 if actor.role<>'admin' and p_payload->'company' is distinct from old->'company' then raise exception 'Profil hanya administrator.';end if;
 if actor.role not in ('admin','director') then
  foreach k in array array['units','plans','documents','meetings'] loop
   if p_payload->k is distinct from old->k then raise exception 'Modul % memerlukan direktur/admin.',k;end if;
  end loop;
 end if;
 if actor.role not in ('admin','finance') then
  if p_payload->'assets' is distinct from old->'assets' or p_payload->'movements' is distinct from old->'movements' or p_payload->'closedThrough' is distinct from old->'closedThrough' then raise exception 'Aset, mutasi dan kunci periode memerlukan bendahara.';end if;
 end if;
 -- No deletion; history and references remain stable.
 foreach k in array array['units','contacts','products','assets','journals','plans','documents','meetings'] loop
  for r in select value from jsonb_array_elements(old->k) loop
   select value into n from jsonb_array_elements(p_payload->k) where value->>'id'=r->>'id';
   if n is null then raise exception 'Data tidak boleh dihapus; gunakan status nonaktif atau koreksi.';end if;
   if k='journals' and r->>'status'='posted' and n<>r then raise exception 'Jurnal dibukukan tidak boleh diubah.';end if;
   if k='products' and exists(select 1 from jsonb_array_elements(old->'movements') where value->>'productId'=r->>'id') and (n->>'unitId'<>r->>'unitId' or n->>'unit'<>r->>'unit') then raise exception 'Unit/satuan produk terkunci setelah mutasi.';end if;
   if k='plans' and r->>'status'='approved' and (n-array['progress','notes']) is distinct from (r-array['progress','notes']) then raise exception 'Dasar program disahkan terkunci.';end if;
  end loop;
 end loop;
 -- Mutations are append-only in their existing order; otherwise average cost could change.
 if jsonb_array_length(p_payload->'movements')<jsonb_array_length(old->'movements') or exists(select 1 from jsonb_array_elements(old->'movements') with ordinality o(v,i) where v is distinct from p_payload->'movements'->((i-1)::integer)) then raise exception 'Riwayat mutasi tidak boleh diubah/disusun ulang.';end if;
 for j in select value from jsonb_array_elements(p_payload->'journals') loop
  select value into r from jsonb_array_elements(old->'journals') where value->>'id'=j->>'id';
  if j is distinct from r then
   if old->>'closedThrough'<>'' and public.bumdes_day(j->>'date')<=public.bumdes_day(old->>'closedThrough') then raise exception 'Periode sudah dikunci.';end if;
   if j->>'status'='posted' and actor.role not in ('admin','finance') then raise exception 'Pembukuan memerlukan bendahara.';end if;
   if coalesce(j->>'reversalOf','')<>'' and not exists(select 1 from jsonb_array_elements(old->'journals') x where x->>'id'=j->>'reversalOf' and x->>'status'='posted') then raise exception 'Pembalik hanya untuk jurnal yang sudah dibukukan sebelumnya.';end if;
  end if;
 end loop;
 if p_payload->>'closedThrough' is distinct from old->>'closedThrough' then
  if p_payload->>'closedThrough'='' or (old->>'closedThrough'<>'' and public.bumdes_day(p_payload->>'closedThrough')<=public.bumdes_day(old->>'closedThrough')) then raise exception 'Tanggal kunci hanya dapat dimajukan.';end if;
  if exists(select 1 from jsonb_array_elements(p_payload->'journals') where value->>'status'='draft' and public.bumdes_day(value->>'date')<=public.bumdes_day(p_payload->>'closedThrough')) then raise exception 'Selesaikan draf sebelum mengunci periode.';end if;
 end if;
 perform public.bumdes_validate(p_payload);
 update public.bumdes_workspace set payload=p_payload,version=version+1 where id=1 returning * into w;
 insert into public.bumdes_audit(actor_id,actor_name,action) values(actor.id,actor.name,p_action);
 return w;
end$$;
revoke all on function public.bumdes_save(integer,jsonb,text) from public;grant execute on function public.bumdes_save(integer,jsonb,text) to authenticated;
create or replace function public.bumdes_set_profile(p_id uuid,p_name text,p_role text,p_active boolean) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare mail text;begin
 if public.bumdes_role() is distinct from 'admin' then raise exception 'Hanya administrator.';end if;
 if p_id=auth.uid() and (p_role<>'admin' or not p_active) then raise exception 'Tidak dapat menonaktifkan/mengurangi peran sendiri.';end if;
 select email into mail from auth.users where id=p_id;if mail is null then raise exception 'Buat akun di Authentication terlebih dahulu.';end if;
 insert into public.bumdes_profiles(id,name,email,role,active) values(p_id,p_name,mail,p_role,p_active) on conflict(id) do update set name=excluded.name,email=excluded.email,role=excluded.role,active=excluded.active;
 insert into public.bumdes_audit(actor_id,actor_name,action) values(auth.uid(),(select name from public.bumdes_profiles where id=auth.uid()),'Akses pengguna diubah: '||p_id::text||' / '||p_role||' / aktif='||p_active);
end$$;
revoke all on function public.bumdes_set_profile(uuid,text,text,boolean) from public;grant execute on function public.bumdes_set_profile(uuid,text,text,boolean) to authenticated;
insert into public.bumdes_workspace(id,payload) values(1,'{"company":{"name":"BUM Desa Sejahtera","village":"Desa Anda","address":"","legal":"","nib":"","ad":"","year":2026,"notes":""},"closedThrough":"","units":[{"id":"pusat","name":"Kantor pusat","manager":"Direktur","sector":"Administrasi","status":"active","description":"Administrasi dan penyertaan modal"}],"contacts":[],"products":[],"movements":[],"assets":[],"journals":[],"plans":[],"documents":[],"meetings":[]}'::jsonb) on conflict(id) do nothing;
commit;
