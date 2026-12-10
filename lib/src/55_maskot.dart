part of '../main.dart';

// Suasana keuangan hari ini (v5.0). Gambar maskot, pilihan maskot, dan
// kalimatnya dihapus di v7.2.0; suasananya tetap dipakai widget layar utama
// (bar sisa jatah, merah saat lewat jatah). Nama MascotMood dipertahankan
// karena namanya dikirim ke widget Android sebagai w_mood.

enum MascotMood { happy, ok, warn, danger, over, sleepy }

/// Hari tanpa catatan yang membuat maskot mengantuk.
const int kSleepyDays = 3;

/// Suasana maskot dari sisa jatah hari ini. Batas sisa jatah:
/// 80% ke atas Senang, 50 sampai kurang dari 80 Aman, 30 sampai kurang dari
/// 50 Hati-hati, 0 sampai kurang dari 30 Bahaya, di bawah 0 Boros.
/// Belum mencatat apa pun [kSleepyDays] hari terakhir: Ngantuk (mengalahkan yang lain).
MascotMood mascotMoodFor(
    {required double leftToday,
    required double perDay,
    required DateTime? lastTx,
    required DateTime now,
    required bool hasAccounts}) {
  if (hasAccounts &&
      (lastTx == null || now.difference(lastTx).inDays >= kSleepyDays)) {
    return MascotMood.sleepy;
  }
  if (leftToday < 0) return MascotMood.over;
  final ratio = perDay > 0 ? leftToday / perDay : 0.0;
  if (ratio >= 0.8) return MascotMood.happy;
  if (ratio >= 0.5) return MascotMood.ok;
  if (ratio >= 0.3) return MascotMood.warn;
  return MascotMood.danger;
}

/// Tanggal transaksi terakhir (tidak termasuk yang terjadwal di masa depan).
DateTime? lastTransactionDate(AppStore store, DateTime now) {
  DateTime? last;
  for (final t in store.transactions) {
    if (t.date.isAfter(now)) continue;
    if (last == null || t.date.isAfter(last)) last = t.date;
  }
  return last;
}
