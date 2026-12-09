# Acuan, kebijakan, dan cakupan implementasi

Diperiksa 9 Desember 2026. Aplikasi ini menyediakan alat pencatatan dan kontrol. Penggunaan resminya harus disesuaikan dengan AD/ART, keputusan Musyawarah Desa, kebijakan akuntansi dan kondisi usaha BUM Desa masing-masing. Tidak menyatakan sertifikasi kepatuhan.

## Acuan resmi

1. **PP Nomor 11 Tahun 2021 tentang Badan Usaha Milik Desa.** JDIH BPK mencatat status berlaku. Acuan fitur identitas, organisasi, modal/aset, program kerja, unit usaha, musyawarah, pertanggungjawaban dan pembagian hasil usaha.
   https://peraturan.bpk.go.id/Details/161841/pp-no-11-tahun-2021
2. **Kepmendesa PDTT Nomor 136 Tahun 2022 tentang Panduan Penyusunan Laporan Keuangan Badan Usaha Milik Desa.** JDIH Kemendesa mencatat status berlaku. Panduan mencakup kebijakan, bagan akun, perlakuan akuntansi dan laporan. Aplikasi menggunakan prinsip jurnal berpasangan, pengelompokan akun, laporan dan jejak bukti sebagai rujukan desain. Kode akun aplikasi adalah kode ringkas internal, bukan salinan lengkap bagan akun resmi.
   https://jdih.kemendesa.go.id/web/regulations/read/panduan-penyusunan-laporan-keuangan-badan-usaha-milik-desa-menteri-desa-pembangunan-daerah-tertinggal-dan-transmigrasi-republik-indonesia-136-2022
   Dokumen lengkap: https://jdih.kemendesa.go.id/public/documents/1680501109__nomor__tahun_2022.pdf

## Pemetaan kebutuhan dan fitur

| Kebutuhan | Implementasi | Batas |
|---|---|---|
| Identitas dan legalitas | Profil, badan hukum, NIB, AD/ART, arsip dokumen | Tidak melakukan pendaftaran badan hukum/OSS atau memverifikasi keaslian |
| Pengelola dan pengawasan | Admin, direktur, bendahara, operator, pembaca pengawas/penasihat | Wewenang formal tetap mengikuti AD/ART; semua akun aktif membaca satu workspace |
| Program kerja dan keputusan | Target, anggaran, progres, referensi pengesahan, musyawarah dan tindak lanjut | Tidak menyelenggarakan voting, tanda tangan elektronik atau pengesahan hukum |
| Pencatatan akuntansi | Jurnal seimbang, draf/posting, bukti unik, pembalik, kunci periode | Bagan akun ringkas tetap; belum subakun kustom atau jurnal penutupan otomatis |
| Modal dan hasil usaha | Akun modal desa/masyarakat, saldo laba, laba periode dan perubahan ekuitas | Persentase pembagian hasil tidak diasumsikan; catat keputusan dan jurnal distribusi setelah diverifikasi |
| Kas/bank dan arus kas | Akun kas/bank, transfer, aktivitas operasi/investasi/pendanaan | Satu klasifikasi aktivitas per jurnal, pisahkan jurnal jika transaksi mencampur aktivitas; belum rekonsiliasi rekening otomatis |
| Piutang dan utang | Mitra, jurnal kredit, jatuh tempo, buku mitra, saldo bersih | Tidak ada matching pelunasan per faktur, aging invoice atau angsuran simpan-pinjam |
| Persediaan | Kuantitas 3 desimal, biaya 2 desimal, HPP rata-rata bergerak dan jurnal atomik | Satu lokasi per produk/unit; belum retur, transfer antargudang, opname otomatis atau barang dengan HPP nol |
| Aset tetap | Register, residu, masa manfaat, simulasi garis lurus | Jurnal perolehan dan penyusutan dibuat terpisah oleh bendahara; belum penyusutan/pelepasan otomatis |
| Pelaporan | Laba rugi, posisi keuangan, perubahan ekuitas, neraca saldo, buku besar, arus kas langsung | Arus kas ini ringkasan metode langsung, bukan reproduksi persis contoh format tidak langsung pedoman |
| Catatan dan LPJ | Catatan kebijakan, checklist LPJ, ringkasan program, cetak | CaLK/rincian narasi, laporan pengawasan/penasihat dan lampiran resmi tetap dilengkapi manual |
| Unit usaha | Analisis segmen internal dan laporan terfilter unit | Bukan konsolidasi entitas/anak perusahaan berbadan hukum terpisah; tidak ada eliminasi antarentitas |
| Arsip | Metadata, kedaluwarsa, URL HTTPS | Tidak mengunggah berkas atau mengatur izin penyedia dokumen |
| Audit dan data | RLS, RPC transaksi, audit append-only dari sisi aplikasi, version lock | Database administrator tetap dapat mengubah lewat SQL; bukan audit forensik tersertifikasi |

Tidak termasuk: simpan pinjam/LKD, perizinan, pengadaan/tender lengkap, payroll, integrasi bank/payment gateway, pelaporan pemerintah otomatis, pajak otomatis atau e-faktur. Pajak dicatat manual sesuai bukti/kebijakan melalui akun beban/utang pajak. Tidak ada tarif pajak hukum bawaan.

## Kebijakan perhitungan

- Uang disimpan sebagai bilangan bulat satuan **sen rupiah**, maksimal dua desimal saat input. Kuantitas disimpan sebagai seperseribu satuan. UI menampilkan dalam rupiah.
- Batas satu jurnal Rp1 triliun; total akumulasi debit seluruh jurnal workspace maksimal Rp10 triliun untuk menjaga ketepatan integer di browser. Nilai ini adalah batas teknis, bukan batas regulasi.
- Transaksi yang berstatus draf tidak masuk laporan. Jurnal dibukukan harus seimbang dan tidak dapat diedit/dihapus. Pembalik mempertahankan jurnal asli dan membuat nilai kebalikan pada tanggal koreksi.
- Bukti unik case-insensitive setelah spasi tepi diabaikan. Tanggal transaksi mengikuti hari Indonesia (Asia/Jakarta) dan tidak boleh masa depan.
- HPP penjualan = nilai persediaan sebelum penjualan × kuantitas keluar ÷ kuantitas tersedia, dibulatkan setengah ke atas ke sen. Pada penjualan seluruh sisa stok, seluruh sisa nilai dilepas sehingga tidak menyisakan nilai tanpa kuantitas.
- Setiap produk harus dimutasikan menurut urutan tanggal; backdate sebelum mutasi terakhir ditolak. Browser menghitung pratinjau; database menghitung ulang dan memeriksa jurnal terhadap mutasi.
- Laba = pendapatan − beban periode. Posisi keuangan mencakup semua jurnal sampai tanggal akhir. Ekuitas = modal/saldo laba dari akun ekuitas + laba akumulatif yang belum ditutup. Saldo akun kontra aset (akumulasi penyusutan) mengurangi aset.
- Aplikasi tidak melakukan penutupan laba/rugi ke ekuitas. Jangan membuat jurnal tutup akun pendapatan/beban di versi ini karena akan mengurangi angka laba rugi periode. Kunci periode hanya mengunci tanggal, bukan menutup akun nominal.
- Arus kas mengambil neto mutasi akun 110/111 dari setiap jurnal dibukukan sesuai klasifikasi aktivitas. Transfer kas tidak dihitung sebagai arus aktivitas; nonkas tidak dihitung sebagai perubahan kas. Saldo awal + perubahan kas harus sama dengan saldo akhir.
- Selisih nol menunjukkan keseimbangan matematis, bukan jaminan kelengkapan, kewajaran nilai atau kebenaran klasifikasi. Tetap cocokkan bukti fisik dan rekening.

## Arsitektur dan kapasitas

Satu project Supabase memuat satu workspace BUM Desa. Payload JSONB disimpan secara atomik dengan optimistic locking dan validasi server di dalam RPC. Maksimal 10 MB payload dan 10.000 entri per daftar; arsitektur memuat seluruh workspace pada browser dan ditujukan untuk skala kecil/pilot. Untuk volume besar, migrasikan ke tabel jurnal/detail, paginasi dan agregasi SQL; jangan menaikkan batas tanpa evaluasi kinerja.

Autentikasi memakai Supabase email/password. Peran `anon` tidak memiliki akses tabel. Pengguna authenticated hanya membaca data sesuai RLS; perubahan lewat RPC yang memeriksa akun aktif, peran, versi, integritas jurnal, stok dan periode. Data mentah tidak bisa ditulis langsung dari browser. Workspace bukan multitenant dan tidak mengisolasi operator per unit.

Penyimpanan dokumen hanyalah referensi HTTPS. Font web opsional dari Google Fonts, dengan fallback system font; seluruh kalkulasi dan grafik tidak memerlukan CDN JavaScript.

Cadangan JSON tidak memuat password/session tetapi memuat data keuangan dan operasional: simpan secara pribadi. Pemulihan lewat aplikasi hanya ke workspace kosong; bukan alat menimpa database aktif. Untuk pemulihan operasional, gunakan prosedur backup database yang disetujui pengelola.
