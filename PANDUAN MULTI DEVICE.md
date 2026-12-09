# Pembaruan responsif dan beberapa perangkat

## Memasang pada situs yang sudah ada

1. Ekstrak ZIP terbaru.
2. Ganti `index.html`, `app.js` dan `style.css` di lokasi frontend GitHub Pages yang sama.
3. Pertahankan `config.js` Anda yang sudah terhubung ke Supabase. `engine.js`, `icon.svg` dan database yang sudah digunakan tetap dipertahankan.
4. Tunggu deployment selesai. Muat ulang dengan Ctrl+F5 di Windows atau reload tanpa cache pada browser lain.

Tidak memerlukan query SQL baru, reset database, penghapusan data atau impor ulang data contoh. Untuk pemasangan pertama, tetap gunakan PANDUAN ONLINE.md.

## Tampilan menurut perangkat

- Desktop di atas 1024px: sidebar tetap di sisi kiri.
- Tablet dan HP sampai 1024px: tombol menu membuka navigasi samping. Tutup dengan X, area luar, atau Escape. Fokus keyboard dibatasi ke menu ketika terbuka.
- HP sampai 680px: formulir satu kolom, tombol aksi dialog mudah dijangkau, baris jurnal menampilkan akun di atas debit/kredit. Tabel lebar bergeser di panel masing-masing.
- Layar sampai 360px: kartu ringkasan menjadi satu kolom dan header dipadatkan.
- Formulir dan menu mengunci scroll halaman belakang. Dialog mengikuti tinggi layar. Input 16px pada HP membantu menghindari pembesaran otomatis saat fokus di browser mobile.

## Data bersama

Semua perangkat harus membuka URL aplikasi yang sama dan `config.js` harus memakai `mode:'supabase'`, dengan Project URL dan publishable key dari project Supabase yang sama. Masuk dengan akun yang memiliki profil aktif dan peran sesuai kebutuhan. Data demo tetap lokal per browser dan tidak tersinkron ke perangkat lain.

Pembaruan data dilakukan setiap 45 detik ketika tab terlihat, ketika tab kembali aktif, dan ketika jaringan kembali online. Ini polling, bukan Supabase Realtime. Tombol Perbarui data tetap tersedia untuk mengambil perubahan segera.

Pembaruan ditunda ketika dialog terbuka, pengguna sedang fokus pada input/select/textarea, atau penyimpanan sedang berjalan. Respons yang tiba ketika pengguna baru mulai mengisi formulir juga ditunda; data isian tidak diganti otomatis. Setelah formulir selesai, pembaruan dicoba pada kesempatan berikutnya atau lewat tombol Perbarui data.

Database menggunakan versi satu workspace. Jika perangkat lain telah menyimpan terlebih dahulu, server menolak versi lama. Simpan/catat isian yang diperlukan, tutup formulir, Perbarui data dan ulangi perubahan pada versi terbaru. Jangan mereset database untuk mengatasi konflik. Indikator header menampilkan waktu pembaruan, kondisi offline atau penundaan.

Penyimpanan online membutuhkan internet; tidak ada antrean perubahan offline. Halaman tidak menyinkronkan data ke project Supabase lain. Pengguna aktif tetap mengikuti lingkup akses satu workspace yang dijelaskan dalam ACUAN DAN CAKUPAN.md.

## Pemeriksaan

Browser ukuran 390px dan 768px diperiksa untuk dashboard, menu, serta formulir jurnal. Lebar konten sama dengan viewport (375px dan 753px setelah scrollbar); formulir jurnal juga diperiksa saat scroll halaman belakang dikunci. Tes DOM memeriksa navigasi, Escape, perlindungan fokus/inert, region tabel, penundaan respons selama mengedit, versi data baru, offline, dan pembersihan kunci scroll saat kembali ke login. Pengujian perhitungan dan alur formulir tetap lulus.

Belum diuji pada dua perangkat fisik dengan database Supabase pengguna. Pengujian sinkronisasi memakai respons server simulasi; mekanisme konflik versi tetap menggunakan RPC yang sudah tersedia.
