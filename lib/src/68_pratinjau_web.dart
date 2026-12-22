part of '../main.dart';

// =============================================================================
// PRATINJAU WEB (v7.4.1)
// Prototipe web dibuat CI di setiap branch (web.zip di branch ci-out) supaya
// tampilan bisa dibuka dan dipotret di browser sebelum rilis. Alamatnya boleh
// diberi pilihan, misalnya index.html?contoh&tema=gelap&bahasa=en:
//   contoh          isi data contoh (hanya kalau belum ada transaksi)
//   notif           isi antrean Dari Notifikasi (web tidak punya notifikasi)
//   tema=gelap|terang
//   bahasa=id|en|zh
// Hanya dipanggil di web; APK Android tidak pernah menjalankannya.
// =============================================================================

/// Terapkan pilihan pratinjau dari alamat. Mengembalikan true kalau ada yang
/// diubah.
bool applyWebPreview(AppStore store, Map<String, String> q) {
  var changed = false;
  if (q.containsKey('contoh') && store.transactions.isEmpty) {
    store.resetDemo();
    store.updateSettings((s) => s.onboarded = true);
    changed = true;
  }
  if (q.containsKey('notif')) {
    final now = DateTime.now();
    const isi = [
      ('com.contoh.arisan', 'Arisan RT', 'Iuran Rp 50.000 bulan ini sudah dikonfirmasi.'),
      ('com.bca', 'BCA', 'QRIS Rp 28.000 ke KOPI TETANGGA berhasil.'),
      ('com.gojek.gopay', 'GoPay', 'Pembayaran Rp 65.000 ke Apotek Sehat berhasil.'),
      ('com.gojek.gopay', 'GoPay', 'GoFood Rp 48.500 berhasil dibayar.'),
      ('com.bca', 'BCA', 'Dana masuk Rp 250.000 dari ANDI PRATAMA.'),
      ('com.gojek.gopay', 'GoPay', 'Pembayaran Rp 32.000 ke Warung Bu Tini berhasil.'),
    ];
    store.pendingCaptures = [
      for (final (i, (pkg, judul, teks)) in isi.indexed)
        CapturedNotif(
            id: 'contoh_$i',
            pkg: pkg,
            title: judul,
            text: teks,
            time: now.subtract(Duration(hours: 9 * (isi.length - i)))),
    ];
    store.updateSettings((s) => s.captureMode = 'ask');
    changed = true;
  }
  final tema = q['tema'];
  if (tema == 'gelap' || tema == 'terang') {
    store.updateSettings((s) => s.themeMode = tema == 'gelap' ? 'dark' : 'light');
    changed = true;
  }
  final bahasa = q['bahasa'];
  if (bahasa == 'id' || bahasa == 'en' || bahasa == 'zh') {
    store.updateSettings((s) => s.lang = bahasa!);
    changed = true;
  }
  return changed;
}
