# Kept (dulu Infinity): dokumen teknis

Untuk siapa pun (termasuk AI) yang akan mengubah kode. Setiap klaim di sini sudah dicocokkan dengan kode pada v6.6.0. Kalau kode berubah dan dokumen ini tidak, percayai kodenya, lalu perbaiki dokumen ini.

## Bentuk proyek

Repo ini **tidak berisi proyek Flutter utuh**. Tidak ada `pubspec.yaml` dan tidak ada folder `android/`. CI membuatnya setiap kali lewat `tool/ci_setup.sh`:

1. `flutter create` proyek baru, lalu menyalin `tests/` menjadi `test/`.
2. `flutter pub add` paket dari `tool/versions.env`, lalu mengunci dependensi dengan `tool/pubspec.lock`.
3. `tool/setup_android.py` menyalin `android_overlay/` (Kotlin, manifest, widget, ikon) dan menyetel Gradle.

Versi terkunci: Flutter 3.47.6, Dart 3.13.5 (`tool/versions.env`).

Kode Dart adalah **satu library**: `lib/main.dart` memuat `lib/src/NN_nama.dart` sebagai `part`. Semua file bisa saling mengakses nama privat. Nomor file mengikuti urutan dibuatnya, bukan urutan ketergantungan. File baru ditambahkan dengan satu baris `part` di `main.dart`.

## Peta kode

| Perlu mengubah | Buka |
|---|---|
| Warna, token desain, `AppCard`, `PrimaryButton` | `01_design_tokens.dart`, `10_shared_ui.dart` |
| Gaya bersama sejak v7.6.0: `kSectionStyle` (judul bagian 16 w600), `kTabular` (digit uang), `TxGroup` (baris transaksi dalam satu kartu), `UnderlineTabs`, `ChoiceChipRow`, `PeriodMenuButton` | `01_design_tokens.dart`, `10_shared_ui.dart`. `txTile` sekarang hanya baris; pemanggil membungkusnya dengan `TxGroup`. Daftar per hari memakai `TxDaySection`, yang menyusun barisnya saat hari itu mendekati layar (v7.7.1). |
| Daftar pengaturan sejak v7.8.0: `GroupRow` (baris di dalam `TxGroup`), `EditDeleteMenu` (menu ⋮ Edit/Hapus), `signedAmount` (teks nominal dengan tanda plus atau minus; warnanya dari `TxType.amountColor`), `CategoryGroup` (satu kartu per kategori utama) | `10_shared_ui.dart`, `12_aksi_transaksi.dart`, `21_halaman_kategori.dart`. Dipakai Transaksi berulang, Catat cepat, dan Kategori. Baris akun di `20_halaman_akun.dart` tidak memakai `TxGroup` karena harus bisa ditarik untuk diurutkan; sudutnya dibulatkan hanya di baris pertama dan terakhir. |
| Tanda sentuh di dalam wadah berwarna: `TapLayer` (v7.8.1) | `10_shared_ui.dart`. Efek `InkWell` digambar di `Material` terdekat di atasnya. Kalau di antaranya ada `Container` atau `DecoratedBox` berwarna, efeknya tertutup dan ketukan terasa mati. Bungkus isi wadah berwarna dengan `TapLayer`. |
| Skala ketebalan huruf sejak v7.7.0: w700 judul layar dan angka besar, w600 judul kecil, isian, dan pilihan terpilih, w500 pilihan tidak terpilih, w400 teks biasa. w800/w900 hanya di gambar Rekap cerita, gambar Bagikan ringkasan, isi PDF, dan logo; dijaga tes "w800 dan w900 hanya tersisa di ..." | semua file `lib/src` |
| Enum jenis transaksi, akun, periode | `04_enums.dart` |
| Model data dan JSON-nya | `05_models.dart` |
| Penyimpanan terenkripsi, kunci, jembatan native | `06_platform_penyimpanan_terenkripsi_biometr.dart` |
| Logika bisnis (saldo, jumlah, simpan, gabung) | `07_store_seluruh_data_logika_bisnis.dart` (file terbesar) |
| Kerangka app, tab bawah, kunci PIN | `09_app_shell.dart`, `28_pin.dart`. Dua jalan kunci (v7.8.1): saat dibuka, `RootPage` menampilkan `PinLockScreen` sebagai isinya; saat kembali setelah 30 detik, `appLock` diisi dan `LockGate` (di `MaterialApp.builder`, di atas Navigator) menutup semua halaman, lembar, dan dialog tanpa membuangnya. Jangan mengunci dengan mengganti isi `RootPage` saja: halaman yang sudah terbuka tidak ikut tertutup. `PinLockScreen` tidak boleh membuka lembar atau dialog, karena `LockGate` berada di atas Navigator; penjelasan "Lupa PIN?" (`kForgotPin`, sama dengan di Bantuan) menggantikan tombol angka di layar yang sama (v7.11.0). |
| Tanggal, angka berkoma, dan teks bawaan Flutter (v7.11.0) | `dfmt(pola)` di `47_bahasa.dart` untuk semua tanggal yang tampil: polanya ditulis dalam urutan Indonesia, dan 中文 diterjemahkan lewat `_kZhDates` (pola baru perlu entri di sana). `DateFormat` langsung hanya untuk nama file dan kunci data. `dec1(v)` di `02_format_parsing.dart` untuk satu angka di belakang koma. `KeptMaterialLocalizations` dan `KeptWidgetsLocalizations` di `71_teks_flutter.dart` untuk pemilih tanggal dan jam, menu Salin/Tempel, dan label TalkBack. Paket `flutter_localizations` sengaja tidak dipakai. |
| Tab utama dan tombol kembali: `HomeTabs` (v7.10.0) | `09_app_shell.dart`. Satu `PopScope` untuk keempat tab. Jangan memasang `PopScope` di dalam tab: `IndexedStack` membiarkan tab yang tidak terlihat tetap hidup, jadi ia ikut menahan tombol kembali di tab lain. Tab yang perlu menutup sesuatu dulu menyediakan fungsi seperti `handleBack()` di Riwayat. |
| Beranda | `13_tab_1_beranda.dart` |
| Form Catat (transaksi, berulang, template) | `17_form_transaksi_berulang_template.dart` |
| Peringatan saldo, pesan setelah menyimpan, "Lanjutkan" (v7.9.0) | `12_aksi_transaksi.dart`: `FundsWarning`, `FundsCheck` (`fundsWarning`, `budgetNote`, `savedMessage`), `_offerResume` |
| Daftar transaksi dan aksinya | `12_aksi_transaksi.dart`, `14_tab_2_riwayat.dart` |
| Transaksi satu kategori (v7.10.0): `openCategoryTx`, `CategoryTxPage`, `categoryTx` | `69_transaksi_kategori.dart`. `categoryTx` mengembalikan bagian transaksi untuk satu kategori utama; jumlahnya selalu sama dengan `byTopCategory`, dijaga tes. Tanpa kategori = `kNoCategory`. |
| Antrean Dari Notifikasi (v7.10.0): `CaptureQueuePage`, `CaptureRow` | `70_dari_notifikasi.dart`. Baris yang sama dipakai kartu di Beranda. |
| Anggaran | `22_halaman_anggaran.dart` |
| Jatah harian dan saran Beranda | `33_aman_dibelanjakan_insight.dart` |
| Suasana jatah (untuk widget), ritme anggaran | `55_maskot.dart`, `56_ritme_budget.dart` |
| Saklar fitur | `53_fitur.dart`, `kFeatureDefaults` di `05_models.dart` |
| Panduan dan FAQ di app | `40_panduan_bantuan.dart`. Saldo di panduan awal: `StartBalances` (v7.11.0), langsung menulis saldo awal lewat `setInitialBalance`; akun yang sudah punya transaksi hanya bisa diubah lewat edit akun. |
| Halaman Backup (v7.11.0) | `29_halaman_backup_pulihkan.dart`: `BackupPage` dan `BackupTextPage` (salin/tempel teks). Setiap jalan pemulihan memakai `backupCompareText` lalu `saveCurrentBeforeRestore`. |
| Terjemahan | `47_bahasa.dart` (mesin), `48_terjemahan_en.dart` dan `49_terjemahan_zh.dart` (hasil generate, jangan diedit tangan) |
| Notifikasi bank dan e-wallet | `27_...catat_otomatis...dart`, `60_log_tangkapan.dart`, Kotlin `NotificationCaptureService.kt` |

Bar bawah (v7.0.0): empat tab (Beranda, Riwayat, Rencana, Statistik) dan tombol **Catat** bulat di tengah, widget `_BottomBar` di `09_app_shell.dart`. Pengaturan (dulu tab Lainnya, kelas `MoreTab` di `16_tab_4_lainnya.dart`) adalah halaman yang dibuka dari ikon gerigi di kartu utama Beranda; baris Preferensi di dalamnya membuka `SettingsPage` (`43_rencana_pengaturan.dart`).

Form Catat (v7.1.0, `_buildOnePage` di `17_form_transaksi_berulang_template.dart`): kartu berlabel teks (`_fRow`: Tanggal, Jumlah, Kategori, Akun, Detail; 52 dp) di atas panel bawah yang berganti. Panel angka (`_amountPanelBody`) berisi deretan kategori (`_categoryStrip`, `frequentCategories` dengan batas `kCatStripSlots` = 5, ditambah "Semua") dan keypad; tingginya tetap (`amountPanelHeight`, tambah 52 dp kalau fitur `nominal` menyala untuk chip "Biasanya di ..."). Panel kategori (`_categoryPanelBody`) dua kolom: grup di kiri, isi kolom kanan dari `catPanelGroup` dan `catPanelItems`. Saklar "Di luar jatah harian" ada di lembar Detail (`_outsideTile`), statusnya ditulis di baris Detail lewat `txDetailSummary`. Transfer memakai kartu yang sama sejak v7.11.0: baris Dari dan Ke sebagai ganti Kategori dan Akun, baris Diterima kalau mata uangnya beda, dan panel tanpa deretan kategori (`amountPanelHeight(strip: false)`). Form berulang dan catat cepat masih tata letak lama (`_buildClassic`).

Isian yang tidak hilang (v7.9.0):
- `TxFormSheet` menandai isian awalnya (`_savedSig`, dari `_signature()`). Saat lembarnya tertutup tanpa hasil, `PopScope` di `build` mengirim `UnsavedForm` lewat `onUnsaved`; ini menangkap semua jalan keluar, termasuk geser ke bawah. Pemanggilnya (`openTxForm`, `editTx`, `openRecurringForm`, `openTemplateForm`) menampilkan `_offerResume`. **Isian baru di form harus ikut di `_signature()` dan `_snapshot()`**, kalau tidak isian itu hilang saat dilanjutkan.
- Pesan yang tombolnya membuka lembar memakai `_rootContext`, bukan konteks halaman pemanggil, karena halamannya bisa sudah tertutup saat tombolnya diketuk.
- Halaman pengaturan dengan tombol simpan: `UnsavedGuard` membungkus `Scaffold`, dan `StickySaveBar` dipasang sebagai `bottomNavigationBar` (bukan di dalam `body`, supaya pesan singkat tidak menutupinya).
- Saldo atau limit: `FundsCheck.fundsWarning`. Kosong berarti cukup. Hanya form transaksi yang memeriksa; aturan berulang tidak.

Kartu informasi "Perlu perhatian" (`InsightStrip`, `33_...insight.dart`): id yang berawalan `kInsightDismissOnce` (recap, proj, event, bill, inst, cc, unusual) disembunyikan selamanya setelah ditutup; id lain (save_fail, pend_full, rates, debt, goal) muncul lagi besok. Aturannya di `insightHidden`; `pruneDismissedInsights` membuang catatan lebih dari 62 hari. Petunjuk Catat cepat dihitung di `AppSettings.quickHintSeen` (opsional, ditulis hanya kalau > 0). **Setiap `Insight` baru wajib punya `action` dan cabang di `InsightStrip._act`** (v7.10.0); baris yang tidak bisa ditindak membuat orang mengetuk tanpa hasil. Jenis yang sudah punya tab sendiri di Rencana tidak masuk `kPlanInsights`.

## Data

### Penyimpanan

- Seluruh data satu objek JSON di memori (`AppStore`, sebuah `ChangeNotifier`): `accounts`, `categories`, `transactions`, `recurring`, `installments`, `waitItems`, `templates`, `debts`, `goals`, `events`, `settings`.
- Disimpan ke `infinity_data.bin` di folder dukungan app. Isi file: nonce 12 byte, MAC 16 byte, lalu data, dienkripsi **AES-256-GCM** (`DataFile`).
- Kunci ada di Android Keystore lewat `flutter_secure_storage`, dengan salinan di `infinity_key.bak` di folder privat app. Kalau file ada tapi kunci tidak ditemukan, app **tidak membuat kunci baru** (itu membuat data lama tak terbuka) dan menampilkan layar "Data tidak bisa dibuka".
- Kalau data gagal dibuka (`dataLocked`), tidak ada yang ditulis sampai pengguna memilih.
- Setiap `_commit()` menaikkan `_rev`, memberi tahu UI, lalu `_persist()` menulis di akhir event yang sama. Satu tulis bisa menampung banyak perubahan beruntun.
- Kalau file diubah proses lain sejak dibaca (dua salinan app berjalan bersamaan), `flush()` memakai `_mergeForeign()` dan `mergeThreeWay()`, menyimpan salinan file itu dulu, lalu menulis hasil gabungan.

### Aturan kompatibilitas data (penting)

Data pengguna sudah ada di HP. Perubahan model harus tetap membuka data lama:

- Field baru **opsional** dengan nilai bawaan yang berarti "perilaku lama".
- Field baru ditulis ke JSON **hanya kalau bernilai bukan-bawaan**. Contoh: `Transaction.outside` ditulis sebagai `'outside': true` hanya saat true (`05_models.dart`), dan `AppSettings.specialBudget` hanya saat > 0.
- Membaca memakai `j['x'] == true` atau nilai bawaan, tidak pernah melempar karena field hilang.
- Setiap field baru butuh tes "data lama tanpa field ini tetap terbaca".

### Nama app: Kept, bukan Infinity (v7.4.0)

Yang dilihat pengguna bernama Kept: label app dan widget di manifest, teks di kode dan terjemahan, judul PDF dan Excel, nama APK rilis. Yang **sengaja tetap** Infinity karena data, backup, atau widget yang sudah terpasang bergantung padanya: id paket `com.jose.infinity`, file data, folder `Download/Infinity` dan nama file `infinity-backup-*`, penanda backup `'app': 'Infinity'`, URI `infinity://`, kanal notifikasi (id), dan nama kelas widget (`InfinityWidgetProvider` dkk.). `AppSettings.displayName` bernilai `'Infinity'` di data lama dibaca sebagai bawaan baru `'Kept'` (`kLegacyDisplayName`).

Logo toples koin digambar di dua tempat yang harus sama ukurannya: `LogoPainter` di `67_logo_gerak.dart` (splash, Bantuan, rekap, foto profil bawaan) dan `tool/make_logo.py` (ikon Android dan `docs/icon.png`, dijalankan manual). Splash Android memakai `@color/ic_bg` (krem; gelap di `values-night`) dan `ic_splash_logo` versi terang/gelap (`drawable-night-nodpi`), lalu `AnimatedSplash` mulai dari warna yang sama (`systemSplashBg`).

### Model utama

| Model | Hal yang perlu diingat |
|---|---|
| `Transaction` | `amount` selalu positif, dalam mata uang akun asal. `type` menentukan arah. Transfer beda mata uang memakai `toAmount`. `splits` membagi nominal ke beberapa kategori. `outside` menandai belanja di luar jatah harian. |
| `Account` | Tipe di `AccountType`. Saldo dihitung ulang dari saldo awal ditambah semua transaksi, jadi edit dan hapus selalu konsisten. |
| `RecurringRule` | Menghasilkan transaksi biasa (dengan `recurringId`) saat jatuh tempo lewat `processRecurring`. Transaksi hasilnya **tidak** bertanda `outside`. |
| `AppSettings` | Semua pengaturan, termasuk `globalBudget`, `specialBudget`, `budgetPeriod`, `periodStartDay`, tema, warna utama, dan `features` (hanya pilihan yang berbeda dari `kFeatureDefaults`). |

Fitur yang bisa dimatikan (`kFeatureDefaults`): cicilan dan target menyala bawaan; nominal biasa mati bawaan. Data fitur yang mati tetap tersimpan, hanya disembunyikan dan tidak ikut hitungan. Utang & Piutang, Patungan, Acara, dan Tunda beli dihapus di v7.3.0: model `Debt`, `TxEvent`, `WaitItem`, `Transaction.eventId`, dan daftarnya di `AppStore` tetap dibaca dan ditulis apa adanya (data lama tidak hilang), tapi tidak ditampilkan dan tidak dihitung. `kTalanganId` dipertahankan supaya akun talangan lama tetap dikecualikan dari jatah.

## Rumus penting

### `safeToSpend(now)` di `33_aman_dibelanjakan_insight.dart`

Hasilnya `SafeSpend` dengan `perDay`, `spentToday`, `outsideToday`, `base`, `daysLeft`, `fromBudget`, `special`, `specialUsed`, dan daftar `parts` untuk rincian.

- `spentToday` = pengeluaran hari ini yang **tidak** bertanda `outside`, dikurangi `recurringToday` (pengeluaran hari ini yang punya `recurringId`, sejak v7.5.1). `outsideToday` = yang bertanda. Alasannya: tagihan berulang sudah disisihkan dari `base` sejak awal periode, jadi saat tercatat tidak boleh memotong sisa jatah hari itu lagi.
- `daysLeft = max(1, periodEnd - hari ini)`, jadi hari ini ikut dihitung. `perDay = max(0, base) / daysLeft`.
- `leftToday = perDay - spentToday`.

**Mode anggaran** (`globalBudget > 0`):
- Tanpa amplop: `base = anggaran - terpakai sebelum hari ini`.
- Dengan amplop (`specialBudget > 0`): `held = max(amplop, belanja outside sebelum hari ini)`, `base = anggaran - held - belanja biasa sebelum hari ini`.
- Dari `base` dikurangi lagi: transaksi berulang berjenis pengeluaran yang belum jatuh tempo sebelum akhir periode, dan cicilan yang jatuh tempo sampai sehari setelah periode berakhir.
- Kalau `recurringToday > 0`, `base` dikurangi `recurringToday` dengan baris rincian "Tagihan berulang tercatat hari ini" (v7.5.1). Mulai besok tagihan itu masuk "terpakai sebelum hari ini".

**Mode saldo** (anggaran kosong):
- `base = saldo likuid + spentToday + outsideToday`. Belanja hari ini dikembalikan supaya jatah hari ini tidak mengecil oleh belanja hari ini. Karena `spentToday` tidak memuat `recurringToday`, tagihan berulang yang tercatat hari ini tetap terpotong dari `base` lewat saldo likuid.
- Akun kartu kredit dan investasi tidak dihitung. Tabungan dan dana darurat dilewati. Akun bertanda "jangan hitung" dikurangi sebesar yang ditahan.
- Ditambah pemasukan berulang sebelum akhir periode. Dikurangi tagihan kartu kredit jatuh tempo, setoran target tabungan, tagihan berulang, dan cicilan.
- Amplop diabaikan di mode ini.

Akibat yang disengaja: jatah **hari ini** ditentukan oleh hari-hari sebelumnya; belanja hari ini hanya memperkecil jatah **besok**.

### Suasana jatah (`mascotMoodFor`, `55_maskot.dart`)

Gambar maskot dan paket gaya dihapus di v7.2.0 (`63_gaya_ikon.dart`, `65_motif_ikon.dart`, `assets/mascots` dibuang). Suasananya tetap dihitung untuk widget layar utama (`w_mood`; bar sisa jatah berganti saat `over`). Kunci pengaturan lama (`homeMaskot`, `stylePack`, `packMotif`, `mascotSkin`, `packTone`, `mascotCustomPath`) diabaikan saat dibaca. Berurutan: mengantuk bila tidak ada transaksi `kSleepyDays` hari (dan ada akun); `over` bila `leftToday < 0`; lalu rasio `leftToday / perDay`: ≥ 0,8 senang, ≥ 0,5 aman, ≥ 0,3 hati-hati, selain itu bahaya. Belanja bertanda `outside` tidak masuk `spentToday`, jadi tidak menurunkan suasana.

## Terjemahan (EN dan 中文)

- Teks di kode ditulis dalam bahasa Indonesia dan jadi kunci. `Text` buatan app (menutupi `Text` Flutter) menerjemahkan teks literal otomatis. Teks dinamis harus lewat `tr('...')`.
- Yang tidak lewat `Text` buatan app harus dibungkus `tr` sendiri: `Tab(text:)`, label `SnackBarAction`, `TextSpan`, `Semantics(label:)`, dan teks yang digambar `TextPainter`. Nama hari memakai `weekdayName`, bukan kamus ("Minggu" di kamus berarti pekan).
- Kamus ditulis di `tool/i18n/trN.py` dengan `t('Indonesia','English','中文')`. Isian `{0}` harus sama di ketiga bahasa.
- Membuat ulang: `cd tool/i18n && python3 gen.py $(ls tr*.py | sed 's/\.py//' | sort -V | tr '\n' ' ')`. Ini menimpa `48_terjemahan_en.dart` dan `49_terjemahan_zh.dart`.
- `missing.py` tidak bisa dipercaya sepenuhnya (kadang menampilkan teks yang sudah diterjemahkan). Cara memeriksa yang lebih aman: cari teks barunya langsung di `tr*.py`.
- Teks tanpa terjemahan tampil dalam bahasa Indonesia, jadi kekurangan terjemahan tidak merusak layar.
- Sejak v7.5.0 `gen.py` hanya menulis kunci yang muncul sebagai teks literal di `lib/` (selain file terjemahan) atau `tests/`. Kunci teks yang sudah diganti terbuang sendiri; kalau lebih dari 40% kunci akan terbuang, `gen.py` berhenti supaya dicek dulu. Teks yang dirakit saat berjalan (bukan literal) tidak bisa punya terjemahan, jadi selalu tulis `tr('... {0} ...', [x])`.
- Istilah dan gaya tulisan: [TULISAN](TULISAN.md).

## Tes dan CI

CI (GitHub Actions) adalah **satu-satunya** tempat kode dikompilasi dan dites. Tidak ada Dart atau Flutter di lingkungan kerja AI. Artinya: kode belum terbukti benar sampai CI hijau, dan tampilan belum terbukti bagus sampai Jose melihatnya di HP.

| Workflow | Kapan | Isinya |
|---|---|---|
| `Tes branch (tanpa rilis)` | push ke branch selain `main`, `ci-logs`, `ci-out` | tes, analyze, kompilasi web; hasil disimpan di branch `ci-out` |
| `Build APK Infinity` | push ke `main` (kecuali perubahan dokumen, lihat bawah) | tes, analyze, build APK, cek library 16 KB dan tanda tangan v1 (`tool/check_apk.py`), cek tanpa izin INTERNET (aapt2), rilis; kalau gagal, log ke branch `ci-logs` |
| `Sinkron catatan rilis` | `CHANGELOG.md` berubah di `main` | menyalin teks CHANGELOG ke halaman rilis |
| `Build prototipe web (iPhone)` | `lib/**` berubah di `main` | prototipe web; langkah publish pernah gagal sekali di v6.3.1 (hanya penerbitan) |

Hal yang menentukan hasil:
- **Tes memblokir**. `flutter analyze` tidak memblokir untuk warning dan info (`--no-fatal-infos --no-fatal-warnings`).
- Semua tes ada di satu berkas, `tests/infinity_test.dart` (sekitar 290 tes saat ini), dikelompokkan dengan `group(...)`. Tes jatah harian ada di grup `Aman dibelanjakan & insight`.
- Perubahan hanya di `README.md`, `CHANGELOG.md`, `docs/**`, dan beberapa berkas pendukung **tidak** memicu build APK (`paths-ignore` di `build-apk.yml`).

### Memotret tampilan sebelum rilis (v7.4.1)

`Tes branch` menyimpan prototipe web di `ci-out` (`web.zip`, satu salinan: yang terakhir selesai menang, cek `info.txt`). AI bisa membukanya di Chromium bawaan lingkungan kerja:

```bash
git fetch origin ci-out && git show origin/ci-out:info.txt
git show origin/ci-out:web.zip > /tmp/web.zip && unzip -q /tmp/web.zip -d /tmp/web
python3 -m http.server 8765 --directory /tmp/web   # lalu Playwright ke http://localhost:8765/?contoh
```

Pilihan alamat (`68_pratinjau_web.dart`, hanya berlaku di web): `contoh` mengisi data contoh dari `resetDemo()` dan melewati panduan pertama, `notif` mengisi antrean Dari Notifikasi, `tema=gelap|terang`, `bahasa=id|en|zh`. Pakai viewport 412x915 (vivo X100). Yang tidak teruji di web: font Roboto dari Google Fonts (diblokir di lingkungan kerja, jadi memakai font cadangan), notifikasi, widget, sidik jari, ikon launcher, dan splash bawaan Android. Error di web tidak muncul di console karena ditangkap `ErrorLog`; layar yang berhenti di krem biasanya berarti `store.load()` melempar.

Emoji dan simbol (▲ ▼ ☆ ⋮ →) serta huruf 中文 juga diambil dari `fonts.gstatic.com`, jadi tampil kotak di tangkapan layar. Itu masalah lingkungan, bukan masalah app. Cara membuatnya benar: pasang `@fontsource/noto-color-emoji`, `noto-sans-symbols`, `noto-sans-symbols-2`, dan `noto-sans-sc` dari npm, lalu jawab permintaannya lewat `context.route('https://fonts.gstatic.com/**', ...)` di Playwright dengan berkas woff2 bernomor sama (nomor potongan ada di ujung alamatnya). Aplikasi yang "ditinggal ke latar belakang" ditiru dengan menimpa `document.visibilityState` lalu mengirim `visibilitychange`.

## Alur rilis

1. Kerjakan di branch. Tunggu `Tes branch` hijau pada commit yang sama persis (cocokkan `headSha`).
2. Tambahkan bagian `## Berikutnya (vX.Y.Z)` di paling atas CHANGELOG, lengkap dengan "Belum terbukti".
3. Gabung ke `main`. Workflow `Build APK Infinity` mengambil versi dari heading itu. Kalau heading tidak ada, nomor dihitung dari tag dua bagian terakhir (`vA.B`), padahal rilis terbaru bertag tiga bagian, jadi nomornya bisa salah.
4. Setelah rilis terbit, ganti judul heading jadi `## vX.Y.Z (tanggal)` lewat satu commit khusus dokumen. Ini dilakukan manual, bukan oleh workflow.

Catatan lingkungan kerja AI: kueri GraphQL (`gh release list`) diblokir. Pakai `gh api repos/joseyap124/Infinity/releases/tags/vX.Y.Z`. Untuk menunggu CI, gunakan `gh run list --branch X --json headSha,status,conclusion,name`.

## Jebakan Flutter yang sudah pernah kena

- `Container(alignment: ...)` membuat anak melebar penuh.
- Anak `Stack` yang tidak `Positioned` menempel di kiri atas.
- Panel keypad yang tinggi menutupi chip dan form; tinggi keypad dibatasi 282 dp (v6.3.3).
- Penerusan deep link dimatikan lewat manifest.
