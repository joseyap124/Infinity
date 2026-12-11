part of '../main.dart';

// =============================================================================
// PRATINJAU WEB (v7.4.1)
// Prototipe web dibuat CI di setiap branch (web.zip di branch ci-out) supaya
// tampilan bisa dibuka dan dipotret di browser sebelum rilis. Alamatnya boleh
// diberi pilihan, misalnya index.html?contoh&tema=gelap&bahasa=en:
//   contoh          isi data contoh (hanya kalau belum ada transaksi)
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
