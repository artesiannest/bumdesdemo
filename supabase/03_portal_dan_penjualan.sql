-- Jalankan SELURUH file setelah schema.sql, pada proyek Supabase BUMDes yang benar.
-- Menambahkan tabel baru tanpa menghapus atau mengubah data akuntansi lama.
begin;
create table if not exists public.bumdes_portal (
 id integer primary key check(id=1), draft jsonb not null default '{}'::jsonb,
 published jsonb not null default '{}'::jsonb, version integer not null default 1,
 updated_at timestamptz not null default now()
);
create table if not exists public.bumdes_orders (
 id uuid primary key default gen_random_uuid(), code text not null unique,
 customer text not null, phone text not null default '', notes text not null default '',
 items jsonb not null, total bigint not null check(total>=0),
 status text not null check(status in ('draft','confirmed','paid','completed','cancelled')),
 version integer not null default 1, created_by uuid references auth.users(id),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.bumdes_portal enable row level security;
alter table public.bumdes_orders enable row level security;
revoke all on public.bumdes_portal, public.bumdes_orders from public,anon,authenticated;
grant select(published) on public.bumdes_portal to anon;
grant select on public.bumdes_portal,public.bumdes_orders to authenticated;
drop policy if exists bumdes_portal_public on public.bumdes_portal;
create policy bumdes_portal_public on public.bumdes_portal for select to anon using(true);
drop policy if exists bumdes_portal_staff on public.bumdes_portal;
create policy bumdes_portal_staff on public.bumdes_portal for select to authenticated using(public.bumdes_role() is not null);
drop policy if exists bumdes_orders_staff on public.bumdes_orders;
create policy bumdes_orders_staff on public.bumdes_orders for select to authenticated using(public.bumdes_role() in ('admin','director','finance'));
insert into public.bumdes_portal(id) values(1) on conflict(id) do nothing;

create or replace function public.bumdes_portal_validate(p jsonb) returns void
language plpgsql set search_path=public,pg_temp as $$
declare k text; x jsonb; seen text[]:='{}';
begin
 if jsonb_typeof(p)<>'object' or octet_length(p::text)>1000000 then raise exception 'Konten tidak valid atau terlalu besar (maks. 1 MB).'; end if;
 for k in select jsonb_object_keys(p) loop
  if not k=any(array['name','village','demo','tagline','description','history','vision','missions','whatsapp','email','address','hours','stats','images','units','team','awards','products','destinations','tours','services','forms','news']) then raise exception 'Kolom konten tidak dikenal: %',k; end if;
 end loop;
 if coalesce(length(p->>'name'),0) not between 1 and 160 then raise exception 'Nama BUMDes wajib diisi (maks. 160 karakter).'; end if;
 for k in select unnest(array['missions','stats','units','team','awards','products','destinations','tours','services','forms','news']) loop
  if jsonb_typeof(p->k) is distinct from 'array' or jsonb_array_length(p->k)>200 then raise exception 'Daftar % tidak valid (maks. 200 baris).',k; end if;
 end loop;
 if jsonb_typeof(p->'images') is distinct from 'object' then raise exception 'Daftar gambar tidak valid.';end if;
 for k in select unnest(array['stats','team','units']) loop
  for x in select value from jsonb_array_elements(p->k) loop
   if jsonb_typeof(x) is distinct from 'array' or jsonb_array_length(x)<2 then raise exception 'Struktur % tidak valid.',k;end if;
  end loop;
 end loop;
 for k in select unnest(array['news','destinations','tours','services','forms','awards']) loop
  for x in select value from jsonb_array_elements(p->k) loop
   if jsonb_typeof(x) is distinct from 'object' or coalesce(length(coalesce(x->>'name',x->>'title')),0)=0 then raise exception 'Nama/judul % wajib diisi.',k;end if;
   if k='news' and (coalesce(x->>'date','')!~'^[0-9]{4}-[0-9]{2}-[0-9]{2}$' or coalesce(length(x->>'category'),0)=0) then raise exception 'Tanggal/kategori berita wajib diisi.';end if;
   if k='destinations' and jsonb_typeof(x->'tags') is distinct from 'array' then raise exception 'Tag destinasi tidak valid.';end if;
   if k='services' and jsonb_typeof(x->'requirements') is distinct from 'array' then raise exception 'Persyaratan layanan tidak valid.';end if;
   if k='tours' and (jsonb_typeof(x->'includes') is distinct from 'array' or jsonb_typeof(x->'itinerary') is distinct from 'array' or coalesce(x->>'price','')!~'^[0-9]+$' or (x->>'price')::numeric>1000000000) then raise exception 'Paket wisata tidak valid.';end if;
   if k='forms' and coalesce(x->>'url','')!~'^https://' then raise exception 'URL formulir harus HTTPS.';end if;
  end loop;
 end loop;

 for x in select value from jsonb_array_elements(p->'products') loop
  if coalesce(x->>'id','')!~'^[a-zA-Z0-9_-]{1,80}$' or (x->>'id')=any(seen) then raise exception 'ID produk kosong/duplikat/tidak valid.';end if;
  seen:=array_append(seen,x->>'id');
  if x ? 'active' and jsonb_typeof(x->'active') is distinct from 'boolean' then raise exception 'Status produk harus boolean.';end if;
  if coalesce(length(x->>'name'),0) not between 1 and 160 or coalesce(length(x->>'category'),0) not between 1 and 80 then raise exception 'Nama/kategori produk wajib diisi.';end if;
  if coalesce(x->>'price','')!~'^[0-9]+$' or (x->>'price')::numeric>1000000000 or coalesce(x->>'stock','')!~'^[0-9]+$' or (x->>'stock')::numeric>1000000 then raise exception 'Harga/stok harus bilangan bulat dalam batas yang diizinkan.';end if;
 end loop;
end$$;
revoke all on function public.bumdes_portal_validate(jsonb) from public,anon,authenticated;

create or replace function public.bumdes_portal_save(p_version integer,p_payload jsonb,p_publish boolean default false)
returns public.bumdes_portal language plpgsql security definer set search_path=public,pg_temp as $$
declare r public.bumdes_portal; prod jsonb; oldprod jsonb; reserved bigint;
begin
 if coalesce(public.bumdes_role(),'') not in ('admin','director') then raise exception 'Hanya administrator/direktur dapat mengelola konten.';end if;
 perform public.bumdes_portal_validate(p_payload);
 select * into r from public.bumdes_portal where id=1 for update;
 if r.version is distinct from p_version then raise exception 'Konten berubah di perangkat lain. Muat ulang sebelum menyimpan.';end if;
 -- Stock changes go through order transactions after the catalog has been initialized.
 for oldprod in select value from jsonb_array_elements(coalesce(r.draft->'products','[]'::jsonb)) loop
  select value into prod from jsonb_array_elements(p_payload->'products') where value->>'id'=oldprod->>'id';
  select count(*) into reserved from public.bumdes_orders o where o.status in ('confirmed','paid','completed') and exists(select 1 from jsonb_array_elements(o.items) i where i->>'productId'=oldprod->>'id');
  if prod is not null and (prod->>'stock')::bigint<>(oldprod->>'stock')::bigint and exists(select 1 from public.bumdes_orders o where o.status in ('confirmed','paid') and exists(select 1 from jsonb_array_elements(o.items) i where i->>'productId'=oldprod->>'id')) then raise exception 'Stok produk dengan pesanan aktif tidak boleh diubah.';end if;
  if reserved>0 and prod is null then raise exception 'Produk yang sudah dipesan tidak boleh dihapus. Nonaktifkan produk.';end if;
 end loop;
 update public.bumdes_portal set draft=p_payload,
  published=case when p_publish then jsonb_set(p_payload,'{products}',coalesce((select jsonb_agg(value) from jsonb_array_elements(p_payload->'products') where coalesce((value->>'active')::boolean,true)),'[]'::jsonb)) else published end,
  version=version+1,updated_at=now() where id=1 returning * into r;
 insert into public.bumdes_audit(actor_id,actor_name,action) values(auth.uid(),(select name from bumdes_profiles where id=auth.uid()),case when p_publish then 'Konten portal dipublikasikan' else 'Draf konten portal disimpan' end);
 return r;
end$$;
revoke all on function public.bumdes_portal_save(integer,jsonb,boolean) from public,anon;
grant execute on function public.bumdes_portal_save(integer,jsonb,boolean) to authenticated;

create or replace function public.bumdes_order_save(p_id uuid,p_version integer,p_customer text,p_phone text,p_notes text,p_items jsonb,p_status text)
returns public.bumdes_orders language plpgsql security definer set search_path=public,pg_temp as $$
declare r public.bumdes_orders; site public.bumdes_portal; i jsonb; product jsonb; items jsonb:='[]'; seen text[]:='{}'; q bigint; total_value bigint:=0; old_reserved boolean:=false; new_reserved boolean; diff bigint; products jsonb; pubproducts jsonb;
begin
 if coalesce(public.bumdes_role(),'') not in ('admin','director','finance') then raise exception 'Akses penjualan hanya untuk administrator, direktur, dan bendahara.';end if;
 if p_status not in ('draft','confirmed','paid','completed','cancelled') or p_status is null then raise exception 'Status tidak valid.';end if;
 if coalesce(length(trim(p_customer)),0) not between 1 and 160 or coalesce(length(p_phone),0)>80 or coalesce(length(p_notes),0)>2000 then raise exception 'Data pelanggan tidak valid.';end if;
 -- Always lock portal first: serialize stock reservation and avoid overselling.
 select * into site from public.bumdes_portal where id=1 for update;
 if p_id is not null then
  select * into r from public.bumdes_orders where id=p_id for update;
  if not found or r.version is distinct from p_version then raise exception 'Pesanan tidak ditemukan atau berubah. Muat ulang.';end if;
  if r.status in ('completed','cancelled') then raise exception 'Pesanan final tidak dapat diubah.';end if;
  if not ((r.status='draft' and p_status in ('confirmed','cancelled')) or (r.status='confirmed' and p_status in ('paid','cancelled')) or (r.status='paid' and p_status='completed')) then raise exception 'Transisi status tidak diizinkan.';end if;
  items:=r.items;total_value:=r.total;old_reserved:=r.status in ('confirmed','paid','completed');
 else
  if p_status<>'draft' then raise exception 'Pesanan baru harus berstatus draf.';end if;
  if jsonb_typeof(p_items) is distinct from 'array' or jsonb_array_length(p_items) not between 1 and 100 then raise exception 'Isi 1–100 item pesanan.';end if;
  for i in select value from jsonb_array_elements(p_items) loop
   if coalesce(i->>'productId','')=any(seen) then raise exception 'Produk duplikat pada pesanan.';end if;
   seen:=array_append(seen,i->>'productId');
   if coalesce(i->>'qty','')!~'^[1-9][0-9]*$' or (i->>'qty')::numeric>10000 then raise exception 'Jumlah harus 1–10000 unit.';end if;
   q:=(i->>'qty')::bigint;
   select value into product from jsonb_array_elements(coalesce(site.draft->'products','[]'::jsonb)) where value->>'id'=i->>'productId';
   if product is null or not coalesce((product->>'active')::boolean,true) then raise exception 'Produk tidak tersedia.';end if;
   items:=items||jsonb_build_array(jsonb_build_object('productId',product->>'id','name',product->>'name','qty',q,'price',(product->>'price')::bigint));
   total_value:=total_value+q*(product->>'price')::bigint;
  end loop;
 end if;
 if total_value>9000000000000 then raise exception 'Total pesanan terlalu besar.';end if;
 new_reserved:=p_status in ('confirmed','paid','completed');
 if new_reserved<>old_reserved then
  products:=site.draft->'products';pubproducts:=coalesce(site.published->'products','[]'::jsonb);
  for i in select value from jsonb_array_elements(items) loop
   q:=(i->>'qty')::bigint;diff:=case when new_reserved then -q else q end;
   select value into product from jsonb_array_elements(products) where value->>'id'=i->>'productId';
   if product is null or (new_reserved and (not coalesce((product->>'active')::boolean,true) or (product->>'stock')::bigint<q)) then raise exception 'Stok tidak cukup / produk nonaktif: %',i->>'name';end if;
   products:=(select jsonb_agg(case when value->>'id'=i->>'productId' then jsonb_set(value,'{stock}',to_jsonb((value->>'stock')::bigint+diff)) else value end) from jsonb_array_elements(products));
   -- Publish only inventory availability changes, never unpublished content or prices.
   pubproducts:=coalesce((select jsonb_agg(case when value->>'id'=i->>'productId' then jsonb_set(value,'{stock}',to_jsonb((product->>'stock')::bigint+diff)) else value end) from jsonb_array_elements(pubproducts)),'[]'::jsonb);
  end loop;
  update public.bumdes_portal set draft=jsonb_set(draft,'{products}',products),published=case when published ? 'products' then jsonb_set(published,'{products}',pubproducts) else published end,version=version+1,updated_at=now() where id=1;
 end if;
 if p_id is null then
  insert into public.bumdes_orders(code,customer,phone,notes,items,total,status,created_by)
  values('ORD-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,14)),trim(p_customer),coalesce(p_phone,''),coalesce(p_notes,''),items,total_value,'draft',auth.uid()) returning * into r;
 else
  update public.bumdes_orders set status=p_status,version=version+1,updated_at=now() where id=p_id returning * into r;
 end if;
 insert into public.bumdes_audit(actor_id,actor_name,action) values(auth.uid(),(select name from bumdes_profiles where id=auth.uid()),'Pesanan '||r.code||' / '||r.status);
 return r;
end$$;
revoke all on function public.bumdes_order_save(uuid,integer,text,text,text,jsonb,text) from public,anon;
grant execute on function public.bumdes_order_save(uuid,integer,text,text,text,jsonb,text) to authenticated;
commit;

-- Upload foto publik (blok ini khusus Supabase Storage).
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('bumdes-public','bumdes-public',true,2097152,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
drop policy if exists bumdes_public_images_insert on storage.objects;
create policy bumdes_public_images_insert on storage.objects for insert to authenticated
with check(bucket_id='bumdes-public' and public.bumdes_role() in ('admin','director'));
-- Foto yang diunggah sengaja bersifat publik. Tidak ada izin menimpa/menghapus berkas lama.
