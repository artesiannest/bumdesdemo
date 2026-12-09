# Pembaruan lanjutan

Konten kini dapat dikelola dari dashboard admin setelah migrasi 03. Instruksi pengeditan public-content.js di bawah berlaku sebagai fallback awal. Untuk penggunaan terbaru ikuti **PANDUAN ADMIN KONTEN DAN PENJUALAN.md**.

# Halaman publik BUMDes

Pembaruan 9 Desember 2026. Tampilan mengikuti jendela kanan pada screenshot referensi: navigasi putih, banner foto alam, kartu statistik, bagian profil berlatar lembut, layanan, produk, berita, ajakan kerja sama bergradasi hijau–biru, dan footer gelap. Foto ilustratif pengganti digunakan; bukan salinan aset Figma.

## Cara memasang di GitHub Pages yang sudah ada

1. Ekstrak ZIP ini.
2. Tambahkan atau ganti **index.html**, **app.js**, **public.css**, **public.js**, dan **public-content.js** pada folder yang sama dengan config.js di repositori GitHub Pages.
3. Pertahankan config.js milik proyek Anda, termasuk URL dan publishable key Supabase. Tetap pertahankan engine.js, style.css, dan icon.svg yang sudah ada.
4. Commit perubahan dan tunggu proses GitHub Pages selesai. Muat ulang dengan Ctrl+F5.
5. Buka alamat utama situs: sekarang tampil halaman publik. Tombol **Admin** membuka login pengelola di **#admin**. Di dalam ruang kerja tersedia tautan kembali ke halaman publik.
6. Tidak perlu menjalankan SQL, menghapus data, atau mengubah kebijakan RLS untuk pembaruan ini.

## Isi dan pengaturan

Edit **public-content.js** untuk mengganti nama, deskripsi, sejarah, visi/misi, pengurus, statistik, unit usaha, katalog, wisata, layanan, berita, foto, dan kontak. Semua isi file ini dapat dilihat pengunjung; jangan masukkan data keuangan internal atau kredensial.

Isi `whatsapp` dengan nomor internasional tanpa tanda +, misalnya nomor perusahaan yang diawali 62. Nomor bawaan kosong agar tidak menghubungi nomor fiktif. Setelah diisi, tombol Beli/Tanya, reservasi, serta layanan mengarahkan pengunjung ke WhatsApp dengan topik yang sesuai. Pengunjung sendiri melanjutkan pengiriman pesan. Pembayaran tidak diproses di situs.

Ubah `demo:true` menjadi `false` hanya setelah mengganti dan memverifikasi seluruh konten contoh. Angka statistik, harga, stok, artikel, destinasi, dan paket tidak berasal dari database operasional. Konten publik dikelola melalui file; belum ada editor konten publik di dashboard. Harga katalog menggunakan rupiah utuh, sedangkan mesin keuangan internal tetap menggunakan presisi yang sudah ada.

Foto dapat diganti dengan file lokal: simpan di folder assets lalu ubah nilai pada `images` menjadi `assets/nama-foto.jpg`. Foto bawaan dimuat dari Unsplash sehingga memerlukan internet. Jika gagal dimuat tersedia latar pengganti. Sumber lanskap: https://unsplash.com/photos/an-aerial-view-of-a-lush-green-rice-field-pp_PQJj8iWE dan https://unsplash.com/id/foto/pemandangan-udara-sawah-hijau-subur-5yGfRoGv6m8 . Foto produk dan artikel adalah ilustrasi, bukan foto barang atau kegiatan nyata.

## Fitur publik

- Beranda dengan tautan ke seluruh menu.
- Profil: sejarah, visi/misi, struktur pengelola, unit usaha, dan ruang penghargaan. Penghargaan bawaan kosong, tanpa klaim sertifikasi fiktif.
- Marketplace: pencarian, filter kategori (dropdown di mobile), dialog detail, dan tanya produk.
- Wisata: destinasi, dialog detail, paket, jadwal kegiatan contoh, fasilitas, dan kontak reservasi.
- Layanan: informasi kebutuhan layanan, kontak petugas, formulir HTTPS jika telah ditambahkan, dan FAQ.
- Berita: pencarian, kategori, dan dialog isi artikel.
- Admin: login 3D dan demo sistem pengelolaan yang sudah ada.

Pengajuan administrasi kependudukan tidak diproses atau diterbitkan BUMDes melalui halaman ini. Tracking menampilkan keterangan bahwa belum terhubung; tidak membuat status pengajuan palsu. Daftar formulir awal kosong agar tidak menyediakan dokumen resmi fiktif. Tambahkan dokumen yang sah dalam `forms` menggunakan objek `{name:'Nama formulir',url:'https://alamat-dokumen'}`.

## Pengujian dan batas verifikasi

Lulus pengujian enam halaman publik, pencarian, dialog, pengaturan kontak, berita, tracking, login, demo, dan kembali ke publik. Halaman publik tidak memanggil API workspace keuangan. Pengujian regresi mesin akuntansi, formulir internal, sinkronisasi, CAS, dan RLS juga lulus pada lingkungan pengujian lokal.

Diperiksa di browser desktop serta iframe simulasi HP 390 px dan tablet 768 px; menu mobile dan dropdown katalog berfungsi. Tidak ada overflow horizontal pada lebar konten 375 dan 753 px. Ini bukan pengujian pada perangkat fisik. Koneksi Supabase produksi dan deployment GitHub Pages milik Anda belum diuji langsung.
