# Pemeriksaan Desa Niaga 1.0

Tanggal: 9 Desember 2026.

## Yang sudah diuji

- Sintaks engine.js dan app.js valid.
- 11 tampilan utama dirender dan 7 tab laporan dapat dibuka.
- 10 formulir data dapat dibuka; draf jurnal dapat disimpan lalu dibukukan.
- Posisi keuangan, arus kas dan perubahan ekuitas data demo berselisih nol.
- Input uang maksimal 2 desimal, volume 3 desimal; input negatif/scientific notation/tidak valid ditolak engine.
- 100 rangkaian pembelian/penjualan: stok sama dengan buku besar, jurnal selalu seimbang, kas sesuai arus kas. Penjualan habis tidak menyisakan nilai persediaan.
- Schema dan fungsi SQL dikompilasi/dijalankan pada PGlite (PostgreSQL lokal).
- Data demo penuh diterima validator server.
- Pengawas ditolak menulis; operator tidak dapat posting atau memutasi stok; bendahara tidak dapat mengubah profil perusahaan. Akses tabel langsung dibatasi.
- Jurnal tidak seimbang, pemalsuan HPP walaupun jurnal ikut diubah, penghapusan/ubah jurnal dibukukan, pengubahan riwayat mutasi dan perubahan unit produk bermutasikan ditolak.
- Pembalik sesuai nilai asli diterima, penguncian periode bekerja, tanggal kunci tidak dapat dikosongkan/null.
- Konflik versi dari penyimpanan perangkat lain ditolak.
- Cetak struk dibuat dan dibersihkan sesudah afterprint.
- Browser desktop: login demo, dashboard, laba rugi dan rekonsiliasi arus kas diperiksa langsung.
- Browser dengan iframe 390px: login, dashboard, sidebar buka/tutup dan formulir jurnal diperiksa. Area konten 375px setelah scrollbar memiliki scrollWidth 375px; tabel lebar berada dalam panel yang dapat digeser.

## Batas verifikasi

Belum menghubungkan ke proyek Supabase milik pengguna, belum menguji email Authentication nyata, dan belum menerbitkan ke repository GitHub Pages pengguna. Pengujian mobile menggunakan ukuran viewport browser, bukan perangkat fisik Android/iPhone. Tidak melakukan audit keamanan independen, uji beban, atau sertifikasi akuntansi/kepatuhan.

## Mengulang pemeriksaan kode (opsional bagi pengembang)

Pemakaian aplikasi tidak membutuhkan npm. Untuk pengembang yang ingin mengulang pengujian, gunakan Node.js yang didukung jsdom 31 (Node 22.22.2+ pada jalur 22, Node 24.15.0+ pada jalur 24, atau Node 26+) pada folder paket, jalankan `npm install` lalu `npm test`. Dependensi hanya untuk pengujian; jangan unggah node_modules ke GitHub Pages. Tes menggunakan database sementara di memori dan data fiktif, tidak meminta connection string atau mengakses database operasional.


## Responsif dan sinkronisasi
Pemeriksaan terbaru dan batas verifikasi tercantum di **PANDUAN MULTI DEVICE.md**. Tes otomatis tambahan tersedia di `tests/responsive-test.cjs`.


## Halaman publik 9 Desember 2026

Lulus public-test.cjs: enam rute publik, tanpa request API privat, pencarian katalog, detail produk, kontak kosong/WhatsApp, tracking belum terhubung, artikel, login dan demo, kembali ke publik. Browser desktop dan simulasi HP/tablet diperiksa. Lihat PEMBARUAN HALAMAN PUBLIK.md.


## Admin, CMS, dan pesanan

Tambahan: shop-test.cjs, portal-sql-test.mjs, admin-test.cjs. Lulus siklus status, alokasi/pengembalian stok, penolakan stok tidak cukup, harga server, snapshot, CAS, peran dan anon published-only, migrasi ulang, seluruh editor, publikasi ke portal, grafik dan akses keuangan. Browser desktop dan simulasi HP diperiksa. Belum diuji pada Supabase produksi.
