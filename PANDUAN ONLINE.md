# Memasang Desa Niaga di GitHub Pages + Supabase

Anda tidak perlu menjalankan npm atau PowerShell untuk pemasangan ini.

## 1. Buat database Supabase

1. Buka https://supabase.com/dashboard dan masuk ke akun Anda.
2. Buat **New project**. Pilih organisasi, isi nama misalnya `bumdes-sukamaju`, buat password database, pilih region yang sesuai lalu tunggu project siap. Simpan password database secara pribadi; password ini bukan password login aplikasi.
3. Buka **SQL Editor → New query**.
4. Di folder hasil ekstrak ZIP, buka `supabase/schema.sql` menggunakan Notepad/VS Code.
5. Salin SELURUH isi file, tempel ke SQL Editor lalu klik **Run**. Jangan menyalin hanya bagian tengah `declare`, `begin`, atau loop.
6. Periksa Table Editor: `bumdes_profiles`, `bumdes_workspace` dan `bumdes_audit` harus tersedia. Workspace awal kosong sudah dibuat. Jangan menonaktifkan RLS.

Script hanya membuat tabel berawalan `bumdes_`; tidak menghapus tabel RAB atau proyek lain. Untuk pemisahan akses dan kapasitas, sebaiknya gunakan project Supabase tersendiri untuk BUM Desa ini. Satu workspace = satu BUM Desa; semua akun aktif dapat melihat data workspace sesuai peran. Tidak mendukung isolasi data antar-BUM Desa atau pembatasan unit per operator.

## 2. Buat akun administrator

1. Buka **Authentication → Users**.
2. Gunakan **Add user / Create user** sesuai tampilan dashboard. Isi email Anda dan password yang kuat. Jika membuat akun manual, aktifkan konfirmasi email sesuai pilihan yang tersedia agar akun siap login. Jangan memakai password database sebagai password akun.
3. Buka file `supabase/02_admin_awal.sql`.
4. Ganti `GANTI_EMAIL_ADMIN_ANDA` dengan email yang sama persis dengan akun tadi. Pertahankan tanda petik tunggal SQL; jika email mengandung tanda petik, gandakan tanda petiknya.
5. Salin seluruh file ke SQL Editor lalu Run. Ini menghubungkan akun Authentication ke peran admin aplikasi. Jangan menggunakan script ini untuk akun yang tidak boleh menjadi admin.
6. Pada pengaturan Authentication, nonaktifkan pendaftaran publik jika tidak dibutuhkan. Aplikasi tidak menyediakan formulir signup.

## 3. Sambungkan frontend

1. Pada dashboard project, cari **Project URL** dan **Publishable key** melalui **Connect** atau **Project Settings / API Keys** sesuai tampilan dashboard Anda.
2. Buka `config.js` dalam folder hasil ekstrak.
3. Ubah menjadi:

```js
window.BUMDES_CONFIG = {
  mode: 'supabase',
  supabaseUrl: 'https://PROJECT_ANDA.supabase.co',
  publishableKey: 'PUBLISHABLE_KEY_PROJECT_ANDA'
};
```

4. Ganti kedua placeholder dengan nilai dari PROJECT YANG SAMA. `supabaseUrl` tanpa `/rest/v1` dan tanpa trailing slash. Kode mendukung publishable key dan legacy anon key yang masih diaktifkan project.
5. Jangan memasukkan password database, connection string PostgreSQL, secret key atau service_role key ke config.js. Publishable key memang dipakai browser; perlindungan data ditegakkan oleh login, RLS dan RPC.

## 4. Upload ke GitHub Pages

1. Masuk GitHub. Buat repository misalnya `BUMDes-Desa-Niaga`.
2. Pilih **Add file → Upload files**.
3. Unggah berkas frontend berikut DI ROOT repository, bukan di dalam folder bertingkat:
   - `index.html`
   - `style.css`
   - `icon.svg`
   - `config.js` yang sudah Anda sesuaikan
   - `engine.js`
   - `app.js`
   - `.nojekyll` bila terlihat di File Explorer (berkas kosong, opsional untuk frontend ini).
4. Jangan upload ZIP saja. GitHub Pages harus bisa menemukan `index.html` langsung pada folder publikasinya. Folder SQL dan panduan tidak perlu dipublikasikan.
5. Klik **Commit changes**.
6. Buka **Settings → Pages**. Pada Build and deployment pilih **Deploy from a branch**, branch `main`, folder `/(root)`, lalu **Save**.
7. Tunggu deployment selesai. Periksa tab **Actions** bila masih proses. Buka URL yang ditampilkan GitHub Pages; jangan menebak URL jika repository memakai custom domain.
8. Bila pengaturan Authentication membutuhkan Site URL, isi URL Pages tadi pada **Authentication → URL Configuration → Site URL**. Aplikasi menggunakan login password langsung; tidak memerlukan callback OAuth atau Edge Function.
9. Di halaman aplikasi, masukkan email admin dan password AKUN Authentication Anda. Klik **Masuk ke ruang kerja**. Demo interaktif selalu terpisah dari login online, meskipun tersedia pada halaman yang sama.

## 5. Pengguna tambahan

1. Buat akun email/password di Supabase Authentication seperti pada langkah 2. Jangan berbagi satu akun admin.
2. Salin UUID akun tersebut dari daftar Users.
3. Masuk aplikasi sebagai admin → **Pengaturan & jejak audit → Kelola akses profil**.
4. Tempel UUID, isi nama, pilih peran dan status aktif, lalu simpan. Email diambil server dari Authentication.
5. Pilihan peran:

| Peran | Akses tulis |
|---|---|
| Administrator | Semua modul, profil dan akses pengguna |
| Direktur | Unit, program, dokumen, musyawarah, mitra/produk dan draf jurnal |
| Bendahara | Mitra/produk, draf/pembukuan/pembalik, stok, register aset, kunci periode |
| Operator | Mitra/produk dan draf jurnal |
| Pengawas / penasihat | Membaca laporan dan data; tidak menulis |

Pengguna aktif membaca satu workspace bersama. Peran bukan pengganti kewenangan formal menurut AD/ART. Admin tidak bisa menonaktifkan atau menurunkan perannya sendiri melalui aplikasi.

## 6. Mengisi data awal dengan benar

1. Isi profil badan hukum, NIB, desa dan referensi AD/ART. Tambahkan kebijakan akuntansi pada catatan.
2. Daftarkan unit/segmen internal dan PIC. Daftarkan mitra dan produk.
3. Tentukan tanggal mulai pembukuan dan verifikasi saldo awal bersama pengelola keuangan.
4. Buat jurnal saldo awal selain persediaan: setiap aset, kewajiban dan modal harus punya akun lawan dan jurnal seimbang. Jangan mengakui modal sebagai pendapatan.
5. Persediaan awal perlu dicatat melalui mutasi produk. Versi ini menyediakan pembelian dengan akun lawan kas/bank/utang; untuk migrasi persediaan lama gunakan akun utang mitra migrasi dan jurnal reklasifikasi utang ke akun saldo awal yang tepat. Konsultasikan jurnal migrasi dengan akuntan agar tidak menggandakan pembelian/kas/modal.
6. Register aset tidak membuat jurnal perolehan. Catat debit 140 dan akun lawan yang sesuai secara terpisah. Penyusutan periodik debit 540, kredit 149; simpan perhitungan pendukung.
7. Periksa **Laporan → Neraca saldo**, **Posisi keuangan**, dan **Arus kas**. Selisih posisi dan rekonsiliasi kas harus nol; nol tidak menjamin seluruh akun sudah diklasifikasikan benar.
8. Cadangkan data JSON setelah pemeriksaan. Pemulihan melalui aplikasi hanya tersedia untuk admin pada workspace baru/kosong, bukan menimpa data aktif.

## 7. Mengoperasikan dari HP dan beberapa perangkat

Buka URL Pages yang sama dari Chrome Android atau Safari. Tombol menu membuka sidebar; X/area luar menutupnya. Tabel lebar digeser secara horizontal di dalam panel. Formulir menyesuaikan menjadi satu kolom.

Online: data tersimpan di Supabase. Data diperbarui setiap 45 detik saat tab aktif, dengan penundaan selama mengisi formulir. Klik **Perbarui data** untuk mengambil perubahan perangkat lain segera. Sistem menolak penyimpanan jika versi berubah; perbarui lalu ulangi perubahan, bukan menimpa data orang lain. Tidak ada realtime subscription atau sinkronisasi offline otomatis.

Demo: tersimpan pada browser/perangkat masing-masing dan tidak tersinkron ke Supabase. Penghapusan data browser juga menghapus data demo. Session login online berada di sessionStorage tab browser; hindari penggunaan pada perangkat umum tanpa keluar.

## 8. Jika ada kendala

| Pesan / kondisi | Periksa |
|---|---|
| Belum diaktifkan administrator | Akun Auth harus punya `bumdes_profiles` dengan UUID yang sama dan active=true |
| Invalid login credentials | Gunakan email/password Auth, bukan password database; periksa email sudah terkonfirmasi |
| Workspace belum disiapkan | Jalankan SELURUH schema.sql pada project yang sama dengan config.js |
| Could not find function | Pastikan schema selesai dijalankan. Tunggu pembaruan cache Data API lalu coba ulang |
| RLS / permission denied | Jangan mematikan RLS. Periksa akun aktif, peran dan schema RPC |
| Halaman 404 | `index.html` harus berada di root branch/folder yang dipilih Pages |
| Tampilan lama | Ctrl+F5 atau muat ulang tanpa cache setelah commit/deployment selesai |
| Data berubah di perangkat lain | Klik Perbarui data, buka lagi formulir dan ulangi perubahan |
| Periode dikunci | Gunakan tanggal koreksi setelah tanggal kunci. Tidak ada pembukaan periode di UI |
| Stok kurang/HPP tidak sesuai | Periksa urutan mutasi; jangan mengubah riwayat atau jurnal stok secara terpisah |

Dokumentasi resmi:
- https://supabase.com/docs/guides/getting-started/api-keys
- https://supabase.com/docs/guides/database/postgres/row-level-security
- https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site
