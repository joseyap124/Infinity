part of '../main.dart';

// =============================================================================
// ACARA / TAG (mis. "Trip Bali", "Lebaran 2027", "Nikahan Andi")
// Menjumlah pengeluaran satu acara lintas kategori & akun, dengan anggaran.
// =============================================================================

// Fitur Acara dihapus di v7.3.0. Model [TxEvent] dan `Transaction.eventId`
// tetap ada supaya acara lama di file tetap terbaca dan tersimpan apa adanya;
// acara tidak lagi ditampilkan, dipilih, atau ditandai otomatis.

class TxEvent {
  TxEvent({
    required this.id,
    required this.name,
    required this.start,
    this.end,
    this.budget = 0,
    this.color = 0xFF7C4DFF,
    this.autoTag = true,
  });

  final String id;
  String name;
  DateTime start;

  /// Hari terakhir acara (inklusif). Null = belum ditentukan.
  DateTime? end;

  /// Anggaran dalam Rupiah. 0 = tanpa anggaran.
  double budget;
  int color;

  /// Transaksi baru selama acara berlangsung otomatis ditandai acara ini.
  bool autoTag;

  Color get colorValue => Color(color);

  bool ongoing(DateTime at) {
    final d = dayOnly(at);
    if (d.isBefore(dayOnly(start))) return false;
    final e = end;
    return e == null || !d.isAfter(dayOnly(e));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'start': start.toIso8601String(),
        'end': end?.toIso8601String(),
        'budget': budget,
        'color': color,
        'autoTag': autoTag,
      };

  factory TxEvent.fromJson(Map<String, dynamic> j) => TxEvent(
        id: j['id'] as String,
        name: _s(j['name']) ?? 'Acara',
        start: DateTime.tryParse(_s(j['start']) ?? '') ?? DateTime.now(),
        end: DateTime.tryParse(_s(j['end']) ?? ''),
        budget: _d(j['budget']),
        color: _i(j['color'], 0xFF7C4DFF),
        autoTag: j['autoTag'] != false,
      );
}
