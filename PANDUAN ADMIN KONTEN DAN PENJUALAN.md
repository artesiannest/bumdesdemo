# Dashboard Admin, Konten Publik, dan Penjualan

Pembaruan 9 Desember 2026. Dashboard mengikuti jendela kanan referensi: header putih, tab, kartu ringkasan, daftar pesanan, dan tabel produk. Pada HP, bagian konten memakai dropdown, sedangkan tabel digeser pada area tabel.

## Pemasangan pada proyek lama

1. Ekstrak ZIP. Unggah/ganti **index.html, app.js, engine.js, style.css, public.css, public.js, public-content.js, admin.css, admin.js, shop-core.js, icon.svg**, dan `.nojekyll` pada folder website GitHub Pages yang sama.
2. **Pertahankan config.js** milik proyek Anda. Jangan menimpa URL/publishable key yang benar. Mode harus `supabase` untuk penggunaan nyata. Tidak perlu npm untuk hosting ini.
3. Di Supabase Dashboard, periksa **nama proyek dan Project URL**, pastikan itu proyek **BUMDes yang dipakai config.js**, bukan database proyek lain.
4. Buka **SQL Editor → New query**. Buka **supabase/03_portal_dan_penjualan.sql** dari ZIP, salin **seluruh isi file**, tempel, lalu Run. Jangan menjalankan sebagian deklarasi fungsi.
5. Migrasi 03 membutuhkan schema.sql BUMDes yang sudah terpasang. Instalasi baru: jalankan schema.sql dan siapkan admin menurut PANDUAN ONLINE.md terlebih dahulu. Proyek lama: cukup migrasi 03.
6. Migrasi menambahkan **bumdes_portal**, **bumdes_orders**, RPC, RLS, serta bucket **bumdes-public**. Tidak menghapus data akuntansi lama.
7. Di Storage, pastikan **bumdes-public** tersedia. Foto pada bucket ini bersifat publik. Batas unggah 2 MB, JPG/PNG/WebP. Jangan mengunggah identitas pelanggan atau bukti pembayaran ke bucket ini.
8. Commit perubahan frontend, tunggu deployment Pages, lalu Ctrl+F5. Website → Admin → login akun aktif. Admin/direktur dapat mengelola konten; admin/direktur/bendahara dapat mengelola pesanan.
9. Jika tampil “Portal belum siap”, periksa hasil SQL, proyek, dan peran akun, lalu klik Perbarui. Jangan menonaktifkan RLS.

Migrasi dapat dijalankan ulang untuk objek yang dibuat paket ini. Konfigurasi bucket yang sudah ada dipertahankan. Jika bucket bernama sama sudah ada tetapi private atau batasnya berbeda, periksa terlebih dahulu. Blok Storage berjalan setelah transaksi tabel/fungsi; bila hanya Storage gagal, objek database sebelumnya dapat sudah terpasang.

## Mengelola konten

1. Buka **Manajemen Konten → Profil & pengaturan → Edit profil**. Isi nama, desa, tagline, WhatsApp internasional (62…), email, alamat, jam layanan, sejarah, visi, misi, dan foto hero.
2. Pilih bagian untuk mengelola **berita, destinasi, paket wisata, layanan, pengurus, unit usaha, formulir, penghargaan, dan statistik**. Pada HP tersedia dropdown bagian.
3. Unggah foto atau gunakan URL HTTPS/path lokal. Foto yang diunggah sudah tersedia secara publik walaupun kontennya masih draf. Berkas lama tidak ditimpa/dihapus otomatis ketika foto diganti.
4. **Simpan** menyimpan draf ke Supabase. Jika perangkat lain mengubah versi, server menolak penimpaan. Tutup editor, klik Perbarui, lalu terapkan kembali perubahan pada versi terbaru.
5. **Publikasikan Konten** menerbitkan seluruh draf sekaligus. Tinjau semua bagian sebelum menerbitkan.
6. Klik **Lihat Website** untuk meninjau hasil. Muat ulang bila perangkat lain baru menerbitkan perubahan.

Pengunjung hanya dapat membaca kolom **published**, bukan draf, pelanggan, catatan pesanan, atau keuangan. Editor produksi memulai katalog/pesanan kosong. public-content.js tetap menjadi fallback demonstrasi hingga ada konten terbit. Setelah mengisi data yang benar, nonaktifkan label demo pada profil dan publikasikan. Perubahan rutin selanjutnya dapat dilakukan dari dashboard.

Layanan administrasi resmi tetap mengikuti kewenangan pemerintah desa/instansi terkait. Modul ini tidak menambahkan penerbitan surat, penerimaan berkas kependudukan, atau tracking pengajuan resmi.

## Produk dan stok katalog

1. **Produk → Tambah Produk**: isi nama, kategori, harga per unit dalam **rupiah utuh**, stok tersedia, deskripsi, foto, dan status.
2. Simpan, kemudian publikasikan agar tampil pada marketplace umum.
3. Pilih **Arsipkan** lalu publikasikan untuk menonaktifkan produk. Produk tidak dihapus agar referensi pesanan terjaga.
4. Stok katalog adalah **stok tersedia untuk alokasi pesanan portal**, dengan unit bulat. Persediaan akuntansi tetap dikelola pada modul keuangan.
5. Stok tersedia berkurang saat pesanan dikonfirmasi dan kembali ketika pesanan dikonfirmasi dibatalkan. Pembayaran/penyelesaian tidak menguranginya lagi.
6. Penyesuaian stok melalui Edit Produk dilakukan setelah rekonsiliasi. Perubahan manual stok ditolak server selama produk memiliki pesanan dikonfirmasi/dibayar yang belum selesai.

Draf harga/stok menjadi dasar pesanan admin berikutnya; halaman publik tetap memakai versi terbit sebelumnya hingga dipublikasikan. Perubahan stok dari konfirmasi/pembatalan langsung memperbarui ketersediaan publik, tanpa menerbitkan perubahan harga atau konten draf lainnya.

## Penjualan dan pesanan

Pengunjung menanyakan produk melalui WhatsApp setelah nomor diatur. Pengelola mencatat pesanan dari WhatsApp/penjualan langsung melalui **Pesanan → Catat Pesanan**. Belum ada checkout, pembayaran otomatis, atau formulir pesanan anonim yang menulis ke database.

1. Isi nama pelanggan, telepon opsional, catatan/referensi, produk, dan jumlah. Produk sama tidak boleh diduplikasi pada beberapa baris; gabungkan jumlah.
2. Simpan sebagai **Draf**. Server menghitung total dari harga katalog dan mengunci snapshot nama, harga, serta jumlah dalam pesanan.
3. Detail → **Dikonfirmasi** setelah pesanan disepakati. Server mengunci data dan mengalokasikan stok secara atomik. Jika stok tidak cukup, seluruh perubahan ditolak.
4. **Dibayar** dipilih setelah pengelola memverifikasi pembayaran dari bukti yang sah. Ini verifikasi manual.
5. **Selesai** setelah penyerahan dipenuhi. Status final tidak dapat diubah melalui modul ini.
6. Draf/dikonfirmasi dapat **Dibatalkan**. Alokasi stok dilepas satu kali jika ada. Pesanan dibayar tidak dapat dibatalkan di modul ini; retur/refund mengikuti prosedur keuangan yang sesuai.

Harga produk yang berubah tidak mengubah pesanan lama. Jika pesanan draf keliru, batalkan dan buat yang baru. Detail pesanan tercatat tidak diedit diam-diam. Nomor pesanan dibuat otomatis. Perubahan dicatat pada jejak audit BUMDes.

## Keuangan dan analitik

**Keuangan & Operasional** membuka modul lama: laporan, jurnal, persediaan, mitra, aset, RKA, dokumen, dan musyawarah. Sidebar Ringkasan kembali ke dashboard admin baru.

**Pesanan portal tidak otomatis membuat jurnal atau mutasi persediaan akuntansi.** Bendahara tetap mencatat penerimaan, penjualan, HPP, pajak, dan pergerakan persediaan sesuai bukti pada modul keuangan, menggunakan nomor pesanan sebagai referensi. Status Dibayar tidak berarti sudah dibukukan. Rekonsiliasikan stok katalog dengan persediaan dan hindari pencatatan ganda.

Dashboard menampilkan jumlah pesanan, unit dibayar, nilai pesanan dibayar, dan yang perlu ditindaklanjuti. Tidak ada angka pengunjung/persentase pertumbuhan fiktif. Grafik garis memakai **bulan pembuatan pesanan yang saat ini berstatus dibayar/selesai**, bukan tanggal kas diterima. Ini bukan laporan laba, pendapatan, ataupun arus kas akuntansi. Modul menampilkan hingga **1.000 pesanan terbaru**, bukan arsip analitik tanpa batas.

## Akses dan multi perangkat

| Peran | Konten/produk | Pesanan |
| --- | --- | --- |
| Administrator / Direktur | Kelola, simpan, publikasikan | Kelola |
| Bendahara | Baca | Kelola |
| Operator / Pengawas | Baca | Tidak dapat membaca data pesanan |
| Pengunjung | Hanya konten terbit | Tidak dapat membaca data pelanggan/pesanan |

Izin modul keuangan tetap mengikuti peran yang sudah ada. Mode Supabase memakai database bersama; klik **Perbarui** untuk mengambil perubahan portal/pesanan perangkat lain. Portal memakai pembaruan manual dan konflik versi, bukan polling otomatis modul akuntansi.

Mode demo menyimpan data di browser/perangkat yang sama dan menyediakan tiga pesanan fiktif. Foto demo maksimal 500 KB; keseluruhan JSON konten maksimal 1 MB. Untuk operasional gunakan Supabase Storage.

## Pengujian

Lulus pengujian mesin akuntansi lama, UI internal/publik, dan portal. PostgreSQL lokal memverifikasi migrasi ulang, role, RLS, anonim hanya published, CAS, harga server, stok tidak cukup, pelepasan stok, larangan edit stok saat pesanan aktif, snapshot harga, dan status final. UI diuji untuk semua tab/editor, produk, publikasi berita ke halaman umum, siklus pesanan, grafik, dan akses keuangan.

Browser desktop dan simulasi viewport HP/tablet diperiksa; bukan perangkat fisik. Deployment Pages serta database dan Storage Supabase produksi belum diuji langsung. Setelah pemasangan, lakukan transaksi uji terkontrol sebelum penggunaan operasional.
