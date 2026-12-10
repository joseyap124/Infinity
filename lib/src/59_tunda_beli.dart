part of '../main.dart';

// =============================================================================
// TUNDA BELI (v5.0)
// Daftar tunggu sebelum membeli sesuatu yang tidak mendesak. Setelah masa
// tunggu lewat, Infinity mengingatkan sekali: masih mau? "Batal beli" dihitung
// sebagai uang yang tidak jadi keluar. Dimatikan secara bawaan (Pengaturan > Fitur).
// =============================================================================

/// Masa tunggu bawaan (hari).
const int kWaitDefaultDays = 7;


// Fitur Tunda beli dihapus di v7.3.0. Model [WaitItem] tetap ada supaya
// daftar lama di file tetap terbaca dan tersimpan apa adanya.

class WaitItem {
  WaitItem({
    required this.id,
    required this.name,
    required this.price,
    required this.createdAt,
    this.waitDays = kWaitDefaultDays,
    this.status = 'waiting',
    this.decidedAt,
  });

  final String id;
  String name;
  double price;
  final DateTime createdAt;
  int waitDays;

  /// 'waiting' | 'bought' | 'canceled'
  String status;
  DateTime? decidedAt;

  bool get waiting => status == 'waiting';
  bool get canceled => status == 'canceled';

  /// Hari masa tunggu berakhir (awal hari).
  DateTime get readyAt {
    final c = dayOnly(createdAt);
    return DateTime(c.year, c.month, c.day + waitDays);
  }

  /// Sisa hari menunggu, 0 kalau sudah lewat.
  int daysLeft(DateTime now) {
    final d = readyAt.difference(dayOnly(now)).inDays;
    return d < 0 ? 0 : d;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'createdAt': createdAt.toIso8601String(),
        'waitDays': waitDays,
        'status': status,
        if (decidedAt != null) 'decidedAt': decidedAt!.toIso8601String(),
      };

  static WaitItem fromJson(Map<String, dynamic> j) {
    final st = '${j['status']}';
    return WaitItem(
      id: '${j['id']}',
      name: '${j['name'] ?? ''}',
      price: (j['price'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
      waitDays: ((j['waitDays'] as num?)?.toInt() ?? kWaitDefaultDays).clamp(1, 365),
      status: (st == 'bought' || st == 'canceled') ? st : 'waiting',
      decidedAt: DateTime.tryParse('${j['decidedAt']}'),
    );
  }
}
