-- Jalankan SETELAH schema.sql dan setelah membuat akun di Authentication.
-- Ganti email di bawah dengan email akun admin Anda, lalu jalankan SELURUH blok.
-- Tidak membuat atau menyimpan password; password diatur melalui Supabase Authentication.
do $$
declare admin_id uuid;admin_email text:='GANTI_EMAIL_ADMIN_ANDA';
begin
 select id into admin_id from auth.users where lower(email)=lower(admin_email);
 if admin_id is null then raise exception 'Akun belum ditemukan. Buat akun di Authentication > Users, lalu ganti email pada script ini.';end if;
 insert into public.bumdes_profiles(id,name,email,role,active)
 values(admin_id,'Administrator BUM Desa',admin_email,'admin',true)
 on conflict(id) do update set name=excluded.name,email=excluded.email,role='admin',active=true;
end $$;
