# Halaman login modern dan 3D

Halaman login Desa Niaga kini menggunakan latar hijau lembut, kartu login dengan bayangan halus, ilustrasi kawasan desa tiga dimensi, serta kartu informasi mengambang. Ilustrasi dibangun dengan CSS perspective dan transform-style preserve-3d, bukan WebGL atau unduhan gambar tambahan.

Desktop menampilkan ilustrasi dan kartu login berdampingan. HP menampilkan ilustrasi di atas dan kartu login di bawah; ukuran mengikuti layar. Animasi ringan mengikuti pengaturan prefers-reduced-motion pada perangkat.

## Memasang

1. Ganti `index.html`, `app.js` dan `style.css` pada GitHub Pages.
2. Pertahankan `config.js` yang sudah terhubung ke Supabase, serta `engine.js` dan `icon.svg` yang sudah ada.
3. Tunggu deployment selesai, lalu muat ulang tanpa cache (Ctrl+F5 pada Windows).

Tidak ada query SQL, perubahan password, perubahan akun atau reset data. Form login, tombol lihat kata sandi dan demo interaktif tetap memakai alur sebelumnya.

## Pemeriksaan

Login desktop dan ukuran HP 390px diperiksa di browser. Halaman tidak melebar melebihi viewport; posisi ilustrasi disesuaikan saat diskalakan. Pemeriksaan DOM untuk satu form login, input, tombol tampilkan password, ilustrasi dan tombol demo lulus. Tes formulir sistem dan sinkronisasi tetap lulus. Belum diterapkan pada situs pengguna dan tidak menguji login ke akun Supabase pengguna.
