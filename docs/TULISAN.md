# Kept: panduan tulisan

Aturan untuk semua teks di app (Bahasa Indonesia sebagai sumber, lalu English dan 中文). Disepakati Jose 11 Des 2026 (v7.5.0). Tes `Tulisan rapi (v7.5.0)` di `tests/infinity_test.dart` menjaga daftar istilah di bawah.

## Nada

- Sapaan **kamu**, tidak pernah "Anda".
- Kalimat pendek dan langsung. Teks di layar (bukan Bantuan) sebaiknya di bawah 200 huruf; penjelasan panjang taruh di Bantuan.
- Tenang, tidak menghakimi. Lewat anggaran ditulis "Sudah lewat batas", bukan "Jebol!" atau "Waduh".
- Tombol berupa kata kerja: Simpan, Hapus, Batal, Pulihkan.

## Istilah

| Pakai | Jangan pakai | Catatan |
|---|---|---|
| jatah harian, Sisa jatah hari ini | Aman dibelanjakan | "Jatah" = jatah per hari; "Sisa jatah" = jatah dikurangi belanja hari ini |
| aplikasi | app | "Info aplikasi" mengikuti nama menu Android |
| Catat cepat | template | Nama fitur pintasan; satu itemnya juga disebut "catat cepat" |
| anggaran | budget | |
| backup | cadangan | Sudah umum dan dipakai di 50+ teks |
| HP | ponsel, perangkat | |
| akun | rekening (kecuali jenis akun "Rekening bank") | "dompet" boleh di kalimat santai |
| ketuk | tekan, klik | "tahan" untuk tekan lama |
| perbarui, unggah | update, upload | |
| dihapus, dipasang (aplikasi) | di-uninstall, di-install | |
| Kept | Infinity | Kecuali folder `Download/Infinity` yang sengaja tetap |

## Penulisan

- Huruf kapital hanya di awal kalimat dan nama (Kept, GoPay, Google Drive). Judul dan tombol juga: "Mata uang & kurs", bukan "Mata Uang & Kurs".
- Titik tiga memakai satu karakter **…**, bukan "...".
- Jalur menu ditulis dengan panah: Beranda → gerigi → Preferensi.
- Emoji **hanya** di pesan berhasil (selalu ✅ di akhir), sapaan di Beranda, dan pujian di rekap bulanan. Tidak di judul, tombol, peringatan, notifikasi, atau keadaan kosong. Nama kategori bawaan adalah data dan tidak diubah.

## Terjemahan

- Setiap teks baru wajib punya entri di `tool/i18n/trN.py` baru (lanjutkan nomor terakhir), lalu jalankan `gen.py` (perintahnya di [TEKNIS](TEKNIS.md)).
- Sejak v7.5.0 `gen.py` hanya menulis kunci yang muncul sebagai teks di `lib/` atau `tests/`. Kunci untuk teks yang sudah diganti atau fitur yang dihapus terbuang sendiri.
- English memakai sentence case dan istilah yang sama: daily allowance, Allowance left today, Quick add, budget, backup.
- 中文 memakai 每日额度, 今日剩余额度, 快速记账, 预算, 备份.
