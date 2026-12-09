# Alur kerja harian Desa Niaga

## Awal penggunaan

Isi identitas, unit usaha, mitra dan produk. Tentukan kebijakan akuntansi serta saldo awal yang sudah diverifikasi. Pembukuan dimulai dari jurnal seimbang; kas/modal tidak boleh dianggap sebagai pendapatan usaha. Lihat panduan online untuk pemasangan dan migrasi stok awal.

## Mencatat transaksi jasa atau operasional

1. Buka Transaksi & jurnal → Catat transaksi.
2. Isi tanggal, unit, nomor bukti, mitra jika terkait piutang/utang, klasifikasi arus kas dan uraian.
3. Isi baris debit/kredit. Contoh penerimaan jasa tunai Rp100.000: debit Kas Rp100.000, kredit Pendapatan usaha Rp100.000, aktivitas Operasi.
4. Simpan draf. Draf belum memengaruhi laporan.
5. Bendahara memeriksa bukti lalu klik Bukukan dan konfirmasi. Pembukuan adalah tindakan pencatatan, tidak memindahkan uang di rekening bank.
6. Jika salah pada jurnal manual dibukukan, buka Detail → Buat jurnal pembalik. Isi tanggal, bukti koreksi dan alasan. Buat jurnal yang benar sesudahnya. Periode terkunci tidak boleh diubah.

Gunakan Kas dan Bank untuk uang nyata. Piutang memerlukan mitra dan dicatat debit Piutang / kredit Pendapatan. Pelunasan piutang debit Kas/Bank dan kredit Piutang dengan mitra yang sama. Utang pembelian/beban kredit Utang, pembayaran debit Utang/kredit Kas/Bank. Selalu isi klasifikasi kas yang sesuai.

## Produk dan penjualan

1. Operator/bendahara membuat produk: nama, SKU, unit pemilik, satuan, stok minimum dan harga jual saran.
2. Bendahara membuka Catat mutasi: pilih pembelian atau penjualan, jumlah, bukti dan pelunasan.
3. Nilai pembelian/penjualan adalah TOTAL transaksi. Misalnya 10 sak × Rp60.000 = total pembelian Rp600.000, bukan Rp60.000.
4. Penjualan tidak boleh melampaui stok. HPP ditentukan dari rata-rata bergerak, bukan dari harga jual saran.
5. Pembelian dan penjualan langsung membuat jurnal dibukukan bersama mutasinya. Jangan menambahkan jurnal stok yang sama lagi di menu jurnal.
6. Penjualan → Struk untuk melihat/cetak bukti. Dokumen bukan faktur pajak.
7. Riwayat mutasi tidak bisa dihapus atau dibalik terpisah dari jurnal. Retur dan opname belum otomatis di versi ini; rencanakan prosedur pendukung sebelum penggunaan usaha yang memerlukannya.

## Aset

Register mencatat aset milik BUM Desa: kode, unit, tanggal, biaya, residu, umur, lokasi dan kondisi. Simulasi penyusutan tidak membukukan apa pun. Bendahara harus mencatat jurnal perolehan dan penyusutan berdasarkan daftar aset yang sudah diperiksa. Aset milik desa yang hanya dikelola harus diperlakukan sesuai perjanjiannya.

## Program, arsip dan musyawarah

Direktur/admin menyusun program kerja dengan target, anggaran dan progres. Setelah ada keputusan resmi, Catat pengesahan menggunakan rujukan berita acara. Dasar program disahkan tidak dapat diedit; perubahan memerlukan program revisi baru dan rujukan keputusan baru. Progres/catatan dapat diperbarui. Anggaran program tidak terhubung ke realisasi per program otomatis; gunakan laporan unit dan perhitungan pendukung.

Arsip dokumen menyimpan metadata dan tautan HTTPS dari penyedia dokumen. Musyawarah menyimpan peserta, keputusan, PIC/tenggat tindak lanjut dalam teks dan status. Aplikasi tidak menyelenggarakan pengesahan atau tanda tangan hukum.

## Laporan dan akhir periode

1. Pilih tanggal dan unit pada Laporan keuangan. Posisi keuangan memakai saldo sampai tanggal akhir; laba/rugi memakai rentang tanggal.
2. Periksa neraca saldo, buku besar, piutang/utang per mitra dan persediaan. Cocokkan kas/bank dengan bukti/rekening. Catat penyesuaian, beban penyusutan dan pajak manual bila relevan.
3. Posisi keuangan dan arus kas harus berselisih nol. Periksa klasifikasi, bukan hanya keseimbangan.
4. Catatan & LPJ menyediakan checklist. Lengkapi penjelasan kebijakan, rincian akun, masalah, capaian usaha, pengawasan dan nasihat di dokumen laporan resmi.
5. Gunakan Export CSV atau Cetak / PDF. Di browser pilih Save as PDF bila ingin menyimpan PDF.
6. Selesaikan semua draf pada periode tersebut. Cadangkan JSON. Pengaturan → Kunci periode setelah rekonsiliasi. Penguncian hanya maju dan tidak membuat jurnal penutupan laba rugi.
7. Perubahan lewat perangkat lain diambil dengan Perbarui data. Konflik versi harus diselesaikan dengan memuat data terbaru lalu mengulangi perubahan.

## Contoh hasil demo

Data contoh bulan berjalan berisi modal desa Rp150.000.000, toko desa, wisata, layanan air, pembelian produk, penjualan kredit/tunai dan aset pompa. Hasil awal demo sebelum pengguna mengubah data:

| Ukuran | Nilai |
|---|---:|
| Kas & bank | Rp136.450.000 |
| Pendapatan | Rp10.830.000 |
| HPP + beban | Rp8.130.000 |
| Laba | Rp2.700.000 |
| Piutang usaha | Rp630.000 |
| Utang usaha | Rp1.600.000 |
| Nilai persediaan | Rp4.720.000 |
| Aset tetap (belum penyusutan) | Rp12.500.000 |
| Total aset | Rp154.300.000 |
| Kewajiban + ekuitas | Rp154.300.000 |

Data ini fiktif dan tidak masuk Supabase. Seluruh angka berubah jika Anda memodifikasi demo. Demo dapat dicadangkan; untuk memulai ulang contoh hapus hanya data situs demo melalui pengaturan browser pada origin demo yang sesuai.
