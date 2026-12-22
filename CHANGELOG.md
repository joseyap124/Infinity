# Catatan rilis Kept (dulu Infinity)

Setiap rilis mencatat apa yang **ditambah**, **diubah**, **dihapus**, dan **diperbaiki**.
Bagian *Berikutnya* berisi perubahan yang akan masuk rilis selanjutnya.

## v7.11.0 (22 Des 2026)

Bagian ketiga dan terakhir dari mockup "Perbaikan alur Kept": layar yang belum ikut dirapikan.

### Ditambah
- **Saldo diisi langsung di panduan awal.** Halaman kedua berisi ketiga akun bawaan dengan kolom saldonya, "Tambah akun", dan total yang ikut berubah. Dulu halamannya hanya teks, dan pengguna baru harus membuka akunnya satu per satu.
- **"Lupa PIN?" di layar PIN**, dengan jawaban yang sama seperti di Bantuan. Tidak ada jalan pintas melewati PIN.
- **Pemilih tanggal dan jam dalam bahasa aplikasi**: "Sel, 22 Des", minggu mulai Senin, jam 24, dan tanggal yang diketik dibaca hari lalu bulan. Dulu Inggris, mulai Minggu, dan 3/12 dibaca 12 Maret. Menu Salin/Tempel dan label yang dibacakan TalkBack ikut diterjemahkan.

### Diubah
- **Form Transfer memakai kartu yang sama** dengan pengeluaran dan pemasukan: Tanggal, Jumlah, Dari, Ke, Detail. Memilih akun tujuan sebagai asal menukar keduanya. Kalau mata uangnya beda, muncul baris Diterima yang terisi dari kurs.
- **Halaman Backup disusun ulang.** Tombol hijaunya sekarang "Backup sekarang"; dulu "Salin backup", yang menyalin data sebagai teks tidak terkunci. Pindah HP, Excel, dan Money Manager jadi baris di bawah, dan backup sebagai teks punya halaman sendiri.
- Tombol simpan pemasukan dan transfer cukup menulis nominalnya ("Simpan Rp 504.990"), sama dengan pengeluaran.
- Layar PIN dan bagian bawah Pengaturan memakai logo toples, bukan lambang lama (∞).
- Angka berkoma memakai koma dalam bahasa Indonesia ("93,5%"), dan tanggal dalam 中文 ditulis 2026年12月22日.

### Dihapus
- "Reset semua data" dari halaman Backup. Tetap ada di Pengaturan.

### Diperbaiki
- Sekitar 50 kalimat berisi angka atau nama (misalnya "Tanggal 25 (gajian)" dan "Backup terakhir 3 hari lalu") tetap berbahasa Indonesia dalam mode English dan 中文.
- Dalam English dan 中文: hari Minggu tertulis "Week", nominal singkat memakai "55 rb" (sekarang "55K" atau "5.5万"), dan tab Kategori, kalender Riwayat, kartu Aset, serta tombol Urungkan belum diterjemahkan.
- Yang lupa PIN tapi bisa masuk dengan sidik jari tidak bisa mengganti PIN-nya, karena selalu diminta PIN lama. Sekarang sidik jarinya cukup.
- Konfirmasi reset dalam English menulis DELETE di kolomnya, tapi yang diterima hanya HAPUS.
- Judul pengingat "Besok: Gaji Bulanan" masih memakai emoji jam, padahal notifikasi lain sudah tidak.

### Belum terbukti
- Belum dilihat di HP: seluruh tampilan di atas, keyboard angka di kolom saldo panduan awal dan di baris Diterima, sidik jari saat mengganti PIN, dan layar simpan Google Drive dari halaman Backup yang baru.
- TalkBack membacakan label baru belum dicoba.

## v7.10.0 (22 Des 2026)

Bagian kedua dari mockup "Perbaikan alur Kept": setiap peringatan dan angka punya jalan lanjut.

### Ditambah
- **Halaman transaksi per kategori.** Ketuk baris kategori di Statistik, Per kategori di Rencana, atau "lagi tinggi" di Beranda. Isinya total, anggaran dengan penanda ritme, pilihan sub-kategori, dan semua transaksinya per hari; panah pindah periode. Dulu Statistik berhenti di jumlah per sub-kategori dan kategori tanpa sub tidak bisa diketuk. Belanja yang dibagi ke beberapa kategori hanya dihitung bagiannya, nominal utuhnya ditulis di bawahnya.
- **Halaman Dari Notifikasi** berisi semua notifikasi yang menunggu, dibuka dari "Semua (12)" di kartu Beranda. Dulu hanya 3 terbaru yang terlihat, dan tombol "Cek" saat antrean hampir penuh tidak melakukan apa pun.
- **Titik merah di tab Tagihan** (Rencana) kalau ada yang jatuh tempo dalam 3 hari.
- Satu entri baru di Bantuan, dua diperbarui.

### Diubah
- **Perlu perhatian: setiap baris bisa ditindak.** Tagihan kartu kredit mendapat "Bayar" yang membuka transfer berisi kartu dan nominalnya. Tagihan rutin menulis "Tercatat otomatis 3 hari lagi" supaya tidak dicatat dua kali. "Lagi tinggi" membuka transaksinya.
- **Rencana: empat tab di atas** (Anggaran, Tagihan, Cicilan, Target) yang tidak ikut bergulir. Dulu tiga tab ada di bawah kartu anggaran dan berpindah tempat kalau isinya lebih pendek. "Tambah" dan "Buat" langsung membuka form.
- **Tombol kembali** di Riwayat, Rencana, dan Statistik menuju Beranda dulu, baru keluar dari aplikasi. Di Riwayat, pilihan atau pencarian yang terbuka ditutup lebih dulu.
- **Abaikan semua / Kosongkan antrean** bertanya dulu. Dulu langsung menghapus.
- Tagihan kartu tidak lagi diulang sebagai Saran di Rencana; sudah ada di tab sebelahnya.
- Ikon di kartu Dari Notifikasi mengikuti jenis akunnya. Tombol Atur pindah ke ikon gerigi di halaman antreannya.

### Dihapus
- Lembar "Rincian" sub-kategori di Statistik, digantikan halaman transaksi per kategori.

### Diperbaiki
- Pencarian atau pilihan yang ditinggal terbuka di Riwayat menahan tombol kembali di tab lain.
- Baris "Terpakai" dan "Jatah" di kartu utama saling menempel di layar sempit kalau nominalnya jutaan.
- Nama kategori berujung emoji tertentu (misalnya Shopping) menyisakan spasi ganda di tempat namanya ditulis ringkas.
- Build rilis mencoba lagi kalau unduhan Gradle ditolak server Maven (terjadi saat merilis v7.9.0).

### Belum terbukti
- Halaman Dari Notifikasi baru dilihat di web dengan contoh buatan; notifikasi asli hanya ada di HP.
- Belum dilihat di HP: gestur kembali (Android 14 ke atas) dari tab lain ke Beranda, dan empat tab Rencana dengan huruf besar.

## v7.9.0 (22 Des 2026)

Bagian pertama dari mockup "Perbaikan alur Kept" (disetujui Jose 22 Des, 12 usulan): tidak kehilangan data.

### Ditambah
- **Isian yang belum disimpan bisa dilanjutkan.** Form Catat, Transaksi berulang, atau Catat cepat yang tertutup (X, digeser ke bawah, atau tombol kembali) menampilkan pesan "Rp 45.000 belum disimpan" dengan tombol **Lanjutkan** selama 8 detik. Dulu isiannya hilang tanpa tanda. Form yang masih kosong tetap tertutup tanpa pesan.
- **Saldo di baris Akun** form Catat. Ikut tersembunyi kalau nominal disembunyikan.
- **Pertanyaan "Simpan perubahan?"** saat meninggalkan Anggaran atau Mata uang & kurs dengan perubahan yang belum disimpan.
- Dua entri di Bantuan: saldo yang berbeda dengan sebenarnya, dan form yang tertutup sebelum disimpan.

### Diubah
- **Saldo atau limit yang kurang diperingatkan, tidak ditolak.** Ketukan pertama menampilkan peringatan di atas tombol, yang berganti jadi "Tetap simpan"; mengubah nominal, akun, atau jenis mengulang peringatannya. Mengetuk peringatannya membuka form akun untuk menyamakan saldo. Dulu pengeluaran ditolak ("Saldo GoPay tidak cukup"), padahal saldo di Kept hanya catatan. Catat cepat langsung menyimpan dan menyebut saldonya jadi berapa.
- **Pesan setelah menyimpan** menyebut nominal, kategori, dan akunnya, dengan tombol **Ubah**. Dulu hanya "Pengeluaran Rp 45.000 tercatat". Pesan bertombol tampil 5 detik (dulu 4).
- **Peringatan anggaran di pesan itu** menulis sisanya ("Anggaran bulan ini tinggal Rp 50.000."), dan "lewat" hanya kalau memang sudah lewat. Dulu "Sudah lewat batas. Anggaran bulan ini hampir habis." muncul bersamaan. Notifikasi anggaran ikut kalimat yang sama dan ikut bahasa yang dipilih.
- **Tombol simpan** di Anggaran dan Mata uang & kurs menempel di bawah layar. Dulu ada di ujung daftar.

### Diperbaiki
- Tulisan tombol utama yang tidak muat sekarang mengecil. Dulu ujungnya terpotong (misalnya "Simpan transfer Rp 504.9").
- **Judul otomatis ikut kategori.** Transaksi tanpa judul memakai nama kategorinya. Kalau kategorinya dibetulkan lewat Edit, judulnya dulu tertinggal di kategori yang lama ("Entertainment" dengan ikon Transportasi). Judul yang diketik sendiri tidak berubah.

### Belum terbukti
- Belum dilihat di HP: tombol simpan yang naik di atas keyboard di Anggaran dan Kurs, geser ke bawah untuk menutup form lalu "Lanjutkan", dan tinggi peringatan saldo di layar kecil atau huruf besar.
- "Lanjutkan" hanya berlaku selama aplikasi terbuka. Kalau Android menutup aplikasinya, isian yang belum disimpan tetap hilang.

## v7.8.1 (22 Des 2026)

Perbaikan dari audit alur. Tata letak dan warna tidak berubah.

### Diperbaiki
- **Kunci PIN menutup semua halaman.** Kalau aplikasi ditinggal lebih dari 30 detik di halaman selain empat tab utama (misalnya Akun, Pengaturan, atau form Catat), halaman itu dulu tetap terbuka dan bisa dipakai tanpa PIN; layar PIN baru muncul setelah kembali ke Beranda. Sekarang layar PIN menutup semuanya, termasuk lembar dan dialog. Isian form yang belum disimpan tetap ada setelah PIN dimasukkan, dan tombol kembali di layar PIN tidak menutup halaman di bawahnya.
- **Saldo akun yang belum punya transaksi** langsung disimpan sebagai saldo awal. Dulu muncul pertanyaan dengan tombol utama "Catat transaksi", yang kalau diketuk mencatat pemasukan "Penyesuaian saldo" yang tidak pernah ada.
- **Kartu Anggaran di Rencana** menulis nama bulan kalender walau awal bulan keuangan bukan tanggal 1, jadi berbeda dengan judul di atasnya (misalnya "Desember" di bawah "Januari (20 Des - 19 Jan)"). Sekarang sama.
- **Tombol Keluar/Masuk di notifikasi:** kalau nominalnya ternyata tidak terbaca, notifikasinya masuk kartu "Dari Notifikasi" untuk diisi, bukan hilang diam-diam.
- **Hapus akun:** dialognya sekarang menyebut juga transaksi berulang, cicilan, dan catat cepat yang ikut terhapus. Dulu tidak disebut kalau akunnya punya transaksi.
- **Tanda sentuh terlihat lagi** di semua lembar bawah, kartu utama Beranda, Perlu perhatian, dan baris form Catat. Dulu efeknya tergambar di balik latar, jadi mengetuk baris tidak memberi tanda apa pun. Ditemukan oleh tes saldo akun di atas.
- **TalkBack:** di Perlu perhatian, mengetuk dua kali barisnya malah menutup kartu karena label "Tutup" menyatu dengan barisnya. Sekarang tombol Tutup terpisah.

### Belum terbukti
- Kunci PIN sudah dites di CI dan dicoba di pratinjau web, belum di HP: sidik jari dari layar kunci yang baru, dan gestur kembali Android saat terkunci (seharusnya aplikasi ke latar belakang).
- Belum dicoba dengan TalkBack sungguhan.

## v7.8.0 (22 Des 2026)

Tiga halaman daftar dirapikan mengikuti mockup "Daftar pengaturan Kept" (disetujui Jose 22 Des, semua usulan).

### Diubah
- **Transaksi berulang:** semua jadwal dalam satu kartu. Edit dan Hapus pindah ke menu ⋮ (dulu tempat sampah merah di bawah sakelar); hapus tetap minta konfirmasi. Warna hanya di nominal, dengan tanda plus atau minus; frekuensinya abu. Nominal jadwal yang dijeda ikut abu.
- **Catat cepat:** satu kartu, dengan menu ⋮ yang sama dan nominal bertanda.
- **Kategori:** satu kartu per kategori utama, sub-kategorinya di dalam. Panah ↳ dan ikon pensil di setiap baris dihapus; mengetuk baris tetap membuka form ubah, dan ada satu kalimat petunjuk di atas daftar.
- **Akun & dompet:** semua akun menyambung jadi satu kartu. Bintang, tahan lama, dan pegangan untuk mengurutkan tetap ada.

### Belum terbukti
- Belum dilihat di HP: mengurutkan akun di dalam kartu yang menyambung (baris yang ditarik jadi kartu sendiri), nominal panjang di Akun dengan huruf besar, dan ikon titik tiga di sebelah sakelar.

## v7.7.1 (22 Des 2026)

Perbaikan kode. Tampilan tidak berubah.

### Diperbaiki
- **Pulihkan backup:** kalau halaman ditutup selagi data lama sedang disimpan, pemulihan lewat tempel teks dibatalkan dan data sekarang tidak disentuh. Dulu data tetap diganti lalu muncul error. Pemulihan dari file juga tidak lagi error kalau gagal setelah halamannya ditutup.

### Diubah
- **Riwayat dan pencarian:** baris transaksi baru disusun saat harinya mendekati layar, bukan semuanya sekaligus setiap kali layar diperbarui.
- Sakelar "Di luar jatah harian" memakai properti Flutter yang baru, dan catatan analyzer lain dibersihkan.

### Belum terbukti
- Belum diukur di HP apakah Riwayat dengan ribuan transaksi memang terasa lebih ringan. Tes hanya membuktikan jumlah baris yang disusun dibatasi.
- Menutup halaman di tengah pemulihan belum dicoba di HP dan belum punya tes.

## v7.7.0 (21 Des 2026)

Perapian lanjutan mengikuti mockup "Perapian lanjutan Kept" (disetujui Jose 21 Des, semua usulan).

### Diubah
- **Huruf satu aturan di semua layar:** w900 jadi w700, w800 jadi w600, w700 jadi w600, w600 jadi w500 (311 tempat, paling banyak di form Catat). Pilihan yang terpilih tetap lebih tebal dari yang tidak. Tidak diubah: gambar slide Rekap cerita, gambar Bagikan ringkasan, isi laporan PDF, dan tulisan Kept di layar pembuka; halaman di sekitarnya ikut aturan baru.
- **Nominal pengeluaran merah di setiap transaksi:** detail transaksi, daftar Transaksi berulang, halaman Catat cepat, dialog hapus, dan Akan datang. Dulu hitam di detail tapi merah di daftar. Total dan ringkasan tetap warna teks biasa; tombol Catat cepat di Beranda juga.
- **Beranda:** baris "Hari ke-... dari ..." di kartu utama dihapus (sudah terwakili "... hari lagi" dan label ritme). Tombol tutup di Perlu perhatian 40×48dp (dulu 34dp), judulnya 14 semibold.
- **Riwayat:** kolom cari jadi ikon kaca pembesar di samping judul; ketuk untuk membuka, X untuk menutup, tombol kembali juga menutupnya. Tombol Cari di notifikasi Pintasan Kept tetap langsung membuka kolom cari. Dua kartu Pemasukan/Pengeluaran jadi satu kartu dua kolom.
- **Menu titik tiga dan menu pilihan** berlatar kartu dengan bayangan, bukan abu kehijauan. Di menu periode Statistik, pilihan yang aktif diberi latar aksen tipis.

### Diperbaiki
- Angka Pemasukan di ringkasan Riwayat memakai warna aksen, jadi ikut biru kalau aksen diganti biru. Sekarang selalu hijau pemasukan.

### Belum terbukti
- Belum dilihat di HP: ketebalan baru dengan font sistem vivo (w500 dan w600 bisa tampil sama), ikon cari dan tombol kembali di Riwayat, menu periode yang baru, dan merah di detail transaksi. Form Catat, Pengaturan, dan halaman lain di luar empat layar utama baru dicek lewat pratinjau web.

## v7.6.0 (21 Des 2026)

Tampilan dirapikan mengikuti mockup "Usulan tampilan Kept" (disetujui Jose 17 Des) yang disusun dari aturan skill ui-ux-pro-max.

### Diubah
- **Beranda:** kartu utama hanya punya satu bar (sisa jatah hari ini). Baris anggaran bulanan jadi teks "23% anggaran terpakai" dengan label Hemat/Pas/Cepat dan hari ke berapa, tetap bisa diketuk ke anggaran.
- **Judul bagian seragam:** "Perlu perhatian", "Catat cepat", "Transaksi terakhir", dan judul kartu lain memakai satu gaya (16, semibold). Tautan di kanan judul ("Kelola", "Lihat semua") juga satu gaya.
- **Daftar transaksi dalam satu kartu** dengan garis pemisah, di Beranda, Riwayat (satu kartu per hari), riwayat akun, dan tinjauan mingguan. Baris setinggi 60dp, sebelumnya kartu sendiri sekitar 71dp ditambah jarak 10dp. Geser ke kiri untuk hapus tetap ada.
- **Rencana:** baris anggaran per kategori jadi tiga lapis (nama utuh dan label ritme, bar, lalu "Rp ... dari Rp ..."), jadi nama panjang tidak terpotong lagi. "Sisa kuota" jadi "Sisa anggaran". Tagihan keluar di Akan datang ditulis merah.
- **Statistik:** pilihan Minggu/Bulan/Tahun jadi tombol "Bulanan" di samping judul; Kategori/Tren/Aset/Kalender jadi tab bergaris bawah; Pengeluaran/Pemasukan jadi dua chip kecil di kartu kategori. Persentase kategori ditulis warna teks biasa karena warna oranye dan kuning yang digelapkan masih di bawah kontras 4,5:1.
- **Huruf lebih ringan di layar yang disentuh:** angka besar w700 (dulu w900), judul w600, nama transaksi w500, jumlah uang w600. Angka uang memakai digit selebar sama supaya kolom rata.

### Dihapus
- Tautan "Semua tagihan" di atas kartu Akan datang (Kelola di kartu itu membuka halaman yang sama).
- Judul "Kartu kredit" yang dobel di Rencana; tinggal judul di dalam kartunya.

### Ditambah
- Bantuan: "Ganti minggu, bulan, atau tahun di Statistik".

### Belum terbukti
- Seluruh tampilan ini baru dilihat di pratinjau web. Belum dilihat di HP: tinggi baris transaksi dengan font sistem vivo, garis pemisah di mode gelap, geser untuk hapus di dalam kartu berkelompok (warna merah harus tetap di dalam sudut kartu), tombol "Bulanan" dan menunya, tab Statistik di layar sempit atau saat ukuran huruf diperbesar, dan apakah w600 tampil sebagai semibold atau bold di HP.

## v7.5.1 (17 Des 2026)

### Diperbaiki
- **"Sisa jatah hari ini" tidak lagi melompat turun saat tagihan berulang tercatat.** Tagihan berulang (kos, langganan) sudah disisihkan dan dibagi rata ke sisa hari sejak awal periode. Dulu, saat tagihan itu tercatat di hari jatuh temponya, nilainya juga memotong sisa jatah hari itu sepenuhnya, jadi angkanya turun tiba-tiba (contoh di tes: dari Rp 260.000 ke minus Rp 100.000) padahal kamu tidak membelanjakan apa pun. Sekarang tagihan itu tetap dihitung sebagai bagian yang sudah disisihkan. Uangnya tidak hilang dari hitungan: di rincian kartu muncul baris "Tagihan berulang tercatat hari ini", dan mulai besok tagihan itu masuk "Sudah terpakai". Berlaku untuk jatah dari anggaran maupun dari saldo.
- Bantuan "Apa arti Sisa jatah hari ini?" menjelaskan hal ini.

### Belum terbukti
- Belum dilihat di HP. Tes membuktikan angkanya sama sebelum dan sesudah tagihan tercatat; yang perlu dicek di HP adalah hari jatuh tempo tagihan berulang berikutnya: angka di kartu utama tidak turun saat tagihan tercatat, dan baris barunya terlihat di rincian.

## v7.5.0 (11 Des 2026)

Tulisan di seluruh app dirapikan mengikuti panduan baru [docs/TULISAN.md](docs/TULISAN.md) (empat keputusan Jose 11 Des: "Sisa jatah", "aplikasi", "Catat cepat", emoji dikurangi). Hitungan uang tidak berubah.

### Diubah
- **"Aman dibelanjakan hari ini" jadi "Sisa jatah hari ini"** di kartu utama Beranda, rinciannya, widget ("Sisa jatah · tanggal"), pengaturan akun ("Jangan hitung di jatah harian"), cicilan, dan Bantuan. Sebelumnya angka yang sama punya dua nama.
- **Template jadi "Catat cepat"** di Pengaturan, halaman, form, konfirmasi, dan pesan hapus.
- Istilah seragam: aplikasi (bukan app), anggaran (bukan budget), ketuk (bukan tekan), perbarui dan unggah, "aplikasi dihapus" (bukan di-uninstall), huruf kapital hanya di awal kalimat ("Mata uang & kurs", "Catat otomatis"), dan titik tiga "…".
- **Emoji dikurangi**: pesan berhasil memakai ✅; emoji dihapus dari judul notifikasi pengingat, peringatan, status, dan keadaan kosong. Sapaan Beranda, pujian di rekap bulanan, dan nama kategori bawaan tetap.
- Notifikasi anggaran lebih tenang: "Mulai menipis" dan "Sudah lewat batas" (dulu "Mulai Seret, Hati-hati! ⚠️" dan "Waduh, Rem Dulu, Jebol! 🚨").
- Penjelasan yang terlalu panjang dipersingkat: backup otomatis, salinan harian, simpan ke Drive, catatan pengingat, Laporan error, dan panduan pertama kali.

### Diperbaiki
- **Teks yang belum pernah diterjemahkan** sekarang punya English dan 中文: seluruh halaman Catat otomatis, panduan pertama kali, beberapa jawaban Bantuan, langkah impor Money Manager, Jejak penyimpanan, dan judul bagian laporan PDF.

### Dihapus
- 468 entri terjemahan yang tidak lagi dipakai (sisa fitur yang dihapus dan teks yang sudah diganti). `tool/i18n/gen.py` sekarang membuangnya sendiri.

### Belum terbukti
- Belum dilihat di HP. Sudah dipotret dari versi web (lihat halaman sebelum-sesudah). Yang perlu dicek di HP: teks yang lebih panjang atau lebih pendek tidak terpotong di kartu utama dan di daftar Pengaturan, terutama dalam English dan 中文; notifikasi pengingat tanpa emoji; nama di widget.

## v7.4.1 (11 Des 2026)

Perbaikan prototipe web, supaya tampilan bisa dibuka dan dipotret di browser sebelum rilis. Tidak ada perubahan yang terlihat di HP.

### Diperbaiki
- Prototipe web (hasil CI tiap branch) berhenti di layar krem sejak penanda penulis jejak simpan memakai nomor proses dari `dart:io`, yang tidak ada di web. `store.load()` gagal diam-diam karena errornya hanya masuk Laporan error. Di web penandanya sekarang `web`; di HP tetap seperti sebelumnya.

### Ditambah
- Pilihan alamat khusus web: `?contoh` (data contoh, panduan pertama dilewati), `tema=gelap|terang`, `bahasa=id|en|zh`. APK Android tidak pernah menjalankannya.
- Cara memotret tampilan dari `ci-out` dicatat di [TEKNIS](docs/TEKNIS.md).

### Belum terbukti
- Tidak ada yang berubah di HP, jadi tidak ada yang perlu dicek di HP untuk rilis ini. Di web sudah terbukti: build branch `web-contoh` terbuka sampai Beranda dengan data contoh, mode terang dan gelap.

## v7.4.0 (11 Des 2026)

Infinity berganti nama jadi **Kept**, dengan logo toples koin (mockup putaran ketiga, pilihan F "Toples koin", disetujui Jose 11 Des). Data, PIN, dan pengaturan tidak berubah; APK baru dipasang di atas versi lama seperti biasa.

### Diubah
- **Nama app jadi Kept** di layar utama, daftar widget (Kept, Kept (kecil), Kept (2x2)), izin akses notifikasi ("Kept: catat otomatis"), notifikasi dan nama kanalnya, dialog sidik jari, seluruh teks di app (Indonesia, English, 中文), Bantuan, judul laporan PDF, lembar Excel, gambar ringkasan, dan catatan error.
- **Logo toples koin**: toples kaca bertutup hijau berisi tiga koin Rp. Ikon app berlatar hitam, ikon monokrom (tema ikon Android 13+), dan ikon status bar ikut diganti. Foto profil bawaan di Beranda, panduan pertama kali, Bantuan, dan rekap cerita memakai logo yang sama, digambar langsung (bukan gambar tertanam).
- **Animasi pembuka**: toples muncul, tiga koin jatuh satu per satu ke dalamnya, tutupnya jatuh dan menutup, lalu tulisan "Kept" naik. Logo di Bantuan saat diketuk: tutup terangkat, koin atas melompat dan berputar.
- **Splash bawaan Android mengikuti mode gelap HP**: krem di mode terang, hitam di mode gelap (dulu selalu krem). Animasi pembuka mulai dari warna yang sama supaya tidak berkedip.
- Nama tampilan bawaan di header jadi "Kept". Data lama yang masih bernama bawaan "Infinity" ikut berganti; nama yang kamu isi sendiri tidak berubah.
- File rilis bernama `Kept-v<versi>.apk`.

### Ditambah
- Bantuan: "Kenapa namanya sekarang Kept?"

### Dihapus
- Gambar logo lama (pita ∞ dan koin) dari kode dan APK, termasuk `ic_widget_logo.png` yang sudah tidak dipakai.

### Sengaja tetap
- Id paket `com.jose.infinity`, kunci tanda tangan, file data, folder backup `Download/Infinity` dan nama file backup, penanda di dalam file backup, alamat `infinity://`, id kanal notifikasi, dan nama kelas widget. Mengubahnya membuat backup lama tidak ditemukan atau widget yang sudah terpasang hilang. Tes baru membuktikan backup tetap saling terbaca dan nama bawaan lama ikut berganti.

### Belum terbukti
- Belum dilihat di HP. Animasi toples di mockup hanya dijelaskan dengan kata-kata, belum pernah dilihat bergerak. Yang perlu dicek: ikon di layar utama vivo X100 (dan ikon tema kalau dipakai), splash Android lalu animasi pembuka di mode terang dan gelap (apakah ada kedipan warna), ikon status bar, logo kecil di foto profil Beranda dan di rekap cerita, logo di Bantuan saat diketuk, nama di daftar widget, dan apakah widget yang sudah terpasang tetap ada.
- Launcher sering menyimpan ikon lama. Kalau ikon Infinity masih muncul setelah update, tunggu sebentar atau mulai ulang HP.

## v7.3.0 (10 Des 2026)

Utang & Piutang, Patungan, Acara, dan Tunda beli dihapus karena tidak dipakai (keputusan Jose, 10 Des; daftar Utang & Piutang di HP Jose kosong). Saldo, transaksi, dan laporan tidak berubah.

### Dihapus
- **Utang & Piutang**: pilihan Utang di tab Rencana, halaman dan lembar utang, pengingat utang (dan saklarnya di Notifikasi), kartu "Perlu perhatian" soal tenggat utang, dan saran "piutang belum kembali" / "utang jatuh tempo" di rekap bulanan.
- **Patungan**: tombol Patungan di tab Rencana dan seluruh alurnya (`35_patungan.dart` dibuang), pengecekan talangan di Cek kesehatan data, dan tanya jawab soal akun Talangan Patungan.
- **Acara**: tombol Acara di tab Rencana dan baris Acara di Pengaturan, halaman acara, pilihan acara di lembar Detail, tanda acara otomatis untuk transaksi baru, dan kartu anggaran acara.
- **Tunda beli**: baris Tunda beli di Pengaturan, halaman dan pengingat masa tunggu.
- Keempatnya hilang dari Preferensi → Fitur (tinggal Cicilan, Target tabungan, Nominal biasa).

### Diubah
- **"Aman dibelanjakan" tidak lagi menyisihkan utang jatuh tempo**, dan catatan "Kalau ... ikut dikurangi" di Kekayaan bersih hanya memakai sisa cicilan. Angka kekayaan bersih utamanya tidak berubah (utang memang tidak pernah masuk ke sana).
- Panduan: penjelasan Aman dibelanjakan dan isi tab Rencana diperbarui.

### Data lama
- Catatan utang, acara, dan tunda beli yang mungkin ada **tetap dibaca dan disimpan apa adanya** (ikut backup), hanya tidak ditampilkan. Tanda acara di transaksi lama tetap ada, juga saat transaksinya diedit. Akun Talangan Patungan (kalau pernah dibuat) tetap akun biasa dan tetap dikecualikan dari jatah. Pilihan fitur dan saklar notifikasi utang lama diabaikan. Tes baru membuktikannya.

### Belum terbukti
- Belum dilihat di HP. Yang perlu dicek: tab Rencana (pilihan tinggal Tagihan, Cicilan, Target; tombol di bawah hilang), Pengaturan bagian Alat bantu, Preferensi → Fitur, halaman Notifikasi, dan lembar Detail di form Catat.

## v7.2.0 (10 Des 2026)

Maskot dan paket gaya dihapus karena tidak dipakai (keputusan Jose, 10 Des). Hitungan uang dan transaksi tidak berubah.

### Dihapus
- **Maskot**: baris Maskot di Beranda, pilihan Maskot di Atur beranda dan di Tampilan (Klasik, Burung Hantu, Rubah, Gagak, gambar sendiri), kalimat status per paket, dan 18 gambar maskot di `assets/mascots` (APK sekitar 1 MB lebih kecil). Suasana jatah tetap dihitung untuk widget layar utama.
- **Paket gaya** (Malam Biru, Kuning Ceria, Merah Kafe): pilihan Gaya, Motif latar, dan Nada kalimat ikut paket di Tampilan, warna dasar per paket, ikon navigasi dan kategori bertema, motif di belakang Beranda, dan warna animasi pembuka per paket. `63_gaya_ikon.dart` dan `65_motif_ikon.dart` dibuang.

### Diubah
- Tampilan: **Tema dan Warna utama selalu tampil** (dulu disembunyikan saat memakai paket selain Klasik).
- Widget layar utama selalu memakai tampilan bersih (bar sisa jatah, tanpa maskot), sama seperti Klasik sebelumnya.
- Rekap cerita bulanan memakai logo Infinity di pojok kiri atas, bukan maskot.
- Panduan "Beli sesuatu yang disengaja": kalimat soal maskot diganti "hari itu tidak berstatus lewat jatah".

### Data lama
- Pengaturan lama (`homeMaskot`, `stylePack`, `packMotif`, `mascotSkin`, `packTone`, `mascotCustomPath`) diabaikan saat dibaca dan tidak ditulis lagi. Tes baru membuktikan pengaturan lain tetap terbaca. Gambar maskot sendiri yang pernah dipilih (kalau ada) tetap di folder app, tidak dipakai.

### Belum terbukti
- Belum dilihat di HP. Yang perlu dicek: Beranda tanpa baris maskot (di HP Jose maskot sudah mati, jadi seharusnya sama), halaman Tampilan, ikon bar bawah, widget layar utama, dan rekap cerita bulanan (logo di lingkaran putih kecil).

## v7.1.0 (10 Des 2026)

Form Catat (pengeluaran dan pemasukan) dibuat lebih rapi dan lebih cepat untuk mengganti kategori. Hitungan uang dan format data tidak berubah.

### Ditambah
- **Deretan kategori di atas tombol angka**: lima kategori yang paling sering dipakai (yang dipin di depan) dan "Semua". Mengganti tebakan kategori cukup satu ketukan, tanpa membuka panel. Tahan kotaknya untuk pin atau sembunyikan.
- Fitur **Nominal biasa** di Preferensi → Fitur untuk chip "Biasanya di ...". Mati bawaannya.
- Panduan: pertanyaan baru "Memilih kategori lebih cepat".

### Diubah
- **Baris form berlabel teks** (Tanggal, Jumlah, Kategori, Akun, Detail), nilainya sejajar dan semua baris setinggi 52 dp. Lingkaran ikon di tiap baris dibuang; ikon hanya untuk kategori dan akun. Kategori ditulis nama sub-nya saja ("Shopping"), bukan jalur grup lengkap.
- **Merah hanya di segmen jenis dan tombol Simpan.** Lingkaran merah nominal, latar merah baris aktif, ikon kalkulator merah, dan bingkai merah "Simpan & lanjut" jadi netral.
- **Panel kategori dua kolom**: grup di kiri, sub dari grup yang terbuka di kanan, sekaligus. Mengetuk grup hanya mengganti kolom kanan, jadi panel tidak berganti isi lagi. Isi kurung nama kategori jadi keterangan abu kecil. Kotak "Sering dipakai" di panel dihapus karena pindah ke deretan di atas tombol angka. Panel ditutup dengan mengetuk baris Kategori atau Jumlah lagi.
- **Saklar "Di luar jatah harian" pindah ke lembar Detail.** Kalau menyala, baris Detail di form menulis "Di luar jatah harian", jadi tidak tersembunyi.
- **Chip "Biasanya di ..." mati bawaannya** (lihat fitur Nominal biasa). Tempatnya dipakai deretan kategori.
- Baris Detail tidak lagi langsung membuka keyboard, supaya saklar di lembar Detail terlihat.
- Panduan: jalan ke saklar di luar jatah dan ke "Bagi ke beberapa kategori" diperbarui (yang kedua sudah lama keliru menyebut tombol "Bagi" di sebelah kategori).
- `tool/i18n/gen.py` memakai jalur relatif ke repo, bukan jalur tetap folder lama.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Yang paling perlu dicek: tinggi lembar Catat di vivo X100 (panel angka sekitar 42 dp lebih tinggi karena deretan, kartu sekitar 80 dp lebih pendek), apakah 9 grup bawaan muat tanpa digulir di panel kategori, dan apakah nama grup panjang terpotong kalau ukuran huruf sistem diperbesar.
- Layar pendek (tinggi di bawah sekitar 830 dp) memakai tombol angka 42 dp. Kartu atas bisa perlu digeser karena panel angka sekarang tidak menyusut mengikuti layar.

## v7.0.2 (1 Nov 2026)

### Diperbaiki
- **Pengenal app bank dan e-wallet salah menebak.** Kata kunci dulu dicocokkan sebagai potongan teks di nama paket, jadi `com.lenovo.*` dianggap OVO, `id.co.danamon.*` dianggap DANA, dan `com.android.bluetooth` dianggap blu. Akibatnya app itu tidak bisa dipakaikan tombol "Jangan tangkap app ini" dan tebakan akunnya keliru. Sekarang kata kunci harus sama dengan satu segmen nama paket (dipisah titik); kata 5 huruf atau lebih boleh jadi awalan segmen. Contoh yang tetap cocok: `id.dana`, `com.gojek.gopay`, `com.bca.mybca.omni.android`, `id.co.bri.brimo`, `id.bmri.livin`.
- Fungsi yang tidak terpakai (`_weekRangeLabel`) dihapus; itu satu-satunya peringatan analyzer.

### Belum terbukti
- Nama paket asli tiap bank dan e-wallet tidak bisa saya verifikasi (pencarian web tidak menemukan daftarnya). Tes memakai nama yang sudah ada di tes lama dan tebakan yang umum. Kalau ada bank yang nama paketnya tidak punya segmen berisi kata kunci, notifikasinya tetap masuk tapi dianggap app biasa: tombol "Jangan tangkap app ini" muncul, tebakan akun tidak jalan. Cek di Beranda → Perlu dicek, apakah notifikasi bankmu masih dikenali.

## v7.0.1 (31 Okt 2026)

### Diubah
- **Form Catat boleh memilih tanggal ke depan**, sampai 60 hari. Dulu pilihan tanggal berhenti di hari ini, jadi gaji yang cair tanggal 1 tidak bisa dicatat tanggal 31. Transaksinya biasa saja, bukan jadwal: langsung menambah atau mengurangi saldo (Total saldo ikut berubah hari itu juga), tapi baru masuk statistik, anggaran, dan jatah di periode tanggalnya. Transaksi berulang tidak berubah.
- Panduan: satu pertanyaan baru, "Bisa mencatat untuk tanggal ke depan?".

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Efek ke angka lain belum diperiksa satu per satu di layar: jatah harian di mode saldo (saldo ikut naik, jadi jatah ikut naik), grafik kekayaan bersih, dan daftar Riwayat dengan transaksi bertanggal besok.

## v7.0.0 (28 Okt 2026)

Rilis besar: Beranda dan navigasi ditata ulang. Hitungan uang, jatah harian, dan format data tidak berubah.

### Ditambah
- **Tombol Catat bulat di tengah bar bawah**, selalu terlihat di semua tab. Menggantikan tombol Catat melayang di kanan bawah yang menutupi isi Beranda, Riwayat, dan Rencana.
- **Ikon gerigi di kartu utama Beranda** (di samping ikon mata) untuk membuka Pengaturan.
- Catatan di Statistik kalau total golongan melewati pemasukan, mis. *Total 104%: tabungan memakai saldo lama.* Kalau penyebabnya pengeluaran biasa, kalimatnya *Total 130%: pengeluaran melebihi pemasukan.*
- Impor dari Money Manager sekarang ada di halaman Backup & pindah HP.

### Diubah
- **Ritme masuk ke kartu utama** sebagai blok tipis di atas Total saldo (persen terpakai, Cepat/Pas/Hemat, bar dengan penanda ritme, hari ke berapa). Hilang hanya saat anggaran sudah habis dan jatah hari ini Rp 0, karena catatan kartu sudah menyebut persennya. Tanpa anggaran, isinya ajakan mengisi anggaran dengan tombol Atur.
- **Maskot jadi satu baris penuh** di bawah kartu utama (gambar kecil, satu kalimat status, titik warna). Pilihan Ritme dan Maskot di Atur beranda tetap berlaku.
- **Bar bawah jadi empat tab**: Beranda, Riwayat, Rencana, Statistik. Tab Lainnya jadi halaman **Pengaturan** (panah kembali, tanpa bar bawah) yang dibuka dari gerigi. Isinya sama; baris "Pengaturan" di dalamnya diganti nama jadi **Preferensi**.
- **Daftar "Perlu perhatian" jadi baris ringkas** (ikon, judul, keterangan, tutup), bukan kartu tinggi tetap yang digeser menyamping.
- **Kartu informasi cukup ditutup sekali** untuk yang terikat satu kejadian: rekap bulan, proyeksi saldo, acara, tagihan, cicilan, kartu kredit, dan belanja tinggi (id sekarang per kategori per bulan). Yang tetap muncul lagi besok: gagal simpan, antrean penuh, kurs lama, utang, target. Catatan tutup yang lebih dari 62 hari dibersihkan otomatis.
- Petunjuk "Ketuk untuk langsung catat, tahan untuk ubah dulu" di Catat cepat tampil 3 kali buka app saja.
- Anggaran di Rencana menampilkan persen sebenarnya (mis. 174%, tidak lagi berhenti di 100%). Warna "Jebol" dan sisa kuota minus jadi kuning tua, bukan merah, sama seperti jatah harian. "Lebih boros dari bulan lalu" di Statistik juga kuning tua.
- **Keterangan dipersingkat** di Pengaturan, kartu utama, dan Statistik. Contoh: Preferensi "Tampilan, gajian, kurs, keamanan"; Backup "Drive, Excel, impor Money Manager"; catatan kartu utama "Anggaran sudah terpakai 174%. Jatah kembali 1 Nov."
- Sheet profil jadi "Profil": hanya nama dan foto. Teks petunjuk "Lainnya → ..." di Bantuan dan pesan error diganti ke "Beranda → gerigi → ...". FAQ Rencana tidak lagi menyebut "menu bawah, tengah".

### Dihapus
- **Header Beranda** (foto, nama, kalimat sapaan atau motivasi). Mata dan gerigi pindah ke kartu utama. Pengaturan sapaan dan motivasi hilang dari sheet profil; datanya tetap tersimpan di berkas, hanya tidak dipakai.
- **Empat pintasan Beranda** (Tagihan, Anggaran, Patungan, Utang). Semuanya ada di tab Rencana.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Yang belum pernah dilihat: bar bawah baru (tinggi 68 dp, ukuran tombol Catat, label tab di layar sempit dan huruf besar), letak mata dan gerigi di kartu utama, baris "Perlu perhatian" dengan judul atau keterangan panjang, baris maskot dan Ritme di kartu yang lebih tinggi, halaman Pengaturan, dan warna kuning tua di Rencana. Semuanya baru ada sebagai mockup HTML.
- Hint Catat cepat dihitung per pembukaan app (bukan per ketukan); belum dicoba bahwa hitungannya benar di HP.

## v6.8.0 (28 Okt 2026)

### Diubah
- **Kartu utama Beranda saat jatah harian Rp 0 karena anggaran sudah habis.** Label "Aman dibelanjakan hari ini" jadi "Jatah hari ini", dan ada satu kalimat penjelas di bawah angka: *Anggaran periode ini sudah terpakai 174%. Jatah harian kembali saat periode baru, 1 Nov.* Kalau Rp 0 itu karena sisa anggaran sudah dicadangkan untuk tagihan, cicilan, atau anggaran khusus (bukan karena anggaran lewat), kalimatnya menjelaskan itu. Angka, warna, bar, dan hitungan jatah tidak berubah. Label lama tetap dipakai selama jatah masih di atas Rp 0, dan "Melewati jatah hari ini" tetap muncul kalau ada belanja hari ini.

### Diperbaiki
- **Jejak simpan (Laporan error) menampilkan sisa potongan baris di paling atas**, mis. `s ok 92758B, file 92758 B`, yang terlihat seperti tulisan terbaru padahal itu ujung baris lama yang terpotong saat file dipangkas. Sekarang potongan itu dibuang.

### Diketahui, belum diubah
- **Tagihan berulang yang jatuh tempo hari ini membuat angka "sisa hari ini" melompat.** Sebelum jam jatuh tempo, tagihan dicadangkan merata ke sisa hari. Begitu diposting, seluruh nominalnya masuk "terpakai hari ini". Contoh di tes: anggaran Rp 3 juta, tagihan Rp 400 ribu, sisa 10 hari: sisa hari ini turun dari +Rp 260 ribu jadi -Rp 100 ribu tepat saat tagihan diposting. Tes baru mencatat perilaku ini apa adanya. Mengubahnya adalah keputusan produk, jadi belum disentuh.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Kalimat penjelas bisa terlalu panjang di layar sempit.

## v6.7.0 (28 Okt 2026)

### Ditambah
- **Tombol "Jangan tangkap app ini" di kartu Dari Notifikasi** untuk notifikasi dari app yang bukan bank atau e-wallet yang dikenal Infinity. Satu ketukan menghapus semua notifikasi app itu dari antrean dan notifikasi berikutnya dari app itu tidak masuk lagi. Ada Urungkan di bar bawah. Daftar app yang diabaikan ada di Catat Otomatis (Atur), dengan tombol *Tangkap lagi*. Riwayat tangkapan mencatat alasannya.
- Latar belakang: Infinity menangkap notifikasi dari **semua** app yang teksnya memuat "Rp" (kecuali Infinity sendiri), bukan hanya bank dan e-wallet. Notifikasi balasan app Claude yang menyebut nominal ikut masuk antrean di HP Jose. Daftar GoPay, OVO, BCA dan lainnya hanya dipakai untuk menebak akun, dan untuk notifikasi bertombol di luar app.

### Diperbaiki
- README keliru menyebut notifikasi hanya dibaca dari daftar bank dan e-wallet. Sudah dikoreksi.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Tombol baru ada di baris yang sama dengan *Abaikan* dan *Catat*; di layar sempit tombolnya turun ke baris berikutnya.
- Tidak ada filter di sisi native (Kotlin), jadi app yang diabaikan tetap "terbaca" oleh layanan notifikasi lalu dibuang saat Infinity memprosesnya. Notifikasi bertombol di luar app memang sudah hanya untuk app yang dikenal.
- Tombol hanya muncul untuk app yang namanya tidak cocok dengan daftar yang dikenal. Pencocokan memakai potongan nama paket (mis. `bni`, `blu`, `dana`), jadi app lain yang namanya kebetulan memuat potongan itu dianggap bank dan tombolnya tidak muncul.

## v6.6.0 (27 Okt 2026)

### Diubah
- **Beranda lebih tenang saat lewat jatah.** Label kartu utama jadi *Melewati jatah hari ini*, angkanya tidak lagi merah, dan bar memakai kuning tua. Ada satu baris netral: *Tercatat. Jatah besok dihitung ulang dari sisa periode.* Angka selisih, terpakai, dan saldo tetap tampil apa adanya.
- **Ritme anggaran**: bar di atas 100% dan penanda *Cepat* sekarang kuning tua, bukan merah.
- **Dua kalimat maskot dilembutkan** di paket gaya: *Aduh kebablasan!* (Kuning Ceria) jadi *Hari ini lewat jatah. Tercatat, besok mulai lagi ya.* dan *Berhenti belanja* (Merah Tegas) jadi *Pikir dulu sebelum belanja*. Nada paket lain tidak diubah.

### Belum terbukti
- Belum dilihat di HP. Gambar maskot tidak diubah: ekspresi Bahaya dan Boros tetap sama. Kalau tetap mengganggu, maskot bisa dimatikan di Atur beranda, dan nada paket bisa dimatikan di pengaturan gaya.
- Warna merah untuk pengeluaran, anggaran per kategori yang jebol, dan peringatan lain tidak diubah.

## v6.5.0 (27 Okt 2026)

### Ditambah
- **Anggaran khusus (amplop) di halaman Anggaran.** Satu kolom baru, *Anggaran khusus (di dalam batas total)*, untuk self reward atau barang besar. Jumlahnya disisihkan dari batas total, jadi jatah harian dihitung dari sisanya. Belanja yang ditandai *Di luar jatah harian* memakai amplop ini dan tidak menyentuh jatah harian, hari ini maupun besok. Kalau amplop habis, kelebihannya mengurangi jatah seperti belanja biasa (mulai besok kalau terjadi hari ini). Amplop yang belum terpakai tetap disisihkan sampai periode berakhir.
- Beranda menampilkan baris *Anggaran khusus: sisa X dari Y* dengan bar tipis, dan form Catat menampilkan sisa amplop di barisnya (label jadi *Pakai anggaran khusus*). Kosongkan kolomnya untuk kembali ke perilaku v6.4.0.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Amplop hanya berlaku kalau anggaran bulanan diisi; di cara hitung dari saldo diabaikan.
- Ritme anggaran dan status anggaran tetap menghitung belanja khusus sebagai bagian anggaran terpakai, karena uangnya memang keluar.

## v6.4.0 (27 Okt 2026)

### Ditambah
- **Saklar "Di luar jatah harian" di form Catat pengeluaran.** Untuk pembelian yang disengaja (self reward, barang besar). Transaksinya tetap tercatat dan tetap mengurangi sisa anggaran, tapi tidak dihitung ke "terpakai hari ini". Hari itu tidak berstatus *Lewat jatah* dan maskot tidak berubah jadi Boros karenanya. Bawaannya mati, jadi pengeluaran biasa tidak berubah.
- **Jatah besok menyesuaikan, tidak ada uang yang disembunyikan.** Karena uangnya memang keluar, sisa anggaran berkurang dan jatah hari-hari berikutnya turun, dibagi ke sisa hari. Jatah hari ini tidak berubah. Di cara hitung dari saldo (tanpa anggaran bulanan) berlaku sama.
- Beranda menampilkan baris "Belanja khusus Rp X" di kartu utama kalau ada transaksi bertanda hari ini, rincian di layar *Aman dibelanjakan* ikut menjelaskannya, dan transaksi bertanda diberi ikon kecil di daftar.
- Satu entri di Panduan tentang saklar ini.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI (tes baru untuk kedua cara hitung, jatah besok, maskot, dan data lama).
- Saklar hanya ada di form pengeluaran biasa. Tidak ada di transfer, pemasukan, transaksi berulang, atau template.

## v6.3.3 (20 Okt 2026)

### Diperbaiki
- **Nominal yang biasa dipakai ("Biasanya di Jajan: 18.000 ...") tertutup panel keypad** di form Catat v6.3.2 (hanya ujung atas chip yang kelihatan). Sekarang chip itu ada di panel, di atas keypad, dan hilang setelah nominal terisi seperti sebelumnya. Ketahuan dari screenshot Jose.

### Diubah
- **Keypad lebih kecil dan panelnya lebih pendek** (tombol tinggi 48, sebelumnya sampai 56, dan panel tidak lagi lebih tinggi dari isinya), supaya tidak terasa menutupi form. Panel kategori tetap tinggi. Akibatnya form bergeser sedikit (sekitar 45 dp) saat berpindah antara keypad dan kategori.

### Belum terbukti
- Belum dilihat di HP. Setelah nominal terisi, ruang chip di atas keypad kosong dan form bergeser saat pindah ke daftar kategori; kalau terasa janggal, kita sesuaikan.

## v6.3.2 (20 Okt 2026)

### Diubah
- **Sorotan form Catat kembali memakai warna jenis transaksi**: merah untuk pengeluaran, hijau untuk pemasukan, biru untuk transfer. Di v6.3.1 sorotan memakai warna aksen tema, dan dengan tema Hijau pengeluaran jadi hijau, yang terasa salah. Bentuk form (kartu bulat, ikon bulat 4 kolom, tombol) tidak berubah.

### Belum terbukti
- Belum dilihat di HP.

## v6.3.1 (20 Okt 2026)

### Diubah
- **Form Catat (pengeluaran dan pemasukan) tampil lebih rapi, dengan gaya Infinity sendiri.** Tanggal, Jumlah, Kategori, Akun, dan Catatan sekarang satu kartu bulat (radius 24 seperti kartu lain di aplikasi) dengan garis tipis antar baris. Tiap baris punya ikon bulat di kiri dan nilainya langsung terbaca tanpa label. Baris yang sedang diisi diberi warna latar dan ikonnya terisi.
- **Warna sorotan mengikuti warna tema aplikasi** (yang dipilih di Pengaturan), bukan merah. Berlaku untuk baris aktif, kategori terpilih, tombol Simpan, dan garis tombol Simpan & lanjut. Hanya penanda jenis di paling atas (Pengeluaran, Pemasukan, Transfer) yang tetap berwarna jenisnya. Form transfer tidak berubah.
- **Panel kategori memakai ikon bulat 4 kolom** dengan nama di bawahnya, tanpa kotak bergaris. Ada bagian *Sering dipakai* (4 kategori) dan *Semua*. Induk yang punya sub membuka dua kolom sub di panel yang sama, judulnya bisa diketuk untuk kembali. Tombol tutup di pojok panel. Tekan lama kategori sering dipakai tetap membuka menu sematkan.
- **Keypad mengisi panel** dengan tombol lebih bulat, tanpa tombol *Pilih kategori* di bawahnya. Tinggi panel sama untuk keypad dan kategori, jadi bagian atas tidak bergeser.
- **Tombol bawah**: *Simpan & lanjut* di kiri, *Simpan* di kanan, tinggi 54 dengan sudut 22 seperti tombol lain.

### Belum terbukti
- Belum dilihat di HP, hanya lolos kompilasi dan tes di CI. Yang paling mungkin meleset: tinggi panel di layar kecil (daftar kategori mungkin perlu digulir), nama kategori dua baris di bawah ikon, dan kontras kartu isian di tema terang.

## v6.3.0 (19 Okt 2026)

### Diubah
- **Form Catat (pengeluaran dan pemasukan) dibuat seperti Money Manager.** Form sekarang berupa baris isian: Tanggal, Akun, Jumlah, Kategori, Catatan. Panel di bawahnya berganti sesuai baris yang aktif: keypad angka untuk Jumlah, atau daftar kategori yang tinggi untuk Kategori. Memilih kategori cukup satu ketukan, lalu panel kembali ke keypad. Induk yang punya sub membuka daftar sub di panel yang sama, dengan tombol kembali. Tombol *Pilih kategori* di bawah keypad membawa langsung ke daftar kategori. Keypad lebih besar karena tingginya mengisi panel.
- Tombol *Sembunyikan angka* tidak ada lagi di pengeluaran dan pemasukan, karena panelnya sudah berganti sendiri. Form **transfer** tidak diubah (tetap susunan lama dengan tombol itu).
- Ketuk baris Tanggal, Akun, atau Catatan membuka pemilih yang sama seperti sebelumnya.

### Belum terbukti
- Belum dilihat di HP. Susunannya mengikuti ingatan saya tentang Money Manager dan mockup yang Jose setujui, bukan salinan persis.

## v6.2.3 (19 Okt 2026)

### Dirapikan
- **Form Catat, daftar kategori**: ikon dan nama tiap induk kategori sekarang terpusat di selnya, jadi antar kolom sejajar. Sebelumnya isi sel menempel ke kiri atas dan lebarnya mengikuti teks, sehingga kolom tampak bergeser-geser. Penanda "punya sub" pindah ke pojok ikon (sebelumnya menimpa nama).
- **Sub-kategori** tampil dua kolom sama lebar dengan tepi rata (nama panjang jadi dua baris), bukan chip selebar teks yang tepinya acak.
- **Akun, tanggal, dan catatan** naik ke bawah nominal, bukan di dasar daftar kategori yang harus digulir. Tombol *Catatan, struk, bagi* diperpendek jadi *Catatan*; struk dan bagi tetap ada di dalamnya.

### Belum terbukti
- Diturunkan dari screenshot Jose dan kode, belum dilihat hasilnya di HP.

## v6.2.2 (19 Okt 2026)

### Diperbaiki
- **Nominal "Biasanya di ..." di form Catat tampil selebar layar**, satu baris per nominal, sehingga memakan sekitar 300 px dan mendorong daftar kategori ke bawah keypad. Bug sejak 5.12.0 (kotak berisi `alignment` mengisi lebar yang tersedia). Sekarang berupa chip kecil sebaris dengan labelnya.
- Tombol *Simpan & lanjut* tidak lagi patah jadi dua baris; lebar dua tombol simpan dibuat sama.

### Diubah
- **Keypad angka bisa disembunyikan** dengan tombol *Sembunyikan angka* di atasnya, supaya daftar kategori lebih lega. Pilihannya diingat selama app terbuka. Tinggi tiap tombol angka juga dikurangi sedikit (46 jadi 42).

### Belum terbukti
- Belum dilihat di HP. Perbaikan chip diturunkan dari screenshot Jose dan kode, bukan dari penampakan hasilnya.

## v6.2.1 (19 Okt 2026)

### Diperbaiki
- **Error "Null check operator used on a null value"** yang tercatat di Laporan error setiap kali widget, pintasan ikon, atau tombol notifikasi membuka Infinity. Alamat `infinity://...` yang dibawa ketukan itu ternyata juga dikirim ke sistem rute Flutter, yang tidak punya rute bernama. Tidak merusak data dan app tetap terbuka, hanya mengotori laporan. Sekarang pengiriman alamat ke rute dimatikan; widget dan pintasan tetap ditangani lewat home_widget seperti sebelumnya.

### Belum terbukti
- Perbaikannya bergantung pada pengaturan `flutter_deeplinking_enabled` yang diakui Flutter 3.47.6. Belum dicoba di HP. Cara cek: ketuk widget atau pintasan *Catat pengeluaran*, lalu lihat apakah jumlah error di Laporan error bertambah.

## v6.2.0 (19 Okt 2026)

### Dirapikan
- **Huruf besar-kecil seragam**: judul, tombol, dan menu memakai huruf kecil kecuali kata pertama (mis. *Transaksi terakhir*, *Akun & dompet*, *Reset semua data*, *Simpan akun*, *Edit transaksi*). Sebelumnya dua gaya tercampur, kadang di layar yang sama.
- Ejaan **Impor** dari Money Manager (sebelumnya *Import*).
- Tombol **Kalau...** di Statistik diganti **Simulasi**, sama dengan judul halamannya.
- Daftar kategori di Statistik tidak lagi mengulang *ketuk untuk rincian* di tiap baris; baris yang punya rincian diberi panah.

- **Lainnya dikelompokkan**: *Data saya* (akun, kategori, template, transaksi berulang, impor), *Alat bantu* (tinjauan minggu lalu, tunda beli, acara), lalu *Bantuan*. *Reset semua data* berjudul merah dan terpisah.
- **Rencana** tidak lagi mengulang judul: satu tautan per tab (*Semua tagihan*, *Semua cicilan*, dst.), dan judul *Anggaran* ganda dihapus.
- **Kartu anggaran**: bar sekarang terisi sesuai yang terpakai (sama dengan kartu di Beranda), dengan persen *terpakai* dan chip status pendek (*Aman*, *Mulai seret*, *Jebol*) menggantikan kalimat panjang berikon.
- **Riwayat**: judul dan pilihan Daftar/Kalender sekarang satu baris (dua ikon), jadi kontrol di atas daftar tinggal pencarian dan filter periode.
- **Nominal pengeluaran biasa berwarna netral** di Riwayat, Beranda, detail, transaksi berulang, dan template. Merah dipakai hanya untuk peringatan (anggaran jebol, saldo minus). Pemasukan tetap hijau.
- Teks bantu berukuran 11 sampai 11,5 dinaikkan ke 12 di tempat yang aman (keterangan, subjudul, catatan kaki).

### Ditambah
- **Gabungkan kategori**: di editor kategori, *Gabungkan ke...* memindahkan semua transaksi (termasuk bagian split), transaksi berulang, template, dan batas anggaran ke kategori lain, lalu menghapus kategori asal. Total tidak berubah. Daftar kategori kini menampilkan jumlah transaksi per kategori dan *Belum dipakai* untuk yang kosong.

### Untuk melacak
- Jejak penyimpanan sekarang memuat penanda proses dan salinan di tiap baris, supaya terlihat apakah dua penulis yang menyimpan bersamaan itu dua objek di app yang sama atau dua proses terpisah.

## v6.1.0 (19 Okt 2026)

### Logo bergerak
- **Animasi pembuka lebih hidup**: koin berputar saat jatuh, memantul dua kali, dan gepeng sedikit saat mendarat. Pita berdenyut sekali, ada riak tipis dari tempat koin mendarat, kilau lewat di koin, dan huruf *Infinity* naik satu per satu. Lamanya 2 detik (sebelumnya 1,8 detik); versi *Tiap buka* tetap sekitar 1 detik.
- **Warna animasi pembuka ikut paket gaya** (Malam Biru, Kuning Ceria, Merah Kafe) dan tema gelap. Di latar gelap atau kuning, logo diletakkan di atas cakram krem supaya garis tinta logo tetap terbaca. Latar mulai dari krem yang sama dengan splash Android, lalu bergeser ke warna paket dalam sekitar 0,2 detik.
- **Logo bisa diketuk** di halaman Bantuan (menu Lainnya) dan di panduan pertama kali: koin melompat, berputar sekali, lalu mendarat. Main sekali saat halaman terbuka. Tidak bergerak kalau *Kurangi animasi* di HP menyala.
- Bintang kecil di logo sekarang bergaris tinta; yang putih polos nyaris tidak terlihat di atas krem.

### Diperbaiki
- Layar tunggu sebelum animasi pembuka berwarna gelap padahal splash Android krem, jadi saat membuka app bisa berkedip krem, gelap, krem. Sekarang krem.

### Belum terbukti
- Semua gerak ini baru diuji lewat pratinjau di browser dan tes otomatis untuk garis waktunya. Belum dilihat di HP. Splash Android sebelum app siap tetap krem dan diam.

## v6.0.0 (19 Okt 2026)

Rilis penanda untuk rangkaian 5.11 sampai 5.14.1. Tidak ada perubahan kode dibanding 5.14.1; isinya sama persis, hanya nomornya yang naik supaya satu paket perubahan ini mudah disebut. Yang berubah sejak 5.10:

### Dicatat lebih cepat
- Kategori langsung di form Catat (ketuk induk, sub muncul di tempat), nominal yang biasa, dan Simpan & lanjut (5.12.0).
- Catat cepat di Beranda langsung menyimpan dengan tombol Batalkan; tahan untuk membuka form (5.12.1).

### Beranda dan tampilan
- Beranda dua kartu dengan Maskot dan Ritme, maskot bergambar dengan 6 ekspresi (5.11.0, 5.11.1).
- Widget bersih dan ikut mode gelap, tiga ukuran; angka pengeluaran harian di kotak kalender (5.11.0).
- Tinjauan mingguan: kartu satu baris dan halaman detail dengan tiga temuan (5.14.0).
- Paket gaya: maskot dan nada kalimat ikut paket, cakram Burung Hantu di mode gelap (5.14.1).

### Data
- Salinan harian terenkripsi di HP (7 hari terakhir) dengan layar Pulihkan (5.13.0).

### Belum terbukti di HP
Semua rilis ini hanya lolos tes otomatis dan build di CI. Tampilan widget, Beranda, form Catat, dan kartu-kartu baru belum dilihat langsung di perangkat saat rilis ini dibuat.

## v5.14.1 (19 Okt 2026)

### Ditambah
- **Maskot "Ikut paket".** Pilihan baru di Pengaturan, Tampilan, Maskot: maskot otomatis mengikuti paket gaya, yaitu Malam Biru dengan Burung Hantu, Kuning Ceria dengan Rubah, Merah Kafe dengan Gagak (Klasik tetap maskot klasik). Pengaturan maskot yang sudah kamu pilih tidak diubah. Widget ikut maskot yang berlaku.
- **Nada kalimat ikut paket.** Kalimat di kartu Maskot kini punya watak sesuai paket: Malam Biru tenang, Kuning Ceria ceria, Merah Kafe tegas, masing-masing enam kalimat untuk enam suasana. Bisa dimatikan di Tampilan ("Nada kalimat ikut paket"); paket Klasik tetap netral.

### Diperbaiki
- **Burung Hantu di mode gelap** kini diberi cakram terang tipis di kartu Maskot, karena gambarnya sendiri gelap dan di atas latar biru gelap hanya matanya yang terlihat. Mode terang tidak berubah.

## v5.14.0 (19 Okt 2026)

### Ditambah
- **Tinjauan mingguan.** Kartu satu baris di Beranda (Senin sampai Rabu, setelah ada dua minggu penuh catatan) berisi total pengeluaran minggu lalu dan naik atau turunnya dari minggu sebelumnya. Ketuk untuk membuka halaman detail: 7 batang harian, hari terbesar, dan sampai tiga temuan: kategori dengan kenaikan rupiah terbesar (minimal Rp 50.000 dan 20%), transaksi kecil yang berulang (sampai Rp 50.000, judul sama, minimal 3 kali; angka setahun hanya total minggu itu dikali 52, perkiraan kasar), dan ritme anggaran bulan ini (kalau Anggaran global diisi). Tombol X menutup kartu untuk minggu itu; membuka detail juga menandainya sudah dilihat. Tinjauan tetap bisa dibuka kapan saja dari Lainnya. Hanya pengeluaran yang dihitung; transfer antar akun tidak.
- Kartunya bisa dimatikan di Atur Beranda ("Tinjauan mingguan"). Daftar kartu Beranda yang sudah tersimpan mendapat kartu ini sekali, di paling atas; kalau kamu matikan, tidak muncul lagi.

## v5.13.0 (19 Okt 2026)

### Ditambah
- **Versi harian di HP.** Tiap hari, begitu data terbaca utuh saat app dibuka, Infinity menyalin file datanya (tetap terenkripsi) ke folder app, dan menyimpan 7 hari terakhir. Di Backup & Pulihkan ada daftar "Versi harian di HP" (tanggal, jumlah transaksi dan kantong) dengan tombol Pulihkan. Sebelum memulihkan, data sekarang disimpan dulu ke Download/Infinity, sama seperti pulihkan dari file. Gunanya untuk kasus data tiba-tiba kembali ke kondisi lama. Salinan ini hilang kalau app di-uninstall; untuk itu backup di Download tetap yang dipakai.
- Salinan dibuat dari file yang baru saja terbaca, sebelum ada tulisan hari itu. Jalur tulis data tidak diubah.

## v5.12.1 (19 Okt 2026)

### Diubah
- **Catat cepat langsung menyimpan.** Ketuk template di Beranda: transaksi langsung tersimpan dengan tanggal dan jam sekarang, lalu muncul "Batalkan" selama beberapa detik. Tekan-tahan template untuk membuka form dulu. Kalau template belum lengkap (nominal kosong, kategori atau akun sudah dihapus, jumlah diterima kosong untuk transfer beda mata uang) atau saldo/limit akun tidak cukup, form tetap dibuka seperti sebelumnya supaya bisa dilengkapi. Halaman Template tetap membuka form.

## v5.12.0 (19 Okt 2026)

### Diubah
- **Kategori langsung di form Catat transaksi.** Sheet "Semua kategori" tidak dipakai lagi di form ini. Baris atas tetap "Sering dipakai" (empat teratas, satu ketukan). Di bawahnya ada semua kategori induk; ketuk satu (mis. Kebutuhan Pokok) dan sub-kategorinya muncul tepat di bawah barisnya, ketuk sub untuk memilih. Induk tanpa sub langsung terpilih. Untuk kategori yang jarang dipakai ini 2 ketukan, sebelumnya 3 (Semua, induk, sub). Tekan-tahan untuk pin di "Sering dipakai" tetap ada.

### Ditambah
- **Nominal yang biasa.** Saat jumlah masih kosong, muncul sampai tiga nominal yang paling sering dipakai di kategori terpilih (minimal dua kali dalam 180 hari terakhir). Satu ketukan mengisi jumlah.
- **Simpan & lanjut.** Tombol kedua di form transaksi baru: menyimpan lalu form tetap terbuka dan dikosongkan (jenis, akun, tanggal, dan acara tetap). Tidak tersedia saat mengedit.

## v5.11.1 (19 Okt 2026)

### Diperbaiki
- **Kartu Maskot di Beranda kembali memakai gambar maskot dengan 6 ekspresi** (senang, biasa, waspada, bahaya, lewat jatah, ngantuk), tanpa lingkaran latar. Di v5.11.0 kartu ini memakai satu emoji hewan yang tidak berubah ekspresi.

## v5.11.0 (19 Okt 2026)

### Diubah
- **Beranda dua kartu.** Kartu utama sekarang berisi sisa jatah hari ini, bar, "Terpakai" dan "Jatah", lalu Total saldo. Cincin dan maskot besar diganti baris dua kartu: **Maskot** ("Status Owl", titik status, emoji, satu kalimat kondisi) dan **Ritme** (persen anggaran terpakai dibanding hari di periode). Titik status tidak berkedip, dan kalimatnya tetap menjelaskan kondisi sehingga tidak bergantung pada warna. Owl, Rubah, dan Gagak tampil sebagai emoji; maskot klasik dan gambar sendiri tetap memakai gambarnya. Tanpa anggaran bulanan, kartu Ritme mengajak mengisinya.
- **Catat cepat jadi satu baris, tiga kolom** (tiga template pertama; sisanya lewat Semua).

- **Form Catat: Jumlah, Catatan, lalu Kategori.** Setelah mengisi jumlah, kursor pindah ke Catatan, bukan membuka panel kategori. Kategori sekarang berupa chip: yang terpilih, lima yang paling sering dipakai, dan "Semua kategori" yang membuka panel lengkap. Kategori terisi otomatis dari riwayat catatan yang sama (sebelumnya otomatis ini hampir tidak pernah jalan karena kategori dipilih sebelum Catatan diisi). Kategori tetap wajib.

- **Widget bersih, tanpa maskot, mengikuti mode gelap HP.** Ketiga ukuran (4x2, 2x2, 2x1) untuk gaya Klasik kini berlatar putih di mode terang dan charcoal di mode gelap, dengan bar sisa jatah hari ini (merah saat lewat jatah). Gaya Malam, Kuning, dan Merah tetap memakai widget lama dengan cincin dan maskot. Belum diuji di HP: tampilan widget hanya bisa dicek setelah APK dipasang.

- **Ikon menu Lainnya dan empat pintasan Beranda memakai satu warna aksen** (sebelumnya pelangi: indigo, pink, ungu, biru, amber). Merah hanya tersisa untuk Reset Semua Data. Gaya ikon kategori tetap bisa dipilih di Pengaturan seperti biasa.

### Ditambah
- **Jumlah pengeluaran di kotak kalender** (Riwayat > Kalender dan Statistik > Kalender), ringkas seperti "25 rb". Tidak tampil kalau saldo disembunyikan.
- **Atur Beranda**: pilihan menampilkan kartu Maskot dan Ritme.

## v5.9.2 (15 Okt 2026)

### Diperbaiki
- **Penjaga satu jendela.** Kalau Infinity sudah terbuka lalu dibuka lagi dari luar (ikon, widget, notifikasi, pintasan), jendela baru langsung ditutup dan jendela lama dibawa ke depan, lengkap dengan aksi yang dibawa. Sebelumnya dua jendela bisa hidup sekaligus, masing-masing memegang salinan data sendiri, dan salinan yang lebih lama bisa menimpa yang baru. Ini bagian dari penyebab data yang kadang kembali ke kondisi lama. Perbaikan ini belum terbukti di HP: kalau penyebabnya ternyata dua proses, bukan dua jendela, penjaga ini tidak menolong.

### Ditambah
- **Catatan peluncuran di Jejak penyimpanan** (Lainnya > Laporan error). Tiap jendela Infinity yang dibuat atau dihancurkan tercatat bersama sumber pembukanya, jadi kalau data hilang lagi kelihatan siapa yang membuka jendela kedua.

## v5.9.1 (15 Okt 2026)

### Diperbaiki
- **Notifikasi "Transaksi terdeteksi" sekarang muncul melayang di atas layar.** Sebelumnya channel-nya berprioritas biasa, jadi hanya bunyi dan masuk ke panel notifikasi tanpa pop-up. Sekarang berprioritas tinggi, lengkap dengan tombol Keluar / Masuk / Abaikan. Konfirmasi setelah menekan tombol dibuat tenang (tidak ikut melayang). Android tidak mengizinkan app menaikkan prioritas channel yang sudah ada, jadi dibuat channel baru; pengaturan notifikasi lama untuk channel ini kembali ke bawaan.

## v5.9.0 (15 Okt 2026)

### Ditambah
- **Sisihkan sebagian saldo dari "Aman dibelanjakan".** Saat saklar "Jangan hitung di Aman dibelanjakan" menyala, ada pilihan *Seluruh saldo* atau *Sebagian saja*. Dengan Sebagian saja kamu isi nominal (mis. BCA Rp 500 ribu): hanya nominal itu yang disisihkan, sisanya dihitung sebagai saldo yang boleh dipakai. Kalau saldo turun di bawah nominal itu, semuanya disisihkan.

### Diubah
- Akun dengan sisihan sebagian dianggap akun harian, jadi transfer ke akun itu tidak dihitung sebagai Tabungan di statistik (hanya akun yang disisihkan seluruh saldonya yang dihitung begitu).

## v5.8.0 (15 Okt 2026)

### Ditambah
- **Target Tabungan bisa dihitung dua arah.** Di editor target ada pilihan "Rencana menabung": *Tentukan tenggat* (aplikasi hitung berapa yang perlu disetor per bulan) atau *Tentukan setoran* (isi setoran tetap per bulan, aplikasi hitung kapan target tercapai, dibulatkan ke atas). Ada kartu hasil yang ikut berubah saat angka diketik, plus tombol cepat tenggat 6 bulan, 1 tahun, 2 tahun.

### Diubah
- Kartu target sekarang menampilkan "Rp X / bulan" dengan jelas, lengkap dengan perkiraan bulan tercapai dan sisa bulan, bukan lagi teks abu-abu kecil. Di Beranda tampil versi ringkas.
- Ringkasan "Setoran target tabungan bulan ini" di Aman dibelanjakan ikut memakai setoran tetap kalau dipilih.

## v5.7.0 (15 Okt 2026)

### Ditambah
- **Jenis akun baru: Tabungan dan Dana Darurat.** Keduanya otomatis dihitung sebagai tabungan: transfer ke akun ini dari akun harian masuk golongan Tabungan di statistik, dan saldonya tidak ikut "Aman dibelanjakan" (tidak perlu menyalakan saklar lagi). Saklar tetap ada untuk e-wallet, tunai, dan rekening bank yang dipakai menabung. Impor dari Money Manager sekarang memetakan akun bernama "tabung..." ke jenis Tabungan (sebelumnya Investasi).

## v5.6.2 (15 Okt 2026)

### Diperbaiki
- **Transaksi baru bisa tertimpa kalau dua salinan Infinity berjalan bersamaan.** Terbukti dari Jejak penyimpanan: dua salinan menulis ke file yang sama dalam selisih 2 milidetik, dan salinan yang datanya lebih lama menulis terakhir. Sekarang kedua salinan menggabungkan datanya secara tiga arah (berdasarkan id, dibandingkan dengan keadaan terakhir yang sama-sama diketahui): tambahan dan perubahan dari kedua sisi bertahan, dan hapusan dari satu salinan ikut ke yang lain. Pengaturan digabung per kolom. Pengecekan dilakukan sebelum dan sesudah tiap penyimpanan, dan tiap 5 detik saat app terbuka. Kejadiannya tercatat di Jejak penyimpanan ("file diubah salinan lain").
- Ciri file untuk mendeteksi tulisan salinan lain kini dihitung sebelum file sementara diganti nama, jadi tulisan yang datang tepat sesudahnya tidak lagi terbaca sebagai tulisan sendiri.

## v5.6.1 (15 Okt 2026)

### Diperbaiki
- **Gagal simpan tidak lagi diam-diam.** Kalau perubahan gagal ditulis ke file, muncul pesan di layar (tidak lebih sering dari sekali per 30 detik), dulu hanya terlihat kalau membuka Kesehatan data.
- **Transaksi yang dibuang saat data dimuat sekarang tercatat.** Transaksi yang akunnya tidak ada di data tidak bisa ditampilkan dan sebelumnya dibuang tanpa jejak. Sekarang jumlahnya dan rinciannya (tanggal, jenis, nominal, judul) masuk Laporan error dan Jejak penyimpanan, supaya bisa dicatat ulang.

## v5.6.0 (15 Okt 2026)

### Diperbaiki
- **Transfer ke akun Investasi tidak dihitung sebagai tabungan di statistik.** Sebelumnya hanya akun yang memakai saklar "Jangan hitung di Aman dibelanjakan" yang dihitung, dan saklar itu tidak muncul untuk akun bertipe Investasi, jadi transfer ke akun Investasi tidak pernah masuk golongan Tabungan. Sekarang akun bertipe Investasi otomatis dihitung sebagai tabungan.

### Diubah
- **Keterangan saklar tabungan di form akun.** Sekarang jelas bahwa transfer ke akun itu dari akun harian dihitung sebagai Tabungan di statistik. Akun bertipe Investasi menampilkan catatan yang sama.

## v5.5.6 (14 Okt 2026)

### Ditambah
- **Jejak penyimpanan** di Lainnya, Laporan error: catatan singkat kapan data dimuat dan disimpan (sumber data, jumlah transaksi, nilai anggaran, ukuran file, folder data, dan kegagalan menulis), terbaru di atas, dengan tombol Salin. Untuk melacak kenapa perubahan kadang tidak bertahan setelah app dibuka ulang.

### Diubah
- **Laporan error sekarang terbaru di atas.** Sebelumnya entri terbaru ada di bagian paling bawah, jadi saat file dipotong karena terlalu panjang, yang hilang justru error terbaru.

## v5.5.5 (14 Okt 2026)

### Diperbaiki
- **Tampilan basi kalau ada dua jendela Infinity.** Saat Infinity kembali ke depan, dan tiap 20 detik saat terbuka, app mengecek apakah file data diubah jendela lain. Kalau ya, perubahannya langsung diambil, jadi transaksi yang tampak "hilang lalu muncul lagi" tidak menunggu penyimpanan berikutnya, dan jendela yang basi tidak menimpa data yang lebih baru.

## v5.5.4 (14 Okt 2026)

### Diperbaiki
- **Transaksi bisa hilang diam-diam kalau dua jendela Infinity menulis bergantian.** Sebelum menyimpan, Infinity sekarang mengecek apakah file data diubah pihak lain sejak terakhir dibaca. Kalau ya, versi itu disimpan dulu sebagai salinan pengaman (3 terakhir), lalu transaksi, akun, kategori, aturan berulang, dan template yang belum ada di sini digabung berdasarkan id, baru disimpan. Kejadian ini tercatat di Log error ("file data diubah pihak lain").

### Ditambah
- **Status layanan di Catat Otomatis.** Kartu baru menampilkan apakah layanan penangkap notifikasi tersambung, kapan notifikasi terakhir diterima (beserta nama paket aplikasinya), dan kapan notifikasi berisi nominal terakhir masuk. Ada tombol "Sambungkan ulang", dan Infinity menyambungkan otomatis saat halaman dibuka kalau izin aktif tapi layanan belum tersambung. Ini untuk melacak kenapa notifikasi bank tidak tertangkap.

## v5.5.3 (13 Okt 2026)

### Diperbaiki
- **Gagal menyimpan data ("Cannot rename file ... .tmp: No such file or directory").** Dua penulis bersamaan (mis. dua jendela Infinity terbuka sekaligus, bisa terjadi saat membuka dari widget) memakai satu file sementara yang sama, jadi salah satunya gagal dan perubahannya tidak tersimpan. Sekarang tiap penyimpanan memakai file sementara dengan nama unik, mencoba sekali lagi kalau file itu hilang di tengah jalan, dan sisa file sementara lama dibersihkan saat app dibuka.
- **Infinity tidak lagi membuat jendela kedua.** Membuka dari widget atau notifikasi sekarang kembali ke Infinity yang sudah berjalan (mode peluncuran singleTask), bukan membuat salinan kedua yang bisa menimpa data dengan versi yang lebih lama.
- **Notifikasi uang masuk berbahasa Inggris dibaca sebagai pengeluaran.** Teks seperti "You received IDR 1,496,000.00 from ..." (Financial Diary myBCA di HP berbahasa Inggris) sekarang dikenali sebagai uang masuk, bukan pengeluaran. Kata lain yang ikut dikenali: "incoming transfer", "money received", "funds received", dan "credited".

## v5.5.2 (13 Okt 2026)

### Diperbaiki
- **Layar "Data belum bisa dibuka" saat membuka dari widget.** Gagal membaca kunci data sering hanya sesaat, jadi sekarang Infinity mencoba lagi sendiri sampai tiga kali (tiap 2,5 detik) sebelum menyerah, dan pembacaan kunci di awal dicoba empat kali dengan jeda makin panjang. Kalau tetap gagal, layar itu menampilkan baris kecil "Kode: ..." berisi penyebab teknisnya (mis. secure storage kosong atau dekripsi gagal) supaya masalahnya bisa dilacak. Datamu tidak diubah atau dihapus oleh langkah ini.

## v5.5.1 (13 Okt 2026)

### Diubah
- **Judul langsung bisa diketik.** Ketuk tulisan "+ Tambah judul atau catatan" di form transaksi, dan kolom Judul langsung aktif dengan keyboard terbuka, tanpa perlu mengetuk kolomnya lagi. Tombol "Catatan, struk, bagi" tetap membuka lembar tanpa keyboard, karena isinya juga foto struk dan acara.

## v5.5.0 (13 Okt 2026)

Widget layar utama sekarang ikut gaya dan maskot pilihanmu.

### Diubah
- **Widget ikut gaya.** Ketiga widget (4x2, 2x2, 2x1) memakai warna gaya yang kamu pilih: Malam Biru, Kuning Ceria, atau Merah Kafe, lengkap dengan garis tepi. Gaya Klasik tetap seperti sebelumnya (biru gelap kehijauan).
- **Widget ikut maskot.** Cincin di widget menampilkan Burung Hantu, Rubah, Gagak, atau gambar sendiri sesuai pilihan di Pengaturan, bukan lagi selalu maskot lama. Kalau gambarnya tidak terbaca, widget kembali ke maskot klasik.
- Motif latar (kabut, awan, lampu) belum ada di widget; hanya warna dan garis tepi.

## v5.4.1 (13 Okt 2026)

### Diubah
- **Bagian bawah Statistik lebih ringkas.** Daftar "Lainnya" yang berisi lima baris diganti satu baris empat tombol: Rekap bulan, Rekap tahun, Kalau..., dan Ekspor. Ekspor membuka pilihan Laporan PDF dan Bagikan ringkasan bulan. Di tampilan Minggu dan Tahun hanya Rekap tahun dan Kalau... yang tampil, karena rekap bulan, PDF, dan bagikan memang untuk satu bulan.

## v5.4.0 (13 Okt 2026)

Gaya tidak lagi polos: tiap gaya punya motif latar sendiri, dan ikon kategori serta menu bawah ikut gayanya.

### Ditambah
- **Motif latar di Beranda.** Malam Biru: pusaran, bulan sabit, dan bintang. Kuning Ceria: kabut dan awan putih. Merah Kafe: lampu gantung merah dengan cahaya hangat dan biji kopi. Motif juga tipis di kartu utama. Bisa dimatikan di Pengaturan, Tampilan, Motif latar.
- **Ikon per gaya.** 22 ikon kategori dan ikon menu bawah mengikuti gaya yang dipilih, dengan gambar yang sama gayanya dengan ikon Tagihan, Anggaran, Patungan, Utang, dan Target. Lima ikon pintasan itu tidak berubah. Gaya Klasik tetap memakai ikon lama.

### Diubah
- **Merah Panggung jadi Merah Kafe.** Palet baru: merah marun dan krem hangat, bukan lagi hitam dan merah tajam. Selalu gelap.

## v5.3.0 (13 Okt 2026)

Dua cara baru melihat uangmu: kalender pengeluaran dan simulasi "Kalau...". Semuanya dihitung dari data di HP.

### Ditambah
- **Kalender di Statistik.** Tab keempat setelah Kategori, Tren, dan Aset (tidak ada di tampilan Tahun). Tiap hari diwarnai dari hijau (hemat) sampai merah (boros), jadi hari yang jebol langsung kelihatan. Ketuk satu hari untuk melihat total, jumlah transaksi, kategori terbesar, dan selisihnya dari patokan. Patokannya jatah harian dari anggaranmu; kalau belum ada anggaran, rata-rata harian dari data sampai 90 hari terakhir, dan kalau data kurang dari seminggu, warna dibandingkan dengan hari paling boros di bulan itu. Di bawahnya ada ringkasan: berapa hari di bawah patokan dan hari paling boros.
- **Kalau...** Simulasi kebiasaan. Pilih Hemat harian, Tabung, atau Cicilan, lalu geser angka dengan tombol - dan +. Infinity menghitung kapan target tabunganmu tercapai atau cicilanmu lunas, dibanding kalau tidak ada perubahan. Sisa uang bulanan diambil dari rata-rata 3 periode terakhir dan bisa kamu ubah kalau tidak pas. Dibuka dari Statistik (bagian Lainnya) atau dari tab Cicilan dan Target di Rencana. Ini perkiraan, bukan janji.

## v5.2.0 (13 Okt 2026)

Statistik dan Rencana lebih ringan: satu ringkasan di atas, isi lainnya dibagi ke tab, tidak lagi menumpuk panjang ke bawah.

### Diubah
- **Statistik.** Di atas ada satu kartu ringkasan: pengeluaran periode ini, perbandingannya dengan periode sebelumnya (mis. "8% lebih hemat dari bulan lalu"), lalu Pemasukan, Selisih, dan Rata-rata/hari. Perbandingan untuk periode yang masih berjalan memakai jumlah hari yang sama dari periode sebelumnya, supaya adil. Isinya dibagi ke tiga tab: **Kategori** (donat, daftar kategori, Golongan pengeluaran), **Tren** (grafik dan perbandingan dengan bulan lalu), dan **Aset** (kekayaan bersih dan saldo per akun). Rekap dan saran bulan, Rekap tahun, Laporan PDF, dan Bagikan ringkasan pindah ke bagian Lainnya di bawah.
- **Rencana.** Anggaran tetap di atas. Saran jadi satu baris ("N saran untuk bulan ini") yang dibuka dengan sekali ketuk. Tagihan (termasuk kartu kredit), Cicilan, Target, dan Utang sekarang berupa empat tab, jadi hanya satu yang tampil sekaligus. Tab untuk fitur yang kamu matikan tidak muncul. Patungan dan Acara tetap di bawah.

## v5.1.0 (13 Okt 2026)

Tampilan Infinity bisa dipilih: tiga gaya baru dan tiga maskot hewan, semuanya opsional dan tetap offline.

### Ditambah
- **Gaya.** Di Pengaturan, Tampilan, pilih Gaya: Klasik (seperti biasa), Malam Biru (biru malam dengan garis neon cyan), Kuning Ceria (kuning cerah dengan garis hitam tebal), atau Merah Panggung (hitam dan merah tajam). Tiap gaya mengganti warna dasar, Terang atau Gelap, dan ikon pintasan Tagihan, Anggaran, Patungan, dan Utang di Beranda. Gaya selain Klasik mengatur Terang atau Gelap sendiri dan menggantikan Warna utama; pemasukan tetap hijau dan pengeluaran tetap merah.
- **Maskot.** Di Pengaturan, Tampilan, pilih Maskot: Klasik (maskot lama), Burung Hantu, Rubah, Gagak, atau Gambar sendiri dari galeri HP. Tiap hewan punya 6 ekspresi yang berganti sesuai sisa jatah harian (Senang, Aman, Hati-hati, Bahaya, Boros, Ngantuk). Gambar sendiri hanya tersimpan di HP ini dan dipakai untuk semua suasana, ditandai lewat warna cincin.

### Diubah
- Pilihan gaya dan maskot ikut tersimpan di backup dan tidak hilang saat reset data, seperti pilihan tampilan lainnya.
- Ukuran aplikasi bertambah sekitar 1 MB karena gambar maskot ikut dibundel.

## v5.0.5 (13 Okt 2026)

Judul transaksi dari notifikasi bank lebih jelas, sehingga kategorinya lebih mudah ditebak dari kebiasaanmu.

### Diubah
- **Judul dari notifikasi memakai nama tujuan.** "You spent IDR 10,000.00 at Account Transfer" sekarang berjudul "Account Transfer", "Pengeluaran sebesar IDR 25,000.00 di KOPI KENANGAN" berjudul "Kopi Kenangan", dan "Transferan sejumlah Rp1.000 ke MANDIRI" berjudul "Mandiri". Dulu judulnya "Transaksi myBCA" untuk semuanya, sehingga Infinity tidak bisa belajar kategori per tujuan. Kategori ditebak dari kebiasaanmu setelah judul yang sama dicatat minimal 2 kali dengan kategori yang sama. Nama yang disamarkan bank (mis. "A****** P****") tidak dipakai sebagai judul.

### Diperbaiki
- **Judul "Pembayaran ke X" ikut membawa nominal dan kalimat berikutnya**, mis. "Kopi Kenangan Rp25.000 berhasil. Sisa sa". Sekarang hanya nama tujuannya.

## v5.0.4 (13 Okt 2026)

Perbaikan pembacaan notifikasi BCA dan Mandiri.

### Diperbaiki
- **Notifikasi uang masuk dibaca sebagai pengeluaran.** Format "Pemasukan sebesar IDR 100,000.00 ..." (Catatan Finansial myBCA) dan "Dana Rp 1.000,00 masuk ke rek. ..." (Livin by Mandiri) sekarang dikenali sebagai uang masuk.
- **Nominal salah kalau kalimat berakhir tepat setelah angka**, mis. "Rp 1.000,00." sempat terbaca 100 kali lipat. Tanda baca di ujung angka sekarang diabaikan.

## v5.0.3 (13 Okt 2026)

Catat otomatis bisa ditelusuri, data lebih aman saat kunci gagal dibaca, dan laporan bulanan bisa diekspor ke PDF.

### Ditambah
- **Riwayat tangkapan** (Lainnya > Catat otomatis): daftar 40 notifikasi uang terakhir yang sampai ke Infinity, tiap baris menunjukkan hasilnya (Dicatat, Antrean, atau Dibuang) beserta alasannya, misalnya akun tidak bisa ditebak, mirip transaksi yang sudah ada, atau terdeteksi promo. Gunanya menjawab "kenapa notifikasi ini tidak muncul di Beranda". Notifikasi tanpa nominal "Rp" tidak ikut tercatat di sini.
- **Laporan PDF** (Statistik > Laporan PDF): laporan bulan terpilih berukuran A4 berisi ringkasan (pemasukan, pengeluaran, selisih, rata-rata per hari), pengeluaran per kategori, pengeluaran terbesar, dan daftar transaksi (bisa dimatikan, maksimal 600 baris). Dibuat di HP, bisa disimpan ke Download/Infinity atau dibagikan. Teks di PDF berupa gambar, jadi tidak bisa diseleksi atau dicari.

### Diubah
- **Data yang tidak bisa dibuka tidak lagi diam-diam diganti data kosong.** Kalau file data ada tetapi kuncinya gagal dibaca, Infinity menampilkan layar "Data belum bisa dibuka" dengan tombol Coba lagi, dan Mulai dari awal dan pulihkan dari backup. File lama tidak dihapus. Kunci baru juga tidak lagi dibuat selama file data masih ada.

## v5.0.2 (12 Okt 2026)

### Diubah
- **Form catat transaksi**: setelah memilih kategori, kursor langsung pindah ke kolom Catatan (keyboard terbuka) kalau catatannya masih kosong.

## v5.0.1 (12 Okt 2026)

Perbaikan pengaman data: kunci enkripsi data tidak lagi hilang diam-diam.

### Diperbaiki
- **Data tiba-tiba "tidak bisa dibaca" lalu mulai kosong.** Kalau HP gagal membaca kunci enkripsi untuk sesaat, app dulu langsung membuat kunci baru sehingga data lama tidak bisa dibuka lagi. Sekarang app mencoba membaca kunci beberapa kali, memakai salinan kunci di folder privat app kalau secure storage gagal, dan mencoba membaca file data sekali lagi sebelum menyerah.

## v5.0 (12 Okt 2026)

Rilis besar: Beranda baru dengan maskot, kartu budget dengan penanda ritme, kalender peta panas, rekap bulanan bercerita, Tunda beli, ikon Flat dan Mono, widget baru, serta pengaturan Fitur.

### Ditambah
- **Beranda baru**: cincin jatah harian dengan maskot Infinity di tengahnya, total saldo (ketuk untuk daftar akun), dan 4 pintasan bulat (Tagihan, Anggaran, Patungan, Utang).
- **Maskot 6 suasana** sesuai sisa jatah hari ini: Senang (80% ke atas), Aman (50-80%), Hati-hati (30-50%), Bahaya (di bawah 30%), Boros (lewat jatah, maskot menangis), dan Ngantuk (3 hari tidak mencatat).
- **Kartu Budget dengan penanda ritme**: bar punya penanda putih "seharusnya sekarang", kalimat "Lebih cepat Rp... dari ritme", dan tanda per kategori (▲ Cepat, ● Pas, ▼ Hemat) sehingga statusnya terbaca tanpa bergantung warna.
- **Perkiraan uang habis** di lembar "Dari mana angka ini?": "Dengan kecepatan sekarang, uang habis sekitar ...". Di awal periode, kalimatnya menjelaskan bahwa datanya masih sedikit.
- **Kalender peta panas** di Riwayat: warna merah muda sesuai besar pengeluaran harian, titik hijau untuk uang masuk, titik oranye untuk jatuh tempo (tagihan berulang dan cicilan), garis tebal untuk hari paling boros, dan total Uang masuk/keluar di atas. Ketuk hari untuk melihat nominalnya.
- **Rekap bulanan bercerita**: 5 slide (tabungan, uang masuk dan keluar, kategori terbesar, hari terboros, dibanding bulan lalu). Tiap slide bisa dibagikan sebagai gambar, nominal tersembunyi secara bawaan. Versi Lengkap tetap ada lewat tombol "Lengkap".
- **Tunda beli** (mati bawaannya): daftar tunggu dengan masa tunggu per barang (bawaan 7 hari), "Jadi beli" membuka form transaksi terisi, "Batal beli" dihitung sebagai uang yang tidak jadi keluar bulan ini, dan satu pengingat setelah masa tunggu lewat.
- **Pengaturan > Fitur**: nyalakan atau matikan Cicilan, Utang, Target, Patungan, Acara, dan Tunda beli. Fitur yang dimatikan disembunyikan dan tidak dihitung, datanya tetap tersimpan.
- **Animasi pembuka** bisa dipilih: sekali saja, tiap buka, atau mati.
- **Gaya ikon**: Flat (59 ikon ilustrasi datar baru) dan Mono (satu warna), selain Kartun dan Klasik.
- **Bentuk grafik kategori** di Statistik bisa dipilih: Cincin atau Lingkaran penuh (Pengaturan > Tampilan).
- **Widget baru**: 4x2 dengan cincin dan maskot (suasananya mengikuti jatah), widget 2x2 baru, dan widget 2x1 dengan maskot dan tombol "+". Nominal jadi "Rp ••••" saat saldo disembunyikan.
- Terjemahan English dan 简体中文 untuk semua teks baru.

### Diubah
- Pengingat backup di Beranda baru muncul setelah 30 hari tanpa backup (sebelumnya 7 hari). Saat aman, tidak ada kartu atau chip lagi di Beranda; statusnya tetap ada di Backup & Pulihkan. Salinan di luar HP hanya diingatkan kalau pernah dibuat lalu sudah lebih dari 30 hari.
- Kartu akun di Beranda dihapus; akun dibuka lewat baris Total saldo.
- Daftar kategori di Statistik menampilkan 4 teratas, sisanya di balik "N kategori lainnya".
- Widget 4x2 tidak lagi menampilkan baris Masuk/Keluar bulan ini.

## v4.7 (12 Okt 2026)

Kartu Kekayaan Bersih menunjukkan angka setelah kewajiban.

### Ditambah
- Di kartu **Kekayaan Bersih** (Statistik) muncul satu baris tambahan kalau ada sisa cicilan atau utang kamu ke orang lain: "Kalau sisa cicilan ... ikut dikurangi: ...". Angka utama dan grafiknya tidak berubah, karena utang di Utang & Piutang memang dicatat terpisah dari saldo akun. Baris ini tidak tampil saat nominal disembunyikan.
- Terjemahan English dan 简体中文 untuk baris itu.

### Akan datang
Rencana berikutnya, urutannya bisa bergeser:
- **Dipertimbangkan**: pendeteksi biaya yang bocor (langganan dan biaya kecil berulang) dan fitur "tunda beli".

## v4.6 (12 Okt 2026)

Cicilan 0%: catat barang yang kamu cicil (SPayLater, Kredivo, kartu kredit) supaya tagihannya tidak kelewat dan ikut dihitung di "Aman dibelanjakan".

### Ditambah
- **Cicilan** di tab Rencana (kartu baru) dan halaman **Cicilan**: nama barang, total harga, berapa kali bayar (**1x**, 3, 6, 12, atau jumlah sendiri), tanggal jatuh tempo tiap bulan, sudah dibayar berapa kali, dan akun yang dipakai bayar. Bunga selalu 0%, jadi cicilan per bulan adalah total dibagi jumlah kali bayar (sisa pembulatan masuk ke cicilan terakhir).
- **Tandai dibayar**: mencatat pengeluaran dari akun yang kamu pilih dan mengurangi sisa cicilan. Ada tombol **Urungkan** yang menghapus transaksi itu lagi. Menghapus cicilan juga bisa diurungkan; transaksi yang sudah tercatat tetap ada di Riwayat.
- **Aman dibelanjakan** menyisihkan cicilan yang jatuh tempo sampai sehari setelah periode berakhir (mis. tagihan tanggal 1 saat periode berakhir tanggal 31), termasuk yang sudah lewat tapi belum ditandai dibayar. Rinciannya muncul sebagai baris "Cicilan jatuh tempo", dan kartu di Beranda menunjukkan berapa yang sudah dikurangi.
- **Saran** di Beranda dan Rencana saat ada cicilan jatuh tempo dalam 3 hari atau sudah lewat.
- **Pengingat** lewat notifikasi pada hari jatuh tempo (08.00) dan sehari sebelumnya (19.00), mengikuti pengaturan notifikasi "berulang".
- Cicilan ikut backup dan pemulihan, dan ikut terhapus bersama akunnya kalau akun dihapus. Backup lama tanpa cicilan tetap bisa dipulihkan.
- Terjemahan English dan 简体中文 untuk semua teks baru.

### Catatan
- Infinity tidak mengambil data dari Shopee atau aplikasi lain. Cicilan diisi manual.
- Tanggal jatuh tempo 29 sampai 31 dipotong ke hari terakhir di bulan yang lebih pendek.
- Mengubah "sudah dibayar berapa kali" di form edit menghitung ulang jadwal dari hari ini, tanpa membuat atau menghapus transaksi.

## v4.5 (12 Okt 2026)

Bahasa tahap 2: hampir semua layar sekarang ikut pilihan bahasa.

### Ditambah
- **Terjemahan English dan 简体中文 untuk layar yang tadinya masih Indonesia**: Utang & Piutang, Target tabungan, Patungan, Acara, Riwayat akun, Kekayaan bersih, Rekap tahunan, Rekap & saran bulanan, Transaksi berulang, Template, Mata uang & kurs, Notifikasi, PIN dan keamanan, Import Money Manager, Cek kesehatan data, Laporan error, dan Panduan.
- **Saran bulanan** (rekap, tingkat tabungan, dana darurat, anggaran, kategori yang naik) ikut bahasa yang dipilih, termasuk kalimat yang disusun dari angka.
- Tombol di widget layar utama (Keluar, Masuk, Transfer) ikut bahasa. Widget diperbarui saat bahasa diganti.

### Diubah
- Teks yang kamu ketik sendiri (judul transaksi, catatan, nama akun, nama kategori yang kamu buat, nama orang di utang dan patungan) tetap apa adanya dan tidak diterjemahkan.

### Catatan
- English membedakan tunggal dan jamak untuk kata yang umum ("1 day", "2 days", "1 transaction"). Bahasa lain tidak punya bentuk jamak.
- Teks yang tidak ada di kamus tetap tampil dalam bahasa Indonesia, bukan kosong atau rusak.

## v4.4 (12 Okt 2026)

Pilih banyak transaksi sekaligus, dan bagikan ringkasan bulan sebagai gambar.

### Ditambah
- **Pilih banyak transaksi di Riwayat**: tahan satu transaksi untuk mulai memilih, ketuk yang lain untuk menambah. Bilah di atas menunjukkan jumlah terpilih dengan tombol **Pilih semua**, **Ubah kategori**, **Ubah akun**, dan **Hapus**. Setelah mengubah atau menghapus ada tombol **Urungkan** beberapa detik. Selama memilih, geser-untuk-hapus dimatikan, dan tombol Kembali membatalkan pilihan dulu.
- Ubah kategori hanya berlaku untuk transaksi yang jenisnya sama (semua pengeluaran atau semua pemasukan). Transfer tidak punya kategori, jadi dilewati. Transaksi yang dibagi ke beberapa kategori menjadi satu kategori.
- Ubah akun melewati transfer dan transaksi yang mata uang akunnya beda, karena nominal tidak ikut dikonversi. Jumlah yang diubah dan dilewati ditampilkan setelahnya.
- **Bagikan ringkasan bulan sebagai gambar**: tombol bagikan di halaman Rekap bulanan, dan "Bagikan ringkasan bulan" di Statistik (mode bulan). Gambar berisi persentase yang tersisa dari pemasukan, pemasukan dan pengeluaran, serta 5 kategori terbesar. **Sembunyikan nominal** aktif secara bawaan, jadi hanya persentase yang tampil. Dikirim lewat menu bagikan Android, atau **Simpan ke HP** (Download/Infinity). Gambar dibuat di HP, tidak ada yang diunggah.

## v4.3 (12 Okt 2026)

Notifikasi bank atau e-wallet sekarang bisa langsung dijawab dari panel notifikasi.

### Ditambah
- **Notifikasi dengan tombol**: saat notifikasi bank atau e-wallet terdeteksi (mis. SeaBank Rp 15.000), Infinity memunculkan notifikasi "Transaksi terdeteksi" dengan tombol **Keluar**, **Masuk**, dan **Abaikan**. Keluar atau Masuk langsung menyiapkan transaksinya (akun dan kategori ditebak seperti biasa), Abaikan membuangnya. Di layar kunci, isi notifikasi disembunyikan.
- Pilihanmu **dicatat begitu Infinity dibuka berikutnya**, bukan saat tombol ditekan, karena data Infinity terenkripsi dan hanya app yang bisa menulisnya. Saldo dan "Aman dibelanjakan" baru berubah setelah itu.
- Saklar **Notifikasi dengan tombol** ada di Lainnya, Catat Otomatis (muncul kalau mode bukan Mati). Mode Mati, Tanya dulu, dan Langsung catat tetap seperti sebelumnya.
- Hanya aplikasi keuangan yang dikenali (GoPay, OVO, DANA, ShopeePay, BCA, Jago, BRImo, Livin, BNI, SeaBank, LinkAja, blu, Flip) yang memunculkan notifikasi bertombol, dan notifikasi promo dilewati. Saat Infinity sedang terbuka, notifikasi bertombol tidak muncul karena app membaca sendiri.
- Isi saldo e-wallet tetap menunggu di "Dari Notifikasi" karena itu transfer, bukan pengeluaran.

### Catatan
- Notifikasi bertombol memakai izin notifikasi Android yang sama dengan pengingat. Kalau tidak muncul, cek izin notifikasi Infinity di pengaturan HP.

## v4.2 (12 Okt 2026)

Pilihan bahasa: Indonesia, English, dan 简体中文.

### Ditambah
- **Bahasa**: Pengaturan, Tampilan, **Bahasa**. Pilihan Indonesia, English, atau 简体中文. Berlaku seketika tanpa menutup halaman yang sedang dibuka, dan ikut tersimpan di backup. Nama bulan dan hari di tanggal ikut bahasa yang dipilih.
- Yang sudah diterjemahkan di tahap ini: Beranda, Riwayat, form catat transaksi, Statistik, Rencana (anggaran dan tagihan), Akun, Pengaturan, Backup, notifikasi, kategori dan akun bawaan, serta pesan di layar.
- Tulisan yang kamu ketik sendiri (judul transaksi, nama akun, nama kategori yang kamu buat) tidak pernah diterjemahkan.

### Catatan
- Layar yang belum diterjemahkan tetap tampil Indonesia, bukan kosong. Yang belum: utang, target dan tabungan, patungan, acara, rekap dan saran bulanan, serta beberapa layar lain. Semuanya masuk tahap 2.
- Label tetap di widget layar utama (mis. "Masuk", "Keluar") masih Indonesia.

## v4.1 (12 Okt 2026)

Backup lebih terlihat, dan pintasan langsung dari ikon app.

### Ditambah
- **Kartu kesehatan backup di Beranda**: chip hijau "Backup aman" saat backup di HP baru dan ada salinan di luar HP. Kalau belum ada salinan di luar HP (Google Drive dll) muncul kartu kuning dengan tombol **Simpan ke Drive**. Kalau backup di HP sudah seminggu lebih dan datanya berubah, muncul kartu merah dengan tombol **Simpan sekarang**. Baru muncul setelah ada 10 transaksi. Kartu bisa ditutup untuk hari itu.
- **Status backup** di Lainnya, Backup & Pulihkan: kapan backup otomatis terakhir, kapan salinan di luar HP terakhir, dan apakah isi data masih sama dengan backup terakhir.
- **Pintasan ikon**: tahan ikon Infinity di layar utama untuk langsung Catat pengeluaran, Catat pemasukan, atau Transfer.

### Diubah
- Pengingat salinan di luar HP pindah dari deretan "Perlu perhatian" ke kartu backup di atas, supaya tidak muncul dobel.

## v4.0 (12 Okt 2026)

Mencatat transaksi jadi satu layar, plus widget baru dan perapian tampilan.

### Diubah
- **Catat transaksi satu layar**: nominal besar di atas, kategori dipilih langsung dari kotak **Sering dipakai**, akun dan tanggal sebagai chip, lalu tombol angka bawaan app (1 sampai 9, 000, 0, hapus; tahan hapus untuk mengosongkan). Tombol Simpan menampilkan nominalnya, mis. "Simpan Rp 38.000". Tidak ada lagi keyboard sistem yang menutupi layar. Berlaku untuk Pengeluaran, Pemasukan, Transfer, dan edit transaksi.
- **Sering dipakai**: 7 kategori + "Semua" (untuk daftar lengkap dengan sub-kategori). Urutannya otomatis dari kategori yang paling sering kamu pakai 90 hari terakhir, terpisah untuk pengeluaran dan pemasukan. Kategori yang terpilih awal juga yang paling sering dipakai.
- **Pin**: tahan sebuah kategori untuk pin ke atas (maksimal 7), lepas pin, atau sembunyikan dari Sering dipakai. Kategori yang dipin tidak bergeser. Pin ikut tersimpan di backup.
- **Transfer**: akun asal dan tujuan dipilih lewat chip yang bisa digeser. Kalau beda mata uang, kolom "Diterima" muncul.
- **Judul, catatan, foto struk, acara, bagi kategori, tempel struk, dan template** dipindah ke satu layar "Detail transaksi" (tombol "Catatan, struk, bagi"), supaya layar utama tetap bersih. Kolom yang tadinya "Catatan" sekarang bernama **Judul**, dan "Deskripsi" menjadi **Catatan**.
- Transaksi berulang dan template tetap memakai form lama.
- **Widget baru**: kartu gelap seperti di Beranda dengan logo baru. Angka besarnya sekarang **Aman dibelanjakan hari ini** (sebelumnya total saldo), lalu Masuk dan Keluar bulan ini, total saldo, dan tombol Keluar/Masuk/Transfer. Tetap menyembunyikan angka kalau mode sembunyikan saldo aktif.
- **Beranda**: tombol Bills, Budget, Patungan, dan Utang ikut bergambar kartun. Saat belum ada transaksi, ada tombol "Catat transaksi pertama".
- **Avatar dan panduan awal** memakai logo baru, bukan celengan atau simbol ∞ polos lagi.

### Ditambah
- **Widget kecil 2x1**: sisa aman hari ini dan satu tombol "+" untuk langsung mencatat pengeluaran. Tambahkan lewat daftar widget di layar utama HP.

## v3.7.1 (12 Okt 2026)

### Ditambah
- **Ikon kartun untuk semua menu dan status**, bukan cuma kategori. Tiap tipe akun (E-Wallet, Tunai, Rekening Bank, Kartu Kredit, Investasi), transfer, utang, acara, dan target tabungan (piala saat tercapai) punya gambar sendiri. Menu Lainnya dan Pengaturan juga bergambar (gear, awan backup, petir template, perisai cek data, kutu laporan error, palet, lonceng, jam, gembok, kurs, kalender, dan lainnya), begitu pula saran bulanan, status PIN, status notifikasi, dan tombol Masuk/Keluar di Riwayat. 27 gambar baru.
- Semua ini mengikuti pilihan "Gaya ikon kategori" di Pengaturan, Tampilan. Di gaya Klasik semuanya tetap ikon lama.

## v3.7 (12 Okt 2026)

Logo baru dan ikon kategori bergambar kartun.

### Ditambah
- **Ikon kategori kartun**: 26 ikon bergambar (Makan, Kopi, Belanja, Obat, Investasi, Personal Care, Darurat, Donasi, dan lainnya) menggantikan ikon polos di Beranda, Riwayat, Statistik, Anggaran, Kategori, template, dan detail transaksi. Pilihan ikon saat membuat atau mengubah kategori ikut berubah jadi gambar.
- **Pilihan gaya ikon**: di Pengaturan, Tampilan, "Gaya ikon kategori": **Kartun** (baru, bawaan) atau **Klasik** (ikon lama). Bisa diganti kapan saja, dan ikut tersimpan di backup.
- **8 ikon baru** untuk kategori: Tabungan, Personal Care, Obat, Darurat, Donasi, Kartu/cicilan, Olahraga, dan Bank.

### Diubah
- **Logo baru**: pita ∞ hijau-tosca dengan koin Rp di latar krem, menggantikan celengan. Dipakai di ikon app (termasuk ikon tematik Android 13+), splash bawaan, splash animasi (pita tergambar, koin jatuh, lalu nama Infinity), dan ikon di status bar.
- Beberapa kategori bawaan memakai ikon yang lebih pas: Personal Care, Health (Obat), Olahraga, Darurat, Emergency, Donasi, Cicilan, dan Admin Bank. Hanya yang ikonnya belum pernah kamu ganti. Di gaya Klasik, kategori ini juga tampil dengan ikon Material yang baru.

## v3.6.2 (12 Okt 2026)

### Diperbaiki
- **Nominal salah dari notifikasi atau email bank berbahasa Inggris**: "IDR 263,000.00" sebelumnya terbaca Rp 26.300.000. Sekarang format Inggris ("263,000.00", "1,250,000.50") dan Indonesia ("1.250.000,00") sama-sama dibaca benar. Berlaku juga untuk teks struk yang ditempel.
- **Notifikasi bank tidak masuk ke Beranda setelah update**: layanan pembaca notifikasi di sebagian HP terputus setelah app diperbarui. Infinity sekarang meminta Android menyambungkannya lagi saat dibuka, dan saat layanan terputus.

## v3.6.1 (10 Okt 2026)

### Diubah
- **Beranda tanpa warna di belakang**: tidak ada lagi blok hijau atau warna aksen di latar atas. Latar sama dengan halaman lain; nama, sapaan, dan ikon status bar mengikuti tema. Kartu gelap sekarang berisi juga Total saldo dan "Kelola akun". Akun dan tombol Bills/Budget/Patungan/Utang jadi kartu putih polos bergaris tipis (akun diberi titik warna kecil), bukan lagi kotak berwarna di dalam satu kartu besar.

## v3.6 (10 Okt 2026)

Beranda baru, statistik kebutuhan/keinginan/tabungan, dan backup yang lebih aman.

### Ditambah
- **Beranda baru**: kartu gelap berisi "Aman dibelanjakan hari ini", Masuk dan Keluar periode ini dengan bar perbandingan, dan "N transaksi periode ini" yang membuka daftar transaksi. Di bawahnya total saldo, akun dalam grid 2 kolom (maksimal 4, sisanya lewat "Semua akun"), dan empat tombol: **Bills** (tagihan dan langganan), **Budget**, **Patungan**, **Utang**. Tombol "Catat" di kanan bawah tetap ada.
- **Catat cepat** jadi satu baris chip kecil yang bisa digeser, supaya Beranda fokus ke informasi dan transaksi terakhir.
- **Statistik golongan pengeluaran** (Statistik): berapa persen pemasukan periode ini yang jadi Kebutuhan, Keinginan, Tabungan, Investasi diri, dan Kewajiban, dibanding periode sebelumnya. Murni statistik, tidak membatasi apa pun. Golongan tiap kategori bisa diubah (Atur golongan), kategori anak mengikuti induknya. Transfer ke akun yang ditandai "jangan hitung" (tabungan, dana darurat) dihitung sebagai Tabungan.
- **Cadangan otomatis sebelum memulihkan**: data di HP disimpan dulu ke Download/Infinity (`infinity-sebelum-pulih-...`), jadi salah pilih file backup bisa dikembalikan.
- **Pratinjau backup sebelum memulihkan**: dialog menampilkan isi file (tanggal dibuat, jumlah kantong, transaksi, target, utang/piutang, berulang, template, acara) di samping data di HP sekarang, plus peringatan kalau data sekarang lebih baru atau lebih banyak. Kata sandi file .infb ditanya dan diperiksa sebelum dialog ini.

### Diubah
- **Pulihkan backup sekarang memulihkan semua pengaturan**, termasuk tema, ukuran huruf, warna, susunan kartu Beranda, nama, sapaan, dan golongan pengeluaran. Yang tetap milik HP ini hanya PIN, biometrik, layar aman, catatan backup otomatis, dan foto profil (filenya tidak ikut backup). Backup lama yang tidak punya pengaturan tampilan tidak menimpa tampilan HP ini dengan nilai bawaan.
- Ukuran huruf sekarang selalu ditulis di backup (sebelumnya dilewati kalau normal).
- Reset dan hapus semua tetap mempertahankan tampilan seperti biasa.
- Tombol pintas "Bayar / Terima / Transfer / Rencana" di Beranda diganti Bills / Budget / Patungan / Utang. Mencatat tetap lewat tombol "Catat".

## v3.5.2 (9 Okt 2026)

### Diperbaiki
- **Gagal pasang di HP Vivo** ("App not installed as package appears to be invalid" / "APK is missing the developer certificate"): APK sekarang punya tanda tangan model lama (v1) selain v2 dan v3, karena installer beberapa HP masih memeriksanya. Sertifikatnya tetap sama, jadi tetap bisa dipasang di atas versi lama tanpa hapus data. CI menolak rilis yang tidak punya tanda tangan v1.

## v3.5.1 (9 Okt 2026)

### Diperbaiki
- **Transfer beda mata uang**: simbol mata uang di kolom "diterima" tetap tampil walau kolomnya kosong.
- **Urutan akun**: geser urutan di halaman Akun memakai cara baru Flutter (cara lama akan dihapus Flutter). Tidak ada perubahan yang terlihat.

## v3.5 (9 Okt 2026)

Tampilan baru: Beranda lebih lega, rencana keuangan punya tab sendiri, dan semua setelan jadi satu.

### Ditambah
- **Tab Rencana** (menu bawah): anggaran, tagihan & langganan 30 hari ke depan, kartu kredit, target tabungan, utang & piutang, plus saran langganan dan proyeksi saldo. Ada pintasan Patungan dan Acara.
- **Atur Beranda**: pilih kartu yang tampil di Beranda (catat cepat, tagihan, anggaran, kartu kredit, target, dibanding bulan lalu, transaksi terakhir) dan urutannya. Tombolnya di bawah Beranda dan di Pengaturan.
- **Pengaturan** (Lainnya → Pengaturan): Tampilan (tema, ukuran huruf, warna, nama & foto), Atur Beranda, awal bulan keuangan, mata uang & kurs, catat otomatis, notifikasi, keamanan dalam satu halaman.

### Diubah
- **Beranda** bawaan sekarang hanya: Aman dibelanjakan & saldo, hal yang perlu dicek, catat cepat, dan transaksi terakhir. Tombol "Budget" di atas jadi "Rencana".
- **Dibanding bulan lalu** pindah ke Statistik (bulan berjalan). Tetap bisa ditampilkan di Beranda lewat Atur Beranda.
- **Lainnya** dirapikan: profil, Pengaturan, Backup, lalu Kelola data dan Bantuan.

## v3.4 (9 Okt 2026)

### Ditambah
- **Satu transaksi, beberapa kategori**: di form transaksi, ketuk "Bagi" di sebelah kategori. Misalnya belanja Indomaret Rp 150.000 dibagi ke Makan, Rumah tangga, dan Pulsa. Baris pertama otomatis berisi sisanya, jadi total selalu pas. Riwayat tetap menampilkan satu transaksi; Statistik, Anggaran, rekap, Acara, dan ekspor Excel menghitung per kategori.
- **Ukuran huruf** (Lainnya → Tampilan): Normal, Besar, Sangat besar. Dikalikan dengan ukuran huruf HP, dibatasi supaya tampilan tetap rapi.

### Diubah
- **Widget layar utama** menampilkan "Aman dibelanjakan" hari ini (dengan tanggalnya) dan sisa anggaran, serta nama bulan keuangan kalau memakai tanggal gajian.

## v3.3 (9 Okt 2026)

Mencatat lebih cepat dan bulan keuangan bisa ikut tanggal gajian.

### Ditambah
- **Awal bulan keuangan** (Lainnya → Anggaran): misalnya gajian tanggal 25, "Oktober" dihitung 25 Sep sampai 24 Okt. Berlaku untuk anggaran, Aman dibelanjakan, Statistik bulanan, rekap & saran, perbandingan dengan bulan lalu, widget, dan filter "Bulan ini". Kalender di Riwayat dan kekayaan bersih tetap pakai bulan kalender.
- **Kategori pintar**: judul yang sudah minimal 2 kali kamu taruh di kategori yang sama (mis. "Kopi Kenangan" → Kafe) otomatis masuk kategori itu, baik saat mengetik maupun dari notifikasi. Kategori yang kamu pilih sendiri tidak pernah ditimpa.
- **Pencarian lebih lengkap**: semua kata harus cocok ("kopi gopay"), saring nominal (">50rb", "<20000", ">=1jt"), pilihan jenis (keluar/masuk/transfer) dan waktu (bulan ini, bulan lalu, tahun ini), serta total hasil.

### Diubah
- **Saran judul** sekarang menampilkan nominal, kategori, dan akun terakhir. Memilih saran ikut mengisi nominal kalau masih kosong.

## v3.2 (9 Okt 2026)

Fokus keandalan: data tidak mudah hilang. Data lama aman, cukup pasang di atas versi sebelumnya.

### Diubah
- **Simpan langsung**: perubahan ditulis ke penyimpanan begitu selesai (sebelumnya ada jeda 0,4 detik). Kalau app ditutup paksa, misalnya saat update, transaksi terakhir tidak ikut hilang.
- **Backup otomatis harian**: setiap hari kalau ada perubahan (sebelumnya seminggu sekali). Disimpan 14 file terakhir (sebelumnya 8).
- **Antrean "Perlu dicek"** sekarang menampung 300 notifikasi (sebelumnya 50). Kalau tinggal 60 lagi penuh, muncul peringatan di Beranda.

### Ditambah
- **Pengingat simpan ke Google Drive** di Beranda kalau salinan terakhir sudah lebih dari 7 hari.
- **Cek kesehatan data** memberi tahu kalau ada notifikasi lama yang terbuang karena antrean penuh, salinan Drive sudah lama, atau penyimpanan gagal.
- **Peringatan kalau penyimpanan gagal** paling atas di Beranda (sebelumnya gagal diam-diam).

### Diperbaiki
- **Notifikasi bank tidak bisa hilang saat app ditutup paksa**: antrean notifikasi baru dikosongkan setelah isinya benar-benar tersimpan.
- **Keamanan build**: action GitHub dikunci ke kode commit tertentu, jadi tidak bisa diganti diam-diam oleh pihak lain.

## v3.1 (8 Okt 2026)

Perbaikan kecil setelah v3.0. Data lama aman, cukup pasang di atas versi sebelumnya.

### Diperbaiki
- **Input kurs**: "17.910" sekarang terbaca 17.910 Rupiah (sebelumnya terbaca 17,91). Kolom kurs memakai format Indonesia: titik untuk ribuan, koma untuk desimal (JPY 113,28). Di bawah tiap kolom ada keterangan "Terbaca: 1 USD = Rp 17.910" supaya bisa dicek sebelum disimpan.
- **Hapus piutang patungan**: kalau piutangnya belum lunas, Infinity bertanya dulu sisanya diapakan: *tidak dibayar* (sisa jadi pengeluaranmu) atau *salah catat* (sisa dikembalikan ke akun yang dulu membayar). Saldo Talangan Patungan tetap cocok, tidak ada uang "nyangkut".
- **Halaman Kategori**: item paling bawah tidak lagi tertutup bar navigasi gestur di HP Android 15/16.

## v3.0 (8 Okt 2026)

Versi matang untuk dipakai lama tanpa update: fokusnya data aman, tahan HP Android baru, dan bisa dirawat tanpa bertanya.

### Ditambah
- **Panduan pertama kali**: install baru disambut 4 layar singkat (cara kerja Infinity, isi akun & saldo, aktifkan catat otomatis, pasang PIN & kata sandi backup) dengan tombol langsung ke halamannya. Pengguna lama tidak melihatnya; bisa dibuka lagi dari Bantuan.
- **Bantuan** (Lainnya → Bantuan): langkah pindah HP dan FAQ (arti "Aman dibelanjakan", catat otomatis tidak jalan, nominal salah, backup, update tanpa hapus data, lupa PIN, kurs, Talangan Patungan, laporan error).
- **Cek kesehatan data** (Lainnya): mencari kemungkinan transaksi dobel, transaksi yang kategorinya sudah dihapus (bisa diperbaiki sekali tekan), saldo minus yang tidak wajar, talangan patungan yang tidak cocok dengan piutangnya, transaksi bertanggal jauh ke depan, dan backup yang sudah lama.
- **Laporan error** (Lainnya): error app dicatat ke file di HP (tidak dikirim ke mana pun), bisa disimpan ke Download atau disalin untuk dikirim. Bagian layar yang gagal digambar sekarang menampilkan pesan yang jelas, bukan kotak abu-abu.
- **Rekap tahunan** (Statistik → Rekap tahun): pemasukan, pengeluaran, porsi yang ditabung, rata-rata keluar per hari, bulan paling boros & paling hemat, pengeluaran terbesar, kategori dan catatan dengan pengeluaran terbesar, grafik per bulan, serta kekayaan bersih awal vs akhir tahun. Tahun lain bisa dipilih.
- **Langkah pindah HP** juga ada di halaman Backup & Pulihkan.
- **Rekap & saran bulanan** (Statistik mode Bulan → *Rekap & saran*, atau kartu di Beranda pada awal bulan): angka bulan itu dibanding bulan lalu dan rata-rata 3 bulan, **tingkat menabung 1–7** (Defisit besar, Tekor tipis, Baru mulai menabung, Lumayan, Bagus!, Luar biasa! 🎉, Juara menabung! 🏆), lalu daftar **yang perlu diperbaiki** dan **yang sudah bagus** (dipuji). Sarannya dihitung dari datamu: pengeluaran lebih besar dari pemasukan, pengeluaran atau kategori yang naik (lengkap dengan saran anggaran dan tips), jajan kecil yang menumpuk, anggaran jebol atau terjaga, dana darurat (target 3–6 bulan pengeluaran), tagihan rutin terhadap pemasukan, piutang yang belum ditagih, dan utang jatuh tempo. Bulan berjalan memakai perkiraan dari laju sejauh ini.

### Diubah
- **Backup lebih aman**: backup otomatis menyimpan **8 backup terakhir** di Download/Infinity (yang lebih lama dihapus otomatis, hanya file buatan Infinity), dan setiap backup **dicoba dibuka dulu** sebelum disimpan supaya tidak ada backup rusak.
- **Lebih cepat untuk data besar**: saldo semua akun dihitung sekali jalan dan disimpan sampai data berubah. Diuji dengan 20.000 transaksi selama 5 tahun: semua hitungan Beranda, statistik, dan cek kesehatan selesai sekitar 0,1 detik.
- **Siap Android 15/16**: isi halaman tidak lagi tertutup tombol navigasi sistem (tampilan layar penuh/edge-to-edge), dan setiap build dicek bahwa library native rata 16 KB (syarat HP baru dengan halaman memori 16 KB).
- **Build dikunci**: versi Flutter (3.47.6) dan semua paket dikunci, jadi APK bisa dibangun ulang kapan pun dengan hasil yang sama walau paket di internet sudah berubah.

## v2.7 (8 Okt 2026)

### Ditambah
- **Acara** (Lainnya → Acara): buat acara seperti "Trip Bali" atau "Lebaran" dengan tanggal mulai–selesai dan anggaran (opsional). Transaksi bisa ditandai lewat baris *Acara* di form catat; selama acara berlangsung, transaksi baru otomatis ditandai (bisa dimatikan per acara). Halaman acara menampilkan total, sisa anggaran, rincian per kategori, dan semua transaksinya. Refund yang ditandai acara mengurangi total. Kalau anggaran acara terpakai 80% atau lebih, muncul kartu di *Perlu perhatian*. Menghapus acara tidak menghapus transaksinya.
- **Kekayaan bersih per bulan** (Statistik): grafik total saldo semua akun di akhir tiap bulan selama 12 bulan terakhir, dengan selisih dari bulan lalu dan dalam 12 bulan. Kartu kredit dihitung minus; akun mata uang asing memakai kurs sekarang.
- **Perkiraan saldo akhir bulan per akun**: di riwayat akun (bulan berjalan) muncul *Perkiraan akhir bulan* dari transaksi berulang yang belum tercatat (gaji, kos, isi saldo rutin, dll.); ketuk untuk melihat jadwalnya. Kalau ada akun yang diperkirakan minus sebelum akhir bulan, muncul peringatan di *Perlu perhatian*.

### Diperbaiki
- **Patungan**: setelah menekan Enter di kolom nama teman, kursor tetap di kolom itu supaya bisa langsung mengetik teman berikutnya. Piutang dari patungan sekarang menampilkan keterangannya (mis. "Patungan: Makan malam").

## v2.6 (8 Okt 2026)

### Ditambah
- **Patungan / split bill** (Lainnya → Patungan, atau tombol *Patungan* di Utang & Piutang): isi total tagihan, akun yang dipakai bayar, dan nama teman. Dibagi rata (sisa pembulatan masuk bagianmu) atau atur bagian masing-masing. Bagianmu dicatat sebagai **pengeluaran**; bagian teman dipindah ke akun **Talangan Patungan** dan tiap teman jadi **piutang**. Jadi saldo akun pembayar turun sesuai yang benar-benar keluar, sementara statistik dan anggaran hanya menghitung bagianmu. Saat teman bayar (*Terima pembayaran* atau *Tandai lunas*), kamu pilih uangnya masuk ke akun mana, dan uangnya pindah dari Talangan ke akun itu.
- **Pilih bulan langsung di riwayat akun**: ketuk nama bulan untuk melompat ke bulan mana saja (lengkap dengan jumlah transaksinya), atau pilih **Semua** untuk melihat seluruh riwayat akun sekaligus.
- **Akun yang tidak dihitung di "Aman dibelanjakan"**: di edit akun ada saklar *Jangan hitung di "Aman dibelanjakan"* untuk rekening tabungan atau dana darurat. Saldonya tetap masuk total saldo, tapi tidak dianggap uang belanja. Rinciannya menyebut berapa yang tidak dihitung.
- **Pengingat kurs**: halaman Mata Uang & Kurs menampilkan kapan kurs terakhir diperbarui, plus tombol *Isi kurs BI 7 Okt 2026*. Kalau ada akun mata uang asing dan kurs belum diperbarui lebih dari 30 hari, muncul kartu di *Perlu perhatian*.

### Diubah
- **Kurs bawaan diperbarui** ke kurs tengah Bank Indonesia 7 Okt 2026: USD Rp17.910, SGD Rp14.008, MYR Rp4.383, CNY Rp2.671, AUD Rp12.496, EUR Rp20.133, JPY Rp113,28 (TWD tetap Rp564). Sebelumnya USD masih Rp16.300. Kurs yang sudah tersimpan di HP tidak berubah sendiri; pakai tombol *Isi kurs BI* lalu *Simpan Kurs*.

## v2.5 (8 Okt 2026)

### Ditambah
- **Riwayat per akun**: ketuk akun (mis. SeaBank, BCA) di Beranda atau di Kelola Akun untuk melihat semua transaksinya per bulan, dikelompokkan per hari, lengkap dengan saldo setelah tiap transaksi (seperti buku tabungan). Di atasnya ada saldo sekarang serta total masuk dan keluar bulan itu. Transfer ditampilkan dari sisi akun: keluar minus, masuk plus. Edit akun lewat tombol ✏️ di pojok kanan atas, dan tombol *Catat* langsung memakai akun itu.
- **Dolar Australia (AUD, A$)** sebagai mata uang akun dan transfer. Kurs awal 1 AUD = Rp12.460 (kurs 7 Okt 2026), bisa diubah di Lainnya → Mata Uang & Kurs.

### Diubah
- Ketuk akun di Beranda sekarang membuka riwayatnya, bukan langsung form edit.

## v2.4 (8 Okt 2026)

### Diubah
- **Catat Cepat di Beranda lebih rapi**: template tampil sebagai tombol 2 kolom dengan lebar sama (ikon, nama, nominal), bukan lagi chip yang lebarnya mengikuti panjang teks sehingga sisi kanannya bolong. Maksimal 6 tombol; sisanya lewat *Semua*.
- Jarak antar bagian di bawah Beranda diseragamkan.
- **Halaman Template lebih lega**: tombol edit dan hapus digabung ke menu ⋮, nama panjang tidak lagi turun baris, dan menghapus template sekarang minta konfirmasi dulu.

## v2.3 (8 Okt 2026)

### Ditambah
- **Simpan backup ke Google Drive** (Backup & Pulihkan): membuka layar simpan Android, lalu pilih Google Drive. Upload dikerjakan app Drive, jadi Infinity tetap tanpa izin internet dan tanpa login Google. Yang dikirim selalu backup terkunci kata sandi (`.infb`), jadi isinya tidak bisa dibaca Google. Memulihkan cukup lewat *Pulihkan dari file* lalu pilih dari Drive.

## v2.2 (8 Okt 2026)

### Diubah
- **Template catat cepat bisa diedit**: di Lainnya → Template ada tombol ✏️ untuk mengubah nama, nominal, kategori, dan akun template tanpa harus menghapus lalu membuat baru.

## v2.1 (8 Okt 2026)

### Diubah
- **Splash animasi koin cuma sekali**: diputar hanya saat app pertama kali dibuka setelah dipasang. Setelah itu app langsung masuk ke Beranda (atau PIN). Yang sudah memakai versi sebelumnya tidak akan melihatnya lagi.

## v2.0 (8 Okt 2026)

### Ditambah
- **Aman dibelanjakan hari ini**: angka utama di Beranda. Kalau anggaran diatur, sisa anggaran dibagi sisa hari periode. Kalau belum, dihitung dari saldo e-wallet, tunai, dan bank, ditambah pemasukan berulang, dikurangi tagihan kartu kredit, utang yang jatuh tempo, setoran target tabungan, serta tagihan dan langganan berulang sampai akhir bulan. Ketuk kartunya untuk melihat rinciannya.
- **Perlu perhatian**: deretan kartu di Beranda untuk hal yang butuh tindakan, yaitu utang/piutang dan tagihan berulang yang jatuh tempo ≤3 hari, tagihan kartu kredit, target tabungan yang tenggatnya dekat, dan pengeluaran yang sedang tidak biasa. Kartu bisa ditutup (muncul lagi besok kalau masih relevan).
- **Deteksi langganan**: pengeluaran dengan catatan sama yang muncul 3 bulan berturut dengan nominal mirip (mis. Netflix) ditawarkan untuk dijadikan transaksi berulang. Bisa ditolak dan tidak akan ditawarkan lagi.
- **Pengeluaran tidak biasa**: kategori yang 7 hari terakhir lebih dari 2× rata-rata mingguan 2 bulan sebelumnya (dan selisihnya minimal Rp50.000) ditandai.
- **Cocokkan saldo dari notifikasi**: notifikasi yang menyebut saldo (mis. GoPay "Saldomu sekarang: Rp612.500", "Sisa saldo Rp…") disimpan. Kalau saldo di Infinity pada jam itu berbeda, muncul kartu dengan tombol *Samakan*. Penyesuaiannya dicatat pada jam notifikasi, jadi transaksi sesudahnya tetap benar.

### Diubah
- **Beranda disusun ulang**: yang pertama terlihat adalah *Aman dibelanjakan hari ini*, lalu total saldo dan akun, lalu *Perlu perhatian*.
- **Isi saldo e-wallet** (mis. "berhasil isi saldo GO-PAY sebesar Rp250.000") tidak lagi dicatat otomatis sebagai pengeluaran. Notifikasinya masuk ke *Dari Notifikasi* sebagai transfer dari rekening bank ke e-wallet untuk dicek dulu.

### Diperbaiki
- **Nominal salah dari notifikasi yang menyebut saldo**: angka saldo akhir (mis. "Saldomu sekarang: Rp612.500") tidak lagi terbaca sebagai nominal transaksi. Angka setelah "sebesar" sekarang didahulukan.

## v1.7.1 (8 Okt 2026)

### Diperbaiki
- **Izin internet dibuang lagi**: library baca struk (Google ML Kit) diam-diam menambah izin INTERNET untuk mengirim log pemakaian ke Google. Izin itu sekarang dibuang, jadi Infinity kembali 100% offline. Baca struk tetap jalan karena modelnya ada di dalam app. Setiap build sekarang dicek otomatis dan gagal kalau izin INTERNET muncul lagi.

## v1.7 (8 Okt 2026)

> ⚠️ Pakai **v1.7.1**. APK v1.7 tidak sengaja membawa izin internet dari library ML Kit.

### Ditambah
- **Baca struk otomatis (offline)**: saat menambah foto struk dan nominal masih kosong, Infinity membaca fotonya langsung di HP (Google ML Kit, tanpa internet) lalu mengisi nominal total, nama toko sebagai catatan, dan kategori kalau tertebak. Baris *Subtotal*, *Total item*, *Diskon*, dan *Tunai/Kembali* diabaikan. Hasilnya tebakan, jadi tetap dicek sebelum simpan.
- **Splash animasi**: saat app dibuka, koin jatuh masuk ke celengan, celengan memantul, lalu tulisan Infinity muncul. Splash bawaan Android juga dibuat gelap dengan celengan supaya menyambung. Kalau *Kurangi animasi* di HP aktif, animasi dilewati.

### Diubah
- **Penyimpanan data baru**: data dipindah dari secure storage ke **file terenkripsi AES-256** di folder pribadi app (kuncinya tetap di Android Keystore). Jauh lebih cepat untuk data besar, misalnya hasil import Money Manager bertahun-tahun. Pindahnya otomatis saat update; data lama baru dihapus setelah file baru terbukti bisa dibaca.
- Penyimpanan sekarang dikumpulkan (sekali tulis untuk beberapa perubahan beruntun) dan langsung disimpan saat app ditutup.
- Kode app dipecah dari satu file 13 ribu baris menjadi 32 file per bagian, supaya lebih mudah dirawat.

## v1.6 (8 Okt 2026)

### Ditambah
- **Ekspor ke Excel** (Backup & Pulihkan): bulan ini, tahun ini, atau semua, disimpan sebagai `.xlsx` di Download/Infinity. Kolomnya sama seperti ekspor Money Manager, jadi bisa dibuka di Excel/Google Sheets atau diimpor ulang.
- **Ringkasan bulanan** di Beranda: pengeluaran bulan ini dibanding bulan lalu pada tanggal yang sama (naik/turun berapa persen) dan 3 kategori yang naik paling banyak.

## v1.5 (8 Okt 2026)

### Ditambah
- **Utang & Piutang** (Lainnya): catat siapa meminjam berapa, tanggal dan tenggat, cicilan pembayaran, lalu tandai lunas. Total piutang dan utang tampil di atas, yang lewat tenggat ditandai merah. Pengingat sehari sebelum dan saat tenggat (bisa dimatikan di Notifikasi). Catatan ini tidak mengubah saldo akun.
- **Target Tabungan** (Lainnya): mis. "Dana darurat Rp10 juta". Progres bisa ikut saldo akun (mis. akun Tabungan) atau diisi manual dengan *Setor* / *Ambil*. Kalau ada tenggat, ditampilkan berapa yang perlu disisihkan per bulan. Target pertama juga tampil di Beranda.

## v1.4 (8 Okt 2026)

### Ditambah
- **Foto struk di transaksi**: di form catat ada baris *Foto*. Ambil dari kamera atau galeri, bisa lebih dari satu. Foto disimpan di folder pribadi Infinity (offline), tampil di detail transaksi dan bisa diperbesar.
- **Backup terenkripsi**: atur *kata sandi backup* di Backup & Pulihkan. Backup mingguan dan *Backup sekarang* lalu disimpan sebagai file `.infb` yang terkunci (AES-256) dan ikut menyimpan foto struk.
- **Pulihkan dari file**: pilih file `.infb` (diminta kata sandi) atau `.json` lama langsung dari HP, tanpa salin-tempel.
- **Saldo minus** bisa diisi saat edit akun (centang *Saldo minus* / *Kelebihan bayar*).
- **Tes otomatis** untuk hitungan saldo, transfer beda mata uang, penyesuaian saldo, urutan akun, teks cepat, saran ketikan, import Money Manager, dan backup terenkripsi. APK baru hanya terbit kalau semua tes lolos.

### Diperbaiki
- **Saldo berubah lagi setelah diubah manual**: notifikasi bank/e-wallet yang terjadi *sebelum* saldo diubah manual tidak lagi dicatat otomatis (saldo yang kamu ketik sudah termasuk transaksi itu). Notifikasi seperti itu masuk ke kartu *Dari Notifikasi* untuk dicek.
- **Saldo minus terbaca plus** saat membuka edit akun yang saldonya minus, sehingga menyimpan bisa mengubah saldo. Sekarang tanda minus dipertahankan.
- Notifikasi **Urungkan** setelah menghapus sekarang hilang sendiri dalam 3 detik.

## v1.3.2 (8 Okt 2026)

### Diperbaiki
- **Widget terpotong** di sebagian HP: tata letak widget disusun ulang supaya tombol Keluar · Masuk · Transfer selalu terlihat utuh di bawah, dan teks di tengah menyesuaikan tinggi widget. Nominal masuk/keluar/sisa anggaran di widget ditulis ringkas (mis. "Rp 7,5 jt") supaya muat. Widget juga tidak bisa dikecilkan sampai terpotong.

## v1.3.1 (7 Okt 2026)

### Ditambah
- **Dolar Taiwan (TWD, NT$)** sebagai mata uang akun dan transfer. Kurs awal 1 TWD = Rp564 (kurs 6 Okt 2026), bisa diubah di Lainnya → Mata Uang & Kurs. Nominal TWD tanpa sen, seperti Rupiah dan Yen.

## v1.3 (7 Okt 2026)

### Ditambah
- **Saran dari ketikan sebelumnya**: di kolom *Catatan* dan *Deskripsi*, ketik beberapa huruf (mis. "pot") dan muncul yang pernah kamu ketik ("Potong rambut"), diurutkan dari yang paling sering dipakai. Memilih saran Catatan juga mengisi kategori dan akun dari transaksi terakhir dengan catatan yang sama.

## v1.2 (7 Okt 2026)

### Ditambah
- **Kalkulator di Akun & Dompet**: kolom *Saldo sekarang* / *Tagihan* dan *Limit kartu* punya tombol kalkulator, sama seperti saat mencatat transaksi. Hasil hitungan langsung masuk ke kolom, dan kalau saldo berubah tetap ditanya mau dicatat sebagai transaksi atau ubah saldo awal saja.

## v1.1 (7 Okt 2026)

### Ditambah
- **Import dari Money Manager**: Lainnya → Import dari Money Manager, pilih file `.xlsx` hasil *Ekspor ke Excel*. Ada pratinjau dulu; akun dan kategori dicocokkan otomatis, yang belum ada dibuat. Import ulang file yang sama tidak membuat transaksi dobel.
- **Akun utama**: ketuk ☆ di Akun & Dompet, akun itu otomatis terpilih saat mencatat transaksi baru.
- **Urutkan akun**: tahan lama kartu akun atau tarik ikon ⠿ di Akun & Dompet.
- **Penyesuaian saldo ala Money Manager**: edit akun sekarang menampilkan *Saldo sekarang*. Kalau diubah, pilih *Catat transaksi* (masuk Riwayat sebagai "Penyesuaian saldo") atau *Ubah saldo awal* saja.
- **Mode gelap** (Ikut HP / Terang / Gelap) dan **warna utama**: 8 warna biasa + 6 pastel (Sage, Lavender, Rose, Peach, Langit, Mint).
- **Atur Beranda**: foto profil dari galeri, nama sendiri, dan kalimat di bawah nama (sapaan jam, tulis sendiri, atau motivasi harian).
- **Pintasan di panel notifikasi** ala Money Manager: Riwayat, Cari, Template, ＋.
- **Backup otomatis mingguan** ke `Download/Infinity`, plus tombol *Backup sekarang*.
- **Reset semua data** dengan konfirmasi mengetik `HAPUS`.
- Nomor versi tampil di bawah halaman Lainnya.

### Diubah
- **Form catat** dibuat seperti Money Manager: baris Tanggal, Jumlah, Kategori, Akun, Catatan, Deskripsi.
- **Panel kategori** muncul di bawah tanpa animasi, tingginya pas dengan isi, dan terbuka sendiri setelah nominal diisi. Kategori yang punya sub membelah layar (induk kiri, sub kanan).
- **Hapus dengan geser** harus digeser lebih jauh dan **selalu dikonfirmasi** dulu. Notifikasi *Transaksi dihapus* dengan tombol *Urungkan* dibuat lebih jelas.
- **Hapus akun** sekarang menampilkan saldo dan jumlah transaksi yang ikut terhapus sebelum dikonfirmasi.
- **Warna utama** dipilih lewat ketukan (tidak langsung menampilkan semua pilihan).
- Header Beranda dan kartu akun dibuat lebih ringkas.
- **Ikon app** jadi celengan babi dengan latar gelap; widget ikut mode gelap HP.
- **Screenshot** sekarang boleh dari awal (Mode layar aman bisa dinyalakan di Keamanan).
- Install baru mulai **kosong**, tanpa data demo.

### Dihapus
- Data demo bawaan dan tombol *Muat ulang data demo*.
- Fitur ketik nominal langsung di notifikasi (diganti pintasan 4 ikon).

### Diperbaiki
- Pintasan notifikasi tidak muncul di sebagian HP (Huawei/Honor/Xiaomi): sekarang tampil normal tanpa suara, terpisah dari saklar pengingat, dan muncul lagi setelah HP restart.
- Teks cepat seperti "25 rbu nasgor" terbaca Rp25: sekarang `rbu/rebu/ribuan/k` dibaca ribu, `jt/jta/juta` dibaca juta.

