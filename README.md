# Dashboard Admin, CMS, dan Penjualan

Pembaruan terbaru: dashboard admin, editor konten, produk, pesanan, serta analitik. Baca **PANDUAN ADMIN KONTEN DAN PENJUALAN.md** dan jalankan migrasi **supabase/03_portal_dan_penjualan.sql** setelah schema.sql pada proyek BUMDes.

# Pembaruan: halaman publik

Alamat utama kini membuka halaman publik. Login pengelola melalui tombol Admin / #admin. Baca PEMBARUAN HALAMAN PUBLIK.md untuk cara memperbarui lima file frontend, mengatur konten, serta batas fitur publik.

# Desa Niaga — Sistem Manajemen BUM Desa

Aplikasi modern dan responsif untuk satu BUM Desa dengan beberapa segmen operasional. Frontend HTML/CSS/JavaScript tanpa proses build; backend Supabase PostgreSQL + Authentication + RLS + RPC. Dapat ditempatkan pada GitHub Pages. Tidak memerlukan Node.js, Render, atau server Node tersendiri untuk pemakaian online.

## Mencoba sekarang

Ekstrak ZIP, buka `index.html`, lalu pilih **Buka demo interaktif**. Data fiktif tersimpan pada browser, terpisah dari data Supabase. Jika browser membatasi berkas lokal, unggah frontend ke GitHub Pages terlebih dahulu. Peralihan peran simulasi ada di Pengaturan, khusus mode demo.

Untuk data operasional, ikuti **PANDUAN ONLINE.md**. Konfigurasi bawaan sengaja memakai `mode:'demo'`; tidak berisi kredensial atau data produksi. Akun online dibuat oleh administrator, bukan kredensial demo bersama.

## Modul

- Dashboard: kas/bank, pendapatan, laba/rugi, unit aktif, tren 6 bulan, transaksi dan pengingat stok minimum.
- Unit usaha: segmen, bidang, PIC, status, pendapatan dan laba per unit.
- Jurnal: draf, pembukuan bendahara, baris debit/kredit, mitra, jatuh tempo, bukti unik, klasifikasi kas, detail, pembalik.
- Persediaan/penjualan: produk, SKU, stok minimum, pembelian, penjualan tunai/kredit, HPP rata-rata bergerak, struk dan jurnal atomik.
- Mitra: pemasok/pelanggan, saldo bersih piutang/utang dan buku mitra.
- Aset: register, kepemilikan, lokasi, kondisi, umur manfaat, residu dan simulasi penyusutan garis lurus.
- Rencana kerja: target, anggaran, progres dan pencatatan pengesahan dengan referensi berita acara; dasar program disahkan terkunci.
- Dokumen: kategori, nomor, masa berlaku dan tautan HTTPS arsip.
- Musyawarah: peserta, keputusan, berita acara, tindak lanjut dan status.
- Laporan: laba rugi, posisi keuangan, perubahan ekuitas, arus kas langsung, neraca saldo mutasi, buku besar, catatan dan checklist LPJ; periode, unit, CSV dan cetak PDF.
- Kontrol: peran server, audit server, konflik versi, penguncian periode, export JSON dan pemulihan ke workspace kosong.

Baca **ACUAN DAN CAKUPAN.md** sebelum penggunaan resmi. Sistem mengacu pada pengelolaan BUM Desa dan prinsip pembukuan berpasangan; bukan klaim sertifikasi atau jaminan memenuhi seluruh ketentuan semua jenis usaha. Modul simpan pinjam/LKD, konsolidasi anak perusahaan dan perpajakan otomatis tidak disertakan.


## Pembaruan multi-device
Lihat **PANDUAN MULTI DEVICE.md** untuk tampilan HP/tablet, polling aman 45 detik dan pemasangan tanpa mengubah database.


## Login 3D
Lihat **PEMBARUAN LOGIN 3D.md** untuk pembaruan visual login, efek 3D ringan dan cara memasangnya.
