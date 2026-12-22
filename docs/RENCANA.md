# Kept (dulu Infinity): rencana dan status

Daftar kerja yang bisa dicentang. Perbarui setiap rilis: pindahkan yang selesai ke "Selesai", tulis apa yang belum terbukti. Riwayat lengkap tiap rilis ada di [CHANGELOG](../CHANGELOG.md).

Terakhir diperbarui: v7.11.0 (22 Des 2026).

## Cara membaca status

- **Lolos CI** artinya terkompilasi dan semua tes hijau. Itu tidak membuktikan tampilannya benar.
- **Terlihat di HP** artinya Jose sudah melihatnya, biasanya lewat tangkapan layar. Hanya v6.3.2 yang sudah pernah dilihat sampai sekarang.
- **Terlihat di web** artinya AI sudah membuka prototipe web hasil CI (web.zip di branch `ci-out`) di Chromium ukuran 412x915 dan memotretnya. Mesin gambarnya sama dengan Android, tapi font, notifikasi, widget, ikon launcher, dan splash bawaan Android tidak ikut teruji. Lebih kuat dari "lolos CI", tetap belum sama dengan "terlihat di HP".

## Selesai (lolos CI, belum terlihat di HP kecuali disebut)

- [x] v6.3.1 sampai v6.3.3: form Catat gaya Infinity (kartu bulat, ikon bulat 4 kolom, tombol 54/22, warna sesuai jenis transaksi, chip nominal di panel keypad). v6.3.2 sudah terlihat di HP lewat tangkapan layar; v6.3.3 belum.
- [x] v6.4.0: saklar "Di luar jatah harian" di form pengeluaran.
- [x] v6.5.0: anggaran khusus (amplop) di halaman Anggaran, tampil di Beranda dan form Catat.
- [x] v6.6.0: Beranda lebih tenang saat lewat jatah, dua kalimat maskot dilembutkan.
- [x] v6.7.0: tombol "Jangan tangkap app ini" di kartu Dari Notifikasi (Infinity menangkap notifikasi dari semua app yang memuat "Rp", bukan hanya bank). README bagian itu sudah dikoreksi.
- [x] v6.8.0: kartu utama menjelaskan Rp 0 saat anggaran habis; jejak simpan dirapikan; tes yang membuktikan lompatan sisa hari ini saat tagihan berulang diposting.
- [x] v7.0.0: Beranda baru dan navigasi baru. Ritme di kartu utama, maskot satu baris, header dan empat pintasan dihapus, mata dan gerigi di kartu utama, bar bawah empat tab dengan Catat di tengah, Lainnya jadi Pengaturan, daftar Perlu perhatian ringkas, kartu informasi cukup ditutup sekali, anggaran 174% dan warna kuning tua di Rencana, catatan golongan di Statistik, keterangan dipersingkat.
- [x] v7.0.1: form Catat boleh memilih tanggal sampai 60 hari ke depan (transaksi biasa, langsung masuk saldo). Opsi "jadwal sekali" (saldo naik di tanggalnya) sempat dimockup, tidak dipilih karena gaji berubah tiap bulan.
- [x] v7.0.2: pengenal app bank cocok per segmen nama paket (lenovo tidak lagi dianggap OVO, danamon bukan DANA); fungsi tak terpakai dihapus.
- [x] v7.1.0: form Catat lebih rapi (baris berlabel teks, merah hanya di segmen dan Simpan), deretan 5 kategori + Semua di atas keypad, panel kategori dua kolom (grup kiri, sub kanan), saklar "Di luar jatah harian" pindah ke lembar Detail, chip nominal jadi fitur "Nominal biasa" yang mati bawaannya. Latar: Jose malas mencatat saat boros karena memilih kategori lama; mockup disetujui 10 Des.
- [x] v7.2.0: Maskot dan Paket gaya dihapus (keputusan Jose: tidak dipakai). Widget selalu tampilan bersih, rekap cerita memakai logo, gambar maskot keluar dari APK. Pengaturan lama diabaikan.
- [x] v7.3.0: Utang & Piutang, Patungan, Acara, Tunda beli dihapus (daftar utang Jose kosong). Datanya tetap dibaca dan disimpan apa adanya; tidak ditampilkan dan tidak dihitung. Jatah tidak lagi menyisihkan utang jatuh tempo.
- [x] v7.4.0: nama Kept dan logo toples koin (mockup putaran ketiga, pilihan F, disetujui 11 Des). Id paket, file data, folder `Download/Infinity`, penanda backup, URI, dan nama kelas widget sengaja tetap. Animasi pembuka (mode terang dan gelap) dan logo di Pengaturan sudah terlihat di web lewat build branch `web-contoh`.
- [x] v7.4.1: prototipe web hasil CI bisa dibuka lagi (dulu berhenti di layar krem) dan menerima `?contoh`, `tema=`, `bahasa=`. Sejak ini AI bisa memotret tampilan branch sebelum rilis (lihat TEKNIS, "Memotret tampilan sebelum rilis").
- [x] v7.5.0: tulisan dirapikan mengikuti [TULISAN](TULISAN.md) (Sisa jatah, aplikasi, Catat cepat, emoji dikurangi, teks panjang dipersingkat), 25 teks yang dulu belum diterjemahkan, 468 terjemahan usang dibuang. Beranda, Pengaturan, Catat cepat, Backup, dan Catat otomatis (EN) sudah terlihat di web.
- [x] v7.5.1: sisa jatah hari ini tidak lagi melompat turun saat tagihan berulang tercatat di hari jatuh temponya (masalah #1). Tiga tes baru, 294 tes lolos.
- [x] v7.6.0: tampilan dirapikan mengikuti mockup "Usulan tampilan Kept" (dari aturan skill ui-ux-pro-max, disetujui 17 Des): satu bar di kartu utama Beranda, judul bagian seragam, transaksi dalam satu kartu per kelompok, per kategori di Rencana tiga lapis, "Sisa anggaran", tombol periode dan tab bergaris bawah di Statistik, huruf lebih ringan, digit tabular. Empat layar sudah terlihat di web (terang dan gelap). 300 tes lolos.
- [x] v7.7.0: perapian lanjutan (mockup "Perapian lanjutan Kept", disetujui 21 Des): skala ketebalan huruf yang sama di semua layar, nominal pengeluaran merah di setiap transaksi, baris "Hari ke-" di Beranda dihapus, tombol tutup Perlu perhatian 40×48, cari di Riwayat jadi ikon, ringkasan Riwayat satu kartu (pemasukan tidak lagi ikut warna aksen), menu berlatar kartu. Beranda, Riwayat, form Catat, detail, menu periode, dan Pengaturan sudah terlihat di web. 302 tes lolos.
- [x] v7.7.1: pemulihan backup aman kalau halaman ditutup di tengah proses, Riwayat disusun per hari sesuai layar, analyzer 0 catatan. 303 tes lolos.
- [x] v7.8.0: halaman Transaksi berulang, Catat cepat, Kategori, dan Akun dalam kartu berkelompok, Edit/Hapus di menu ⋮ (mockup "Daftar pengaturan Kept", disetujui 22 Des). Keempatnya sudah terlihat di web, terang dan gelap. 307 tes lolos.
- [x] v7.8.1: perbaikan dari audit alur (dilakukan dengan menjalankan prototipe web, 22 Des): kunci PIN menutup semua halaman, saldo akun baru langsung jadi saldo awal, nama bulan di kartu Anggaran ikut awal bulan keuangan, pilihan notifikasi tanpa nominal masuk antrean, dialog hapus akun lengkap, tanda sentuh terlihat di lembar. Kunci PIN, saldo awal, dan kartu Anggaran sudah dicoba di web. 315 tes lolos.
- [x] v7.9.0: tidak kehilangan data (bagian 1 mockup "Perbaikan alur Kept"): saldo atau limit kurang diperingatkan lalu boleh disimpan, saldo terlihat di baris Akun, isian form yang tertutup bisa dilanjutkan, pesan simpan menyebut kategori dan akun, Anggaran dan Kurs bertanya sebelum ditinggal, judul otomatis ikut kategori. Semuanya sudah dicoba di web, terang dan gelap, termasuk layar 360x640. 326 tes lolos.
- [x] v7.10.0: setiap peringatan dan angka punya jalan lanjut (bagian 2 mockup yang sama): halaman transaksi per kategori, halaman Dari Notifikasi, empat tab di Rencana, tiap baris Perlu perhatian menjalankan isinya, dan tombol kembali dari Riwayat, Rencana, dan Statistik ke Beranda dulu. Sudah dicoba di web, terang dan gelap, English dan 中文, termasuk layar 360 px. 335 tes lolos.
- [x] v7.11.0: layar yang belum ikut dirapikan (bagian 3, terakhir, dari mockup yang sama): form Transfer, pemilih tanggal dan jam berbahasa aplikasi, halaman Backup, layar PIN dengan "Lupa PIN?", dan saldo di panduan awal. Ditambah sapu bersih teks yang belum diterjemahkan, dicari dengan menelusuri semua halaman utama di web dalam English dan 中文. Sudah dicoba di web, terang dan gelap, termasuk layar 360 px. 349 tes lolos.

## Berikutnya

Ke-12 usulan mockup "Perbaikan alur Kept" sudah dirilis (v7.9.0 sampai v7.11.0). Belum ada pekerjaan lain yang disetujui. Temuan dari audit alur yang belum masuk mockup mana pun, urut dari yang paling terasa:

- [ ] Form Transaksi berulang dan Catat cepat masih tata letak lama (`_buildClassic`), belum memakai kartu berlabel dan tombol angka seperti form Catat.
- [ ] Lembar akun, kategori, target, dan cicilan: isiannya hilang kalau lembarnya tergeser tertutup. Form Catat sudah aman sejak v7.9.0.
- [ ] Baris akun di Statistik → Aset tidak bisa diketuk, padahal baris kategori bisa.
- [ ] Simulasi tanpa target hanya berisi teks, tanpa tombol ke Rencana.
- [ ] Kartu kredit: "Tagihan" adalah seluruh utang kartu, bukan tagihan periode ini.
- [ ] "Lagi tinggi" di Beranda menghitung 7 hari terakhir, tapi halaman yang terbuka per bulan, jadi angkanya bisa beda di awal bulan.
- [ ] Kolom isian mata uang berdesimal memakai titik ("28.20"), sedangkan saldo di layar memakai koma ("US$ 150,00").
- [ ] "Rp" bisa terpisah dari angkanya di ujung baris.

## Perlu dicek di HP (urutkan dari yang paling mungkin meleset)

- [ ] v7.11.0: keyboard angka di panduan awal (Bantuan → Lihat lagi panduan awal) dan di baris Diterima saat transfer beda mata uang, sidik jari saat mengganti PIN, pemilih tanggal dengan huruf besar, dan layar simpan Google Drive.
- [ ] v7.10.0: gestur kembali dari Riwayat, Rencana, dan Statistik ke Beranda, empat tab Rencana dengan huruf besar, dan halaman Dari Notifikasi berisi notifikasi bank asli.
- [ ] v7.9.0: tombol simpan di Anggaran dan Kurs naik di atas keyboard, form Catat digeser ke bawah lalu "Lanjutkan", dan tinggi peringatan saldo dengan huruf besar.
- [ ] v7.8.1: kunci PIN dengan sidik jari setelah aplikasi ditinggal lebih dari 30 detik di halaman Akun atau form Catat, tombol dan gestur kembali saat terkunci (seharusnya aplikasi ke latar belakang), tombol Keluar/Masuk di notifikasi yang nominalnya tidak terbaca, dan TalkBack di Perlu perhatian.
- [ ] v7.8.0: mengurutkan akun (tahan pegangannya, lalu tarik) di dalam kartu yang menyambung, nominal panjang di Akun saat ukuran huruf diperbesar, dan menu ⋮ yang bersebelahan dengan sakelar di Transaksi berulang.
- [ ] v7.7.1: Riwayat "Semua" digulir lancar, dan hapus transaksi terakhir di satu hari lalu "Urungkan" tetap jalan.
- [ ] v7.7.0: ketebalan huruf baru dengan font sistem vivo (w500 dan w600 bisa tampil sama), ikon cari dan tombol kembali di Riwayat, menu periode Statistik, dan merah di detail transaksi.
- [ ] v7.6.0: tinggi baris transaksi dan garis pemisahnya (terang dan gelap), geser untuk hapus di dalam kartu berkelompok, tombol "Bulanan" dan menunya, tab Statistik saat ukuran huruf diperbesar, dan apakah w600 tampil semibold atau bold dengan font sistem vivo.
- [ ] v7.5.1: di hari tagihan berulang jatuh tempo, sisa jatah hari ini tetap sama setelah tagihan tercatat, dan rincian kartu menampilkan baris "Tagihan berulang tercatat hari ini".
- [ ] v7.5.0: teks yang lebih panjang atau pendek tidak terpotong di kartu utama dan daftar Pengaturan (terutama English dan 中文), notifikasi pengingat tanpa emoji, label "Sisa jatah" di widget.
- [ ] v7.4.0: ikon di layar utama (cache launcher bisa menahan ikon lama), ikon tema monokrom, splash bawaan Android lalu animasi pembuka di mode terang dan gelap (kedipan warna), ikon status bar, nama di daftar widget dan apakah widget terpasang tetap ada, logo di Bantuan saat diketuk. Logo di foto profil bawaan terlihat kecil di web; cek apakah perlu diperbesar.
- [ ] v7.3.0: tab Rencana (Tagihan, Cicilan, Target), Pengaturan bagian Alat bantu, Preferensi → Fitur, halaman Notifikasi, lembar Detail di form Catat.
- [ ] v7.2.0: halaman Tampilan (Tema dan Warna utama selalu tampil), ikon bar bawah, widget layar utama, dan logo di rekap cerita bulanan.
- [ ] v7.1.0: tinggi lembar Catat di vivo X100 (panel angka 324 dp), apakah 9 grup muat tanpa digulir di panel kategori, nama grup panjang saat ukuran huruf sistem diperbesar, dan apakah mengganti kategori lewat deretan benar-benar terasa lebih cepat. Ini menggantikan catatan v6.3.3 dan v6.3.1 soal panel kategori.
- [ ] v7.0.0: seluruh tampilan baru belum pernah dilihat di HP. Paling mungkin meleset: bar bawah (tinggi, tombol Catat, label di layar sempit atau huruf besar), letak mata dan gerigi di kartu utama, baris Perlu perhatian, baris maskot, halaman Pengaturan.
- [ ] v6.7.0: tombol baru di baris Abaikan/Catat di layar sempit, dan apakah notifikasi app non-bank berhenti masuk setelah diabaikan.
- [ ] v6.5.0: baris amplop di Beranda dan di form Catat; apakah penjelasannya cukup jelas tanpa dibaca dua kali.
- [ ] v6.6.0: apakah Beranda saat lewat jatah benar-benar terasa tenang. Gambar maskot Bahaya dan Boros **tidak diubah**; kalau tetap mengganggu, matikan maskot di Atur beranda atau matikan nada paket.
- [ ] v6.3.3: ruang kosong di atas keypad setelah nominal terisi, dan form yang bergeser sekitar 45 dp saat berpindah ke daftar kategori.
- [ ] v6.3.1: tinggi panel di layar kecil, nama kategori dua baris, kontras kartu isian di tema terang.

## Masalah terbuka

### 1. "Jatah hari ini" di Beranda tidak cocok dengan hitungan Jose

**Diperbaiki di v7.5.1** (keputusan Jose 17 Des: tagihan yang sudah disisihkan tidak dipotong dua kali). Transaksi dengan `recurringId` yang tercatat hari ini dikeluarkan dari `spentToday` dan, di mode anggaran, dikurangkan dari `base`. Catatan lama di bawah disimpan sebagai riwayat.

Penyebab ditemukan di v6.8.0 lewat tes (CI hijau). **Terbukti:** transaksi berulang yang jatuh tempo hari ini punya dua keadaan.

- Sebelum diposting, tagihan itu dikurangkan dari `base` lewat `upcomingRecurring`, jadi jatah hari ini turun sebesar tagihan dibagi sisa hari.
- Setelah diposting (`processRecurring`, saat app dibuka setelah jam jatuh tempo), tagihan itu masuk `spentToday` sebagai pengeluaran biasa, jadi sisa hari ini turun sebesar **seluruh** tagihan.

Dengan sisa hari D > 1, angka "sisa hari ini" lebih rendah sebesar tagihan × (1 - 1/D) setelah posting dibanding sebelumnya. Pengguna melihat angka melompat tanpa melakukan apa pun.

Cara membuktikan: tulis tes di grup `Aman dibelanjakan & insight` yang membuat satu aturan berulang bernilai jatuh tempo hari ini, hitung `safeToSpend` sebelum dan sesudah `processRecurring`, lalu bandingkan `leftToday`. Cara lain yang tidak butuh kode: Jose mengirim tangkapan layar Beranda dengan angka yang dianggap salah, bersama daftar transaksi hari itu dan transaksi berulang yang aktif.

Kalau dugaan ini benar, itu keputusan produk, bukan sekadar bug: apakah tagihan hari ini sebaiknya mengurangi sisa hari ini sepenuhnya, atau dibagi rata seperti sekarang sebelum diposting.

### 2. Dua penulis ke file data

Pernah teramati bahwa file data ditulis oleh dua proses sekaligus (bukan kesimpulan dari kode). Penyebab belum diketahui. Pengaman yang sudah ada: `_mergeForeign` dan `mergeThreeWay` menggabung tiga arah dan menyimpan salinan file lain. Belum diketahui apakah pengaman itu cukup di semua kasus.

### 3. Perbaikan v6.2.1 (error null check)

Belum dibuktikan di HP. Cara cek: ketuk widget atau pintasan *Catat pengeluaran*, lalu lihat apakah jumlah error di Laporan error bertambah.

### 4. Branch lama di remote

Per 1 Nov 2026 ada 80 branch di remote. 75 di antaranya sudah masuk `main` (diperiksa dengan `git merge-base --is-ancestor`), jadi menghapusnya tidak menghilangkan kode; commit-nya tetap ada di `main`. Dua branch belum masuk dan **tidak boleh dihapus tanpa keputusan Jose**: `teks-kategori` (v6.2.4, kategori di form Catat jadi chip teks dua kolom tanpa ikon) dan `v6.2.2` (hapus pintasan di ikon app; berbeda dari rilis v6.2.2 yang sebenarnya). Jangan hapus `main`, `ci-logs`, `ci-out`. Penghapusan massal lewat sesi AI diblokir oleh pemeriksa izin, jadi perlu dijalankan Jose atau diizinkan secara eksplisit.

## Ditunda sampai Jose menyetujui mockup

Aturan kerja: perubahan tampilan selalu mockup dulu, lalu kode.

- [x] **Beranda baru**: disetujui dan dikerjakan di v7.0.0. Yang ditolak atau ditunda: pemilih bank dan e-wallet (nilainya kecil, tidak boleh memakai logo asli), strip kebiasaan 7 hari, "mode sederhana", maskot jadi ikon kecil.
- [ ] **Merapikan fitur yang tumpang tindih**: sebagian selesai 10 Des: maskot dan paket gaya dihapus (v7.2.0); Utang & Piutang, Patungan, Acara, Tunda beli dihapus (v7.3.0). Sisa: lima rekap dan empat gaya ikon (Jose memakai mono; diputuskan tetap jadi opsi). Perlu keputusan mana yang dipertahankan sebelum ada yang dihapus. Hapus berarti data pengaturan lama harus tetap terbaca (lihat aturan kompatibilitas di [TEKNIS](TEKNIS.md)).

- [ ] **Keputusan Jose: tagihan berulang yang diposting hari ini.** Usulan: tagihan yang sudah dicadangkan tidak dihitung lagi sebagai belanja hari itu, supaya "sisa hari ini" tidak melompat (lihat Masalah terbuka 1). Mengubah hitungan jatah, jadi perlu persetujuan.

## Dokumentasi

- [x] Dokumen produk, teknis, rencana, dan aturan kerja AI (`CLAUDE.md`).
- [x] README disegarkan (v7.0.2+): navigasi baru, Rencana, Ritme dan Maskot, tanggal ke depan, jalur "Beranda → gerigi", backup harian (14 salinan). Catatan: klaim lama "README salah menyebut 14 warna" ternyata keliru, jumlahnya memang 14 (8 + 6 pastel).
- [x] Komentar pembuka `lib/main.dart` diperbarui (satu library dengan banyak `part`, Flutter 3.47.6).
- [x] `tool/i18n/README.md` diperbarui dengan perintah yang benar.
