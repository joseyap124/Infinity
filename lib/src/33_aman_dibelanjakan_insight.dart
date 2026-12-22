part of '../main.dart';

// =============================================================================
// AMAN DIBELANJAKAN HARI INI & INSIGHT (v1.9)
// =============================================================================

/// Hasil hitung "aman dibelanjakan hari ini".
class SafeSpend {
  const SafeSpend({
    required this.perDay,
    required this.spentToday,
    required this.daysLeft,
    required this.base,
    required this.fromBudget,
    required this.parts,
    required this.periodEnd,
    this.outsideToday = 0,
    this.special = 0,
    this.specialUsed = 0,
    this.excluded = 0,
    this.installments = 0,
    this.installmentsOn,
  });

  /// Belanja hari ini yang ditandai "di luar jatah harian". Tidak masuk
  /// [spentToday], tapi tetap mengurangi sisa anggaran mulai besok.
  final double outsideToday;

  /// Anggaran khusus (amplop) periode ini; 0 kalau tidak dipakai atau jatah
  /// dihitung dari saldo.
  final double special;

  /// Belanja "di luar jatah" sepanjang periode ini, termasuk hari ini.
  final double specialUsed;

  /// Sisa amplop (tidak minus). Kelebihan [specialUsed] atas [special] mengurangi
  /// jatah mulai hari berikutnya.
  double get specialLeft => special > specialUsed ? special - specialUsed : 0;

  /// Semua pengeluaran hari ini, termasuk yang di luar jatah.
  double get spentTodayAll => spentToday + outsideToday;

  /// Cicilan 0% yang jatuh tempo sebelum akhir periode + 1 hari (sudah dikurangkan).
  final double installments;

  /// Tanggal tagihan cicilan terdekat yang dicadangkan.
  final DateTime? installmentsOn;

  /// Saldo akun yang ditandai "jangan hitung" (dalam Rupiah).
  final double excluded;

  /// Jatah per hari mulai hari ini (belum dikurangi belanja hari ini).
  final double perDay;

  /// Belanja hari ini yang memotong jatah. Tidak termasuk belanja "di luar
  /// jatah" dan tagihan berulang yang tercatat hari ini (sudah dicadangkan).
  final double spentToday;
  final int daysLeft;

  /// Uang yang boleh dipakai sampai akhir periode (sebelum dibagi hari).
  final double base;

  /// true = dihitung dari anggaran, false = dari saldo akun harian.
  final bool fromBudget;

  /// Rincian: (keterangan, nominal; minus = mengurangi).
  final List<(String, double)> parts;
  final DateTime periodEnd;

  double get leftToday => perDay - spentToday;
  double get usedRatio =>
      perDay <= 0 ? (spentToday > 0 ? 1 : 0) : (spentToday / perDay).clamp(0.0, 1.0);
}

/// Kartu informasi yang terikat satu kejadian (rekap bulan, tagihan tertentu,
/// belanja tinggi bulan ini) cukup ditutup sekali (v7.0.0). Id lain (backup
/// gagal, antrean penuh, kurs, utang, target) tetap muncul lagi besok.
const List<String> kInsightDismissOnce = [
  'recap_', 'proj_', 'event_', 'bill_', 'inst_', 'cc_', 'unusual_',
];

/// Apakah kartu [id] sedang disembunyikan. [dismissed] = id -> tanggal tutup
/// (yyyy-MM-dd), [todayKey] = tanggal hari ini dalam format yang sama.
bool insightHidden(Map<String, String> dismissed, String id, String todayKey) {
  final day = dismissed[id];
  if (day == null) return false;
  if (kInsightDismissOnce.any(id.startsWith)) return true;
  return day == todayKey;
}

/// Buang catatan tutup yang sudah lebih dari [days] hari supaya tidak menumpuk.
Map<String, String> pruneDismissedInsights(
    Map<String, String> dismissed, DateTime now,
    {int days = 62}) {
  final cut = DateTime(now.year, now.month, now.day - days);
  return {
    for (final e in dismissed.entries)
      if (DateTime.tryParse(e.value)?.isBefore(cut) != true) e.key: e.value
  };
}

/// Id kartu belanja tinggi: per kategori per bulan, jadi ditutup sekali per bulan.
String unusualInsightId(String cat, DateTime now) =>
    'unusual_${cat}_${now.year}_${now.month}';

enum InsightKind { capture, recap, balance, projection, rates, bill, subscription, unusual, goal, backup, installment }

/// Saldo di notifikasi bank/e-wallet berbeda dengan hitungan Infinity.
class BalanceMismatch {
  const BalanceMismatch(this.accountId, this.reported, this.app, this.at);
  final String accountId;
  final double reported;
  final double app;
  final DateTime at;
  double get diff => reported - app;
}

class Insight {
  const Insight({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    this.action,
    this.payload,
  });
  final String id;
  final InsightKind kind;
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String? action;
  final Object? payload;
}

/// Langganan yang terdeteksi dari transaksi yang berulang tiap bulan.
class SubSuggestion {
  const SubSuggestion({
    required this.title,
    required this.amount,
    required this.day,
    required this.accountId,
    this.categoryId,
    required this.months,
  });
  final String title;
  final double amount;
  final int day;
  final String accountId;
  final String? categoryId;
  final int months;
}

String _subKey(String title) =>
    title.toLowerCase().replaceAll(RegExp(r'[^a-z ]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

extension InsightStore on AppStore {
  /// Jadwal transaksi berulang yang belum tercatat, dari sekarang sampai [end].
  double upcomingRecurring(TxType type, DateTime now, DateTime end) {
    var sum = 0.0;
    for (final r in recurring) {
      if (!r.active || r.type != type) continue;
      for (var k = 0; k < 400; k++) {
        final d = occurrence(r.start, r.frequency, r.generated + k);
        if (!d.isBefore(end)) break;
        if (d.isAfter(now)) sum += toIDR(r.amount, currencyOf(r.accountId));
      }
    }
    return sum;
  }

  SafeSpend safeToSpend(DateTime now) {
    final today = dayOnly(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final todayRange = DateTimeRange(start: today, end: tomorrow);
    // Tagihan berulang yang tercatat hari ini sudah dicadangkan merata sebelum
    // jatuh tempo, jadi tidak dihitung lagi sebagai belanja hari ini (v7.5.1).
    // Tanpa ini "Sisa jatah hari ini" melompat turun saat tagihan diposting.
    var recurringToday = 0.0;
    for (final t in transactions) {
      if (t.type == TxType.expense &&
          !t.outside &&
          t.recurringId != null &&
          inRange(t.date, todayRange)) {
        recurringToday += amountIDR(t);
      }
    }
    final spentToday =
        sumIDR(TxType.expense, todayRange, outside: false) - recurringToday;
    final outsideToday = sumIDR(TxType.expense, todayRange, outside: true);
    final parts = <(String, double)>[];
    double base;
    DateTime end;
    var specialAmount = 0.0;
    var specialUsed = 0.0;
    final s = settings;
    final fromBudget = s.globalBudget > 0;
    var skipped = 0.0;
    if (fromBudget) {
      final r = s.budgetPeriod.range(now);
      end = r.end;
      final before = DateTimeRange(start: r.start, end: today);
      final hasBefore = r.start.isBefore(today);
      final special = math.min(s.specialBudget, s.globalBudget);
      parts.add((
        switch (s.budgetPeriod) {
          BudgetPeriod.weekly => 'Anggaran mingguan',
          BudgetPeriod.monthly => 'Anggaran bulanan',
          BudgetPeriod.yearly => 'Anggaran tahunan',
        },
        s.globalBudget
      ));
      if (special > 0) {
        // Amplop disisihkan dulu. Belanja "di luar jatah" memakai amplop; kalau
        // sudah melebihi amplop, kelebihannya mengurangi sisa seperti belanja biasa.
        final normalBefore =
            hasBefore ? sumIDR(TxType.expense, before, outside: false) : 0.0;
        final outsideBefore =
            hasBefore ? sumIDR(TxType.expense, before, outside: true) : 0.0;
        final held = math.max(special, outsideBefore);
        parts.add((outsideBefore > special ? 'Anggaran khusus (terpakai melebihi)' : 'Anggaran khusus disisihkan', -held));
        parts.add(('Sudah terpakai sebelum hari ini', -normalBefore));
        base = s.globalBudget - held - normalBefore;
        if (recurringToday > 0) {
          parts.add(('Tagihan berulang tercatat hari ini', -recurringToday));
          base -= recurringToday;
        }
        specialAmount = special;
        specialUsed = sumIDR(TxType.expense, r, outside: true);
      } else {
        final spentBefore = hasBefore ? sumIDR(TxType.expense, before) : 0.0;
        parts.add(('Sudah terpakai sebelum hari ini', -spentBefore));
        base = s.globalBudget - spentBefore;
        if (recurringToday > 0) {
          parts.add(('Tagihan berulang tercatat hari ini', -recurringToday));
          base -= recurringToday;
        }
      }
    } else {
      end = currentPeriod(now).end;
      var liquid = 0.0;
      for (final a in accounts) {
        if (a.type == AccountType.credit || a.type == AccountType.investment) {
          continue;
        }
        if (a.type == AccountType.savings || a.type == AccountType.emergency) {
          skipped += toIDR(balanceOf(a.id), a.currency);
          continue;
        }
        // Akun bertanda "jangan hitung": seluruh saldo, atau hanya nominal
        // yang disisihkan (sisanya ikut jadi saldo yang boleh dipakai).
        final bal = balanceOf(a.id);
        final held = a.heldOf(bal);
        skipped += toIDR(held, a.currency);
        liquid += toIDR(bal - held, a.currency);
      }
      // Belanja hari ini dikembalikan dulu supaya jatah hari ini tidak ikut
      // mengecil karena belanja hari ini sendiri.
      parts.add(('Saldo e-wallet, tunai & bank', liquid));
      if (spentToday + outsideToday > 0) {
        parts.add(('Belanja hari ini (dihitung terpisah)', spentToday + outsideToday));
      }
      base = liquid + spentToday + outsideToday;
      final inc = upcomingRecurring(TxType.income, now, end);
      if (inc > 0) {
        parts.add(('Pemasukan berulang sebelum akhir bulan', inc));
        base += inc;
      }
      var card = 0.0;
      for (final a in accounts.where((a) => a.type == AccountType.credit)) {
        final bal = balanceOf(a.id);
        if (bal < 0 && nextDueDate(a.dueDay, now).isBefore(end)) {
          card += toIDR(-bal, a.currency);
        }
      }
      if (card > 0) {
        parts.add(('Tagihan kartu kredit jatuh tempo', -card));
        base -= card;
      }
      var save = 0.0;
      for (final g in goalsOn) {
        save += goalPerMonth(g, now) ?? 0;
      }
      if (save > 0) {
        parts.add(('Setoran target tabungan bulan ini', -save));
        base -= save;
      }
    }
    final upExp = upcomingRecurring(TxType.expense, now, end);
    if (upExp > 0) {
      parts.add(('Tagihan & langganan berulang', -upExp));
      base -= upExp;
    }
    // Cicilan yang jatuh tempo sampai sehari setelah periode berakhir (mis.
    // tagihan tanggal 1 saat periode berakhir tanggal 31) dicadangkan dari sekarang.
    final dues = installmentsDueBefore(end.add(const Duration(days: 1)));
    var instSum = 0.0;
    for (final d in dues) {
      instSum += d.amount;
    }
    if (instSum > 0) {
      parts.add(('Cicilan jatuh tempo', -instSum));
      base -= instSum;
    }
    final daysLeft = math.max(1, end.difference(today).inDays);
    final perDay = math.max(0.0, base) / daysLeft;
    return SafeSpend(
      perDay: perDay,
      spentToday: spentToday,
      outsideToday: outsideToday,
      special: specialAmount,
      specialUsed: specialUsed,
      daysLeft: daysLeft,
      base: base,
      fromBudget: fromBudget,
      parts: parts,
      periodEnd: end,
      excluded: fromBudget ? 0 : skipped,
      installments: instSum,
      installmentsOn: dues.isEmpty ? null : dues.first.date,
    );
  }

  /// Jatah harian 0 karena anggaran periode sudah habis atau sudah dicadangkan
  /// (mode anggaran, belum ada belanja hari ini). Mengembalikan rasio
  /// pengeluaran periode terhadap anggaran (1,74 = 174%), atau null kalau
  /// jatah masih ada atau dihitung dari saldo. Dipakai untuk menjelaskan "Rp 0".
  double? budgetUsedWhenNoAllowance(SafeSpend s, DateTime now) {
    if (!s.fromBudget || s.perDay > 0 || settings.globalBudget <= 0) return null;
    final spent = sumIDR(TxType.expense, settings.budgetPeriod.range(now));
    return spent / settings.globalBudget;
  }

  /// Pengeluaran dengan catatan yang sama muncul >= 3 bulan berbeda dalam
  /// 4 bulan terakhir, nominal mirip (±15%), dan belum jadi transaksi berulang.
  List<SubSuggestion> detectSubscriptions(DateTime now) {
    final since = DateTime(now.year, now.month - 4, now.day);
    final groups = <String, List<Transaction>>{};
    for (final t in transactions) {
      if (t.type != TxType.expense || t.recurringId != null) continue;
      if (t.date.isBefore(since)) continue;
      final k = _subKey(t.title);
      if (k.length < 3) continue;
      groups.putIfAbsent(k, () => []).add(t);
    }
    final existing = recurring.map((r) => _subKey(r.title)).toSet();
    final dismissed = settings.dismissedSubs.toSet();
    final out = <SubSuggestion>[];
    groups.forEach((k, list) {
      if (existing.contains(k) || dismissed.contains(k)) return;
      final months = list.map((t) => t.date.year * 12 + t.date.month).toSet();
      if (months.length < 3) return;
      final amounts = list.map(amountIDR).toList()..sort();
      final median = amounts[amounts.length ~/ 2];
      if (median <= 0) return;
      if (amounts.any((a) => (a - median).abs() > median * 0.15)) return;
      list.sort((a, b) => b.date.compareTo(a.date));
      final last = list.first;
      out.add(SubSuggestion(
        title: last.title,
        amount: median,
        day: last.date.day,
        accountId: last.accountId,
        categoryId: last.categoryId,
        months: months.length,
      ));
    });
    out.sort((a, b) => b.amount.compareTo(a.amount));
    return out;
  }

  /// Jadikan langganan terdeteksi sebagai transaksi berulang bulanan.
  void acceptSubscription(SubSuggestion s, DateTime now) {
    var start = DateTime(now.year, now.month, s.day, 9);
    if (!start.isAfter(now)) start = DateTime(now.year, now.month + 1, s.day, 9);
    recurring.add(RecurringRule(
      id: newId(),
      title: s.title,
      amount: s.amount,
      type: TxType.expense,
      categoryId: s.categoryId,
      accountId: accountById(s.accountId) != null ? s.accountId : accounts.first.id,
      frequency: Frequency.monthly,
      start: start,
    ));
    _commit();
  }

  void dismissSubscription(String title) {
    settings.dismissedSubs = [...settings.dismissedSubs, _subKey(title)];
    _commit();
  }

  /// Saldo akun menurut Infinity pada waktu [at] (transaksi sampai 1 menit
  /// setelahnya ikut dihitung, karena notifikasi transaksi dan saldo bisa
  /// datang berselisih beberapa detik).
  double balanceAsOf(String accountId, DateTime at) {
    final acc = accountById(accountId);
    if (acc == null) return 0;
    final limit = at.add(const Duration(minutes: 1));
    var b = acc.initialBalance;
    for (final t in transactions) {
      if (t.date.isAfter(limit)) continue;
      switch (t.type) {
        case TxType.income:
          if (t.accountId == accountId) b += t.amount;
        case TxType.expense:
          if (t.accountId == accountId) b -= t.amount;
        case TxType.transfer:
          if (t.accountId == accountId) b -= t.amount;
          if (t.toAccountId == accountId) b += t.receivedAmount;
      }
    }
    return b;
  }

  /// Akun yang saldonya di notifikasi beda dengan di Infinity. Dilewati kalau
  /// masih ada notifikasi akun itu yang menunggu dicek (bisa jadi itu
  /// penyebabnya), atau saldo sudah diubah manual setelah notifikasi.
  List<BalanceMismatch> balanceMismatches() {
    final out = <BalanceMismatch>[];
    settings.reportedBalance.forEach((accId, v) {
      final acc = accountById(accId);
      if (acc == null) return;
      final parts = v.split('|');
      if (parts.length != 2) return;
      final reported = double.tryParse(parts[0]);
      final at = DateTime.tryParse(parts[1]);
      if (reported == null || at == null) return;
      final setAt = DateTime.tryParse(settings.balanceSetAt[accId] ?? '');
      if (setAt != null && setAt.isAfter(at)) return;
      final waiting = pendingCaptures.any((c) {
        if (c.time.isAfter(at.add(const Duration(minutes: 1)))) return false;
        final p = parseReceipt(c.fullText, this);
        final a = p.accountId ?? accountForPackage(c.pkg);
        return a == accId || (p.isTopUp && a == null);
      });
      if (waiting) return;
      final app = balanceAsOf(accId, at);
      if ((reported - app).abs() >= 1) {
        out.add(BalanceMismatch(accId, reported, app, at));
      }
    });
    return out;
  }

  /// Samakan saldo dengan notifikasi: transaksi penyesuaian pada waktu
  /// notifikasi, jadi transaksi sesudahnya tetap dihitung.
  void reconcileBalance(BalanceMismatch m) {
    final acc = accountById(m.accountId);
    if (acc == null || m.diff.abs() < 0.0005) return;
    final type = m.diff > 0 ? TxType.income : TxType.expense;
    transactions.add(Transaction(
      id: newId(),
      title: 'Penyesuaian saldo',
      amount: m.diff.abs(),
      type: type,
      categoryId: fallbackCategory(type),
      accountId: acc.id,
      date: m.at,
      note: 'Disamakan dengan saldo di notifikasi',
    ));
    settings.balanceSetAt = {
      ...settings.balanceSetAt,
      acc.id: m.at.toIso8601String(),
    };
    _commit();
  }

  void ignoreReportedBalance(String accountId) {
    settings.reportedBalance = {...settings.reportedBalance}..remove(accountId);
    _commit();
  }

  void dismissInsight(String id) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    settings.dismissedInsights = {
      ...pruneDismissedInsights(settings.dismissedInsights, DateTime.now()),
      id: today
    };
    _commit();
  }

  /// Ada pengeluaran rutin atau tagihan kartu yang jatuh tempo dalam
  /// [kBillSoonDays] hari (titik merah di tab Tagihan). Tetap menyala walau
  /// barisnya di Perlu perhatian sudah ditutup.
  bool billDueSoon(DateTime now) {
    final today = dayOnly(now);
    bool soon(DateTime d) {
      final days = dayOnly(d).difference(today).inDays;
      return days >= 0 && days <= kBillSoonDays;
    }

    return recurring.any((r) =>
            r.active && r.type == TxType.expense && soon(r.nextDate)) ||
        accounts.any((a) =>
            a.type == AccountType.credit &&
            balanceOf(a.id) < 0 &&
            soon(nextDueDate(a.dueDay, now)));
  }

  /// Kategori induk yang 7 hari terakhir > 2x rata-rata mingguan 8 minggu
  /// sebelumnya (dan selisihnya minimal Rp50.000).
  List<(String, double, double)> unusualSpending(DateTime now) {
    final end = DateTime(now.year, now.month, now.day + 1);
    final weekStart = end.subtract(const Duration(days: 7));
    final histStart = weekStart.subtract(const Duration(days: 56));
    final week = <String, double>{}, hist = <String, double>{};
    for (final t in transactions) {
      if (t.type != TxType.expense) continue;
      if (t.recurringId != null) continue;
      for (final (cid, v) in categoryParts(t)) {
        if (cid == null) continue;
        final top = topCategoryId(cid);
        if (!t.date.isBefore(weekStart) && t.date.isBefore(end)) {
          week[top] = (week[top] ?? 0) + v;
        } else if (!t.date.isBefore(histStart) && t.date.isBefore(weekStart)) {
          hist[top] = (hist[top] ?? 0) + v;
        }
      }
    }
    final out = <(String, double, double)>[];
    week.forEach((cat, w) {
      final avg = (hist[cat] ?? 0) / 8;
      if (avg > 0 && w > avg * 2 && w - avg >= 50000) out.add((cat, w, avg));
    });
    out.sort((a, b) => (b.$2 - b.$3).compareTo(a.$2 - a.$3));
    return out;
  }

  List<Insight> insights(DateTime now) {
    final out = <Insight>[];
    final today = dayOnly(now);
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    bool hidden(String id) =>
        insightHidden(settings.dismissedInsights, id, todayKey);
    final df = dfmt('d MMM');
    final tf = dfmt('d MMM HH:mm');

    // Penyimpanan gagal: paling penting, tampil paling atas.
    if (!lastSaveOk) {
      out.add(Insight(
        id: 'save_fail',
        kind: InsightKind.backup,
        title: 'Perubahan terakhir gagal disimpan',
        body: 'Jangan tutup aplikasi dulu. Buat backup sekarang, lalu cek Laporan error.',
        icon: Icons.error_rounded,
        color: C.redDark,
        action: 'Backup',
      ));
    }
    // Antrean "Perlu dicek" hampir penuh.
    if (pendingCaptures.length >= kMaxPendingCaptures - 60 && !hidden('pend_full')) {
      out.add(Insight(
        id: 'pend_full',
        kind: InsightKind.capture,
        title: tr('{0} notifikasi menunggu dicek', [pendingCaptures.length]),
        body: tr('Batasnya {0}. Kalau lewat, yang paling lama terbuang. Cek atau abaikan sebagian.', [kMaxPendingCaptures]),
        icon: Icons.inbox_rounded,
        color: C.amberDark,
        action: 'Cek',
      ));
    }
    // Backup di HP dan salinan di luar HP: kartu khusus di Beranda (BackupHealthCard).
    for (final m in balanceMismatches()) {
      final acc = accountById(m.accountId)!;
      out.add(Insight(
        id: 'bal_${m.accountId}',
        kind: InsightKind.balance,
        title: tr('Saldo {0} beda {1}', [acc.name, money(m.diff.abs(), acc.currency)]),
        body: tr(
            'Menurut notifikasi ({0}) {1}, di Kept {2}. Ada transaksi yang belum dicatat?',
            [
              tf.format(m.at),
              money(m.reported, acc.currency),
              money(m.app, acc.currency)
            ]),
        icon: Icons.account_balance_wallet_rounded,
        color: C.amberDark,
        action: 'Samakan',
        payload: m,
      ));
    }
    // Awal bulan: rekap bulan lalu sudah siap.
    final curStart = currentPeriod(now).start;
    if (dayOnly(now).difference(curStart).inDays < 7) {
      final cur = periodLabelOf(now);
      final last = DateTime(cur.year, cur.month - 1);
      final id = 'recap_${last.year}_${last.month}';
      if (!hidden(id) &&
          transactions.any((t) =>
              t.type != TxType.transfer && inRange(t.date, periodRange(last)))) {
        final rc = monthRecap(last, now);
        final tier = rc.tier;
        final fixes = rc.advice.where((a) => !a.isPraise).length;
        out.add(Insight(
          id: id,
          kind: InsightKind.recap,
          title:
              tr('Rekap {0} siap {1}', [dfmt('MMMM').format(last), tier?.emoji ?? '📋']),
          body:
              tr('{0}{1} hal yang bisa diperbaiki bulan ini.', [tier == null ? '' : '${tr(tier.label)}. ', fixes]),
          icon: Icons.fact_check_rounded,
          color: C.accentDark,
          action: 'Lihat',
          payload: last,
        ));
      }
    }
    for (final a in accounts) {
      if (a.type == AccountType.credit || a.id == kTalanganId) continue;
      final items = upcomingForAccount(a.id, now);
      if (items.isEmpty) continue;
      final proj = projectedMonthEnd(a.id, now);
      if (proj >= 0) continue;
      final id = 'proj_${a.id}_${now.month}';
      if (hidden(id)) continue;
      out.add(Insight(
        id: id,
        kind: InsightKind.projection,
        title: tr('Saldo {0} bisa minus', [a.name]),
        body: tr('Perkiraan akhir bulan {0} setelah {1} tagihan/transfer berulang. Isi saldonya dulu.', [money(proj, a.currency), items.length]),
        icon: Icons.warning_amber_rounded,
        color: C.redDark,
        action: 'Lihat',
        payload: a,
      ));
    }
    final stale = staleRatesDays(now);
    if (stale != null && !hidden('rates')) {
      out.add(Insight(
        id: 'rates',
        kind: InsightKind.rates,
        title: 'Kurs mata uang sudah lama',
        body: stale < 0
            ? 'Kurs belum pernah diperbarui, jadi total saldo akun asing bisa meleset.'
            : tr('Terakhir diperbarui {0} hari lalu. Cek kurs terbaru supaya total saldo akurat.', [stale]),
        icon: Icons.currency_exchange_rounded,
        color: C.amberDark,
        action: 'Perbarui',
      ));
    }
    for (final r in recurring) {
      if (!r.active || r.type != TxType.expense) continue;
      final next = r.nextDate;
      final days = dayOnly(next).difference(today).inDays;
      if (days < 0 || days > kBillSoonDays) continue;
      final id = 'bill_${r.id}_${next.millisecondsSinceEpoch}';
      if (hidden(id)) continue;
      out.add(Insight(
        id: id,
        kind: InsightKind.bill,
        title: '${r.title} ${money(r.amount, currencyOf(r.accountId))}',
        // "Tercatat otomatis" supaya tidak dicatat dua kali.
        body: days == 0
            ? 'Tercatat otomatis hari ini.'
            : tr('Tercatat otomatis {0} hari lagi ({1}).',
                [days, df.format(next)]),
        icon: Icons.event_repeat_rounded,
        color: C.blueDark,
        action: 'Lihat',
      ));
    }
    // Cicilan 0% yang jatuh tempo dalam 3 hari (atau sudah lewat), per tanggal.
    final instByDate = <DateTime, List<InstallmentDue>>{};
    for (final d in nextInstallmentDues()) {
      if (d.date.difference(today).inDays > 3) continue;
      instByDate.putIfAbsent(d.date, () => []).add(d);
    }
    for (final e in instByDate.entries) {
      final id = 'inst_${e.key.millisecondsSinceEpoch}';
      if (hidden(id)) continue;
      final days = e.key.difference(today).inDays;
      final sum = e.value.fold(0.0, (v, d) => v + d.amount);
      final dateText = df.format(e.key);
      out.add(Insight(
        id: id,
        kind: InsightKind.installment,
        title: days < 0
            ? tr('Cicilan lewat jatuh tempo')
            : days == 0
                ? tr('Cicilan jatuh tempo hari ini')
                : tr('Cicilan jatuh tempo {0}', [dateText]),
        body: tr('{0} cicilan, {1}. Pastikan saldo cukup.', [e.value.length, money(sum)]),
        icon: Icons.schedule_rounded,
        color: days < 0 ? C.redDark : C.amberDark,
        action: 'Lihat',
      ));
    }
    for (final a in accounts.where((a) => a.type == AccountType.credit)) {
      final bal = balanceOf(a.id);
      if (bal >= 0) continue;
      final due = nextDueDate(a.dueDay, now);
      final days = due.difference(today).inDays;
      if (days > kBillSoonDays) continue;
      final id = 'cc_${a.id}_${due.millisecondsSinceEpoch}';
      if (hidden(id)) continue;
      out.add(Insight(
        id: id,
        kind: InsightKind.bill,
        title: tr('Tagihan {0} {1}', [a.name, money(-bal, a.currency)]),
        body: days == 0
            ? 'Jatuh tempo hari ini.'
            : tr('Jatuh tempo {0} hari lagi.', [days]),
        icon: Icons.credit_card_rounded,
        color: C.redDark,
        action: 'Bayar',
        payload: a,
      ));
    }
    for (final (cat, w, avg) in unusualSpending(now).take(2)) {
      final id = unusualInsightId(cat, now);
      if (hidden(id)) continue;
      final name = categoryById(cat)?.name ?? 'Pengeluaran';
      out.add(Insight(
        id: id,
        kind: InsightKind.unusual,
        title: tr('{0} lagi tinggi', [shortCategoryName(name)]),
        body: tr('7 hari terakhir {0}, biasanya ±{1} per minggu ({2}×).', [money(w), money(avg), dec1(w / avg)]),
        icon: Icons.trending_up_rounded,
        color: C.redDark,
        action: 'Lihat',
        payload: cat,
      ));
    }
    for (final s in detectSubscriptions(now).take(2)) {
      out.add(Insight(
        id: 'sub_${_subKey(s.title)}',
        kind: InsightKind.subscription,
        title: tr('Langganan? {0}', [s.title]),
        body: tr('±{0} muncul {1} bulan berturut. Jadikan transaksi berulang tiap tgl {2}?', [money(s.amount), s.months, s.day]),
        icon: Icons.autorenew_rounded,
        color: C.accentDark,
        action: 'Jadikan berulang',
        payload: s,
      ));
    }
    for (final g in goalsOn) {
      final d = g.deadline;
      if (d == null || goalProgress(g) >= g.target) continue;
      final days = dayOnly(d).difference(today).inDays;
      if (days > 30) continue;
      final id = 'goal_${g.id}';
      if (hidden(id)) continue;
      out.add(Insight(
        id: id,
        kind: InsightKind.goal,
        title: tr('Target "{0}" tinggal {1} hari', [g.name, days]),
        body: tr('Kurang {0}.', [money(g.target - goalProgress(g))]),
        icon: Icons.savings_rounded,
        color: Color(g.color),
        action: 'Lihat',
      ));
    }
    return out;
  }
}

/// Kartu utama Beranda: angka yang paling sering dibutuhkan saat app dibuka.
class SafeSpendCard extends StatelessWidget {
  const SafeSpendCard({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final s = store.safeToSpend(DateTime.now());
    final hide = store.settings.hideBalance;
    final left = s.leftToday;
    final over = left < 0;
    final color = over ? C.redDark : (s.usedRatio > 0.8 ? C.amberDark : C.income);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => showSheet<void>(context, SafeSpendSheet(store: store)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: CircularProgressIndicator(
                      value: s.usedRatio,
                      strokeWidth: 6,
                      strokeCap: StrokeCap.round,
                      backgroundColor: color.withValues(alpha: 0.15),
                      color: color,
                    ),
                  ),
                  Icon(over ? Icons.warning_amber_rounded : Icons.wallet_rounded,
                      color: color, size: 24),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(over ? 'Lewat jatah hari ini' : 'Sisa jatah hari ini',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: C.muted)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                        hide ? 'Rp ••••••' : money(over ? -left : left),
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: over ? C.redDark : C.carbon)),
                  ),
                  Text(
                      hide
                          ? 'Ketuk untuk rincian'
                          : tr('Jatah {0}/hari · {1} hari lagi{2}', [money(s.perDay), s.daysLeft, s.spentToday > 0 ? tr(' · keluar hari ini {0}', [money(s.spentToday)]) : '']) +
                              (s.installments > 0
                                  ? '\n${tr('Sudah dikurangi cicilan {0} ({1})', [money(s.installments), dfmt('d MMM').format(s.installmentsOn!)])}'
                                  : ''),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: C.muted),
          ],
        ),
      ),
    );
  }
}

class SafeSpendSheet extends StatelessWidget {
  const SafeSpendSheet({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final s = store.safeToSpend(DateTime.now());
    final df = dfmt('d MMM');
    Widget line(String label, double v, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 13.5,
                          color: bold ? C.carbon : C.muted,
                          fontWeight: bold ? FontWeight.w600 : FontWeight.w400))),
              Text('${v < 0 ? '−' : ''}${money(v.abs())}',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                      color: v < 0 ? C.redDark : C.carbon)),
            ],
          ),
        );
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Dari mana angka ini?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: tr('Tutup'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(
              s.fromBudget
                  ? tr('Dihitung dari anggaranmu sampai {0}.', [df.format(s.periodEnd.subtract(const Duration(days: 1)))])
                  : 'Dihitung dari saldo e-wallet, tunai & bank sampai akhir bulan. Atur anggaran bulanan supaya angkanya lebih pas dengan rencanamu.',
              style: TextStyle(fontSize: 12.5, color: C.muted)),
          const SizedBox(height: 10),
          for (final (label, v) in s.parts) line(label, v),
          if (s.excluded != 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                  tr('Tidak dihitung: {0} di akun yang ditandai "jangan hitung" (tabungan/dana darurat).', [money(s.excluded)]),
                  style: TextStyle(fontSize: 12, color: C.muted)),
            ),
          Divider(color: C.line),
          line('Boleh dipakai sampai akhir periode', s.base, bold: true),
          line(tr('Dibagi {0} hari (termasuk hari ini)', [s.daysLeft]), s.perDay, bold: true),
          line('Sudah keluar hari ini', -s.spentToday),
          if (s.outsideToday > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                  s.special > 0
                      ? tr('Belanja khusus hari ini {0} memakai anggaran khusus dan tidak dihitung ke jatah hari ini.', [money(s.outsideToday)])
                      : tr('Belanja khusus hari ini {0} tidak dihitung ke jatah hari ini. Jatah besok menyesuaikan.', [money(s.outsideToday)]),
                  style: TextStyle(fontSize: 12, color: C.muted)),
            ),
          Divider(color: C.line),
          line(s.leftToday < 0 ? 'Lewat jatah hari ini' : 'Sisa jatah hari ini', s.leftToday, bold: true),
          const SizedBox(height: 10),
          Text(runOutSentence(store, s, DateTime.now()),
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w600, color: C.carbon)),
          const SizedBox(height: 6),
          Text(
              'Kalau hari ini hemat, jatah besok naik. Kalau boros, jatah hari-hari berikutnya otomatis mengecil.',
              style: TextStyle(fontSize: 12, color: C.muted)),
          if (!s.fromBudget) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => BudgetPage(store: store)));
              },
              icon: const Icon(Icons.track_changes_rounded),
              label: const Text('Atur anggaran bulanan'),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20))),
            ),
          ],
        ],
      ),
    );
  }
}

/// Deretan kartu "Perlu perhatian" di Beranda (geser ke samping).
/// Insight yang mendesak/harian (tampil di Beranda).
const Set<InsightKind> kHomeInsights = {
  InsightKind.backup,
  InsightKind.installment,
  InsightKind.capture,
  InsightKind.balance,
  InsightKind.bill,
  InsightKind.recap,
  InsightKind.rates,
  InsightKind.unusual,
};

/// Insight soal rencana (tampil di tab Rencana). Tagihan tidak ikut sejak
/// v7.10.0: sudah ada di tab Tagihan di sebelahnya dan di Beranda.
const Set<InsightKind> kPlanInsights = {
  InsightKind.subscription,
  InsightKind.projection,
  InsightKind.goal,
  InsightKind.installment,
};

/// Tagihan yang jatuh tempo dalam sekian hari dianggap mendesak: masuk Perlu
/// perhatian dan memberi titik merah di tab Tagihan.
const int kBillSoonDays = 3;

/// Form transfer yang sudah terisi kartu dan tagihannya.
void payCardBill(BuildContext context, AppStore store, Account card) {
  final bal = store.balanceOf(card.id);
  openTxForm(context, store,
      type: TxType.transfer,
      toAccountId: card.id,
      amount: bal < 0 ? -bal : 0);
}

class InsightStrip extends StatelessWidget {
  const InsightStrip({
    super.key,
    required this.store,
    this.kinds,
    this.title = 'Perlu perhatian',
  });
  final AppStore store;

  /// Jenis insight yang ditampilkan (null = semua).
  final Set<InsightKind>? kinds;
  final String title;

  void _act(BuildContext context, Insight i) {
    switch (i.kind) {
      case InsightKind.capture:
        _pushPage(context, CaptureQueuePage(store: store));
      case InsightKind.recap:
        final m = i.payload;
        if (m is DateTime) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => MonthStoryPage(store: store, month: m)));
        }
      case InsightKind.projection:
        final a = i.payload;
        if (a is Account) openAccountHistory(context, store, a);
      case InsightKind.rates:
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CurrencyPage(store: store)));
      case InsightKind.balance:
        final m = i.payload;
        if (m is BalanceMismatch) _confirmReconcile(context, m);
      case InsightKind.subscription:
        final s = i.payload;
        if (s is SubSuggestion) {
          store.acceptSubscription(s, DateTime.now());
          snack(context, tr('{0} dijadikan transaksi berulang ✅', [s.title]));
        }
      case InsightKind.goal:
        Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => GoalsPage(store: store)));
      case InsightKind.backup:
        Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => BackupPage(store: store)));
      case InsightKind.installment:
        Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => InstallmentsPage(store: store)));
      case InsightKind.bill:
        final a = i.payload;
        if (a is Account) {
          payCardBill(context, store, a);
        } else {
          _pushPage(context, RecurringPage(store: store));
        }
      case InsightKind.unusual:
        final top = i.payload;
        if (top is String) openCategoryTx(context, store, top);
    }
  }

  Future<void> _confirmReconcile(BuildContext context, BalanceMismatch m) async {
    final acc = store.accountById(m.accountId);
    if (acc == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Samakan saldo {0}?', [acc.name])),
        content: Text(
            tr('Kept akan mencatat penyesuaian {0} pada waktu notifikasi, supaya saldo saat itu jadi {1}. Kalau selisihnya karena transaksi yang lupa dicatat, lebih baik catat transaksinya saja.', [
              '${m.diff > 0 ? '+' : '-'}${money(m.diff.abs(), acc.currency)}',
              money(m.reported, acc.currency)
            ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Samakan')),
        ],
      ),
    );
    if (ok == true) {
      store.reconcileBalance(m);
      if (context.mounted) snack(context, tr('Saldo {0} sudah disamakan', [acc.name]));
    }
  }

  void _dismiss(Insight i) {
    final s = i.payload;
    final m = i.payload;
    if (i.kind == InsightKind.balance && m is BalanceMismatch) {
      store.ignoreReportedBalance(m.accountId);
      return;
    }
    if (i.kind == InsightKind.subscription && s is SubSuggestion) {
      store.dismissSubscription(s.title);
    } else {
      store.dismissInsight(i.id);
    }
  }

  /// Satu baris daftar (v7.0.0): ikon, judul, keterangan, tombol aksi dan tutup.
  Widget _row(BuildContext context, Insight i, {required bool last}) {
    return InkWell(
      onTap: i.action != null ? () => _act(context, i) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: C.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: i.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(i.icon, color: i.color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: C.carbon)),
                  Text(i.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, color: C.muted, height: 1.25)),
                ],
              ),
            ),
            if (i.action != null)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(i.action!,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: i.color)),
              ),
            // v7.7.0: area sentuh 40×48 (dulu 34), ikonnya tetap kecil.
            if (i.kind != InsightKind.capture)
              // container: tanpa ini pembaca layar menggabungkan "Tutup" ke
              // barisnya, dan mengetuk baris itu malah menutup kartunya.
              Semantics(
                container: true,
                button: true,
                label: tr('Tutup'),
                child: InkWell(
                  onTap: () => _dismiss(i),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 40,
                    height: 48,
                    child: Icon(Icons.close_rounded, size: 18, color: C.muted),
                  ),
                ),
              )
            else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = kinds;
    final list = store
        .insights(DateTime.now())
        .where((i) => k == null || k.contains(i.kind))
        .toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${tr(title)} (${list.length})',
                  style: kSectionStyle),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TapLayer(
            child: Column(
              children: [
                for (var n = 0; n < list.length; n++)
                  _row(context, list[n], last: n == list.length - 1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
