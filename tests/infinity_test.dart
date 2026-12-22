// Tes otomatis untuk logika uang Kept (dulu Infinity). Dijalankan CI sebelum build APK.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io' show Directory, File, zlib;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart'
    show
        AlertDialog,
        AppLifecycleState,
        BuildContext,
        Builder,
        Color,
        Column,
        DateTimeRange,
        Dismissible,
        Center,
        Divider,
        FilledButton,
        FittedBox,
        Icons,
        ListView,
        MaterialApp,
        MaterialPageRoute,
        Navigator,
        Offset,
        Rect,
        Scaffold,
        SingleChildScrollView,
        Size,
        SizedBox,
        StatefulBuilder,
        TextButton,
        TextField,
        TimeOfDay,
        Widget,
        showDialog;
import 'package:flutter/material.dart' as m show Text;
import 'package:flutter/services.dart'
    show MethodCall, MethodChannel, SystemChannels, TextInputAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:infinity/main.dart';

Account acc(String id, {double initial = 0, AccountType type = AccountType.bank, String currency = 'IDR'}) =>
    Account(id: id, name: id.toUpperCase(), type: type, initialBalance: initial, color: 0xFF000000, currency: currency);

Transaction tx(String id, TxType type, double amount, String from,
        {String? to, double? toAmount, String? cat, String title = 'x', DateTime? date}) =>
    Transaction(
        id: id,
        title: title,
        amount: amount,
        type: type,
        accountId: from,
        toAccountId: to,
        toAmount: toAmount,
        categoryId: cat,
        date: date ?? DateTime(2026, 10, 1, 12));

AppStore storeWith(List<Account> accounts, [List<Transaction> txs = const []]) {
  final s = AppStore();
  s.accounts = [...accounts];
  s.transactions = [...txs];
  return s;
}

/// Layar setinggi HP: form Catat tidak muat di 800x600 bawaan tes.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

AppStore toko(List<Account> accounts, [List<Transaction> txs = const []]) {
  final s = storeWith(accounts, txs);
  s.categories = [
    TxCategory(id: 'makan', name: 'Makan dan Minum 🍲', type: TxType.expense, icon: 'food', color: 0xFFFB8C00),
    TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'salary', color: 0xFFFFA000),
  ];
  return s;
}

/// Layar dengan satu tombol "mulai" yang menjalankan [onTap], lalu mengetuknya.
Future<void> open(WidgetTester tester, AppStore s, void Function(BuildContext) onTap) async {
  phone(tester);
  await tester.pumpWidget(MaterialApp(
      home: Builder(
          builder: (ctx) => Scaffold(
              body: TextButton(
                  onPressed: () => onTap(ctx),
                  child: const m.Text('mulai'))))));
  await tester.tap(find.text('mulai'));
  await tester.pumpAndSettle();
}

Future<void> ketik(WidgetTester tester, List<String> keys) async {
  for (final k in keys) {
    await tester.tap(find.text(k).last);
    await tester.pump();
  }
}

void main() {
  setUpAll(() async {
    // Sama seperti main() app: format tanggal Indonesia.
    await initializeDateFormatting('id_ID', null);
  });

  group('Saldo', () {
    test('pemasukan, pengeluaran, transfer', () {
      final s = storeWith([acc('a', initial: 100000), acc('b')], [
        tx('1', TxType.income, 50000, 'a'),
        tx('2', TxType.expense, 30000, 'a'),
        tx('3', TxType.transfer, 20000, 'a', to: 'b'),
      ]);
      expect(s.balanceOf('a'), 100000);
      expect(s.balanceOf('b'), 20000);
    });

    test('transfer beda mata uang memakai jumlah diterima', () {
      final s = storeWith([acc('idr', initial: 1000000), acc('usd', currency: 'USD')], [
        tx('1', TxType.transfer, 163000, 'idr', to: 'usd', toAmount: 10),
      ]);
      expect(s.balanceOf('idr'), 837000);
      expect(s.balanceOf('usd'), 10);
    });

    test('excludeTxId mengabaikan transaksi yang sedang diedit', () {
      final s = storeWith([acc('a', initial: 100)], [tx('1', TxType.expense, 40, 'a')]);
      expect(s.balanceOf('a', excludeTxId: '1'), 100);
    });

    test('penyesuaian saldo dicatat sebagai transaksi', () {
      final s = storeWith([acc('a', initial: 100000)]);
      s.addBalanceAdjustment(s.accounts.first, -25000);
      expect(s.balanceOf('a'), 75000);
      expect(s.transactions.single.type, TxType.expense);
      s.addBalanceAdjustment(s.accounts.first, 5000);
      expect(s.balanceOf('a'), 80000);
    });
  });

  group('Akun', () {
    test('urutkan akun (aturan ReorderableListView)', () {
      final s = storeWith([acc('a'), acc('b'), acc('c')]);
      s.moveAccount(0, 3); // a ke paling bawah
      expect(s.accounts.map((a) => a.id), ['b', 'c', 'a']);
      s.moveAccount(2, 0);
      expect(s.accounts.map((a) => a.id), ['a', 'b', 'c']);
    });

    test('hapus akun ikut menghapus transaksinya', () {
      final s = storeWith([acc('a', initial: 10), acc('b')], [
        tx('1', TxType.expense, 1, 'a'),
        tx('2', TxType.transfer, 1, 'b', to: 'a'),
        tx('3', TxType.expense, 1, 'b'),
      ]);
      expect(s.deleteAccountWithData('a'), isNull);
      expect(s.transactions.map((t) => t.id), ['3']);
    });

    test('akun utama dipakai sebagai bawaan', () {
      final s = storeWith([acc('a'), acc('b')]);
      expect(s.defaultAccountId, 'a');
      s.settings.defaultAccountId = 'b';
      expect(s.defaultAccountId, 'b');
      s.settings.defaultAccountId = 'hilang';
      expect(s.defaultAccountId, 'a');
    });
  });

  group('Catat otomatis', () {
    AppStore setup() {
      final s = storeWith([acc('bca', initial: 1000000)]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'auto';
      return s;
    }

    Map<String, dynamic> notif(DateTime at) => {
          'pkg': 'com.bca.mybca.omni.android',
          'title': 'myBCA',
          'text': 'Transfer berhasil sebesar Rp 50.000,00',
          'time': at.millisecondsSinceEpoch,
        };

    test('notifikasi baru langsung dicatat', () {
      final s = setup();
      expect(s.ingestCaptured([notif(DateTime.now())]), 1);
      expect(s.balanceOf('bca'), 950000);
    });

    test('notifikasi sebelum saldo diubah manual tidak mengubah saldo', () {
      final s = setup();
      final at = DateTime.now().subtract(const Duration(minutes: 5));
      s.settings.balanceSetAt['bca'] = DateTime.now().toIso8601String();
      expect(s.ingestCaptured([notif(at)]), 0);
      expect(s.balanceOf('bca'), 1000000);
      expect(s.pendingCaptures, hasLength(1));
    });

    group('abaikan app (v6.7.0)', () {
      const other = 'com.anthropic.claude';
      Map<String, dynamic> otherNotif(DateTime at, String text) => {
            'pkg': other,
            'title': 'Claude',
            'text': text,
            'time': at.millisecondsSinceEpoch,
          };

      test('app tak dikenal masuk antrean, setelah diabaikan antrean dibersihkan dan tidak masuk lagi', () {
        final s = setup();
        final t0 = DateTime.now();
        s.ingestCaptured([otherNotif(t0, 'Total pembayaran Rp 50.000,00')]);
        expect(s.pendingCaptures.where((c) => c.pkg == other), hasLength(1));
        s.ingestCaptured([notif(t0)]);
        final bankTx = s.transactions.length;

        expect(s.canIgnoreCaptureApp(other), true);
        s.ignoreCaptureApp(other);
        expect(s.settings.ignoredCapturePkgs, [other]);
        expect(s.pendingCaptures.where((c) => c.pkg == other), isEmpty);

        // Notifikasi baru dari app itu (isi berbeda supaya tidak dianggap dobel) tidak masuk.
        s.ingestCaptured([
          otherNotif(t0.add(const Duration(minutes: 10)), 'Struk Rp 75.000,00 selesai')
        ]);
        expect(s.pendingCaptures.where((c) => c.pkg == other), isEmpty);
        expect(s.transactions.length, bankTx);
        // Log mencatat alasannya.
        expect(s.captureLog.any((e) => e.code == 'ignoredapp'), true);
      });

      test('app bank/e-wallet yang dikenal tidak bisa diabaikan dari kartu', () {
        final s = setup();
        const bca = 'com.bca.mybca.omni.android';
        expect(s.canIgnoreCaptureApp(bca), false);
        s.ignoreCaptureApp(bca);
        expect(s.settings.ignoredCapturePkgs, isEmpty);
        expect(s.ingestCaptured([notif(DateTime.now())]), 1);
      });

      test('Tangkap lagi mengembalikan, dan pengaturan tersimpan di JSON', () {
        final s = setup();
        s.ignoreCaptureApp(other);
        final back = AppSettings.fromJson(s.settings.toJson());
        expect(back.ignoredCapturePkgs, [other]);

        s.allowCaptureApp(other);
        expect(s.settings.ignoredCapturePkgs, isEmpty);
        s.ingestCaptured([otherNotif(DateTime.now(), 'Total pembayaran Rp 90.000,00')]);
        expect(s.pendingCaptures.where((c) => c.pkg == other), hasLength(1));
      });

      test('data lama tanpa field ini tetap terbaca, dan field tidak ditulis saat kosong', () {
        expect(AppSettings.fromJson(<String, dynamic>{}).ignoredCapturePkgs, isEmpty);
        expect(AppSettings().toJson().containsKey('ignoredCapturePkgs'), false);
      });
    });
  });

  group('v4.3 tombol notifikasi', () {
    const gopayTopUp =
        'Kamu berhasil isi saldo GO-PAY sebesar Rp250.000. Saldomu sekarang: Rp612.500.';
    AppStore setup() {
      final s = storeWith([
        acc('bca', initial: 1000000),
        acc('gopay', initial: 100000, type: AccountType.ewallet),
      ]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'ask';
      return s;
    }

    Map<String, dynamic> item(String decision,
            {DateTime? at,
            String pkg = 'com.bca.mybca.omni.android',
            String text = 'Transfer berhasil sebesar Rp 50.000,00',
            String qid = 'q1'}) =>
        {
          'pkg': pkg,
          'title': 'myBCA',
          'text': text,
          'time': (at ?? DateTime(2026, 10, 12, 9, 0)).millisecondsSinceEpoch,
          'qid': qid,
          'decision': decision,
        };

    test('Keluar mencatat pengeluaran', () {
      final s = setup();
      expect(s.applyCaptureDecisions([item('expense')]), (1, 0));
      final t = s.transactions.single;
      expect(t.type, TxType.expense);
      expect(t.accountId, 'bca');
      expect(t.amount, 50000);
      expect(t.note, startsWith('Dari notifikasi'));
      expect(s.balanceOf('bca'), 950000);
    });

    test('Masuk mencatat pemasukan walau teksnya tidak jelas', () {
      final s = setup();
      expect(s.applyCaptureDecisions([item('income')]), (1, 0));
      expect(s.transactions.single.type, TxType.income);
      expect(s.balanceOf('bca'), 1050000);
    });

    test('Abaikan tidak mencatat, dan tidak diproses dua kali', () {
      final s = setup();
      expect(s.applyCaptureDecisions([item('ignore')]), (0, 1));
      expect(s.transactions, isEmpty);
      // Notifikasi yang sama terkirim lagi, lalu user menekan Keluar.
      expect(s.applyCaptureDecisions([item('expense', qid: 'q2')]), (0, 0));
      expect(s.transactions, isEmpty);
    });

    test('pilihan yang sama dua kali hanya dicatat sekali', () {
      final s = setup();
      s.applyCaptureDecisions([item('expense'), item('expense', qid: 'q2')]);
      expect(s.transactions, hasLength(1));
    });

    test('pilihan menggantikan item di "Dari Notifikasi"', () {
      final s = setup();
      final at = DateTime(2026, 10, 12, 9, 0);
      s.ingestCaptured([
        {
          'pkg': 'com.bca.mybca.omni.android',
          'title': 'myBCA',
          'text': 'Transfer berhasil sebesar Rp 50.000,00',
          'time': at.millisecondsSinceEpoch,
        }
      ]);
      expect(s.pendingCaptures, hasLength(1));
      expect(s.applyCaptureDecisions([item('expense', at: at)]), (1, 0));
      expect(s.pendingCaptures, isEmpty);
      expect(s.transactions, hasLength(1));
    });

    test('akun yang tidak dikenal memakai akun utama', () {
      final s = setup();
      s.applyCaptureDecisions([
        item('expense', pkg: 'id.co.bankbaru', text: 'Pembayaran Rp 20.000 berhasil')
      ]);
      expect(s.transactions.single.accountId, s.defaultAccountId);
    });

    test('isi saldo e-wallet tetap menunggu dicek, bukan jadi pengeluaran', () {
      final s = setup();
      expect(
          s.applyCaptureDecisions(
              [item('expense', pkg: 'com.gojek.gopay', text: gopayTopUp)]),
          (0, 0));
      expect(s.transactions, isEmpty);
      expect(s.pendingCaptures, hasLength(1));
    });

    test('keputusan tak dikenal atau tanpa nominal dilewati', () {
      final s = setup();
      expect(
          s.applyCaptureDecisions([
            item('lainnya'),
            item('expense', text: 'Halo tanpa nominal', qid: 'q3'),
          ]),
          (0, 0));
      expect(s.transactions, isEmpty);
    });

    test('pengaturan native: nyala hanya kalau mode bukan mati dan saklar aktif', () {
      final s = setup();
      Map<String, dynamic> cfg() => jsonDecode(s.captureConfigJson());
      expect(cfg()['on'], true);
      s.settings.captureButtons = false;
      expect(cfg()['on'], false);
      s.settings.captureButtons = true;
      s.settings.captureMode = 'off';
      expect(cfg()['on'], false);
      s.settings.captureMode = 'auto';
      expect(cfg()['on'], true);
      expect((cfg()['pkgs'] as List), contains('seabank'));
      expect((cfg()['promo'] as List), contains('voucher'));
      expect(cfg()['out'], 'Keluar');
    });

    test('saklar tersimpan di pengaturan', () {
      final a = AppSettings()..captureButtons = false;
      expect(AppSettings.fromJson(a.toJson()).captureButtons, false);
      expect(AppSettings.fromJson(<String, dynamic>{}).captureButtons, true);
      // v5.11: Ritme di Beranda, nyala bawaan. (Maskot dihapus di v7.2.0.)
      final b = AppSettings()..homeRitme = false;
      final b2 = AppSettings.fromJson(b.toJson());
      expect(b2.homeRitme, false);
      final d = AppSettings.fromJson(<String, dynamic>{});
      expect(d.homeRitme, true);
    });
  });

  group('v4.4 pilih banyak', () {
    AppStore setup() {
      final s = storeWith([
        acc('a', initial: 1000000),
        acc('b', initial: 500000),
        acc('usd', initial: 100, currency: 'USD'),
      ], [
        tx('e1', TxType.expense, 10000, 'a', cat: 'makan'),
        tx('e2', TxType.expense, 20000, 'a', cat: 'makan'),
        tx('i1', TxType.income, 300000, 'a', cat: 'gaji'),
        tx('t1', TxType.transfer, 50000, 'a', to: 'b'),
        tx('u1', TxType.expense, 5, 'usd', cat: 'makan'),
      ]);
      s.categories = [
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0),
        TxCategory(id: 'bensin', name: 'Bensin', type: TxType.expense, icon: 'fuel', color: 0),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'work', color: 0),
      ];
      return s;
    }

    Transaction byId(AppStore s, String id) =>
        s.transactions.firstWhere((t) => t.id == id);

    test('ubah kategori: hanya yang jenisnya sama, transfer dan jenis lain dilewati', () {
      final s = setup();
      final r = s.bulkSetCategory({'e1', 'e2', 'i1', 't1'}, 'bensin');
      expect(r, const BulkResult(2, 2));
      expect(byId(s, 'e1').categoryId, 'bensin');
      expect(byId(s, 'e2').categoryId, 'bensin');
      expect(byId(s, 'i1').categoryId, 'gaji');
      expect(byId(s, 't1').categoryId, isNull);
    });

    test('ubah kategori menggantikan pembagian (split)', () {
      final s = setup();
      final i = s.transactions.indexWhere((t) => t.id == 'e1');
      s.transactions[i] = s.transactions[i]
          .copyWith(splits: const [TxSplit('makan', 6000), TxSplit('bensin', 4000)]);
      s.bulkSetCategory({'e1'}, 'bensin');
      expect(byId(s, 'e1').splits, isEmpty);
      expect(byId(s, 'e1').categoryId, 'bensin');
    });

    test('ubah kategori ke kategori yang sama tidak dihitung berubah', () {
      final s = setup();
      expect(s.bulkSetCategory({'e1'}, 'makan'), const BulkResult(0, 0));
    });

    test('jenis kategori dari pilihan: transfer diabaikan', () {
      final s = setup();
      expect(s.categoryTypesOf({'e1', 't1'}), {TxType.expense});
      expect(s.categoryTypesOf({'e1', 'i1'}), {TxType.expense, TxType.income});
      expect(s.categoryTypesOf({'t1'}), isEmpty);
    });

    test('ubah akun: saldo ikut pindah; transfer dan beda mata uang dilewati', () {
      final s = setup();
      final r = s.bulkSetAccount({'e1', 'e2', 't1', 'u1'}, 'b');
      expect(r, const BulkResult(2, 2));
      expect(byId(s, 'e1').accountId, 'b');
      expect(byId(s, 'u1').accountId, 'usd');
      expect(byId(s, 't1').accountId, 'a');
      expect(s.balanceOf('b'), 500000 - 30000 + 50000);
    });

    test('hapus massal dan urungkan', () {
      final s = setup();
      final removed = s.bulkDelete({'e1', 'e2', 'tidak-ada'});
      expect(removed.map((t) => t.id), unorderedEquals(['e1', 'e2']));
      expect(s.transactions.any((t) => t.id == 'e1'), false);
      s.restoreTransactions(removed);
      expect(s.transactions.map((t) => t.id), containsAll(['e1', 'e2']));
      // Memulihkan dua kali tidak menggandakan.
      s.restoreTransactions(removed);
      expect(s.transactions.where((t) => t.id == 'e1'), hasLength(1));
    });

    test('urungkan ubah kategori mengembalikan isi semula', () {
      final s = setup();
      final before = s.transactionsByIds({'e1', 'e2'});
      s.bulkSetCategory({'e1', 'e2'}, 'bensin');
      s.restoreSnapshot(before);
      expect(byId(s, 'e1').categoryId, 'makan');
      expect(byId(s, 'e2').categoryId, 'makan');
    });
  });

  group('Utang & target', () {
    test('lewat tenggat', () {
      final d = Debt(id: 'd', person: 'X', theyOwe: false, amount: 1, date: DateTime(2026, 1, 1), due: DateTime(2026, 2, 1));
      expect(d.overdue(DateTime(2026, 2, 2)), isTrue);
      expect(d.overdue(DateTime(2026, 2, 1, 23)), isFalse);
    });

    test('target ikut saldo akun atau manual', () {
      final s = storeWith([acc('tab', initial: 2500000)]);
      final linked = Goal(id: 'g1', name: 'Darurat', target: 10000000, accountId: 'tab', color: 0);
      final manual = Goal(id: 'g2', name: 'Liburan', target: 3000000, color: 0, deadline: DateTime(2027, 1, 15));
      expect(s.goalProgress(linked), 2500000);
      s.addToGoal(manual, 1000000);
      s.addToGoal(manual, -5000000); // tidak boleh minus
      expect(s.goalProgress(manual), 0);
      s.addToGoal(manual, 1200000);
      expect(s.goalPerMonth(manual, DateTime(2026, 10, 8)), closeTo(600000, 0.01));
    });

    test('v5.8.0 mode setoran: perkiraan tercapai dihitung dari setoran tetap', () {
      final s = storeWith([acc('a')]);
      final now = DateTime(2026, 10, 8);
      final g = Goal(id: 'g', name: 'Laptop', target: 10000000, color: 0, saved: 1000000, monthly: 2000000);
      // sisa 9 juta / 2 juta = 4,5 jadi dibulatkan ke atas: 5 bulan
      expect(s.goalPerMonth(g, now), 2000000);
      expect(s.goalEta(g, now), DateTime(2027, 3));
      expect(s.goalMonthsLeft(g, now), 5);
    });

    test('v5.8.0 setoran lebih besar dari sisa dibatasi sisa; sudah tercapai tidak ada hitungan', () {
      final s = storeWith([acc('a')]);
      final now = DateTime(2026, 10, 8);
      final almost = Goal(id: 'g', name: 'A', target: 1000000, color: 0, saved: 900000, monthly: 500000);
      expect(s.goalPerMonth(almost, now), 100000);
      expect(s.goalMonthsLeft(almost, now), 1);
      final done = Goal(id: 'g2', name: 'B', target: 1000000, color: 0, saved: 1000000, monthly: 500000);
      expect(s.goalPerMonth(done, now), isNull);
      expect(s.goalEta(done, now), isNull);
    });

    test('v5.8.0 tanpa tenggat dan tanpa setoran: tidak ada hitungan', () {
      final s = storeWith([acc('a')]);
      final g = Goal(id: 'g', name: 'C', target: 1000000, color: 0);
      expect(s.goalPerMonth(g, DateTime(2026, 10, 8)), isNull);
      expect(s.goalEta(g, DateTime(2026, 10, 8)), isNull);
      expect(s.goalMonthsLeft(g, DateTime(2026, 10, 8)), isNull);
    });

    test('v5.8.0 setoran tetap tersimpan lewat JSON; data lama tanpa monthly tetap terbaca', () {
      final g = Goal(id: 'g', name: 'D', target: 5000000, color: 1, monthly: 750000);
      expect(Goal.fromJson(g.toJson()).monthly, 750000);
      final lama = Goal(id: 'g2', name: 'E', target: 5000000, color: 1);
      expect(lama.toJson().containsKey('monthly'), isFalse);
      expect(Goal.fromJson(lama.toJson()).monthly, isNull);
    });

    test('tersimpan dan terbaca ulang lewat JSON', () {
      final s = storeWith([acc('a')]);
      s.debts = [Debt(id: 'd', person: 'Ani', theyOwe: false, amount: 50000, date: DateTime(2026, 10, 1), payments: [DebtPayment(date: DateTime(2026, 10, 2), amount: 10000)])];
      s.goals = [Goal(id: 'g', name: 'HP baru', target: 4000000, color: 1, saved: 500000)];
      final s2 = AppStore();
      s2.importJson(s.exportJson());
      expect(s2.debts.single.remaining, 40000);
      expect(s2.goals.single.saved, 500000);
    });
  });

  group('Ekspor Excel', () {
    test('ekspor lalu impor ulang menghasilkan transaksi yang sama', () {
      final s = storeWith([acc('bca', initial: 100), acc('gopay')], [
        tx('1', TxType.expense, 25000, 'bca', cat: 'makan', title: 'Nasi & teh <manis>', date: DateTime(2026, 10, 3, 12, 30)),
        tx('2', TxType.transfer, 50000, 'bca', to: 'gopay', date: DateTime(2026, 10, 4, 9)),
        tx('3', TxType.income, 7000000, 'bca', title: 'Gaji', date: DateTime(2026, 10, 1, 8)),
      ]);
      s.categories = [
        TxCategory(id: 'pokok', name: 'Kebutuhan Pokok', type: TxType.expense, icon: 'home', color: 0),
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0, parentId: 'pokok'),
      ];
      final rows = parseMoneyManagerXlsx(buildXlsx('Infinity', s.exportRows(null)));
      expect(rows, hasLength(3));
      final makan = rows.firstWhere((r) => r.kind == 'Expense');
      expect(makan.category, 'Kebutuhan Pokok');
      expect(makan.subcategory, 'Makan');
      expect(makan.note, 'Nasi & teh <manis>');
      expect(makan.date, DateTime(2026, 10, 3, 12, 30));
      final tf = rows.firstWhere((r) => r.kind == 'Transfer-Out');
      expect(tf.category, 'GOPAY');
      final fresh = storeWith([acc('bca'), acc('gopay')]);
      fresh.categories = s.categories;
      final plan = fresh.planMoneyManagerImport(rows);
      expect(plan.transactions, hasLength(3));
      expect(plan.newAccounts, isEmpty);
    });

    test('ringkasan bulan ini vs bulan lalu (hari yang sama)', () {
      final s = storeWith([acc('a')], [
        tx('1', TxType.expense, 100000, 'a', cat: 'x', date: DateTime(2026, 10, 5)),
        tx('2', TxType.expense, 50000, 'a', cat: 'x', date: DateTime(2026, 9, 4)),
        tx('3', TxType.expense, 999999, 'a', cat: 'x', date: DateTime(2026, 9, 20)), // setelah tgl 8, tidak dihitung
      ]);
      final m = s.monthCompare(DateTime(2026, 10, 8, 10));
      expect(m.expenseNow, 100000);
      expect(m.expenseBefore, 50000);
      expect(m.expensePct, closeTo(100, 0.001));
    });
  });

  group('Struk (OCR)', () {
    test('total di baris yang sama, abaikan subtotal & total item', () {
      const text = 'INDOMARET\nJL MERDEKA 1\nRoti 12.500\nSusu 18.900\nSUBTOTAL 31.400\nTOTAL ITEM 2\nTOTAL 31.400\nTUNAI 50.000\nKEMBALI 18.600';
      expect(receiptTotal(text), 31400);
      expect(receiptMerchant(text), 'Indomaret');
    });
    test('angka total di baris berikutnya', () {
      const text = 'Kopi Kenangan\nGRAND TOTAL\nRp 48.000';
      expect(receiptTotal(text), 48000);
    });
    test('tanpa kata total = null', () {
      expect(receiptTotal('Parkir 5000'), isNull);
    });
  });

  group('Teks cepat', () {
    const cases = {
      '25rb kopi': 25000.0,
      '25 rbu nasgor': 25000.0,
      'kopi 25.000': 25000.0,
      '1,5jt hp': 1500000.0,
      '2 jta motor': 2000000.0,
      '12k ojek': 12000.0,
      '15000 parkir': 15000.0,
      '25 nasgor': 25000.0,
    };
    cases.forEach((input, want) {
      test(input, () => expect(parseQuickInput(input)?.amount, want));
    });
    test('tanpa angka = null', () => expect(parseQuickInput('kopi'), isNull));
  });

  group('Saran ketikan', () {
    test('awal kata, paling sering di atas', () {
      final s = storeWith([acc('a')], [
        tx('1', TxType.expense, 1, 'a', title: 'Potong rambut'),
        tx('2', TxType.expense, 1, 'a', title: 'Potong rambut'),
        tx('3', TxType.expense, 1, 'a', title: 'Pulsa'),
        tx('4', TxType.expense, 1, 'a', title: 'Pot bunga'),
      ]);
      expect(s.suggestTitles('pot', TxType.expense).first, 'Potong rambut');
      expect(s.suggestTitles('ram', TxType.expense), ['Potong rambut']);
      expect(s.suggestTitles('pot', TxType.income), isEmpty);
    });
  });

  group('Import Money Manager', () {
    test('kunci nama mengabaikan emoji, spasi, kurung', () {
      expect(mmKey('Health (Obat , Vitamin, Medcheck)💊'), mmKey('Health (Obat, Vitamin) 💊'));
      expect(mmKey('Darurat/Lain lain 🆘'), mmKey('Darurat / Lain lain 🆘'));
    });

    test('rencana import: akun baru, transfer, anti-dobel', () {
      final s = storeWith([acc('bca')]);
      s.categories = [
        TxCategory(id: 'pokok', name: 'Kebutuhan Pokok 📅', type: TxType.expense, icon: 'home', color: 0),
        TxCategory(id: 'makan', name: 'Makan dan Minum 🍲', type: TxType.expense, icon: 'food', color: 0, parentId: 'pokok'),
      ];
      final rows = [
        MmRow(date: DateTime(2026, 10, 6, 20, 34), account: 'BCA', category: 'Kebutuhan Pokok 📅', subcategory: 'Makan dan Minum 🍲', note: 'market', description: '', kind: 'Expense', amount: 36900, currency: 'IDR'),
        MmRow(date: DateTime(2026, 10, 6, 8, 45), account: 'Seabank', category: 'BCA', subcategory: '', note: '', description: '', kind: 'Transfer-Out', amount: 28000, currency: 'IDR'),
        MmRow(date: DateTime(2026, 10, 5), account: 'BCA', category: 'Hiburan', subcategory: 'Jajan 🌮', note: '', description: '', kind: 'Expense', amount: 18000, currency: 'IDR'),
        MmRow(date: DateTime(2026, 10, 5), account: 'BCA', category: 'Seabank', subcategory: '', note: '', description: '', kind: 'Transfer-In', amount: 5, currency: 'IDR'),
      ];
      final plan = s.planMoneyManagerImport(rows);
      expect(plan.expense, 2);
      expect(plan.transfer, 1);
      expect(plan.skipped, 1);
      expect(plan.newAccounts.map((a) => a.name), ['Seabank']);
      expect(plan.transactions.first.categoryId, 'makan');
      s.applyMoneyManagerImport(plan);
      final again = s.planMoneyManagerImport(rows);
      expect(again.transactions, isEmpty);
      expect(again.duplicates, 3);
    });

    test('baca xlsx (shared strings + tanggal seri Excel)', () {
      String x(String body) => '<?xml version="1.0"?>$body';
      final strings = ['Date', 'Account', 'Category', 'Subcategory', 'Note', 'IDR', 'Income/Expense', 'Description', 'Amount', 'Currency', 'BCA', 'Makan &amp; Minum', 'Expense', '36900.0'];
      final sst = x('<sst>${strings.map((t) => '<si><t>$t</t></si>').join()}</sst>');
      String c(String ref, int idx) => '<c r="$ref" t="s"><v>$idx</v></c>';
      final sheet = x('<worksheet><sheetData>'
          '<row r="1">${List.generate(10, (i) => c('${String.fromCharCode(65 + i)}1', i)).join()}</row>'
          '<row r="2"><c r="A2" s="2" t="n"><v>46301.5</v></c>${c('B2', 10)}${c('C2', 11)}<c r="D2" t="s"><v>4</v></c><c r="F2" t="n"><v>36900.0</v></c>${c('G2', 12)}${c('I2', 13)}<c r="J2" t="inlineStr"><is><t>IDR</t></is></c></row>'
          '</sheetData></worksheet>');
      final arc = Archive()
        ..addFile(ArchiveFile('xl/sharedStrings.xml', utf8.encode(sst).length, utf8.encode(sst)))
        ..addFile(ArchiveFile('xl/worksheets/sheet1.xml', utf8.encode(sheet).length, utf8.encode(sheet)));
      final List<int>? zip = ZipEncoder().encode(arc);
      final rows = parseMoneyManagerXlsx(zip!);
      expect(rows, hasLength(1));
      expect(rows.first.account, 'BCA');
      expect(rows.first.category, 'Makan & Minum');
      expect(rows.first.amount, 36900);
      expect(rows.first.date, DateTime(2026, 10, 6, 12));
    });
  });

  group('Backup terenkripsi', () {
    test('enkripsi lalu buka kembali', () async {
      final enc = await SecureBackup.encrypt('{"a":1}', {'r_1.jpg': [1, 2, 3]}, 'rahasia123');
      expect(SecureBackup.looksEncrypted(enc), isTrue);
      expect(utf8.decode(enc, allowMalformed: true).contains('"a"'), isFalse);
      final (json, photos) = await SecureBackup.decrypt(enc, 'rahasia123');
      expect(json, '{"a":1}');
      expect(photos['r_1.jpg'], [1, 2, 3]);
    });

    test('kata sandi salah ditolak', () async {
      final enc = await SecureBackup.encrypt('{}', {}, 'benar123');
      await expectLater(SecureBackup.decrypt(enc, 'salah123'), throwsFormatException);
    });
  });

  group('Notifikasi GoPay & cocokkan saldo', () {
    const topUp = 'Kamu berhasil isi saldo GO-PAY sebesar Rp250.000. Saldomu sekarang: Rp612.500.';
    AppStore setup({double gopay = 362500}) {
      final s = storeWith([
        acc('bca', initial: 2000000),
        acc('gopay', initial: gopay, type: AccountType.ewallet),
      ]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'auto';
      return s;
    }

    Map<String, dynamic> n(String text, DateTime at) => {
          'pkg': 'com.gojek.app',
          'title': 'GoPay',
          'text': text,
          'time': at.millisecondsSinceEpoch,
        };

    test('nominal bukan angka saldo, isi saldo = transfer', () {
      final p = parseReceipt(topUp, setup());
      expect(p.amount, 250000);
      expect(p.balanceAfter, 612500);
      expect(p.isTopUp, isTrue);
      expect(p.type, TxType.transfer);
    });

    test('pembayaran dengan sisa saldo', () {
      final p = parseReceipt(
          'Pembayaran ke Kopi Kenangan Rp25.000 berhasil. Sisa saldo Rp150.000', setup());
      expect(p.amount, 25000);
      expect(p.balanceAfter, 150000);
      expect(p.isTopUp, isFalse);
    });

    test('email BCA berbahasa Inggris: "IDR 263,000.00" = 263000', () {
      final p = parseReceipt(
          'BCA Internet Transaction Journal\n'
          'Status : Successful\nTransaction Date : 11 Oct 2026 18:51:24\n'
          'Transfer Type : Transfer to BCA Virtual Account\n'
          'BCA Virtual Account No. : 7002785142784769\n'
          'Company/Product Name : DOMPET ANAK BANGSA PT / GoPay Transfer\n'
          'Bill Total : IDR 263,000.00\nTotal Payment : IDR 263,000.00',
          setup());
      expect(p.amount, 263000);
    });

    test('format angka Indonesia dan Inggris dibaca benar', () {
      double? amt(String t) => parseReceipt(t, setup()).amount;
      expect(amt('Pembayaran Rp1.250.000 berhasil'), 1250000);
      expect(amt('Pembayaran Rp1.250.000,00 berhasil'), 1250000);
      expect(amt('Pembayaran Rp 25.000 berhasil'), 25000);
      expect(amt('Payment IDR 1,250,000.50 done'), 1250000);
      expect(amt('Payment IDR 263000.00 done'), 263000);
      expect(amt('Payment IDR 25,000 done'), 25000);
    });

    test('promo diabaikan', () {
      final s = setup();
      s.ingestCaptured([n('Diskon Rp 5.000 di Kedai Boboko. Nikmati potongan harga senilai Rp 5.000', DateTime.now())]);
      expect(s.pendingCaptures, isEmpty);
      expect(s.transactions, isEmpty);
    });

    test('isi saldo masuk antrean sebagai transfer bank → GoPay', () {
      final s = setup();
      final at = DateTime.now().subtract(const Duration(minutes: 2));
      expect(s.ingestCaptured([n(topUp, at)]), 0);
      expect(s.pendingCaptures, hasLength(1));
      final d = s.draftFromCapture(s.pendingCaptures.single);
      expect(d.type, TxType.transfer);
      expect(d.amount, 250000);
      expect(d.accountId, 'bca');
      expect(d.toAccountId, 'gopay');
      // Selama masih menunggu dicek, belum dianggap selisih.
      expect(s.balanceMismatches(), isEmpty);
    });

    test('saldo cocok setelah isi saldo dicatat', () {
      final s = setup();
      final at = DateTime.now().subtract(const Duration(minutes: 2));
      s.ingestCaptured([n(topUp, at)]);
      final c = s.pendingCaptures.single;
      s.transactions.add(tx('t', TxType.transfer, 250000, 'bca', to: 'gopay', date: at));
      s.dismissCapture(c.id);
      expect(s.balanceMismatches(), isEmpty);
    });

    test('saldo beda lalu disamakan pada waktu notifikasi', () {
      final s = setup(gopay: 350000);
      final at = DateTime.now().subtract(const Duration(hours: 1));
      s.ingestCaptured([n(topUp, at)]);
      final c = s.pendingCaptures.single;
      s.transactions.add(tx('t', TxType.transfer, 250000, 'bca', to: 'gopay', date: at));
      s.dismissCapture(c.id);
      // Belanja sesudah notifikasi tidak boleh ikut dibandingkan.
      s.transactions.add(tx('k', TxType.expense, 20000, 'gopay', date: DateTime.now()));
      final m = s.balanceMismatches().single;
      expect(m.diff, 12500);
      s.reconcileBalance(m);
      expect(s.balanceMismatches(), isEmpty);
      expect(s.balanceOf('gopay'), 612500 - 20000);
    });
  });

  group('Aman dibelanjakan & insight', () {
    test('dari saldo: dibagi sisa hari, belanja hari ini terpisah', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([acc('a', initial: 3100000)], [
        tx('1', TxType.expense, 100000, 'a', date: DateTime(2026, 10, 22, 8)),
      ]);
      final r = s.safeToSpend(now);
      expect(r.fromBudget, isFalse);
      expect(r.daysLeft, 10);
      expect(r.perDay, closeTo(310000, 0.01));
      expect(r.leftToday, closeTo(210000, 0.01));
    });

    test('v7.5.1: tagihan berulang hari ini tidak membuat sisa jatah melompat saat diposting (mode anggaran)', () {
      final s = storeWith([acc('a', initial: 9000000)]);
      s.settings.globalBudget = 3000000;
      final r = RecurringRule(
          id: 'r1',
          title: 'Kos',
          amount: 400000,
          type: TxType.expense,
          accountId: 'a',
          frequency: Frequency.monthly,
          start: DateTime(2026, 10, 22, 15));
      s.recurring = [r];
      // Sebelum jam jatuh tempo: tagihan dikurangkan dari anggaran, dibagi 10 hari.
      final sebelum = s.safeToSpend(DateTime(2026, 10, 22, 12));
      expect(sebelum.daysLeft, 10);
      expect(sebelum.perDay, closeTo(260000, 0.01)); // (3 juta - 400 ribu) / 10
      expect(sebelum.leftToday, closeTo(260000, 0.01));
      // Setelah diposting (seperti processRecurring): transaksi bertanggal hari ini, aturan maju.
      s.transactions = [
        Transaction(
            id: 'rec_r1_1',
            title: 'Kos',
            amount: 400000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 15),
            recurringId: 'r1'),
      ];
      r.generated = 1;
      final sesudah = s.safeToSpend(DateTime(2026, 10, 22, 16));
      // Dulu (v6.8.0) sisa hari ini melompat dari +260 ribu ke -100 ribu.
      expect(sesudah.perDay, closeTo(260000, 0.01));
      expect(sesudah.spentToday, 0);
      expect(sesudah.leftToday, closeTo(sebelum.leftToday, 0.01));
      expect(sesudah.parts.any((p) => p.$1 == 'Tagihan berulang tercatat hari ini' && p.$2 == -400000), isTrue);
      // Uang tidak hilang dari hitungan: besok tagihan masuk "sudah terpakai".
      final besok = s.safeToSpend(DateTime(2026, 10, 23, 9));
      expect(besok.daysLeft, 9);
      expect(besok.perDay, closeTo(2600000 / 9, 0.01));
    });

    test('v7.5.1: tagihan berulang hari ini tidak melompat juga saat jatah dihitung dari saldo', () {
      final s = storeWith([acc('a', initial: 3000000)]);
      s.settings.globalBudget = 0;
      final r = RecurringRule(
          id: 'r1',
          title: 'Kos',
          amount: 400000,
          type: TxType.expense,
          accountId: 'a',
          frequency: Frequency.monthly,
          start: DateTime(2026, 10, 22, 15));
      s.recurring = [r];
      final sebelum = s.safeToSpend(DateTime(2026, 10, 22, 12));
      s.transactions = [
        Transaction(
            id: 'rec_r1_1',
            title: 'Kos',
            amount: 400000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 15),
            recurringId: 'r1'),
      ];
      r.generated = 1;
      final sesudah = s.safeToSpend(DateTime(2026, 10, 22, 16));
      expect(sesudah.daysLeft, sebelum.daysLeft);
      expect(sesudah.perDay, closeTo(sebelum.perDay, 0.01));
      expect(sesudah.leftToday, closeTo(sebelum.leftToday, 0.01));
      expect(sesudah.spentToday, 0);
    });

    test('v7.5.1: belanja biasa hari ini tetap memotong sisa jatah, tagihan berulang tidak', () {
      final s = storeWith([acc('a', initial: 9000000)]);
      s.settings.globalBudget = 3000000;
      s.transactions = [
        Transaction(
            id: 'rec_r1_1',
            title: 'Kos',
            amount: 400000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 8),
            recurringId: 'r1'),
        Transaction(
            id: 'kopi',
            title: 'Kopi',
            amount: 25000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 9)),
      ];
      final m = s.safeToSpend(DateTime(2026, 10, 22, 10));
      expect(m.spentToday, 25000);
      expect(m.perDay, closeTo(260000, 0.01));
      expect(m.leftToday, closeTo(235000, 0.01));
    });

    test('v6.8.0 jatah 0 karena anggaran habis: rasio terpakai dikembalikan untuk dijelaskan di Beranda', () {
      final now = DateTime(2026, 10, 22, 10);
      final habis = storeWith([acc('a', initial: 9000000)], [
        tx('1', TxType.expense, 1740000, 'a', date: DateTime(2026, 10, 5, 12)),
      ]);
      habis.settings.globalBudget = 1000000;
      final sh = habis.safeToSpend(now);
      expect(sh.perDay, 0);
      expect(habis.budgetUsedWhenNoAllowance(sh, now), closeTo(1.74, 0.0001));

      // Jatah masih ada: tidak ada penjelasan.
      final lega = storeWith([acc('a', initial: 9000000)]);
      lega.settings.globalBudget = 3000000;
      expect(lega.budgetUsedWhenNoAllowance(lega.safeToSpend(now), now), isNull);

      // Mode saldo (tanpa anggaran): tidak berlaku.
      final saldo = storeWith([acc('a', initial: 0)]);
      expect(saldo.budgetUsedWhenNoAllowance(saldo.safeToSpend(now), now), isNull);

      // Jatah 0 karena dicadangkan untuk tagihan, bukan karena anggaran lewat: rasio < 1.
      final cadang = storeWith([acc('a', initial: 9000000)], [
        tx('1', TxType.expense, 400000, 'a', date: DateTime(2026, 10, 5, 12)),
      ]);
      cadang.settings.globalBudget = 1000000;
      cadang.recurring = [
        RecurringRule(
            id: 'r',
            title: 'Kos',
            amount: 700000,
            type: TxType.expense,
            accountId: 'a',
            frequency: Frequency.monthly,
            start: DateTime(2026, 10, 30, 9)),
      ];
      final sc = cadang.safeToSpend(now);
      expect(sc.perDay, 0);
      expect(cadang.budgetUsedWhenNoAllowance(sc, now), closeTo(0.4, 0.0001));
    });

    test('v7.0.0 baris Ritme di kartu utama: hilang hanya saat anggaran habis', () {
      final now = DateTime(2026, 10, 22, 10);
      // Anggaran habis (174%): catatan di kartu utama sudah menyebut persennya.
      final habis = storeWith([acc('a', initial: 9000000)], [
        tx('1', TxType.expense, 1740000, 'a', date: DateTime(2026, 10, 5, 12)),
      ]);
      habis.settings.globalBudget = 1000000;
      expect(
          showRitmeInHero(
              habis.budgetUsedWhenNoAllowance(habis.safeToSpend(now), now)),
          false);

      // Jatah masih ada: tampil.
      final lega = storeWith([acc('a', initial: 9000000)]);
      lega.settings.globalBudget = 3000000;
      expect(
          showRitmeInHero(
              lega.budgetUsedWhenNoAllowance(lega.safeToSpend(now), now)),
          true);

      // Tanpa anggaran: tampil (baris mengajak mengisi anggaran).
      final saldo = storeWith([acc('a', initial: 0)]);
      expect(
          showRitmeInHero(
              saldo.budgetUsedWhenNoAllowance(saldo.safeToSpend(now), now)),
          true);

      // Jatah 0 karena dicadangkan (rasio di bawah 1): tampil.
      expect(showRitmeInHero(0.4), true);
      expect(showRitmeInHero(0.999), true);
      expect(showRitmeInHero(1.0), false);
    });

    test('v6.4.0 di luar jatah (saldo): tidak masuk terpakai hari ini, jatah hari ini tetap', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([acc('a', initial: 3100000)], [
        tx('1', TxType.expense, 100000, 'a', date: DateTime(2026, 10, 22, 8)),
      ]);
      s.transactions = [
        Transaction(
            id: '1',
            title: 'x',
            amount: 100000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 8),
            outside: true),
      ];
      final r = s.safeToSpend(now);
      expect(r.spentToday, 0);
      expect(r.outsideToday, 100000);
      expect(r.spentTodayAll, 100000);
      expect(r.perDay, closeTo(310000, 0.01));
      expect(r.leftToday, closeTo(310000, 0.01));
    });

    test('v6.4.0 di luar jatah (anggaran): hari ini tetap, jatah besok turun dibagi sisa hari', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1000000, 'a', date: DateTime(2026, 10, 5, 12)),
        Transaction(
            id: '1',
            title: 'hadiah',
            amount: 500000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 8),
            outside: true),
      ]);
      s.settings.globalBudget = 3000000;
      final hariIni = s.safeToSpend(DateTime(2026, 10, 22, 10));
      expect(hariIni.fromBudget, isTrue);
      expect(hariIni.perDay, closeTo(200000, 0.01)); // (3 juta - 1 juta) / 10 hari
      expect(hariIni.spentToday, 0);
      expect(hariIni.leftToday, closeTo(200000, 0.01));
      final besok = s.safeToSpend(DateTime(2026, 10, 23, 10));
      expect(besok.perDay, closeTo(1500000 / 9, 0.01)); // belanja khusus ikut mengurangi sisa
    });

    test('v6.4.0 di luar jatah: maskot tidak masuk Boros karena belanja khusus', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([acc('a', initial: 3100000)], [
        Transaction(
            id: '1',
            title: 'x',
            amount: 900000,
            type: TxType.expense,
            accountId: 'a',
            date: DateTime(2026, 10, 22, 8),
            outside: true),
      ]);
      final r = s.safeToSpend(now);
      expect(
          mascotMoodFor(
              leftToday: r.leftToday,
              perDay: r.perDay,
              lastTx: now,
              now: now,
              hasAccounts: true),
          MascotMood.happy);
    });

    test('v6.4.0 di luar jatah: data lama tanpa penanda tetap terbaca, penanda hanya disimpan kalau aktif', () {
      final lama = Transaction.fromJson({
        'id': 'x',
        'title': 't',
        'amount': 1000.0,
        'type': 'expense',
        'accountId': 'a',
        'date': DateTime(2026, 10, 1).toIso8601String(),
      });
      expect(lama.outside, isFalse);
      expect(lama.toJson().containsKey('outside'), isFalse);
      final baru = Transaction(
          id: 'y',
          title: 't',
          amount: 1000,
          type: TxType.expense,
          accountId: 'a',
          date: DateTime(2026, 10, 1),
          outside: true);
      expect(Transaction.fromJson(baru.toJson()).outside, isTrue);
      expect(baru.copyWith().outside, isTrue);
    });

    test('v6.4.0 di luar jatah: hanya untuk pengeluaran, sumIDR bisa memisahkan', () {
      final d = TxDraft(type: TxType.income, amount: 1000, accountId: 'a', outside: true, date: DateTime(2026, 10, 10));
      expect(d.toTransaction('i').outside, isFalse);
      final e = TxDraft(type: TxType.expense, amount: 1000, accountId: 'a', outside: true, date: DateTime(2026, 10, 10));
      expect(e.toTransaction('e').outside, isTrue);
      final s = storeWith([acc('a', initial: 100000)], [e.toTransaction('e'), tx('n', TxType.expense, 500, 'a')]);
      final r = DateTimeRange(start: DateTime(2026, 10, 1), end: DateTime(2026, 11, 1));
      expect(s.sumIDR(TxType.expense, r), 1500);
      expect(s.sumIDR(TxType.expense, r, outside: false), 500);
      expect(s.sumIDR(TxType.expense, r, outside: true), 1000);
    });

    Transaction khusus(String id, double amount, DateTime date) => Transaction(
        id: id,
        title: 'khusus',
        amount: amount,
        type: TxType.expense,
        accountId: 'a',
        date: date,
        outside: true);

    test('v6.5.0 anggaran khusus: amplop disisihkan, belanja khusus di dalamnya tidak menyentuh jatah', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1300000, 'a', date: DateTime(2026, 10, 5, 12)),
        khusus('1', 500000, DateTime(2026, 10, 10, 12)),
      ]);
      s.settings.globalBudget = 3000000;
      s.settings.specialBudget = 500000;
      final r = s.safeToSpend(DateTime(2026, 10, 20, 10));
      expect(r.special, 500000);
      expect(r.specialUsed, 500000);
      expect(r.specialLeft, 0);
      expect(r.perDay, closeTo(100000, 0.01)); // (3 juta - 500 ribu - 1,3 juta) / 12 hari
    });

    test('v6.5.0 anggaran khusus: amplop yang belum dipakai tetap disisihkan', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1300000, 'a', date: DateTime(2026, 10, 5, 12)),
        khusus('1', 200000, DateTime(2026, 10, 10, 12)),
      ]);
      s.settings.globalBudget = 3000000;
      s.settings.specialBudget = 500000;
      final r = s.safeToSpend(DateTime(2026, 10, 20, 10));
      expect(r.perDay, closeTo(100000, 0.01)); // masih (3 juta - 500 ribu - 1,3 juta) / 12
      expect(r.specialLeft, 300000);
    });

    test('v6.5.0 anggaran khusus: kelebihan di atas amplop mengurangi jatah', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1300000, 'a', date: DateTime(2026, 10, 5, 12)),
        khusus('1', 900000, DateTime(2026, 10, 10, 12)),
      ]);
      s.settings.globalBudget = 3000000;
      s.settings.specialBudget = 500000;
      final r = s.safeToSpend(DateTime(2026, 10, 20, 10));
      expect(r.specialLeft, 0);
      expect(r.perDay, closeTo(800000 / 12, 0.01)); // (3 juta - 1,3 juta - 900 ribu) / 12
    });

    test('v6.5.0 anggaran khusus: belanja khusus hari ini tidak mengubah jatah hari ini', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1300000, 'a', date: DateTime(2026, 10, 5, 12)),
        khusus('1', 300000, DateTime(2026, 10, 20, 8)),
      ]);
      s.settings.globalBudget = 3000000;
      s.settings.specialBudget = 500000;
      final r = s.safeToSpend(DateTime(2026, 10, 20, 10));
      expect(r.perDay, closeTo(100000, 0.01));
      expect(r.leftToday, closeTo(100000, 0.01));
      expect(r.specialLeft, 200000);
    });

    test('v6.5.0 anggaran khusus: tanpa amplop sama dengan v6.4.0, dan saldo-mode tidak memakainya', () {
      final s = storeWith([acc('a', initial: 9000000)], [
        tx('0', TxType.expense, 1300000, 'a', date: DateTime(2026, 10, 5, 12)),
        khusus('1', 900000, DateTime(2026, 10, 10, 12)),
      ]);
      s.settings.globalBudget = 3000000;
      final r = s.safeToSpend(DateTime(2026, 10, 20, 10));
      expect(r.special, 0);
      expect(r.perDay, closeTo(800000 / 12, 0.01));
      final t = storeWith([acc('a', initial: 3100000)]);
      t.settings.specialBudget = 500000; // tanpa anggaran bulanan, amplop diabaikan
      expect(t.safeToSpend(DateTime(2026, 10, 22, 10)).special, 0);
    });

    test('v6.5.0 anggaran khusus: disimpan hanya kalau diisi, dipotong sebesar batas total', () {
      final s = storeWith([acc('a')]);
      s.setBudget(BudgetPeriod.monthly, 1000000, {}, special: 5000000);
      expect(s.settings.specialBudget, 1000000);
      s.setBudget(BudgetPeriod.monthly, 0, {}, special: 5000000);
      expect(s.settings.specialBudget, 0);
      expect(AppSettings().toJson().containsKey('specialBudget'), isFalse);
      s.setBudget(BudgetPeriod.monthly, 2000000, {}, special: 300000);
      expect(AppSettings.fromJson(s.settings.toJson()).specialBudget, 300000);
    });

    test('langganan terdeteksi dari 3 bulan berturut', () {
      final s = storeWith([acc('a', initial: 1000000)], [
        tx('1', TxType.expense, 54000, 'a', title: 'Netflix', date: DateTime(2026, 7, 5)),
        tx('2', TxType.expense, 54000, 'a', title: 'Netflix', date: DateTime(2026, 8, 5)),
        tx('3', TxType.expense, 54000, 'a', title: 'netflix ', date: DateTime(2026, 9, 5)),
        tx('4', TxType.expense, 30000, 'a', title: 'Bakso', date: DateTime(2026, 9, 6)),
      ]);
      final subs = s.detectSubscriptions(DateTime(2026, 10, 10));
      expect(subs, hasLength(1));
      expect(subs.single.amount, 54000);
      expect(subs.single.day, 5);
      s.dismissSubscription('Netflix');
      expect(s.detectSubscriptions(DateTime(2026, 10, 10)), isEmpty);
    });

    test('pengeluaran tidak biasa: 7 hari > 2x rata-rata', () {
      final now = DateTime(2026, 10, 22, 12);
      final s = storeWith([acc('a', initial: 5000000)], [
        for (var w = 1; w <= 8; w++)
          tx('h$w', TxType.expense, 50000, 'a', cat: 'makan', date: now.subtract(Duration(days: 7 * w + 1))),
        tx('n', TxType.expense, 200000, 'a', cat: 'makan', date: now.subtract(const Duration(days: 1))),
      ]);
      s.categories = [TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0)];
      final u = s.unusualSpending(now);
      expect(u.single.$1, 'makan');
      expect(u.single.$2, 200000);
    });
  });

  group('Splash', () {
    test('hanya saat pertama kali dibuka', () {
      expect(AppSettings().splashSeen, isFalse); // install baru
      expect(AppSettings().onboarded, isFalse); // install baru lihat panduan
      expect(AppSettings.fromJson({}).onboarded, isTrue); // pengguna lama tidak
      expect(AppSettings.fromJson({}).splashSeen, isTrue); // data versi lama
      final s = AppSettings()..splashSeen = true;
      expect(AppSettings.fromJson(s.toJson()).splashSeen, isTrue);
    });
  });

  group('Template', () {
    test('edit template tidak membuat template baru', () {
      final s = storeWith([acc('a')]);
      s.addTemplate(const TxTemplate(id: 't1', title: 'Kopi pagi', amount: 24000, type: TxType.expense, accountId: 'a'));
      s.addTemplate(const TxTemplate(id: 't2', title: 'Ojol', amount: 17000, type: TxType.expense, accountId: 'a'));
      s.updateTemplate(const TxTemplate(id: 't1', title: 'Kopi susu', amount: 28000, type: TxType.expense, accountId: 'a'));
      expect(s.templates, hasLength(2));
      expect(s.templates.first.title, 'Kopi susu');
      expect(s.templates.first.amount, 28000);
    });
  });

  group('Riwayat akun', () {
    test('saldo berjalan per akun, transfer masuk dan keluar', () {
      final s = storeWith([acc('sea', initial: 100000), acc('bca', initial: 500000)], [
        tx('1', TxType.expense, 20000, 'sea', date: DateTime(2026, 10, 1, 9)),
        tx('2', TxType.transfer, 50000, 'bca', to: 'sea', date: DateTime(2026, 10, 2, 9)),
        tx('3', TxType.income, 10000, 'bca', date: DateTime(2026, 10, 3, 9)),
        tx('4', TxType.transfer, 30000, 'sea', to: 'bca', date: DateTime(2026, 10, 4, 9)),
      ]);
      final l = s.accountLedger('sea');
      expect(l.map((e) => e.$1.id), ['1', '2', '4']);
      expect(l.map((e) => e.$2), [80000, 130000, 100000]);
      expect(l.last.$2, s.balanceOf('sea'));
      expect(s.accountDelta(l[1].$1, 'sea'), 50000);
      expect(s.accountLedger('bca').last.$2, s.balanceOf('bca'));
    });

    test('AUD tersedia dengan kurs awal', () {
      expect(kCurrencies, contains('AUD'));
      expect(kDefaultRates['AUD'], greaterThan(0));
      expect(hasDecimals('AUD'), isTrue);
      expect(currencySymbol('AUD'), 'A\$');
    });
  });

  group('Kurs & tabungan', () {
    test('kurs basi diingatkan hanya kalau ada akun asing', () {
      final now = DateTime(2026, 10, 8);
      final s = storeWith([acc('a')]);
      expect(s.staleRatesDays(now), isNull); // semua Rupiah
      s.accounts.add(acc('u', currency: 'USD'));
      expect(s.staleRatesDays(now), -1); // belum pernah diisi
      s.setRates({'USD': 17910}, at: DateTime(2026, 10, 1));
      expect(s.staleRatesDays(now), isNull);
      expect(s.staleRatesDays(DateTime(2026, 11, 15)), 45);
      expect(kDefaultRates['USD'], 17910);
    });

    test('akun tabungan tidak dihitung di aman dibelanjakan', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([
        acc('harian', initial: 1000000),
        const Account(id: 'tab', name: 'Tabungan', type: AccountType.bank, initialBalance: 9000000, color: 0, excludeSafe: true),
      ]);
      final r = s.safeToSpend(now);
      expect(r.perDay, closeTo(100000, 0.01)); // 1 juta / 10 hari
      expect(r.excluded, 9000000);
      final back = Account.fromJson(s.accounts[1].toJson());
      expect(back.excludeSafe, isTrue);
    });

    test('v5.9.0 sisihkan sebagian: hanya nominalnya yang tidak dihitung, sisanya boleh dipakai', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([
        const Account(id: 'bca', name: 'BCA', type: AccountType.bank, initialBalance: 1500000, color: 0, excludeSafe: true, reserve: 500000),
      ]);
      final r = s.safeToSpend(now);
      expect(r.excluded, 500000);
      expect(r.perDay, closeTo(100000, 0.01)); // (1,5 juta - 500 ribu) / 10 hari
    });

    test('v5.9.0 saldo di bawah nominal sisihan: semua disisihkan, saldo minus tidak disisihkan', () {
      const a = Account(id: 'a', name: 'A', type: AccountType.bank, color: 0, excludeSafe: true, reserve: 500000);
      expect(a.heldOf(300000), 300000);
      expect(a.heldOf(500000), 500000);
      expect(a.heldOf(2000000), 500000);
      expect(a.heldOf(-100), 0);
      const semua = Account(id: 'b', name: 'B', type: AccountType.bank, color: 0, excludeSafe: true);
      expect(semua.heldOf(2000000), 2000000);
      const biasa = Account(id: 'c', name: 'C', type: AccountType.bank, color: 0, reserve: 500000);
      expect(biasa.heldOf(2000000), 0); // nominal tanpa saklar menyala diabaikan
    });

    test('v5.9.0 sisihan sebagian tersimpan di JSON; akun lama tetap terbaca; bukan akun tabungan', () {
      const a = Account(id: 'a', name: 'A', type: AccountType.bank, color: 0, excludeSafe: true, reserve: 500000);
      final back = Account.fromJson(a.toJson());
      expect(back.reserve, 500000);
      expect(back.excludeSafe, isTrue);
      expect(a.isSavings, isFalse); // akun harian dengan sisihan, transfer ke sini bukan menabung
      const lama = Account(id: 'b', name: 'B', type: AccountType.bank, color: 0, excludeSafe: true);
      expect(lama.toJson().containsKey('reserve'), isFalse);
      expect(Account.fromJson(lama.toJson()).reserve, 0);
      expect(lama.isSavings, isTrue);
    });
  });

  group('Kekayaan bersih', () {
    test('saldo akhir tiap bulan, kartu kredit minus, akun asing dikurs', () {
      final s = storeWith([
        acc('bca', initial: 1000000),
        acc('cc', initial: 0, type: AccountType.credit),
        acc('usd', initial: 10, currency: 'USD'),
      ], [
        tx('1', TxType.income, 500000, 'bca', date: DateTime(2026, 8, 25)),
        tx('2', TxType.expense, 200000, 'cc', date: DateTime(2026, 9, 3)),
        tx('3', TxType.transfer, 100000, 'bca', to: 'cc', date: DateTime(2026, 10, 2)),
      ]);
      s.settings.rates['USD'] = 17000;
      final pts = s.netWorthHistory(DateTime(2026, 10, 8), months: 3);
      expect(pts.map((p) => p.month.month), [8, 9, 10]);
      expect(pts[0].value, 1500000 + 170000);
      expect(pts[1].value, 1300000 + 170000);
      // Transfer ke kartu kredit tidak mengubah kekayaan bersih.
      expect(pts[2].value, 1300000 + 170000);
    });
  });

  group('Perkiraan akhir bulan', () {
    test('saldo sekarang + jadwal berulang yang belum tercatat', () {
      final now = DateTime(2026, 10, 8, 12);
      final s = storeWith([acc('bca', initial: 1000000), acc('gopay')]);
      s.recurring.addAll([
        RecurringRule(id: 'kos', title: 'Kos', amount: 1500000, type: TxType.expense, accountId: 'bca', frequency: Frequency.monthly, start: DateTime(2026, 10, 25, 8)),
        RecurringRule(id: 'isi', title: 'Isi GoPay', amount: 100000, type: TxType.transfer, accountId: 'bca', toAccountId: 'gopay', frequency: Frequency.weekly, start: DateTime(2026, 10, 10, 8)),
        RecurringRule(id: 'old', title: 'Lewat', amount: 999, type: TxType.expense, accountId: 'bca', frequency: Frequency.monthly, start: DateTime(2026, 11, 2, 8)),
      ]);
      final items = s.upcomingForAccount('bca', now);
      // Isi GoPay 10, 17, 24, 31 Okt + Kos 25 Okt. Jadwal November tidak ikut.
      expect(items, hasLength(5));
      expect(s.projectedMonthEnd('bca', now), 1000000 - 1500000 - 400000);
      expect(s.projectedMonthEnd('gopay', now), 400000);
    });
  });

  group('Catatan error', () {
    test('error dicatat dan bisa dihapus', () {
      ErrorLog.clear();
      expect(ErrorLog.count(), 0);
      ErrorLog.record(StateError('uji'), StackTrace.current, source: 'tes');
      expect(ErrorLog.count(), 1);
      expect(ErrorLog.read(), contains('Bad state: uji'));
      ErrorLog.clear();
      expect(ErrorLog.count(), 0);
    });
  });

  group('Kesehatan data & backup', () {
    test('dobel dan kategori hilang terdeteksi, kategori bisa diperbaiki', () {
      final s = storeWith([acc('a', initial: 100000)], [
        tx('1', TxType.expense, 25000, 'a', cat: 'kopi', title: 'Kopi', date: DateTime(2026, 10, 1, 9, 0)),
        tx('2', TxType.expense, 25000, 'a', cat: 'kopi', title: 'kopi ', date: DateTime(2026, 10, 1, 9, 1)),
        tx('3', TxType.expense, 25000, 'a', cat: 'kopi', title: 'Kopi', date: DateTime(2026, 10, 1, 12, 0)),
      ]);
      s.categories = [TxCategory(id: 'lain', name: 'Lain', type: TxType.expense, icon: 'other', color: 0)];
      expect(s.possibleDuplicates(), hasLength(1));
      final issues = s.healthCheck(DateTime(2026, 10, 8));
      final lost = issues.firstWhere((i) => i.title.contains('kategorinya sudah dihapus'));
      lost.fix!();
      expect(s.transactions.every((t) => t.categoryId == 'lain'), isTrue);
      expect(s.healthCheck(DateTime(2026, 10, 8)).any((i) => i.title.contains('kategorinya')), isFalse);
    });

    test('backup diverifikasi sebelum disimpan', () async {
      final s = storeWith([acc('a', initial: 1)]);
      final json = s.exportJson();
      final enc = await SecureBackup.encrypt(json, {}, 'rahasia1');
      expect(await s.verifyBackupBytes(enc, json, password: 'rahasia1'), isTrue);
      expect(await s.verifyBackupBytes(enc, json, password: 'salah'), isFalse);
      expect(await s.verifyBackupBytes(utf8.encode(json), json), isTrue);
      expect(await s.verifyBackupBytes(utf8.encode('{}'), json), isFalse);
    });
  });

  group('Data besar', () {
    test('20.000 transaksi 5 tahun tetap cepat dan saldo konsisten', () {
      final now = DateTime(2026, 10, 8, 12);
      final accs = [
        acc('bca', initial: 10000000),
        acc('gopay', type: AccountType.ewallet),
        acc('cash', type: AccountType.cash),
        acc('cc', type: AccountType.credit),
        acc('usd', currency: 'USD'),
        acc('tab', initial: 50000000),
      ];
      final ids = accs.map((a) => a.id).toList();
      final txs = <Transaction>[];
      for (var i = 0; i < 20000; i++) {
        final d = now.subtract(Duration(minutes: i * 131));
        final from = ids[i % ids.length];
        if (i % 10 == 0) {
          txs.add(tx('t$i', TxType.transfer, 50000, from, to: ids[(i + 1) % ids.length], date: d));
        } else if (i % 7 == 0) {
          txs.add(tx('t$i', TxType.income, 250000, from, cat: 'gaji', title: 'Gaji', date: d));
        } else {
          txs.add(tx('t$i', TxType.expense, 10000 + (i % 50) * 1000, from, cat: 'makan', title: 'Makan ${i % 40}', date: d));
        }
      }
      final s = storeWith(accs, txs);
      s.categories = [
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'salary', color: 0),
      ];
      final sw = Stopwatch()..start();
      for (var k = 0; k < 50; k++) {
        for (final a in accs) {
          s.balanceOf(a.id);
        }
      }
      final tBal = sw.elapsedMilliseconds;
      s.safeToSpend(now);
      s.insights(now);
      final tIns = sw.elapsedMilliseconds - tBal;
      s.netWorthHistory(now);
      s.accountLedger('bca');
      s.healthCheck(now);
      s.detectSubscriptions(now);
      final total = sw.elapsedMilliseconds;
      // ignore: avoid_print
      print('20k tx: saldo x300 ${tBal}ms, insight ${tIns}ms, total ${total}ms');
      expect(total, lessThan(5000));
      // Cache sama dengan hitungan langsung.
      for (final a in accs) {
        expect(s.balanceOf(a.id), closeTo(s.balanceOf(a.id, excludeTxId: 'tidak-ada'), 0.001));
        expect(s.accountLedger(a.id).last.$2, closeTo(s.balanceOf(a.id), 0.001));
      }
      // Cache ikut berubah saat data berubah.
      final before = s.balanceOf('bca');
      s.addBalanceAdjustment(s.accounts.first, 1000);
      expect(s.balanceOf('bca'), closeTo(before + 1000, 0.001));
    });
  });

  group('Kalender & rekap tahunan', () {
    test('tanggal 31, 29 Februari, dan pergantian tahun', () {
      final jan31 = DateTime(2027, 1, 31, 9);
      expect(occurrence(jan31, Frequency.monthly, 1), DateTime(2027, 2, 28, 9));
      expect(occurrence(jan31, Frequency.monthly, 2), DateTime(2027, 3, 31, 9));
      expect(occurrence(DateTime(2028, 1, 31), Frequency.monthly, 1), DateTime(2028, 2, 29));
      final feb29 = DateTime(2028, 2, 29);
      expect(occurrence(feb29, Frequency.yearly, 1), DateTime(2029, 2, 28));
      expect(occurrence(feb29, Frequency.yearly, 4), DateTime(2032, 2, 29));
      expect(occurrence(DateTime(2026, 12, 15), Frequency.monthly, 1), DateTime(2027, 1, 15));
      expect(occurrence(DateTime(2026, 12, 29), Frequency.weekly, 1), DateTime(2027, 1, 5));
      expect(occurrence(DateTime(2026, 12, 31), Frequency.daily, 1), DateTime(2027, 1, 1));
    });

    test('rekap tahun: total, bulan paling boros, kekayaan awal-akhir', () {
      final s = storeWith([acc('a', initial: 1000000)], [
        tx('0', TxType.income, 500000, 'a', date: DateTime(2025, 12, 31, 23)),
        tx('1', TxType.income, 3000000, 'a', cat: 'gaji', date: DateTime(2026, 1, 25)),
        tx('2', TxType.expense, 400000, 'a', cat: 'makan', title: 'Makan', date: DateTime(2026, 2, 3)),
        tx('3', TxType.expense, 900000, 'a', cat: 'makan', title: 'makan', date: DateTime(2026, 3, 3)),
        tx('4', TxType.expense, 100000, 'a', cat: 'kopi', title: 'Kopi', date: DateTime(2026, 3, 9)),
        tx('5', TxType.expense, 50000, 'a', cat: 'kopi', title: 'Kopi', date: DateTime(2027, 1, 1, 0, 1)),
      ]);
      final r = s.yearRecap(2026, DateTime(2026, 12, 31, 12));
      expect(r.income, 3000000);
      expect(r.expense, 1400000);
      expect(r.txCount, 4);
      expect(r.monthlyExpense[2], 1000000); // Maret paling boros
      expect(r.biggest!.id, '3');
      expect(r.topTitles.first.key, 'Makan');
      expect(r.topTitles.first.value, 1300000);
      expect(r.netWorthStart, 1500000);
      expect(r.netWorthEnd, 1500000 + 3000000 - 1400000);
      expect(r.days, 365);
      expect(s.recapYears(DateTime(2026, 10, 8)), [2027, 2026, 2025]);
      // Mulai pakai di tengah tahun: hari dihitung sejak transaksi pertama.
      final baru = storeWith([acc('b')], [tx('x', TxType.expense, 30000, 'b', date: DateTime(2026, 10, 1, 9))]);
      expect(baru.yearRecap(2026, DateTime(2026, 10, 10, 12)).days, 10);
    });
  });

  group('Rekap & saran bulanan', () {
    test('7 tingkat menabung', () {
      expect(savingTier(-0.5).rank, 1);
      expect(savingTier(-0.05).rank, 2);
      expect(savingTier(0.05).rank, 3);
      expect(savingTier(0.15).rank, 4);
      expect(savingTier(0.25).rank, 5);
      expect(savingTier(0.40).rank, 6);
      expect(savingTier(0.60).rank, 7);
    });

    AppStore scenario({required double income, required double makan}) {
      final s = storeWith([acc('bca', initial: 5400000)]);
      s.categories = [
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0),
        TxCategory(id: 'transport', name: 'Transportasi', type: TxType.expense, icon: 'car', color: 0),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'salary', color: 0),
      ];
      var i = 0;
      // Juli–September: pemasukan 5,5 jt, makan 1,3 jt, transport 3,2 jt.
      for (final mo in [7, 8, 9]) {
        s.transactions.addAll([
          tx('g${i++}', TxType.income, 5500000, 'bca', cat: 'gaji', date: DateTime(2026, mo, 25)),
          tx('m${i++}', TxType.expense, 1300000, 'bca', cat: 'makan', title: 'Makan', date: DateTime(2026, mo, 10)),
          tx('t${i++}', TxType.expense, 3200000, 'bca', cat: 'transport', title: 'Bensin', date: DateTime(2026, mo, 12)),
        ]);
      }
      // Oktober.
      s.transactions.addAll([
        tx('g${i++}', TxType.income, income, 'bca', cat: 'gaji', date: DateTime(2026, 10, 25)),
        tx('m${i++}', TxType.expense, makan, 'bca', cat: 'makan', title: 'Makan', date: DateTime(2026, 10, 10)),
        tx('t${i++}', TxType.expense, 3200000, 'bca', cat: 'transport', title: 'Bensin', date: DateTime(2026, 10, 12)),
      ]);
      return s;
    }

    test('boros: tekor, kategori naik, belum ada anggaran, dana darurat kurang', () {
      final s = scenario(income: 5500000, makan: 3000000);
      final r = s.monthRecap(DateTime(2026, 10), DateTime(2026, 11, 3));
      expect(r.isCurrent, isFalse);
      expect(r.expense, 6200000);
      expect(r.prevMonths, 3);
      expect(r.avgExpense, 4500000);
      expect(r.tier!.rank, 1); // tekor 700 rb = -12,7%
      final titles = r.advice.map((a) => a.title).join(' | ');
      expect(titles, contains('tekor'));
      expect(titles, contains('Pengeluaran naik 38%'));
      expect(titles, contains('Makan naik'));
      expect(titles, contains('Belum ada anggaran bulanan'));
      expect(titles, contains('Dana darurat'));
      expect(r.advice.first.level, AdviceLevel.bad); // yang paling penting di atas
    });

    test('bulan berjalan: pengeluaran besar di awal bulan tidak meledakkan perkiraan', () {
      final s = scenario(income: 5500000, makan: 300000);
      // Hapus transport Oktober (tanggal 12) supaya hanya ada sewa besar tgl 2.
      s.transactions.removeWhere((t) => t.date.month == 10 && t.title == 'Bensin');
      s.transactions.add(tx('sewa', TxType.expense, 3000000, 'bca', cat: 'transport', title: 'Sewa', date: DateTime(2026, 10, 2)));
      final now = DateTime(2026, 10, 8, 12);
      final r = s.monthRecap(DateTime(2026, 10), now);
      expect(r.isCurrent, isTrue);
      // Perkiraan = 3,3 jt sejauh ini + 4,5 jt x (23/31), bukan 3,3 jt / (8/31).
      expect(r.projectedExpense, closeTo(3300000 + 4500000 * (23 / 31), 1));
      expect(r.projectedExpense, lessThan(7000000));
    });

    test('hemat: dipuji', () {
      final s = scenario(income: 9000000, makan: 900000);
      final r = s.monthRecap(DateTime(2026, 10), DateTime(2026, 11, 3));
      expect(r.tier!.rank, 7); // (9 jt - 4,1 jt) / 9 jt = 54%
      final titles = r.advice.map((a) => a.title).join(' | ');
      expect(titles, contains('Juara menabung'));
      expect(titles, contains('54% pemasukan ditabung'));
      expect(titles, contains('Makan turun 31%'));
      expect(r.advice.where((a) => a.isPraise).length, greaterThanOrEqualTo(2));
    });

    test('v4.5: saran bulanan ikut bahasa yang dipilih', () {
      addTearDown(() => gLang.value = AppLang.id);
      gLang.value = AppLang.en;
      final s = scenario(income: 5500000, makan: 3000000);
      final r = s.monthRecap(DateTime(2026, 10), DateTime(2026, 11, 3));
      final titles = r.advice.map((a) => a.title).join(' | ');
      final bodies = r.advice.map((a) => a.body).join(' | ');
      expect(titles, contains('short by'));
      expect(titles, contains('Spending is up 38% from usual'));
      expect(titles, contains('No monthly budget yet'));
      expect(titles, isNot(contains('Pengeluaran')));
      expect(bodies, isNot(contains('Sisihkan')));
      gLang.value = AppLang.zh;
      final z = s.monthRecap(DateTime(2026, 10), DateTime(2026, 11, 3));
      expect(z.advice.map((a) => a.title).join(' | '), contains('支出比平时增加了 38%'));
    });
  });

  group('v3.1', () {
    test('parseRate gaya Indonesia', () {
      expect(parseRate('17.910'), 17910);
      expect(parseRate('17910'), 17910);
      expect(parseRate('113,28'), 113.28);
      expect(parseRate('113.28'), 113.28);
      expect(parseRate('17.910,5'), 17910.5);
      expect(parseRate('1.234.567'), 1234567);
      expect(parseRate(''), 0);
      expect(rateToInput(17910), '17.910');
      expect(rateToInput(113.28), '113,28');
      for (final v in kDefaultRates.values) {
        expect(parseRate(rateToInput(v)), closeTo(v, 0.001));
      }
    });

  });

  group('v3.2', () {
    test('sidik backup: abaikan waktu backup, berubah kalau data berubah', () {
      final s = storeWith([acc('bca', initial: 100000)]);
      final a = s.backupSignature();
      s.settings.lastAutoBackup = DateTime(2026, 10, 9, 8);
      s.settings.lastDriveSave = DateTime(2026, 10, 9, 9);
      s.settings.lastBackupSig = a;
      expect(s.backupSignature(), a);
      s.transactions.add(tx('x', TxType.expense, 5000, 'bca', date: DateTime(2026, 10, 9)));
      expect(s.backupSignature(), isNot(a));
    });

    test('antrean Perlu dicek: maksimal 300, yang terbuang dihitung', () {
      final s = storeWith([acc('bca', initial: 1000000)]);
      s.settings.captureMode = 'ask';
      final base = DateTime(2026, 10, 9, 8);
      s.ingestCaptured([
        for (var i = 0; i < 310; i++)
          {
            'pkg': 'com.bca.mybca.omni.android',
            'title': 'myBCA',
            'text': 'Transfer berhasil sebesar Rp ${1000 + i}',
            'time': base.add(Duration(minutes: i * 5)).millisecondsSinceEpoch,
          }
      ]);
      expect(s.pendingCaptures, hasLength(kMaxPendingCaptures));
      expect(s.settings.droppedCaptures, 10);
      // Yang tersisa adalah yang terbaru.
      expect(s.pendingCaptures.last.text, contains('Rp 1309'));
      final back = AppSettings.fromJson(s.settings.toJson());
      expect(back.droppedCaptures, 10);
      expect(s.healthCheck(DateTime(2026, 10, 9)).any((i) => i.title.contains('terbuang')), isTrue);
    });

    test('status backup: tersembunyi, lama, di luar HP, aman', () {
      final now = DateTime(2026, 10, 9, 12);
      List<Transaction> txs(int n) => [
            for (var i = 0; i < n; i++)
              tx('t$i', TxType.expense, 1000, 'bca', date: now.subtract(Duration(days: 60 - i * 3))),
          ];
      // Data masih sedikit: tidak diingatkan.
      var s = storeWith([acc('bca', initial: 100000)], txs(5));
      expect(s.backupStatus(now).level, BackupLevel.hidden);

      // Belum pernah backup.
      s = storeWith([acc('bca', initial: 100000)], txs(12));
      expect(s.backupStatus(now).level, BackupLevel.stale);
      expect(s.backupStatus(now).newTx, 12);

      // Belum pernah backup tapi datanya baru 10 hari: belum ditagih.
      final fresh = storeWith([acc('bca', initial: 100000)], [
        for (var i = 0; i < 12; i++)
          tx('f$i', TxType.expense, 1000, 'bca', date: now.subtract(Duration(days: 10 - (i ~/ 2)))),
      ]);
      expect(fresh.backupStatus(now).level, BackupLevel.ok);

      // Backup di HP baru dan isinya sama, belum pernah ada salinan di luar HP:
      // tidak ditagih.
      s.updateSettings((x) {
        x.lastAutoBackup = now.subtract(const Duration(hours: 2));
        x.lastBackupSig = s.backupSignature();
      });
      expect(s.backupStatus(now).level, BackupLevel.ok);
      expect(s.backupStatus(now).upToDate, isTrue);

      // Salinan di luar HP baru: aman.
      s.markDriveSaved(now.subtract(const Duration(days: 2)));
      expect(s.backupStatus(now).level, BackupLevel.ok);

      // Salinan di luar HP 29 hari: masih belum diingatkan; 31 hari: diingatkan.
      s.markDriveSaved(now.subtract(const Duration(days: 29)));
      expect(s.backupStatus(now).level, BackupLevel.ok);
      s.markDriveSaved(now.subtract(const Duration(days: 31)));
      expect(s.backupStatus(now).level, BackupLevel.offsite);

      // Backup di HP 20 hari lalu dan datanya berubah: belum diingatkan.
      s.updateSettings((x) {
        x.lastAutoBackup = now.subtract(const Duration(days: 20));
        x.lastBackupSig = 'lama';
      });
      expect(s.backupStatus(now).level, isNot(BackupLevel.stale));

      // Backup di HP 35 hari lalu dan datanya sudah berubah: paling mendesak.
      s.updateSettings((x) {
        x.lastAutoBackup = now.subtract(const Duration(days: 35));
        x.lastBackupSig = 'lama';
      });
      final st = s.backupStatus(now);
      expect(st.level, BackupLevel.stale);
      // Transaksi bertanggal setelah backup: hari ke-60-3i < 35 berarti i >= 9.
      expect(st.newTx, 3);

      // Backup 35 hari lalu tapi isinya masih sama persis: tidak dianggap lama.
      s.updateSettings((x) => x.lastBackupSig = s.backupSignature());
      expect(s.backupStatus(now).level, isNot(BackupLevel.stale));
    });

    test('agoLabel', () {
      final now = DateTime(2026, 10, 9, 12);
      expect(agoLabel(now.subtract(const Duration(seconds: 20)), now), 'baru saja');
      expect(agoLabel(now.subtract(const Duration(minutes: 5)), now), '5 menit lalu');
      expect(agoLabel(now.subtract(const Duration(hours: 2)), now), '2 jam lalu');
      expect(agoLabel(now.subtract(const Duration(days: 9)), now), '9 hari lalu');
    });
  });

  group('v3.3', () {
    tearDown(() => gPeriodStartDay = 1);

    test('periode gajian: label dan rentang', () {
      gPeriodStartDay = 25;
      expect(periodLabelOf(DateTime(2026, 10, 9)), DateTime(2026, 10));
      expect(periodLabelOf(DateTime(2026, 10, 27)), DateTime(2026, 11));
      final r = periodRange(DateTime(2026, 10));
      expect(r.start, DateTime(2026, 9, 25));
      expect(r.end, DateTime(2026, 10, 25));
      expect(periodSpanText(DateTime(2026, 10)), contains('25 Sep'));
      // Pergantian tahun.
      expect(periodRange(DateTime(2027, 1)).start, DateTime(2026, 12, 25));
      gPeriodStartDay = 5;
      expect(periodLabelOf(DateTime(2026, 10, 3)), DateTime(2026, 9));
      expect(periodRange(DateTime(2026, 10)).start, DateTime(2026, 10, 5));
      gPeriodStartDay = 1;
      expect(periodRange(DateTime(2026, 10)), monthRange(DateTime(2026, 10)));
      expect(periodSpanText(DateTime(2026, 10)), isEmpty);
    });

    test('anggaran dan rekap ikut tanggal gajian', () {
      final s = storeWith([acc('bca', initial: 1000000)], [
        tx('a', TxType.expense, 100000, 'bca', date: DateTime(2026, 9, 26)),
        tx('b', TxType.expense, 50000, 'bca', date: DateTime(2026, 10, 24)),
        tx('c', TxType.expense, 70000, 'bca', date: DateTime(2026, 10, 25)),
        tx('g', TxType.income, 5000000, 'bca', date: DateTime(2026, 9, 25)),
      ]);
      s.updateSettings((x) => x.periodStartDay = 25);
      expect(gPeriodStartDay, 25);
      final r = BudgetPeriod.monthly.range(DateTime(2026, 10, 9));
      expect(s.sumIDR(TxType.expense, r), 150000);
      final rc = s.monthRecap(DateTime(2026, 10), DateTime(2026, 11, 2));
      expect(rc.expense, 150000);
      expect(rc.income, 5000000);
      expect(rc.daysInMonth, 30);
      // Bersih lagi kalau dikembalikan ke tanggal 1.
      s.updateSettings((x) => x.periodStartDay = 1);
      expect(s.sumIDR(TxType.expense, BudgetPeriod.monthly.range(DateTime(2026, 10, 9))), 120000);
      final back = AppSettings.fromJson((AppSettings()..periodStartDay = 25).toJson());
      expect(back.periodStartDay, 25);
    });

    test('kategori pintar dari kebiasaan', () {
      final s = storeWith([acc('gopay', initial: 1000000, type: AccountType.ewallet)], [
        tx('1', TxType.expense, 24000, 'gopay', cat: 'kafe', title: 'Kopi Kenangan', date: DateTime(2026, 10, 1)),
        tx('2', TxType.expense, 26000, 'gopay', cat: 'kafe', title: 'kopi kenangan #2', date: DateTime(2026, 10, 3)),
        tx('3', TxType.expense, 30000, 'gopay', cat: 'makan', title: 'Bakso', date: DateTime(2026, 10, 3)),
        tx('4', TxType.expense, 30000, 'gopay', cat: 'jajan', title: 'Bakso', date: DateTime(2026, 10, 4)),
      ]);
      s.categories = [
        TxCategory(id: 'kafe', name: 'Kafe', type: TxType.expense, icon: 'cafe', color: 0),
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0),
        TxCategory(id: 'jajan', name: 'Jajan', type: TxType.expense, icon: 'food', color: 0),
      ];
      s.updateSettings((_) {});
      expect(s.learnedCategory('KOPI KENANGAN', TxType.expense), 'kafe');
      expect(s.learnedCategory('Bakso', TxType.expense), isNull); // 50:50
      expect(s.learnedCategory('Sate', TxType.expense), isNull);
      expect(s.learnedCategory('Kopi Kenangan', TxType.income), isNull);
    });

    test('pencarian: semua kata, nominal, jenis, waktu', () {
      final s = storeWith([acc('gopay', initial: 1000000, type: AccountType.ewallet), acc('bca')], [
        tx('1', TxType.expense, 24000, 'gopay', title: 'Kopi susu', date: DateTime(2026, 10, 1)),
        tx('2', TxType.expense, 55000, 'gopay', title: 'Kopi beans', date: DateTime(2026, 9, 1)),
        tx('3', TxType.expense, 1500000, 'bca', title: 'Sewa kos', date: DateTime(2026, 10, 2)),
        tx('4', TxType.income, 50000, 'bca', title: 'Kopi refund', date: DateTime(2026, 10, 3)),
      ]);
      Set<String> ids(List<Transaction> l) => l.map((t) => t.id).toSet();
      expect(ids(s.search('kopi gopay')), {'1', '2'});
      expect(ids(s.search('kopi >=50rb')), {'2', '4'});
      expect(ids(s.search('kopi >50rb')), {'2'});
      expect(ids(s.search('kopi >=50rb', type: TxType.expense)), {'2'});
      expect(ids(s.search('<30000')), {'1'});
      expect(ids(s.search('>=1,5jt')), {'3'});
      expect(ids(s.search('1,5jt')), {'3'});
      expect(ids(s.search('24.000')), {'1'});
      expect(ids(s.search('kopi', range: monthRange(DateTime(2026, 10)))), {'1', '4'});
      expect(AppStore.parseSearchAmount('50rb'), 50000);
      expect(AppStore.parseSearchAmount('abc'), isNull);
    });
  });

  group('v3.4', () {
    AppStore splitStore() {
      final s = storeWith([acc('gopay', initial: 1000000, type: AccountType.ewallet)], [
        Transaction(
          id: 'sp',
          title: 'Indomaret',
          amount: 150000,
          type: TxType.expense,
          categoryId: 'makan',
          accountId: 'gopay',
          date: DateTime(2026, 10, 9, 15),
          splits: const [TxSplit('makan', 90000), TxSplit('rumah', 40000), TxSplit('pulsa', 20000)],
        ),
        tx('k', TxType.expense, 24000, 'gopay', cat: 'makan', title: 'Kopi', date: DateTime(2026, 10, 9, 9)),
      ]);
      s.categories = [
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'food', color: 0),
        TxCategory(id: 'rumah', name: 'Rumah tangga', type: TxType.expense, icon: 'home', color: 0),
        TxCategory(id: 'pulsa', name: 'Pulsa', type: TxType.expense, icon: 'phone', color: 0),
      ];
      return s;
    }

    test('bagi kategori: saldo satu transaksi, statistik per kategori', () {
      final s = splitStore();
      final r = monthRange(DateTime(2026, 10));
      expect(s.balanceOf('gopay'), 1000000 - 150000 - 24000);
      expect(s.sumIDR(TxType.expense, r), 174000);
      final cats = s.byTopCategory(TxType.expense, r);
      expect(cats['makan'], 114000);
      expect(cats['rumah'], 40000);
      expect(cats['pulsa'], 20000);
      expect(s.sumIDR(TxType.expense, r, topCategory: 'rumah'), 40000);
      expect(s.categoryLabel(s.transactions.first), 'Makan + Rumah tangga + Pulsa');
      expect(s.search('pulsa').map((t) => t.id), ['sp']);
    });

    test('bagi kategori: simpan, buka lagi, ekspor', () {
      final s = splitStore();
      final t = s.transactions.first;
      final back = Transaction.fromJson(t.toJson());
      expect(back.splits.length, 3);
      expect(back.splits[1].categoryId, 'rumah');
      expect(back.splits[1].amount, 40000);
      // Transaksi biasa tidak menulis kolom splits.
      expect(s.transactions[1].toJson().containsKey('splits'), isFalse);
      // Draft: kurang dari 2 bagian = transaksi biasa.
      final d = TxDraft.fromTransaction(t);
      expect(d.splits.length, 3);
      d.splits = [const TxSplit('makan', 150000)];
      expect(d.toTransaction('x').splits, isEmpty);
      // Ekspor: satu baris per bagian.
      final rows = s.exportRows(null);
      final indo = rows.where((r) => r[4] == 'Indomaret').toList();
      expect(indo.length, 3);
      expect(indo.fold<double>(0, (a, r) => a + (r[5] as double)), 150000);
    });

    test('bagi kategori: kategori terhapus ikut diperbaiki', () {
      final s = splitStore();
      s.categories.removeWhere((c) => c.id == 'pulsa');
      s.categories.add(TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0));
      final issue = s.healthCheck(DateTime(2026, 10, 9)).firstWhere((i) => i.title.contains('kategorinya sudah dihapus'));
      issue.fix!();
      final t = s.transactions.firstWhere((t) => t.id == 'sp');
      expect(t.splits.any((x) => x.categoryId == 'pulsa'), isFalse);
      expect(t.splits.length, 3);
    });

    test('v4.5: tombol widget ikut bahasa', () {
      addTearDown(() => gLang.value = AppLang.id);
      final s = splitStore();
      expect(s.widgetData()['w_btn_expense'], '− Keluar');
      gLang.value = AppLang.en;
      expect(s.widgetData()['w_btn_income'], '+ In');
      gLang.value = AppLang.zh;
      expect(s.widgetData()['w_btn_transfer'], '⇄ 转账');
    });

    test('widget menampilkan aman dibelanjakan dengan tanggal', () {
      final s = splitStore();
      final w = s.widgetData();
      expect(w['w_safe_label'],
          anyOf(startsWith('Sisa jatah · '), startsWith('Lewat jatah · ')));
      expect(w['w_safe'], startsWith('Rp '));
      expect(w['w_safe'], isNot(contains('•')));
      expect(w['w_balance'], contains('aldo'));
      s.settings.hideBalance = true;
      final h = s.widgetData();
      expect(h['w_safe'], contains('••••'));
      expect(h['w_balance'], contains('••••'));
      expect(h['w_perday'], '');
      expect(h['w_mood'], isNotEmpty);
    });

    test('v5.0 widget: suasana maskot dan cincin', () {
      final s = splitStore();
      final w = s.widgetData();
      expect(MascotMood.values.map((m) => m.name), contains(w['w_mood']));
      final ring = int.parse(w['w_ring']!);
      expect(ring, inInclusiveRange(0, 100));
      expect(w['w_perday'], contains('hari lagi'));
      expect(w['w_days'], contains('hari lagi'));
    });

    test('ukuran huruf tersimpan', () {
      final a = AppSettings()..textScale = 1.3;
      expect(AppSettings.fromJson(a.toJson()).textScale, 1.3);
      expect(AppSettings.fromJson(AppSettings().toJson()).textScale, 1.0);
    });
  });

  group('v3.5', () {
    test('kartu Beranda: bawaan ringkas, urutan tersimpan, id asing dibuang', () {
      expect(AppSettings().homeCards, kDefaultHomeCards);
      final j = AppSettings().toJson()..['homeCards'] = ['recent', 'budget', 'xx', 'recent'];
      expect(AppSettings.fromJson(j).homeCards, ['recent', 'budget']);
      final old = AppSettings().toJson()..remove('homeCards');
      expect(AppSettings.fromJson(old).homeCards, kDefaultHomeCards);
      for (final k in kDefaultHomeCards) {
        expect(kHomeCards.containsKey(k), isTrue);
      }
    });

    test('insight dibagi: Beranda vs Rencana', () {
      expect(kHomeInsights.contains(InsightKind.subscription), isFalse);
      expect(kPlanInsights.contains(InsightKind.subscription), isTrue);
      expect(kHomeInsights.contains(InsightKind.backup), isTrue);
      // Semua jenis tampil di salah satu tempat.
      for (final k in InsightKind.values) {
        expect(kHomeInsights.contains(k) || kPlanInsights.contains(k), isTrue, reason: k.name);
      }
    });
  });

  group('v3.5.3', () {
    AppStore full() {
      final s = storeWith([acc('bca', initial: 501000), acc('gopay')], [
        tx('1', TxType.expense, 450000, 'bca', cat: 'makan', date: DateTime(2026, 10, 3)),
        tx('2', TxType.transfer, 50000, 'bca', to: 'gopay', date: DateTime(2026, 10, 4)),
      ]);
      s.templates = [const TxTemplate(id: 't1', title: 'Kopi', amount: 24000, type: TxType.expense, accountId: 'bca')];
      s.recurring = [
        RecurringRule(id: 'kos', title: 'Kos', amount: 1500000, type: TxType.expense, accountId: 'bca', frequency: Frequency.monthly, start: DateTime(2099, 1, 1)),
      ];
      s.debts = [Debt(id: 'd', person: 'Ani', theyOwe: false, amount: 50000, date: DateTime(2026, 10, 1), payments: [DebtPayment(date: DateTime(2026, 10, 2), amount: 10000)])];
      s.goals = [Goal(id: 'g', name: 'HP baru', target: 4000000, color: 1, saved: 500000)];
      s.events = [TxEvent(id: 'bali', name: 'Trip Bali', start: DateTime(2026, 12, 20))];
      s.settings
        ..themeMode = 'dark'
        ..textScale = 1.3
        ..homeCards = ['goals', 'quick']
        ..accentIndex = 2
        ..displayName = 'Jose'
        ..greetingMode = 'custom'
        ..greetingText = 'Halo'
        ..pin = '1234'
        ..avatarPath = '/a/foto.jpg';
      return s;
    }

    test('semua koleksi dan saldo pulih sama persis', () {
      final s = full();
      final s2 = AppStore();
      s2.importJson(s.exportJson());
      expect(s2.balanceOf('bca'), 1000);
      expect(s2.balanceOf('gopay'), 50000);
      expect(s2.accounts.map((a) => a.id), ['bca', 'gopay']);
      expect(s2.transactions.length, 2);
      expect(s2.templates.single.title, 'Kopi');
      expect(s2.recurring.single.id, 'kos');
      expect(s2.debts.single.remaining, 40000);
      expect(s2.goals.single.saved, 500000);
      expect(s2.events.single.name, 'Trip Bali');
    });

    test('tampilan dan profil ikut pulih, keamanan tetap milik HP ini', () {
      final s2 = AppStore();
      s2.settings
        ..themeMode = 'light'
        ..textScale = 1.0
        ..accentIndex = 0
        ..pin = '9999'
        ..avatarPath = '/b/lain.jpg';
      s2.importJson(full().exportJson());
      expect(s2.settings.themeMode, 'dark');
      expect(s2.settings.textScale, 1.3);
      expect(s2.settings.homeCards, ['goals', 'quick']);
      expect(s2.settings.accentIndex, 2);
      expect(s2.settings.displayName, 'Jose');
      expect(s2.settings.greetingMode, 'custom');
      expect(s2.settings.greetingText, 'Halo');
      expect(s2.settings.pin, '9999');
      expect(s2.settings.avatarPath, '/b/lain.jpg');
    });

    test('backup lama tanpa kunci tampilan memakai nilai HP ini, bukan bawaan', () {
      final j = jsonDecode(full().exportJson()) as Map<String, dynamic>;
      final st = j['settings'] as Map<String, dynamic>;
      for (final k in ['themeMode', 'textScale', 'homeCards', 'accentIndex', 'displayName', 'greetingMode', 'greetingText']) {
        st.remove(k);
      }
      final s2 = AppStore();
      s2.settings
        ..themeMode = 'dark'
        ..textScale = 1.15
        ..homeCards = ['recent']
        ..accentIndex = 3
        ..displayName = 'Rumah'
        ..greetingMode = 'motivation';
      s2.importJson(jsonEncode(j));
      expect(s2.settings.themeMode, 'dark');
      expect(s2.settings.textScale, 1.15);
      expect(s2.settings.homeCards, ['recent']);
      expect(s2.settings.accentIndex, 3);
      expect(s2.settings.displayName, 'Rumah');
      expect(s2.settings.greetingMode, 'motivation');
      expect(s2.transactions.length, 2);
    });

    test('reset tetap mempertahankan tampilan dan keamanan', () {
      final s = full();
      s.clearAll();
      expect(s.settings.themeMode, 'dark');
      expect(s.settings.textScale, 1.3);
      expect(s.settings.pin, '1234');
      expect(s.transactions, isEmpty);
    });

    test('ringkasan isi backup untuk pratinjau', () {
      final s = full();
      final info = AppStore.peekJson(s.exportJson());
      expect(info.accounts, 2);
      expect(info.transactions, 2);
      expect(info.goals, 1);
      expect(info.debts, 1);
      expect(info.recurring, 1);
      expect(info.templates, 1);
      expect(info.events, 1);
      expect(info.lastTransaction, DateTime(2026, 10, 4));
      expect(info.exportedAt, isNotNull);
      final now = s.currentInfo();
      expect(now.transactions, 2);
      expect(now.lastTransaction, DateTime(2026, 10, 4));
      expect(() => AppStore.peekJson('bukan json'), throwsFormatException);
      expect(() => AppStore.peekJson('{"a":1}'), throwsFormatException);
    });

    test('ukuran huruf selalu ditulis di backup', () {
      expect(AppSettings().toJson().containsKey('textScale'), isTrue);
    });
  });

  group('v3.6 golongan pengeluaran', () {
    TxCategory c(String id, {String? parent}) => TxCategory(
        id: id,
        name: id,
        type: TxType.expense,
        icon: 'food',
        color: 0xFF000000,
        parentId: parent);

    AppStore withCats(List<Account> a, [List<Transaction> t = const []]) {
      final s = storeWith(a, t);
      s.categories = [
        c('pokok'),
        c('makan', parent: 'pokok'),
        c('sehat'),
        c('olahraga', parent: 'sehat'),
        c('edu'),
        c('buku', parent: 'edu'),
        c('sosial'),
        c('gift_out', parent: 'sosial'),
        c('donasi', parent: 'sosial'),
        c('hiburan'),
        c('cafe', parent: 'hiburan'),
        c('cicilan'),
        c('mine'),
      ];
      return s;
    }

    final oct = DateTimeRange(start: DateTime(2026, 10, 1), end: DateTime(2026, 11, 1));

    test('golongan bawaan: kategori sendiri, lalu induk, lalu belum digolongkan', () {
      final s = withCats([acc('bca')]);
      expect(s.kindOf('pokok'), SpendKind.need);
      expect(s.kindOf('makan'), SpendKind.need);
      expect(s.kindOf('olahraga'), SpendKind.grow);
      expect(s.kindOf('buku'), SpendKind.grow);
      expect(s.kindOf('gift_out'), SpendKind.want);
      expect(s.kindOf('donasi'), SpendKind.duty);
      expect(s.kindOf('cafe'), SpendKind.want);
      expect(s.kindOf('cicilan'), SpendKind.duty);
      expect(s.kindOf('mine'), SpendKind.other);
      expect(s.kindOf(null), SpendKind.other);
    });

    test('pilihan user menang, anak mengikuti induk, bisa dikembalikan', () {
      final s = withCats([acc('bca')]);
      s.setSpendKind('hiburan', SpendKind.need);
      expect(s.kindOf('cafe'), SpendKind.need);
      s.setSpendKind('cafe', SpendKind.save);
      expect(s.kindOf('cafe'), SpendKind.save);
      expect(s.kindOf('hiburan'), SpendKind.need);
      s.setSpendKind('cafe', null);
      s.setSpendKind('hiburan', null);
      expect(s.kindOf('cafe'), SpendKind.want);
      s.setSpendKind('mine', SpendKind.want);
      expect(s.kindOf('mine'), SpendKind.want);
    });

    test('total per golongan: biasa, dibagi, transfer ke akun tabungan', () {
      final bca = acc('bca', initial: 10000000);
      const sav = Account(
          id: 'sav',
          name: 'Tabungan',
          type: AccountType.bank,
          color: 0xFF000000,
          excludeSafe: true);
      final big = tx('3', TxType.expense, 100000, 'bca', cat: 'makan', date: DateTime(2026, 10, 6))
          .copyWith(splits: const [TxSplit('makan', 60000), TxSplit('cafe', 30000)]);
      final s = withCats([bca, sav], [
        tx('1', TxType.expense, 200000, 'bca', cat: 'makan', date: DateTime(2026, 10, 2)),
        tx('2', TxType.expense, 50000, 'bca', cat: 'cafe', date: DateTime(2026, 10, 3)),
        big,
        tx('4', TxType.transfer, 700000, 'bca', to: 'sav', date: DateTime(2026, 10, 7)),
        tx('5', TxType.expense, 999, 'bca', cat: 'cafe', date: DateTime(2026, 9, 30)),
        tx('6', TxType.income, 5000000, 'bca', date: DateTime(2026, 10, 1)),
      ]);
      final m = s.spendByKind(oct);
      // makan: 200000 + 60000 + sisa 10000 (induk) = 270000
      expect(m[SpendKind.need], 270000);
      // cafe: 50000 + 30000
      expect(m[SpendKind.want], 80000);
      expect(m[SpendKind.save], 700000);
      expect(m.containsKey(SpendKind.duty), isFalse);
    });

    test('transfer ke akun bertipe Investasi dihitung tabungan, tanpa saklar', () {
      const inv = Account(
          id: 'inv',
          name: 'Bibit',
          type: AccountType.investment,
          color: 0xFF000000);
      const sav = Account(
          id: 'sav',
          name: 'Tabungan',
          type: AccountType.bank,
          color: 0xFF000000,
          excludeSafe: true);
      final s = withCats([acc('bca', initial: 5000000), inv, sav], [
        tx('1', TxType.transfer, 300000, 'bca', to: 'inv', date: DateTime(2026, 10, 2)),
        // Dari tabungan ke investasi: sama-sama simpanan, tidak dihitung lagi.
        tx('2', TxType.transfer, 100000, 'sav', to: 'inv', date: DateTime(2026, 10, 3)),
        // Tarik dari investasi ke akun harian: bukan menabung.
        tx('3', TxType.transfer, 50000, 'inv', to: 'bca', date: DateTime(2026, 10, 4)),
      ]);
      expect(s.spendByKind(oct)[SpendKind.save], 300000);
      expect(inv.isSavings, isTrue);
      expect(sav.isSavings, isTrue);
      expect(acc('bca').isSavings, isFalse);
    });

    test('jenis Tabungan dan Dana Darurat dihitung tabungan, dan keluar dari aman dibelanjakan', () {
      const tab = Account(
          id: 'tab',
          name: 'Tabungan',
          type: AccountType.savings,
          color: 0xFF000000);
      const dar = Account(
          id: 'dar',
          name: 'Dana Darurat',
          type: AccountType.emergency,
          color: 0xFF000000);
      final s = withCats([acc('bca', initial: 5000000), tab, dar], [
        tx('1', TxType.transfer, 400000, 'bca', to: 'tab', date: DateTime(2026, 10, 2)),
        tx('2', TxType.transfer, 250000, 'bca', to: 'dar', date: DateTime(2026, 10, 3)),
      ]);
      expect(s.spendByKind(oct)[SpendKind.save], 650000);
      expect(tab.isSavings, isTrue);
      expect(dar.isSavings, isTrue);
      expect(AccountType.savings.isSavingsType, isTrue);
      expect(AccountType.bank.isSavingsType, isFalse);
      // Jenis baru bisa disimpan dan dibaca lagi dari backup.
      expect(Account.fromJson(tab.toJson()).type, AccountType.savings);
      expect(Account.fromJson(dar.toJson()).type, AccountType.emergency);
    });

    test('transfer biasa antar akun harian tidak dihitung tabungan', () {
      final s = withCats([acc('bca', initial: 100000), acc('gopay')], [
        tx('1', TxType.transfer, 50000, 'bca', to: 'gopay', date: DateTime(2026, 10, 2)),
      ]);
      expect(s.spendByKind(oct), isEmpty);
    });

    test('pilihan golongan ikut backup dan pulih', () {
      final s = withCats([acc('bca')]);
      s.setSpendKind('cafe', SpendKind.need);
      final raw = s.exportJson();
      final s2 = withCats([acc('bca')]);
      s2.importJson(raw);
      s2.categories = s.categories;
      expect(s2.settings.spendKinds['cafe'], 'need');
      expect(s2.kindOf('cafe'), SpendKind.need);
      // Pengaturan tanpa pilihan tidak menulis kunci kosong.
      expect(AppSettings().toJson().containsKey('spendKinds'), isFalse);
    });

    test('jumlah transaksi periode ini untuk kartu Beranda', () {
      final s = withCats([acc('bca', initial: 1000)], [
        tx('1', TxType.expense, 10, 'bca', date: DateTime(2026, 10, 2)),
        tx('2', TxType.income, 10, 'bca', date: DateTime(2026, 10, 31, 23)),
        tx('3', TxType.expense, 10, 'bca', date: DateTime(2026, 11, 1)),
        tx('4', TxType.expense, 10, 'bca', date: DateTime(2026, 9, 30)),
      ]);
      expect(periodTxCount(s, oct), 2);
    });
  });
  group('v5.6.2 gabung dua salinan', () {
    Map<String, dynamic> j(AppStore s) => s.toJson();
    List<String> ids(Map<String, dynamic> m, String k) =>
        [for (final x in m[k] as List) (x as Map)['id'] as String]..sort();

    AppStore pair(Map<String, dynamic> base, {List<Transaction>? txs}) {
      final s = storeWith([acc('bca', initial: 1000)], txs ?? const []);
      s.setMergeBase(base);
      return s;
    }

    test('tambahan dari dua sisi sama-sama bertahan', () {
      final t1 = tx('1', TxType.expense, 10, 'bca');
      final base = j(storeWith([acc('bca', initial: 1000)], [t1]));
      final a = pair(base, txs: [t1, tx('2', TxType.expense, 20, 'bca')]);
      final b = pair(base, txs: [t1, tx('3', TxType.expense, 30, 'bca')]);
      final merged = b.mergeThreeWay(j(b), j(a));
      expect(ids(merged, 'transactions'), ['1', '2', '3']);
    });

    test('hapusan dari salinan lain ikut, tidak dihidupkan lagi', () {
      final t1 = tx('1', TxType.expense, 10, 'bca');
      final t2 = tx('2', TxType.expense, 20, 'bca');
      final base = j(storeWith([acc('bca', initial: 1000)], [t1, t2]));
      final a = pair(base, txs: [t1]); // hapus t2
      final b = pair(base, txs: [t1, t2]); // belum tahu
      final merged = b.mergeThreeWay(j(b), j(a));
      expect(ids(merged, 'transactions'), ['1']);
    });

    test('perubahan sendiri menang atas versi lama di file', () {
      final t1 = tx('1', TxType.expense, 10, 'bca');
      final base = j(storeWith([acc('bca', initial: 1000)], [t1]));
      final stale = pair(base, txs: [t1]);
      final mine = pair(base, txs: [tx('1', TxType.expense, 99, 'bca')]);
      final merged = mine.mergeThreeWay(j(mine), j(stale));
      expect(((merged['transactions'] as List).first as Map)['amount'], 99);
    });

    test('pengaturan: anggaran dari salinan lain ikut kalau tidak diubah di sini', () {
      final base = j(storeWith([acc('bca')]));
      final a = pair(base);
      a.settings.globalBudget = 5000000;
      final b = pair(base);
      b.settings.lang = 'en';
      final merged = b.mergeThreeWay(j(b), j(a));
      final st = merged['settings'] as Map;
      expect(st['globalBudget'], 5000000);
      expect(st['lang'], 'en');
    });

    test('hasil gabungan identik dengan isi file tidak perlu ditulis ulang', () {
      final t1 = tx('1', TxType.expense, 10, 'bca');
      final base = j(storeWith([acc('bca', initial: 1000)], [t1]));
      final a = pair(base, txs: [t1, tx('2', TxType.expense, 20, 'bca')]);
      final b = pair(base, txs: [t1]); // tidak punya apa-apa yang baru
      final merged = b.mergeThreeWay(j(b), j(a));
      expect(ids(merged, 'transactions'), ['1', '2']);
    });
  });
  group('v3.7 ikon kartun', () {
    Map<String, dynamic> backupWithOldIcons() {
      final s = AppStore()..clearAll();
      final j = jsonDecode(s.exportJson()) as Map<String, dynamic>;
      final old = {
        'care': 'other',
        'health': 'health',
        'olahraga': 'bike',
        'darurat': 'other',
        'emergency': 'phone',
        'donasi': 'gift',
        'cicilan': 'bill',
        'admin': 'bill',
      };
      for (final c in j['categories'] as List) {
        final id = (c as Map)['id'];
        if (old.containsKey(id)) c['icon'] = old[id];
      }
      (j['settings'] as Map).remove('iconsV37');
      return j;
    }

    test('setiap kunci ikon Material punya gambar kartun, dan sebaliknya', () {
      expect(kArtKeys.toSet(), {...kIcons.keys, ...kExtraArtKeys});
      expect(kExtraArtKeys.toSet().intersection(kIcons.keys.toSet()), isEmpty);
      for (final k in kArtKeys) {
        final b = artBytes(k);
        expect(b, isNotNull, reason: k);
        // tanda tangan PNG
        expect(b!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: k);
      }
      expect(artBytes('tidak-ada'), isNull);
      expect(artBytes(null), isNull);
    });

    test('setiap ikon Material di kFnArt mengarah ke gambar yang ada', () {
      expect(kFnArt, isNotEmpty);
      for (final e in kFnArt.entries) {
        expect(artBytes(e.value), isNotNull, reason: e.value);
      }
    });

    test('instans bytes dipakai ulang supaya cache gambar kena', () {
      expect(identical(artBytes('food'), artBytes('food')), isTrue);
    });

    test('semua kategori bawaan memakai kunci ikon yang dikenal', () {
      final s = AppStore()..clearAll();
      for (final c in s.categories) {
        expect(kIcons.containsKey(c.icon), isTrue, reason: c.id);
        expect(c.art, c.icon);
      }
    });

    test('gaya ikon: bawaan kartun, ikut tersimpan di backup', () {
      expect(AppSettings().iconStyle, 'cartoon');
      final s = AppStore()..clearAll();
      s.settings.iconStyle = 'classic';
      final s2 = AppStore();
      s2.importJson(s.exportJson());
      expect(s2.settings.iconStyle, 'classic');
      expect(AppSettings.fromJson({'iconStyle': 'aneh'}).iconStyle, 'cartoon');
    });

    test('backup lama tanpa iconStyle tidak mengubah gaya di HP ini', () {
      final j = backupWithOldIcons();
      (j['settings'] as Map).remove('iconStyle');
      final s = AppStore()..clearAll();
      s.settings.iconStyle = 'classic';
      s.importJson(jsonEncode(j));
      expect(s.settings.iconStyle, 'classic');
    });

    test('ikon bawaan lama dipindah ke ikon baru sekali saja', () {
      final s = AppStore()..clearAll();
      s.importJson(jsonEncode(backupWithOldIcons()));
      String icon(String id) => s.categoryById(id)!.icon;
      expect(icon('care'), 'care');
      expect(icon('health'), 'pill');
      expect(icon('olahraga'), 'sport');
      expect(icon('darurat'), 'sos');
      expect(icon('emergency'), 'sos');
      expect(icon('donasi'), 'charity');
      expect(icon('cicilan'), 'card');
      expect(icon('admin'), 'bank');
      expect(s.settings.iconsV37, isTrue);
    });

    test('ikon yang sudah diganti user tidak disentuh', () {
      final j = backupWithOldIcons();
      for (final c in j['categories'] as List) {
        if ((c as Map)['id'] == 'care') c['icon'] = 'pet';
      }
      final s = AppStore()..clearAll();
      s.importJson(jsonEncode(j));
      expect(s.categoryById('care')!.icon, 'pet');
      expect(s.categoryById('health')!.icon, 'pill');
    });

    test('setelah dipindah, ikon yang dipilih ulang user tidak dipindah lagi', () {
      final s = AppStore()..clearAll();
      s.importJson(jsonEncode(backupWithOldIcons()));
      final j = jsonDecode(s.exportJson()) as Map<String, dynamic>;
      for (final c in j['categories'] as List) {
        if ((c as Map)['id'] == 'health') c['icon'] = 'health';
      }
      final s2 = AppStore();
      s2.importJson(jsonEncode(j));
      expect(s2.categoryById('health')!.icon, 'health');
    });

    test('txArt: kategori ada kuncinya, transfer pakai ikon transfer', () {
      final s = AppStore()..clearAll();
      s.accounts = [acc('a', initial: 100), acc('b')];
      final e = tx('e', TxType.expense, 10, 'a', cat: 'makan');
      final t = tx('t', TxType.transfer, 10, 'a', to: 'b');
      expect(s.txArt(e), 'food');
      expect(s.txArt(t), 'transfer');
    });

    test('setiap tipe akun punya gambar kartun', () {
      for (final t in AccountType.values) {
        expect(artBytes(t.art), isNotNull, reason: t.name);
      }
    });
  });
  group('v3.7.2 kategori yang disarankan', () {
    final now = DateTime(2026, 10, 12, 12);
    AppStore withDefaults() => AppStore()..clearAll();

    test('belum ada riwayat: tidak ada saran', () {
      expect(withDefaults().suggestedCategory(TxType.expense, now: now), isNull);
    });

    test('kategori yang paling sering dipakai menang', () {
      final s = withDefaults();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 10)),
        tx('2', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 9)),
        tx('3', TxType.expense, 10, 'a', cat: 'cafe', date: DateTime(2026, 10, 8)),
      ];
      expect(s.suggestedCategory(TxType.expense, now: now), 'makan');
    });

    test('transaksi lebih dari 90 hari lalu dan tipe lain diabaikan', () {
      final s = withDefaults();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 6, 1)),
        tx('2', TxType.income, 10, 'a', cat: 'gaji', date: DateTime(2026, 10, 1)),
        tx('3', TxType.expense, 10, 'a', cat: 'cafe', date: DateTime(2026, 10, 1)),
      ];
      expect(s.suggestedCategory(TxType.expense, now: now), 'cafe');
      expect(s.suggestedCategory(TxType.income, now: now), 'gaji');
    });

    test('kategori yang sudah dihapus tidak disarankan', () {
      final s = withDefaults();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'hilang', date: DateTime(2026, 10, 1)),
        tx('2', TxType.expense, 10, 'a', cat: 'cafe', date: DateTime(2026, 10, 2)),
      ];
      expect(s.suggestedCategory(TxType.expense, now: now), 'cafe');
    });

    test('logo digambar langsung, tidak lagi gambar tertanam (v7.4.0)', () {
      expect(artBytes('logo'), isNull);
      expect(kExtraArtKeys, isNot(contains('logo')));
    });
  });

  group('v4.0 catat satu layar', () {
    final now = DateTime(2026, 10, 12, 12);
    AppStore fresh() => AppStore()..clearAll();
    List<String> freq(AppStore s, TxType t, {String? ensure}) =>
        s.frequentCategories(t, now: now, ensure: ensure);

    test('tanpa riwayat: diisi kategori tanpa sub-kategori, maksimal 7', () {
      final s = fresh();
      final f = freq(s, TxType.expense);
      expect(f.length, AppStore.kFrequentSlots);
      expect(f.toSet().length, f.length);
      final parents = {for (final c in s.categories) c.parentId};
      for (final id in f) {
        expect(parents.contains(id), isFalse, reason: '$id punya sub-kategori');
        expect(s.categoryById(id)!.type, TxType.expense);
      }
    });

    test('pemasukan: semua kategori pemasukan bawaan muat', () {
      final s = fresh();
      final f = freq(s, TxType.income);
      expect(f, containsAll(['gaji', 'bonus', 'passive', 'refund']));
      expect(f.every((id) => s.categoryById(id)!.type == TxType.income), isTrue);
    });

    test('urut dari yang paling sering, seri dipecah yang terbaru', () {
      final s = fresh();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'cafe', date: DateTime(2026, 10, 1)),
        tx('2', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 2)),
        tx('3', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 3)),
        tx('4', TxType.expense, 10, 'a', cat: 'transport', date: DateTime(2026, 10, 5)),
        tx('5', TxType.expense, 10, 'a', cat: 'cafe', date: DateTime(2026, 10, 4)),
      ];
      final f = freq(s, TxType.expense);
      // makan 2x, cafe 2x (lebih lama dari makan? cafe terakhir 4 Okt > makan 3 Okt)
      expect(f.take(3).toList(), ['cafe', 'makan', 'transport']);
    });

    test('yang dipin selalu di depan dan tidak bergeser', () {
      final s = fresh();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        for (var i = 0; i < 5; i++)
          tx('m$i', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 1 + i)),
      ];
      expect(s.togglePin('kos'), isTrue);
      expect(s.togglePin('bills'), isTrue);
      final f = freq(s, TxType.expense);
      expect(f.take(3).toList(), ['kos', 'bills', 'makan']);
      expect(s.isPinned('kos'), isTrue);
      // Lepas pin satu: yang lain tetap di depan. Lepas semua: urutan otomatis.
      expect(s.togglePin('kos'), isTrue);
      expect(freq(s, TxType.expense).take(2).toList(), ['bills', 'makan']);
      expect(s.togglePin('bills'), isTrue);
      expect(freq(s, TxType.expense).first, 'makan');
    });

    test('pin kategori jenis lain atau yang sudah dihapus diabaikan', () {
      final s = fresh();
      s.togglePin('gaji');
      s.togglePin('hilang');
      final f = freq(s, TxType.expense);
      expect(f.contains('gaji'), isFalse);
      expect(f.contains('hilang'), isFalse);
      expect(freq(s, TxType.income).first, 'gaji');
    });

    test('pin maksimal 7', () {
      final s = fresh();
      final ids = s.categories
          .where((c) => c.type == TxType.expense)
          .map((c) => c.id)
          .take(8)
          .toList();
      for (final id in ids.take(7)) {
        expect(s.togglePin(id), isTrue);
      }
      expect(s.togglePin(ids[7]), isFalse);
      expect(s.settings.pinnedCats.length, 7);
    });

    test('disembunyikan dilewati, tapi pin menampilkannya lagi', () {
      final s = fresh();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 1)),
      ];
      expect(freq(s, TxType.expense).first, 'makan');
      s.hideFromFrequent('makan');
      expect(freq(s, TxType.expense).contains('makan'), isFalse);
      s.togglePin('makan');
      expect(freq(s, TxType.expense).first, 'makan');
      expect(s.settings.hiddenFreq.contains('makan'), isFalse);
      s.hideFromFrequent('makan');
      expect(s.isPinned('makan'), isFalse);
      s.showInFrequent('makan');
      expect(freq(s, TxType.expense).first, 'makan');
    });

    test('kategori yang sedang dipilih selalu ikut tampil', () {
      final s = fresh();
      final f = freq(s, TxType.expense);
      final other = s.categories
          .firstWhere((c) => c.type == TxType.expense && !f.contains(c.id) &&
              s.childrenOf(c.id).isEmpty)
          .id;
      final withSel = freq(s, TxType.expense, ensure: other);
      expect(withSel.length, AppStore.kFrequentSlots);
      expect(withSel.contains(other), isTrue);
    });

    test('jumlah pemakaian 90 hari', () {
      final s = fresh();
      s.accounts = [acc('a', initial: 1000)];
      s.transactions = [
        tx('1', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 10, 1)),
        tx('2', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 6, 1)),
        tx('3', TxType.expense, 10, 'a', cat: 'makan', date: DateTime(2026, 9, 1)),
      ];
      expect(s.categoryUseCount('makan', now: now), 2);
    });

    test('pin dan sembunyi ikut tersimpan di JSON', () {
      final s = fresh();
      s.togglePin('kos');
      s.hideFromFrequent('makan');
      final back = AppSettings.fromJson(
          jsonDecode(jsonEncode(s.settings.toJson())) as Map<String, dynamic>);
      expect(back.pinnedCats, ['kos']);
      expect(back.hiddenFreq, ['makan']);
      expect(AppSettings.fromJson({}).pinnedCats, isEmpty);
    });

    test('nama pendek untuk kotak kategori', () {
      expect(shortCategoryName('Bills (Listrik, Air, Kuota) 💡'), 'Bills');
      expect(shortCategoryName('Makan dan Minum 🍲'), 'Makan dan Minum');
      expect(shortCategoryName('Personal Care (Skincare, Shampoo) 🛀'), 'Personal Care');
      expect(shortCategoryName('Gaji'), 'Gaji');
      expect(shortCategoryName('🍲'), '🍲');
    });
  });

  group('v4.2 bahasa', () {
    tearDown(() => gLang.value = AppLang.id);

    test('bahasa Indonesia: teks apa adanya, isian {0} diisi', () {
      gLang.value = AppLang.id;
      expect(tr('Beranda'), 'Beranda');
      expect(tr('Saldo {0}', ['Rp 5']), 'Saldo Rp 5');
    });

    test('English dan 中文 memakai terjemahan, yang belum ada kembali ke Indonesia', () {
      gLang.value = AppLang.en;
      expect(tr('Beranda'), 'Home');
      expect(tr('Saldo {0}', ['Rp 5']), 'Balance Rp 5');
      expect(tr('Kalimat yang belum diterjemahkan'), 'Kalimat yang belum diterjemahkan');
      gLang.value = AppLang.zh;
      expect(tr('Beranda'), '首页');
      expect(tr('Simpan {0}', ['Rp 5']), '保存 Rp 5');
      expect(tr('Kalimat yang belum diterjemahkan'), 'Kalimat yang belum diterjemahkan');
    });

    test('isian bisa dipakai lebih dari sekali dan urutannya bebas', () {
      gLang.value = AppLang.en;
      expect(tr('Sisa limit {0} dari {1}', ['Rp 1', 'Rp 9']), 'Limit left Rp 1 of Rp 9');
      gLang.value = AppLang.zh;
      expect(tr('Sisa limit {0} dari {1}', ['Rp 1', 'Rp 9']), '额度剩余 Rp 1 / Rp 9');
      // Urutan isian di terjemahan boleh berbeda dari kalimat Indonesia.
      expect(tr('{0} dari {1} hari', [3, 30]), '30天中的3天');
    });

    test('pola untuk teks berangka', () {
      gLang.value = AppLang.en;
      expect(tr('12 transaksi'), '12 transactions');
      gLang.value = AppLang.zh;
      expect(tr('12 transaksi'), '12 笔交易');
    });

    test('kamus English dan 中文 punya kunci yang sama dan isian yang sama', () {
      expect(kEnStrings.keys.toSet(), kZhStrings.keys.toSet());
      final ph = RegExp(r'\{\d+\}');
      for (final k in kEnStrings.keys) {
        final a = (ph.allMatches(k).map((m) => m.group(0)!).toList()..sort()).join();
        final b = (ph.allMatches(kEnStrings[k]!).map((m) => m.group(0)!).toList()..sort()).join();
        final c = (ph.allMatches(kZhStrings[k]!).map((m) => m.group(0)!).toList()..sort()).join();
        expect(b, a, reason: 'EN: $k');
        expect(c, a, reason: 'ZH: $k');
      }
    });

    test('nama kategori bawaan punya terjemahan', () {
      gLang.value = AppLang.en;
      expect(tr('Makan dan Minum 🍲'), 'Food & Drinks 🍲');
      expect(shortCategoryName('Makan dan Minum 🍲'), 'Food & Drinks');
      gLang.value = AppLang.id;
      expect(shortCategoryName('Makan dan Minum 🍲'), 'Makan dan Minum');
    });

    test('format tanggal mengikuti bahasa', () {
      gLang.value = AppLang.id;
      expect(gDateLoc, 'id_ID');
      gLang.value = AppLang.en;
      expect(gDateLoc, 'en_US');
      gLang.value = AppLang.zh;
      expect(gDateLoc, 'zh_CN');
    });

    test('v4.5: English tidak menulis "1 days" atau "11 days" salah', () {
      gLang.value = AppLang.en;
      expect(tr('Ubah kategori {0} transaksi', [1]), 'Change category of 1 transaction');
      expect(tr('Ubah kategori {0} transaksi', [2]), 'Change category of 2 transactions');
      expect(tr('Ubah kategori {0} transaksi', [11]), 'Change category of 11 transactions');
      expect(tr('Ubah kategori {0} transaksi', [21]), 'Change category of 21 transactions');
      expect(tr('{0} hari lalu', [1]), '1 day ago');
      expect(tr('{0} hari lalu', [3]), '3 days ago');
      expect(tr('Rata-rata {0} bln', [1]), 'Average of 1 mo');
      expect(tr('1 transaksi'), '1 transaction');
      gLang.value = AppLang.zh;
      expect(tr('{0} hari lalu', [1]), contains('天前'));
    });

    test('bahasa tersimpan di pengaturan, backup lama tanpa bahasa tetap Indonesia', () {
      final s = AppSettings()..lang = 'zh';
      expect(AppSettings.fromJson(s.toJson()).lang, 'zh');
      expect(AppSettings().toJson().containsKey('lang'), isFalse);
      expect(AppSettings.fromJson({}).lang, 'id');
      expect(AppSettings.fromJson({'lang': 'xx'}).lang, 'id');
      expect(langOf('en'), AppLang.en);
      expect(langOf(null), AppLang.id);
    });
  });

  group('Cicilan 0% (v4.6)', () {
    Installment inst({
      String id = 'i1',
      double total = 300000,
      int tenor = 3,
      int day = 1,
      DateTime? first,
      String account = 'a',
      List<String>? paid,
    }) =>
        Installment(
          id: id,
          name: 'Headset',
          total: total,
          tenor: tenor,
          dueDay: day,
          firstDue: first ?? DateTime(2026, 11, 1),
          accountId: account,
          paidTx: paid,
        );

    test('total dibagi tenor, sisa pembulatan masuk cicilan terakhir', () {
      final x = inst(total: 100001, tenor: 3);
      expect(x.amountOf(0), 33334);
      expect(x.amountOf(1), 33334);
      expect(x.amountOf(2), 33333);
      expect(x.amountOf(0) + x.amountOf(1) + x.amountOf(2), 100001);
      final once = inst(total: 131266, tenor: 1);
      expect(once.amountOf(0), 131266);
      expect(once.remaining, 131266);
    });

    test('jatuh tempo tanggal 31 dipotong ke akhir bulan pendek', () {
      final x = inst(tenor: 4, day: 31, first: DateTime(2027, 1, 1));
      expect(x.dueOf(0), DateTime(2027, 1, 31));
      expect(x.dueOf(1), DateTime(2027, 2, 28));
      expect(x.dueOf(2), DateTime(2027, 3, 31));
      expect(x.dueOf(3), DateTime(2027, 4, 30));
      expect(inst(tenor: 3, first: DateTime(2026, 11, 1)).lastDue, DateTime(2027, 1, 1));
    });

    test('sisa dan lunas mengikuti jumlah yang sudah dibayar', () {
      final x = inst(total: 300000, tenor: 3, paid: ['', '']);
      expect(x.paidCount, 2);
      expect(x.remaining, 100000);
      expect(x.nextDue, DateTime(2027, 1, 1));
      expect(x.done, isFalse);
      final y = inst(total: 300000, tenor: 3, paid: ['', '', '']);
      expect(y.done, isTrue);
      expect(y.remaining, 0);
      expect(y.nextDue, isNull);
    });

    test('Tandai dibayar mencatat pengeluaran, Urungkan membatalkannya', () {
      final s = storeWith([acc('a', initial: 1000000)]);
      s.installments = [inst()];
      final id = s.markInstallmentPaid('i1')!;
      expect(s.installments.single.paidCount, 1);
      expect(s.balanceOf('a'), 900000);
      final t = s.transactions.single;
      expect(t.id, id);
      expect(t.type, TxType.expense);
      expect(t.amount, 100000);
      s.undoInstallmentPayment('i1');
      expect(s.installments.single.paidCount, 0);
      expect(s.transactions, isEmpty);
      expect(s.balanceOf('a'), 1000000);
      // lunas: tidak bisa dibayar lagi
      s.installments = [inst(paid: ['', '', ''])];
      expect(s.markInstallmentPaid('i1'), isNull);
    });

    test('Aman dibelanjakan menyisihkan cicilan yang jatuh tempo tanggal 1', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([acc('a', initial: 3100000)]);
      s.installments = [inst(total: 131266, tenor: 1)];
      final r = s.safeToSpend(now);
      expect(r.installments, 131266);
      expect(r.installmentsOn, DateTime(2026, 11, 1));
      expect(r.perDay, closeTo((3100000 - 131266) / 10, 0.01));
      // jatuh tempo tanggal 2 sudah di luar jangkauan
      s.installments = [inst(total: 131266, tenor: 1, day: 2)];
      expect(s.safeToSpend(now).installments, 0);
      // yang sudah dibayar tidak disisihkan lagi
      s.installments = [inst(total: 131266, tenor: 1, paid: [''])];
      expect(s.safeToSpend(now).installments, 0);
    });

    test('cicilan yang lewat jatuh tempo dan belum dibayar tetap disisihkan', () {
      final now = DateTime(2026, 10, 22, 10);
      final s = storeWith([acc('a', initial: 3100000)]);
      s.installments = [inst(total: 200000, tenor: 2, first: DateTime(2026, 10, 1))];
      final dues = s.installmentsDueBefore(DateTime(2026, 11, 2));
      expect(dues.map((d) => d.date), [DateTime(2026, 10, 1), DateTime(2026, 11, 1)]);
      expect(s.safeToSpend(now).installments, 200000);
    });

    test('backup: tersimpan, terbaca, dan ikut terhapus bersama akunnya', () {
      final s = storeWith([acc('a', initial: 1000), acc('b')]);
      s.installments = [
        inst(paid: ['tx9']),
        inst(id: 'i2', account: 'b'),
      ];
      final json = s.exportJson();
      expect(AppStore.peekJson(json).installments, 2);
      expect(s.currentInfo().counts(), contains('2'));
      final s2 = AppStore();
      s2.importJson(json);
      expect(s2.installments.map((x) => x.id), ['i1', 'i2']);
      expect(s2.installments.first.paidTx, ['tx9']);
      expect(s2.installments.first.dueOf(1), DateTime(2026, 12, 1));
      expect(s2.accountInUse('b'), isTrue);
      s2.deleteAccountWithData('b');
      expect(s2.installments.map((x) => x.id), ['i1']);
      // backup lama tanpa cicilan tetap bisa dibuka
      final old = jsonDecode(json) as Map<String, dynamic>..remove('installments');
      final s3 = AppStore();
      s3.importJson(jsonEncode(old));
      expect(s3.installments, isEmpty);
    });

    test('kekayaan bersih setelah kewajiban: sisa cicilan dikurangkan, catatan utang lama tidak', () {
      final s = storeWith([acc('a', initial: 1000000)]);
      expect(s.pendingLiabilitiesIDR, 0);
      s.installments = [inst(total: 300000, tenor: 3, paid: [''])];
      // Utang & Piutang dihapus di v7.3.0: catatan lama tidak ikut dihitung.
      s.debts = [
        Debt(id: 'd1', person: 'Budi', theyOwe: false, amount: 50000, date: DateTime(2026, 10, 1)),
        Debt(id: 'd2', person: 'Sari', theyOwe: true, amount: 70000, date: DateTime(2026, 10, 1)),
      ];
      expect(s.pendingLiabilitiesIDR, 200000);
      expect(s.netWorthIDR, 1000000);
      expect(s.netWorthAfterLiabilitiesIDR, 800000);
    });

    test('pengingat cicilan masuk daftar notifikasi', () {
      final s = storeWith([acc('a')]);
      s.settings.notifEnabled = true;
      s.settings.notifRecurring = true;
      final next = DateTime.now().add(const Duration(days: 10));
      s.installments = [
        inst(first: DateTime(next.year, next.month, 1), day: next.day),
      ];
      final titles = s.plannedNotifications().map((n) => n.title).toList();
      expect(titles.any((t) => t.contains('Headset')), isTrue);
    });
  });
  group('v5.0 maskot, fitur, ritme', () {
    final now = DateTime(2026, 10, 12, 12);
    MascotMood mood(double left, {double perDay = 100, DateTime? last, bool accounts = true}) =>
        mascotMoodFor(
            leftToday: left,
            perDay: perDay,
            lastTx: last ?? now,
            now: now,
            hasAccounts: accounts);

    test('suasana maskot mengikuti sisa jatah hari ini', () {
      expect(mood(100), MascotMood.happy);
      expect(mood(80), MascotMood.happy);
      expect(mood(79), MascotMood.ok);
      expect(mood(50), MascotMood.ok);
      expect(mood(49), MascotMood.warn);
      expect(mood(30), MascotMood.warn);
      expect(mood(29), MascotMood.danger);
      expect(mood(0), MascotMood.danger);
      expect(mood(-1), MascotMood.over);
    });

    test('maskot ngantuk setelah 3 hari tanpa catatan, mengalahkan yang lain', () {
      expect(mood(100, last: now.subtract(const Duration(days: 2))), MascotMood.happy);
      expect(mood(100, last: now.subtract(const Duration(days: 3))), MascotMood.sleepy);
      expect(mood(-50, last: now.subtract(const Duration(days: 5))), MascotMood.sleepy);
      expect(mascotMoodFor(leftToday: 100, perDay: 100, lastTx: null, now: now, hasAccounts: true),
          MascotMood.sleepy);
      // Belum punya akun: tidak ngantuk.
      expect(mascotMoodFor(leftToday: 100, perDay: 100, lastTx: null, now: now, hasAccounts: false),
          MascotMood.happy);
    });

    test('transaksi terakhir mengabaikan yang terjadwal di masa depan', () {
      final s = storeWith([acc('a')], [
        tx('1', TxType.expense, 1, 'a', date: DateTime(2026, 10, 10)),
        tx('2', TxType.expense, 1, 'a', date: DateTime(2026, 10, 20)),
      ]);
      expect(lastTransactionDate(s, now), DateTime(2026, 10, 10));
    });

    test('saklar fitur: bawaan, tersimpan, dan hanya menyimpan yang beda', () {
      final a = AppSettings();
      expect(a.feature('cicilan'), isTrue);
      expect(a.feature('nominal'), isFalse);
      a.features['cicilan'] = false;
      a.features['nominal'] = true;
      final back = AppSettings.fromJson(a.toJson());
      expect(back.feature('cicilan'), isFalse);
      expect(back.feature('nominal'), isTrue);
      expect(back.feature('target'), isTrue);
      expect(AppSettings.fromJson(<String, dynamic>{}).features, isEmpty);
    });

    test('cicilan dimatikan: tidak dihitung, data tetap ada', () {
      final s = storeWith([acc('a', initial: 1000000)]);
      final next = DateTime.now().add(const Duration(days: 5));
      s.installments = [
        Installment(
            id: 'i1',
            name: 'Headset',
            total: 1200000,
            tenor: 3,
            firstDue: DateTime(next.year, next.month, 1),
            dueDay: next.day,
            accountId: 'a'),
      ];
      expect(s.installmentsRemaining, greaterThan(0));
      s.updateSettings((x) => x.features['cicilan'] = false);
      expect(s.installmentsRemaining, 0);
      expect(s.activeInstallments, isEmpty);
      expect(s.installments, hasLength(1));
      s.updateSettings((x) => x.features.remove('cicilan'));
      expect(s.installmentsRemaining, greaterThan(0));
    });

    test('mode animasi pembuka tersimpan', () {
      final a = AppSettings();
      expect(a.splashMode, 'once');
      a.splashMode = 'off';
      expect(AppSettings.fromJson(a.toJson()).splashMode, 'off');
      a.splashMode = 'always';
      expect(AppSettings.fromJson(a.toJson()).splashMode, 'always');
      expect(AppSettings.fromJson(<String, dynamic>{'splashMode': 'aneh'}).splashMode, 'once');
    });

    test('bentuk grafik kategori tersimpan', () {
      final a = AppSettings();
      expect(a.chartShape, 'donut');
      expect(a.toJson().containsKey('chartShape'), isFalse);
      a.chartShape = 'pie';
      expect(AppSettings.fromJson(a.toJson()).chartShape, 'pie');
      expect(AppSettings.fromJson(<String, dynamic>{'chartShape': 'aneh'}).chartShape, 'donut');
    });

    test('gaya ikon: flat dan mono diterima, yang aneh jadi kartun', () {
      for (final st in ['cartoon', 'flat', 'classic', 'mono']) {
        final a = AppSettings()..iconStyle = st;
        expect(AppSettings.fromJson(a.toJson()).iconStyle, st);
      }
      expect(AppSettings.fromJson(<String, dynamic>{'iconStyle': 'xx'}).iconStyle, 'cartoon');
    });

    test('ritme: bagian periode berjalan dan penanda kategori', () {
      final range = DateTimeRange(start: DateTime(2026, 10, 1), end: DateTime(2026, 11, 1));
      expect(periodElapsed(range, DateTime(2026, 10, 1, 9)), closeTo(1 / 31, 1e-9));
      expect(periodElapsed(range, DateTime(2026, 10, 31, 23)), 1.0);
      final half = periodElapsed(range, DateTime(2026, 10, 16)); // 16/31
      expect(paceTagFor(0.60 * 1000, 1000, half), PaceTag.even); // 60% vs 51.6%: masih pas
      expect(paceTagFor(0.70 * 1000, 1000, half), PaceTag.fast);
      expect(paceTagFor(0.40 * 1000, 1000, half), PaceTag.slow);
      expect(paceTagFor(0.50 * 1000, 1000, half), PaceTag.even);
      expect(paceTagFor(10, 0, half), PaceTag.even);
    });

    test('kalimat ritme', () {
      // Batas 3.000.000, hari ke-10 dari 30: seharusnya 1.000.000.
      expect(paceDiff(1400000, 3000000, 10 / 30), closeTo(400000, 1e-6));
      expect(paceSentence(1400000, 3000000, 10 / 30), contains('Lebih cepat'));
      expect(paceSentence(600000, 3000000, 10 / 30), contains('Lebih hemat'));
      expect(paceSentence(1000000, 3000000, 10 / 30), contains('Pas'));
    });

    test('perkiraan uang habis', () {
      final today = DateTime(2026, 10, 12);
      // Rata-rata 100rb/hari, sisa 500rb: habis 5 hari lagi.
      expect(runOutDate(remaining: 500000, spentSoFar: 1200000, daysElapsed: 12, today: today),
          DateTime(2026, 10, 17));
      expect(runOutDate(remaining: -1, spentSoFar: 1200000, daysElapsed: 12, today: today), today);
      expect(runOutDate(remaining: 500000, spentSoFar: 0, daysElapsed: 12, today: today), isNull);
    });
  });
  group('v5.0 kalender peta panas', () {
    test('tingkat warna dari pengeluaran harian', () {
      expect(heatLevel(0, 100), 0);
      expect(heatLevel(10, 0), 0);
      expect(heatLevel(25, 100), 1);
      expect(heatLevel(26, 100), 2);
      expect(heatLevel(51, 100), 3);
      expect(heatLevel(76, 100), 4);
      expect(heatLevel(100, 100), 4);
    });

    test('total bulan, hari paling boros, dan titik jatuh tempo', () {
      final s = storeWith([acc('a', initial: 5000000)], [
        tx('1', TxType.expense, 50000, 'a', date: DateTime(2026, 10, 3)),
        tx('2', TxType.expense, 70000, 'a', date: DateTime(2026, 10, 3)),
        tx('3', TxType.expense, 30000, 'a', date: DateTime(2026, 10, 9)),
        tx('4', TxType.income, 1000000, 'a', date: DateTime(2026, 10, 25)),
        tx('5', TxType.expense, 999, 'a', date: DateTime(2026, 9, 30)),
      ]);
      s.recurring = [
        RecurringRule(
            id: 'r1',
            title: 'Internet',
            amount: 300000,
            type: TxType.expense,
            accountId: 'a',
            frequency: Frequency.monthly,
            start: DateTime(2026, 10, 15)),
      ];
      s.installments = [
        Installment(
            id: 'i1',
            name: 'Headset',
            total: 300000,
            tenor: 3,
            dueDay: 20,
            firstDue: DateTime(2026, 10, 20),
            accountId: 'a'),
      ];
      final c = s.calendarMonth(DateTime(2026, 10, 1));
      expect(c.totalOut, 150000);
      expect(c.totalIn, 1000000);
      expect(c.expense[3], 120000);
      expect(c.peakDay, 3);
      expect(c.income[25], 1000000);
      expect(c.dueDays, containsAll(<int>[15, 20]));
      expect(c.dueDays, isNot(contains(3)));
      // Cicilan dimatikan: titiknya hilang.
      s.updateSettings((x) => x.features['cicilan'] = false);
      expect(s.calendarMonth(DateTime(2026, 10, 1)).dueDays, <int>{15});
    });

    test('hari paling boros tidak ditandai kalau pengeluaran hanya satu hari', () {
      final s = storeWith([acc('a')], [
        tx('1', TxType.expense, 50000, 'a', date: DateTime(2026, 10, 3)),
      ]);
      expect(s.calendarMonth(DateTime(2026, 10, 1)).peakDay, isNull);
    });
  });
  group('v5.0 rekap cerita', () {
    // Oktober 2026: 1 Okt = Kamis. Akhir pekan: 3, 4, 10, 11.
    final now = DateTime(2026, 10, 12, 12);
    AppStore data() => storeWith([acc('a', initial: 9000000)], [
          tx('i1', TxType.income, 5000000, 'a', date: DateTime(2026, 10, 1)),
          tx('e1', TxType.expense, 100000, 'a', cat: 'food', date: DateTime(2026, 10, 2)),
          tx('e2', TxType.expense, 100000, 'a', cat: 'food', date: DateTime(2026, 10, 5)),
          tx('e3', TxType.expense, 100000, 'a', cat: 'food', date: DateTime(2026, 10, 6)),
          tx('e4', TxType.expense, 300000, 'a', cat: 'bag', date: DateTime(2026, 10, 3)),
          tx('e5', TxType.expense, 300000, 'a', cat: 'bag', date: DateTime(2026, 10, 10)),
          tx('p1', TxType.expense, 500000, 'a', cat: 'food', date: DateTime(2026, 9, 10)),
          tx('p2', TxType.expense, 200000, 'a', cat: 'bag', date: DateTime(2026, 9, 12)),
        ]);

    test('angka dasar: tersisa, hari terboros, bulan lalu', () {
      final s = data().monthStory(DateTime(2026, 10), now);
      expect(s.hasData, isTrue);
      expect(s.income, 5000000);
      expect(s.expense, 900000);
      expect(s.savingRate, closeTo(0.82, 1e-9));
      expect(s.peakAmount, 300000);
      expect(s.lastExpense, 700000);
      expect(s.expenseChangePct, closeTo((900000 - 700000) / 700000 * 100, 1e-9));
      expect(s.topCats, isNotEmpty);
    });

    test('akhir pekan dibanding hari kerja', () {
      final s = data().monthStory(DateTime(2026, 10), now);
      // Akhir pekan sampai 12 Okt: 3,4,10,11 => 600rb / 4 = 150rb per hari.
      // Hari kerja: 1,2,5,6,7,8,9,12 => 300rb / 8 = 37,5rb per hari.
      expect(s.weekendExtraPct, closeTo((150000 / 37500 - 1) * 100, 1e-6));
    });

    test('tanpa data atau tanpa bulan lalu', () {
      final empty = storeWith([acc('a')]).monthStory(DateTime(2026, 10), now);
      expect(empty.hasData, isFalse);
      expect(empty.savingRate, isNull);
      expect(empty.lastExpense, isNull);
      final onlyThis = storeWith([acc('a')], [
        tx('1', TxType.expense, 1000, 'a', date: DateTime(2026, 10, 2)),
      ]).monthStory(DateTime(2026, 10), now);
      expect(onlyThis.lastExpense, isNull);
      expect(onlyThis.expenseChangePct, isNull);
    });

    test('teks pembantu', () {
      expect(storyDelta(60.4), '▲ 60%');
      expect(storyDelta(-8), '▼ 8%');
      expect(storyDelta(0.2), '● sama');
      expect(storyDelta(null), 'baru');
      expect(storySavingNote(0.25), contains('di atas'));
      expect(storySavingNote(0.15), contains('Sedikit lagi'));
      expect(storySavingNote(-0.1), contains('lebih besar'));
      expect(storySavingNote(null), contains('Belum ada pemasukan'));
    });
  });
  group('v5.0 tunda beli', () {
    final now = DateTime(2026, 10, 12, 12);
    WaitItem item(String id, double price,
            {int days = 7, DateTime? at, String status = 'waiting', DateTime? decided}) =>
        WaitItem(
            id: id,
            name: 'Barang $id',
            price: price,
            createdAt: at ?? DateTime(2026, 10, 9, 20),
            waitDays: days,
            status: status,
            decidedAt: decided);

    test('sisa hari menunggu', () {
      final w = item('a', 100, at: DateTime(2026, 10, 9, 20)); // siap 16 Okt
      expect(w.readyAt, DateTime(2026, 10, 16));
      expect(w.daysLeft(now), 4);
      expect(w.daysLeft(DateTime(2026, 10, 16, 8)), 0);
      expect(w.daysLeft(DateTime(2026, 11, 1)), 0);
    });

    test('tersimpan lewat JSON, termasuk keputusan', () {
      final s = storeWith([acc('a')]);
      s.waitItems = [
        item('a', 1200000),
        item('b', 450000, status: 'canceled', decided: DateTime(2026, 10, 11)),
      ];
      final s2 = AppStore();
      s2.importJson(s.exportJson());
      expect(s2.waitItems, hasLength(2));
      expect(s2.waitItems.first.waiting, isTrue);
      expect(s2.waitItems.last.canceled, isTrue);
      expect(s2.waitItems.last.decidedAt, DateTime(2026, 10, 11));
      // Tanpa daftar tunggu, kuncinya tidak ditulis.
      expect(storeWith([acc('a')]).toJson().containsKey('waitItems'), isFalse);
    });

  });
  group('v5.0 ikon Flat', () {
    test('semua ikon Flat punya padanan Kartun dan berupa PNG', () {
      final kartun = <String>{...kArtKeys, ...kExtraArtKeys};
      expect(kFlatB64.length, greaterThanOrEqualTo(55));
      for (final e in kFlatB64.entries) {
        expect(kartun, contains(e.key), reason: e.key);
        final b = base64Decode(e.value);
        expect(b.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: e.key);
      }
    });

    test('gaya Flat memakai gambar Flat, gaya lain tidak', () {
      addTearDown(() => gIconStyle.value = 'cartoon');
      gIconStyle.value = 'cartoon';
      final k = artBytes('food');
      gIconStyle.value = 'flat';
      final f = artBytes('food');
      expect(f, isNotNull);
      expect(f, isNot(equals(k)));
      gIconStyle.value = 'mono';
      expect(iconsArt('mono'), isFalse);
      expect(iconsArt('flat'), isTrue);
      expect(iconsArt('classic'), isFalse);
    });
  });

  group('v5.0.3 log tangkapan', () {
    AppStore setup() {
      final s = storeWith([acc('bca', initial: 1000000)]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'auto';
      return s;
    }

    Map<String, dynamic> n(String text, DateTime at, {String title = 'myBCA'}) => {
          'pkg': 'com.bca.mybca.omni.android',
          'title': title,
          'text': text,
          'time': at.millisecondsSinceEpoch,
        };

    test('dicatat otomatis: tercatat dengan nama akun', () {
      final s = setup();
      s.ingestCaptured([n('Transfer berhasil sebesar Rp 50.000,00', DateTime.now())]);
      expect(s.captureLog, hasLength(1));
      expect(s.captureLog.single.code, 'auto');
      expect(s.captureLog.single.outcome, CaptureOutcome.auto);
      expect(s.captureLog.single.extra, 'BCA');
    });

    test('promo dan tanpa nominal dicatat sebagai dibuang', () {
      final s = setup();
      final t = DateTime.now();
      s.ingestCaptured([
        n('Diskon Rp 5.000 di Kedai Boboko. Nikmati potongan harga senilai Rp 5.000', t),
        n('Selamat datang kembali di myBCA', t.add(const Duration(minutes: 5)), title: 'Halo'),
      ]);
      expect(s.captureLog.map((e) => e.code), ['promo', 'noamount']);
      expect(s.captureLog.every((e) => e.outcome == CaptureOutcome.dropped), isTrue);
      expect(s.pendingCaptures, isEmpty);
    });

    test('mode bukan auto: masuk antrean dengan alasan mode', () {
      final s = setup();
      s.settings.captureMode = 'ask';
      s.ingestCaptured([n('Transfer berhasil sebesar Rp 50.000,00', DateTime.now())]);
      expect(s.pendingCaptures, hasLength(1));
      expect(s.captureLog.single.code, 'mode');
      expect(s.captureLog.single.outcome, CaptureOutcome.queued);
    });

    test('mirip transaksi yang sudah ada: antrean dengan alasan dup', () {
      final s = setup();
      final t = DateTime.now();
      s.ingestCaptured([n('Transfer berhasil sebesar Rp 50.000,00', t)]);
      s.ingestCaptured([n('Transfer berhasil sebesar Rp 50.000,00 ya', t.add(const Duration(minutes: 4)))]);
      expect(s.captureLog.map((e) => e.code), ['auto', 'dup']);
    });

    test('hanya 40 terakhir, dan alasan punya teks', () {
      final s = setup();
      s.settings.captureMode = 'ask';
      final t = DateTime(2026, 10, 12, 8);
      s.ingestCaptured([
        for (var i = 0; i < 45; i++)
          n('Pembayaran Rp ${(i + 1) * 1000} berhasil', t.add(Duration(minutes: i * 5))),
      ]);
      expect(s.captureLog, hasLength(kCaptureLogMax));
      expect(captureReasonText(s.captureLog.last), isNotEmpty);
      expect(s.captureLog.last.snippet, contains('45000'));
    });

    test('log ikut penyimpanan HP, tidak ikut backup, dan tidak hilang saat impor', () {
      final s = setup();
      s.ingestCaptured([n('Transfer berhasil sebesar Rp 50.000,00', DateTime.now())]);
      expect(s.exportJson().contains('captureLog'), isFalse);
      final saved = s.toJson(includeSecrets: true);
      expect(saved['captureLog'], isA<List>());
      final s2 = AppStore();
      s2.importJson(jsonEncode(saved));
      // Impor biasa mempertahankan log HP ini (kosong di sini).
      expect(s2.captureLog, isEmpty);
      s.importJson(s.exportJson());
      expect(s.captureLog, hasLength(1));
      s.clearCaptureLog();
      expect(s.captureLog, isEmpty);
    });
  });

  group('v5.0.3 laporan PDF', () {
    test('buildImagePdf: struktur dan daftar offset valid', () {
      final px = Uint8List.fromList(List.filled(2 * 2 * 3, 255));
      final page = PdfPageImage(2, 2, Uint8List.fromList(zlib.encode(px)));
      final bytes = buildImagePdf([page, page], title: 'Tes (a) é');
      final txt = latin1.decode(bytes);
      expect(txt.startsWith('%PDF-1.4'), isTrue);
      expect(txt.trimRight().endsWith('%%EOF'), isTrue);
      expect(txt.contains('/Count 2'), isTrue);
      expect(txt.contains('/Title (Tes \\(a\\) )'), isTrue);
      final sx = RegExp(r'startxref\n(\d+)').firstMatch(txt)!;
      expect(txt.substring(int.parse(sx.group(1)!)).startsWith('xref'), isTrue);
      final entries = RegExp(r'(\d{10}) 00000 n ').allMatches(txt).toList();
      expect(entries, hasLength(3 + 3 * 2));
      for (var i = 0; i < entries.length; i++) {
        final off = int.parse(entries[i].group(1)!);
        expect(txt.substring(off).startsWith('${i + 1} 0 obj'), isTrue, reason: 'objek ${i + 1}');
      }
    });

    test('MonthReportData: ringkasan, kategori terurut, transaksi terurut tanggal', () {
      final s = storeWith([acc('bca', initial: 1000000)], [
        tx('a', TxType.income, 1000000, 'bca', date: DateTime(2026, 10, 1)),
        tx('b', TxType.expense, 200000, 'bca', cat: 'makan', date: DateTime(2026, 10, 5)),
        tx('c', TxType.expense, 100000, 'bca', cat: 'transport', date: DateTime(2026, 10, 3)),
        tx('d', TxType.expense, 50000, 'bca', cat: 'makan', date: DateTime(2026, 11, 2)),
      ]);
      s.categories = [
        TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'other', color: 0),
        TxCategory(id: 'transport', name: 'Transport', type: TxType.expense, icon: 'other', color: 0),
      ];
      final d = MonthReportData(s, DateTime(2026, 10, 20), DateTime(2026, 11, 15));
      expect(d.income, 1000000);
      expect(d.expense, 300000);
      expect(d.net, 700000);
      expect(d.days, 31);
      expect(d.perDay, closeTo(300000 / 31, 0.01));
      expect(d.categories.first.value, 200000);
      expect(d.transactions.map((t) => t.id), ['a', 'c', 'b']);
    });
  });

  group('v5.0.4 format notifikasi BCA dan Mandiri', () {
    AppStore setup() {
      final s = storeWith([
        acc('bca', initial: 2000000),
        acc('mandiri', initial: 500000),
      ]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'auto';
      return s;
    }

    test('Catatan Finansial myBCA: "Pemasukan sebesar IDR 100,000.00" = uang masuk 100000', () {
      final p = parseReceipt('Catatan Finansial\nPemasukan sebesar IDR 100,000.00 dari A****** P****.', setup());
      expect(p.amount, 100000);
      expect(p.type, TxType.income);
    });

    test('Financial Diary myBCA berbahasa Inggris: "You received IDR 1,496,000.00" = uang masuk', () {
      final p = parseReceipt(
          'Financial Diary\nYou received IDR 1,496,000.00 from **NY ****ADI at Account Transfer category.',
          setup());
      expect(p.amount, 1496000);
      expect(p.type, TxType.income);
    });

    test('pengeluaran myBCA tetap pengeluaran', () {
      final p = parseReceipt('Pengeluaran sebesar IDR 25,000.00 di KOPI KENANGAN.', setup());
      expect(p.amount, 25000);
      expect(p.type, TxType.expense);
    });

    test('Livin by Mandiri: "Dana Rp 1.000,00 masuk ke rek." = uang masuk 1000', () {
      final p = parseReceipt(
          'Ini Dia Transaksi Terbaru Anda\nDana Rp 1.000,00 masuk ke rek. ****8509. Login ke Livin\' by Mandiri untuk cek Mutasi Transaksi.',
          setup());
      expect(p.amount, 1000);
      expect(p.type, TxType.income);
    });

    test('titik di akhir kalimat tidak ikut jadi angka', () {
      expect(parseReceipt('Saldo bertambah Rp 1.000,00.', setup()).amount, 1000);
      expect(parseReceipt('Transfer Rp50.000.', setup()).amount, 50000);
      expect(parseReceipt('Payment IDR 100,000.00.', setup()).amount, 100000);
    });

    test('notifikasi myBCA dicatat otomatis sebagai pemasukan ke akun BCA', () {
      final s = setup();
      final at = DateTime.now().subtract(const Duration(minutes: 1));
      final n = s.ingestCaptured([
        {
          'pkg': 'com.bca.mybca.omni.android',
          'title': 'Catatan Finansial',
          'text': 'Pemasukan sebesar IDR 100,000.00 dari A****** P****.',
          'time': at.millisecondsSinceEpoch,
        }
      ]);
      expect(n, 1);
      final t = s.transactions.single;
      expect(t.type, TxType.income);
      expect(t.amount, 100000);
      expect(t.accountId, 'bca');
    });
  });

  group('v5.0.5 judul dari notifikasi', () {
    AppStore setup() {
      final s = storeWith([acc('bca', initial: 2000000)]);
      s.categories = [
        TxCategory(id: 'lain', name: 'Lain lain', type: TxType.expense, icon: 'other', color: 0),
        TxCategory(id: 'admin', name: 'Admin', type: TxType.expense, icon: 'other', color: 0),
      ];
      s.settings.captureMode = 'auto';
      return s;
    }

    String? title(String t) => parseReceipt(t, setup()).title;

    test('myBCA berbahasa Inggris: "at Account Transfer"', () {
      expect(title('You spent IDR 10,000.00 at Account Transfer.'), 'Account Transfer');
    });

    test('myBCA berbahasa Indonesia: "di KOPI KENANGAN" dirapikan', () {
      expect(title('Pengeluaran sebesar IDR 25,000.00 di KOPI KENANGAN.'), 'Kopi Kenangan');
    });

    test('GoPay dan Mandiri', () {
      expect(title('Transferan sejumlah Rp1.000 ke MANDIRI berhasil'), 'Mandiri');
      expect(title('Pembayaran Rp25.000 ke Kopi Kenangan berhasil. Sisa saldo Rp150.000'), 'Kopi Kenangan');
    });

    test('judul lama "Pembayaran ke X" tidak ikut nominal dan kalimat berikutnya', () {
      expect(title('Pembayaran ke Kopi Kenangan Rp25.000 berhasil. Sisa saldo Rp150.000'), 'Kopi Kenangan');
    });

    test('nama disamarkan bank atau tanpa tujuan tidak dijadikan judul', () {
      expect(title('Pemasukan sebesar IDR 100,000.00 dari A****** P****.'), isNull);
      expect(title('Dana Rp 1.000,00 masuk ke rek. ****8509. Login ke Livin\' by Mandiri'), isNull);
      expect(title('Isi saldo GO-PAY sebesar Rp250.000. Saldomu sekarang: Rp612.500.'), isNull);
    });

    test('judul tujuan dipakai untuk menebak kategori dari kebiasaan', () {
      final s = setup();
      for (var i = 0; i < 2; i++) {
        s.transactions.add(Transaction(
            id: 'h$i',
            title: 'Account Transfer',
            amount: 5000.0 * (i + 1),
            type: TxType.expense,
            categoryId: 'admin',
            accountId: 'bca',
            date: DateTime.now().subtract(Duration(days: 3 + i)),
            note: ''));
      }
      final at = DateTime.now().subtract(const Duration(minutes: 1));
      final n = s.ingestCaptured([
        {
          'pkg': 'com.bca.mybca.omni.android',
          'title': 'myBCA',
          'text': 'You spent IDR 10,000.00 at Account Transfer.',
          'time': at.millisecondsSinceEpoch,
        }
      ]);
      expect(n, 1);
      final t = s.transactions.last;
      expect(t.title, 'Account Transfer');
      expect(t.categoryId, 'admin');
    });
  });
  group('Salinan harian (v5.13)', () {
    test('nama file bolak-balik ke tanggal', () {
      final n = DataFile.snapFileName(DateTime(2026, 10, 9, 23, 59));
      expect(n, 'infinity_data.bin.snap_20261009');
      expect(DataFile.snapFileDay('/a/b/$n'), DateTime(2026, 10, 9));
      expect(DataFile.snapFileDay('infinity_data.bin'), isNull);
      expect(DataFile.snapFileDay('infinity_data.bin.snap_2026'), isNull);
      expect(DataFile.snapFileDay('infinity_data.bin.snap_abcdefgh'), isNull);
    });

    test('pangkas menyisakan yang terbaru dan tidak menyentuh file lain', () {
      final names = [
        for (var d = 1; d <= 10; d++)
          DataFile.snapFileName(DateTime(2026, 10, d)),
        'infinity_data.bin',
        'infinity_data.bin.timpa_123',
      ];
      final del = DataFile.snapsToPrune(names, 7);
      expect(del.length, 3);
      expect(del.map(DataFile.snapFileDay).map((d) => d!.day).toSet(),
          {1, 2, 3});
      expect(DataFile.snapsToPrune(names.take(5).toList(), 7), isEmpty);
    });
  });

  group('Tinjauan mingguan (v5.14)', () {
    // Rabu 21 Okt 2026: minggu lalu = Senin 12 sampai Minggu 18 Okt.
    final now = DateTime(2026, 10, 21, 10);
    DateTime d(int day, [int h = 12]) => DateTime(2026, 10, day, h);
    Transaction ex(String id, double amt, int day, String cat, String title) =>
        tx(id, TxType.expense, amt, 'a', cat: cat, title: title, date: d(day));

    List<Transaction> data() => [
          tx('gaji', TxType.income, 5000000, 'a', cat: 'gaji', date: d(5, 0)),
          // Minggu sebelumnya (5 sampai 11 Okt): 1.050.000
          ex('p1', 430000, 8, 'makan', 'Makan'),
          ex('p2', 620000, 10, 'lain', 'Belanja'),
          // Minggu lalu: 1.240.000, Sabtu paling besar (390.000, 2 transaksi)
          for (var i = 0; i < 5; i++)
            ex('k$i', 25000, 12 + i, 'makan', 'Kopi susu'),
          ex('m1', 95000, 12, 'makan', 'Makan siang'),
          ex('b1', 70000, 13, 'lain', 'Belanja'),
          ex('b2', 135000, 14, 'lain', 'Bensin'),
          ex('b3', 115000, 15, 'lain', 'Tagihan'),
          ex('m2', 155000, 16, 'makan', 'Makan malam'),
          ex('m3', 235000, 17, 'makan', 'Makan keluarga'),
          ex('h1', 155000, 17, 'lain', 'Hiburan'),
          ex('s1', 155000, 18, 'lain', 'Belanja mingguan'),
        ];

    test('rentang, total, perubahan, dan hari terbesar', () {
      final s = storeWith([acc('a', initial: 9000000)], data());
      final r = s.lastWeekRange(now);
      expect(r.start, DateTime(2026, 10, 12));
      expect(r.end, DateTime(2026, 10, 19));
      expect(s.weekKey(now), '2026-10-12');
      final w = s.weekReview(now)!;
      expect(w.total, 1240000);
      expect(w.prevTotal, 1050000);
      expect(w.change!, closeTo(0.181, 0.001));
      expect(w.days, [120000, 95000, 160000, 140000, 180000, 390000, 155000]);
      expect(w.peakDay, 5);
      expect(w.dayCounts[5], 2);
      expect(w.pace, isNull);
    });

    test('kenaikan kategori terbesar dan transaksi kecil berulang', () {
      final s = storeWith([acc('a', initial: 9000000)], data());
      final w = s.weekReview(now)!;
      expect(w.rise!.categoryId, 'makan');
      expect(w.rise!.now, 610000);
      expect(w.rise!.before, 430000);
      expect(w.rise!.diff, 180000);
      expect(w.rise!.ratio!, closeTo(0.4186, 0.001));
      expect(w.small!.title, 'Kopi susu');
      expect(w.small!.count, 5);
      expect(w.small!.total, 125000);
      expect(w.small!.perYear, 6500000);
      // Kategori terbesar mutlak ('lain' 630.000) bukan yang naik paling banyak.
      expect(w.topCategoryId, 'lain');
      expect(w.topCategoryAmount, 630000);
    });

    test('kenaikan kecil tidak disebut dan transaksi besar tidak dianggap kecil', () {
      final txs = [
        tx('gaji', TxType.income, 5000000, 'a', cat: 'gaji', date: d(5, 0)),
        ex('p1', 500000, 8, 'makan', 'Makan'),
        ex('p2', 300000, 10, 'lain', 'Belanja'),
        ex('n1', 520000, 13, 'makan', 'Makan'),
        for (var i = 0; i < 4; i++) ex('c$i', 60000, 13 + i, 'lain', 'Bensin'),
        ex('q1', 40000, 14, 'lain', 'Parkir'),
        ex('q2', 40000, 15, 'lain', 'Parkir'),
      ];
      final w = storeWith([acc('a', initial: 9000000)], txs).weekReview(now)!;
      expect(w.rise, isNull);
      expect(w.small, isNull);
      expect(w.topCategoryId, 'makan');
    });

    test('belum ada tinjauan sebelum dua minggu penuh atau tanpa pengeluaran', () {
      final late = [
        tx('gaji', TxType.income, 5000000, 'a', cat: 'gaji', date: d(8)),
        ex('a1', 100000, 13, 'makan', 'Makan'),
      ];
      expect(storeWith([acc('a')], late).weekReview(now), isNull);
      expect(storeWith([acc('a')]).weekReview(now), isNull);
      final empty = [
        tx('gaji', TxType.income, 5000000, 'a', cat: 'gaji', date: d(5, 0)),
        ex('a1', 100000, 8, 'makan', 'Makan'),
      ];
      expect(storeWith([acc('a')], empty).weekReview(now), isNull);
    });

    test('hari catatan berjalan dibatasi 14', () {
      final s = storeWith([acc('a')], data());
      expect(s.weekReviewDays(now), 14);
      expect(s.weekReviewDays(DateTime(2026, 10, 9)), 5);
      expect(storeWith([acc('a')]).weekReviewDays(now), 0);
    });

    test('ritme anggaran ikut kalau anggaran global diisi', () {
      final s = storeWith([acc('a', initial: 9000000)], data());
      s.settings.globalBudget = 4000000;
      final p = s.weekReview(now)!.pace!;
      expect(p.day, 21);
      expect(p.totalDays, 31);
      expect(p.used, closeTo(2290000 / 4000000, 0.0001));
    });

    test('kartu Beranda: Senin sampai Rabu dan hilang setelah dilihat', () {
      final s = storeWith([acc('a', initial: 9000000)], data());
      expect(s.weekCardVisible(DateTime(2026, 10, 19, 8)), isTrue);
      expect(s.weekCardVisible(now), isTrue);
      expect(s.weekCardVisible(DateTime(2026, 10, 22, 8)), isFalse);
      s.settings.weekSeen = s.weekKey(now);
      expect(s.weekCardVisible(now), isFalse);
      // Minggu berikutnya (data tetap) kartu muncul lagi.
      expect(s.weekKey(DateTime(2026, 10, 26)), '2026-10-19');
    });

    test('daftar kartu lama mendapat kartu Tinjauan sekali saja', () {
      final old = AppSettings().toJson()
        ..['homeCards'] = ['quick', 'recent']
        ..remove('weekOffered');
      final once = AppSettings.fromJson(old);
      expect(once.homeCards, ['week', 'quick', 'recent']);
      // Sudah ditawarkan: kalau dimatikan, tidak muncul lagi.
      final saved = once.toJson()..['homeCards'] = ['quick', 'recent'];
      expect(AppSettings.fromJson(saved).homeCards, ['quick', 'recent']);
      // Pengaturan baru memuat kartu itu sejak awal.
      expect(AppSettings().homeCards.first, 'week');
    });

    test('weekSeen ikut tersimpan di pengaturan', () {
      final st = AppSettings()..weekSeen = '2026-10-12';
      expect(AppSettings.fromJson(st.toJson()).weekSeen, '2026-10-12');
      expect(AppSettings.fromJson(AppSettings().toJson()).weekSeen, isNull);
    });
  });

  group('Logo toples Kept (v7.4.0)', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      final hi = x > y ? x : y, lo = x > y ? y : x;
      return (hi + 0.05) / (lo + 0.05);
    }

    test('animasi pembuka mulai kosong dan berakhir utuh', () {
      final a = LogoMotion.intro(0);
      expect(a.jar, closeTo(0, 1e-9));
      expect(a.bgMix, 0);
      expect(a.lidA, 0);
      for (final v in a.coinA) {
        expect(v, 0);
      }
      final z = LogoMotion.intro(1);
      expect(z.jar, closeTo(1, 1e-9));
      expect(z.bgMix, 1);
      expect(z.lidA, 1);
      expect(z.lidY, closeTo(0, 1e-9));
      for (var k = 0; k < 3; k++) {
        expect(z.coinA[k], 1);
        expect(z.coinY[k], closeTo(0, 1e-9));
        expect(z.coinSX[k], closeTo(1, 1e-9));
        expect(z.coinSY[k], closeTo(1, 1e-9));
        expect(math.cos(z.coinSpin[k]), closeTo(1, 1e-9));
      }
    });

    test('koin jatuh satu per satu, mendarat tepat, dan tidak tembus dasar', () {
      const s = LogoMotion.coinStart;
      const f = LogoMotion.fallLen;
      // toples sudah utuh sebelum koin pertama jatuh
      expect(LogoMotion.intro(s.first).jar, closeTo(1, 1e-9));
      for (var k = 1; k < 3; k++) {
        expect(s[k], greaterThanOrEqualTo(s[k - 1] + f - 1e-9));
      }
      for (var k = 0; k < 3; k++) {
        expect(LogoMotion.intro(s[k] + f).coinY[k], closeTo(0, 1e-9));
        expect(LogoMotion.intro(s[k] + f / 2).coinY[k], lessThan(-20));
        expect(LogoMotion.intro(s[k] - 0.01).coinA[k], 0);
      }
      for (var i = 0; i <= 400; i++) {
        final m = LogoMotion.intro(i / 400);
        for (var k = 0; k < 3; k++) {
          expect(m.coinY[k], lessThanOrEqualTo(1e-9), reason: 'i=$i k=$k');
          expect(m.coinSX[k], inInclusiveRange(1, 1.15), reason: 'i=$i k=$k');
          expect(m.coinSY[k], inInclusiveRange(0.8, 1), reason: 'i=$i k=$k');
        }
        expect(m.lidY, lessThanOrEqualTo(1e-9), reason: 'i=$i');
      }
    });

    test('tutup baru muncul setelah koin terakhir mendarat', () {
      const s = LogoMotion.coinStart;
      expect(LogoMotion.lidStart,
          greaterThanOrEqualTo(s.last + LogoMotion.fallLen));
      expect(LogoMotion.intro(LogoMotion.lidStart).lidA, 0);
      expect(LogoMotion.intro(LogoMotion.lidLand).lidY, closeTo(0, 1e-9));
    });

    test('koin muat di dalam toples', () {
      final inner = KeptLogoShape.jar.deflate(KeptLogoShape.jarLine / 2);
      for (final c in KeptLogoShape.coins) {
        final box = Rect.fromCircle(
            center: c, radius: KeptLogoShape.coinR * 1.08);
        expect(inner.left, lessThan(box.left));
        expect(inner.right, greaterThan(box.right));
        expect(inner.top, lessThan(box.top));
        expect(inner.bottom, greaterThan(box.bottom));
      }
      // tutup duduk tepat di bibir toples
      expect(KeptLogoShape.lid.bottom, KeptLogoShape.jar.top);
    });

    test('logo diam sama dengan awal dan akhir gerak ketukan', () {
      for (final m in [LogoMotion.rest(), LogoMotion.tap(1)]) {
        expect(m.jar, 1);
        expect(m.lidY, closeTo(0, 1e-9));
        for (var k = 0; k < 3; k++) {
          expect(m.coinA[k], 1);
          expect(m.coinY[k], closeTo(0, 1e-9));
          expect(m.coinSX[k], closeTo(1, 1e-9));
          expect(m.coinSY[k], closeTo(1, 1e-9));
          expect(math.cos(m.coinSpin[k]), closeTo(1, 1e-9));
        }
        // kilau hanya tampil di antara 0 dan 1
        expect(m.shine == 0 || m.shine == 1, isTrue);
      }
      final mid = LogoMotion.tap(0.34);
      expect(mid.coinY[2], lessThan(-30));
      expect(mid.lidY, lessThan(0));
    });

    test('koin yang melompat saat diketuk tidak menabrak tutup', () {
      for (var i = 0; i <= 400; i++) {
        final m = LogoMotion.tap(i / 400);
        final coinTop =
            KeptLogoShape.coins[2].dy + m.coinY[2] - KeptLogoShape.coinR;
        final lidBottom = KeptLogoShape.lid.bottom + m.lidY;
        expect(coinTop, greaterThan(lidBottom + 4), reason: 'i=$i');
      }
    });

    test('warna splash per tema, tulisan Kept dan garis toples terbaca', () {
      final light = splashLook(dark: false);
      expect(light.bg, kSplashCream);
      expect(light.dark, isFalse);
      final dark = splashLook(dark: true);
      expect(dark.bg, kSplashDark);
      expect(dark.dark, isTrue);
      for (final l in [light, dark]) {
        expect(ratio(l.bg, l.text), greaterThan(7), reason: '${l.bg}');
      }
      expect(ratio(kSplashCream, KeptPalette.light.ink), greaterThan(7));
      expect(ratio(kSplashDark, KeptPalette.dark.ink), greaterThan(7));
    });

    test('durasi versi singkat lebih pendek dan tetap di bawah 1,5 detik', () {
      expect(kSplashQuickMs, lessThan(kSplashMs));
      expect(kSplashQuickMs, lessThan(1500));
    });
  });

  group('Perapian 6.2', () {
    test('jejak penyimpanan memuat penanda penulis', () {
      expect(DataFile.who, matches(RegExp(r'^p\d+\.[0-9a-z]+$')));
      DataFile.jot('uji penanda');
      expect(DataFile.journalText(), contains('${DataFile.who} uji penanda'));
    });

    test('label periode Riwayat memakai huruf kecil kecuali kata pertama', () {
      expect(HistoryFilter.today.label, 'Hari ini');
      expect(HistoryFilter.week.label, 'Minggu ini');
      expect(HistoryFilter.month.label, 'Bulan ini');
    });

    test('status anggaran punya label pendek untuk chip', () {
      expect(BudgetStatus.safe.shortLabel, 'Aman');
      expect(BudgetStatus.tight.shortLabel, 'Mulai seret');
      expect(BudgetStatus.broke.shortLabel, 'Jebol');
    });
  });

  group('Gabungkan kategori (v6.2)', () {
    TxCategory cat(String id, {String? parent, TxType type = TxType.expense}) =>
        TxCategory(
            id: id,
            name: id,
            type: type,
            icon: 'other',
            color: 0xFF000000,
            parentId: parent);

    AppStore withCats() {
      final s = storeWith([acc('a')], [
        tx('1', TxType.expense, 10000, 'a', cat: 'makan'),
        tx('2', TxType.expense, 20000, 'a', cat: 'cafe'),
        tx('3', TxType.expense, 30000, 'a', cat: 'cafe'),
      ]);
      s.categories = [
        cat('pokok'),
        cat('makan', parent: 'pokok'),
        cat('hiburan'),
        cat('cafe', parent: 'hiburan'),
        cat('gaji', type: TxType.income),
      ];
      return s;
    }

    test('hitung transaksi per kategori', () {
      final c = withCats().categoryTxCounts();
      expect(c['makan'], 1);
      expect(c['cafe'], 2);
      expect(c.containsKey('pokok'), false);
    });

    test('semua transaksi pindah dan total tidak berubah', () {
      final s = withCats();
      final before = s.transactions.fold<double>(0, (a, t) => a + t.amount);
      expect(s.mergeCategory('cafe', 'makan'), isNull);
      expect(s.categoryById('cafe'), isNull);
      expect(s.transactions.every((t) => t.categoryId == 'makan'), true);
      expect(s.transactions.fold<double>(0, (a, t) => a + t.amount), before);
      expect(s.categoryTxCounts()['makan'], 3);
    });

    test('transaksi dibagi: bagian yang sama dijumlahkan', () {
      final s = withCats();
      s.transactions = [
        Transaction(
            id: 'sp',
            title: 'bagi',
            amount: 10000,
            type: TxType.expense,
            categoryId: 'cafe',
            accountId: 'a',
            date: DateTime(2026, 10, 2),
            splits: const [TxSplit('cafe', 6000), TxSplit('makan', 4000)]),
      ];
      expect(s.mergeCategory('cafe', 'makan'), isNull);
      final t = s.transactions.single;
      expect(t.categoryId, 'makan');
      expect(t.splits.length, 1);
      expect(t.splits.single.categoryId, 'makan');
      expect(t.splits.single.amount, 10000);
    });

    test('berulang, template, anggaran, dan golongan ikut pindah', () {
      final s = withCats();
      s.recurring = [
        RecurringRule(
            id: 'r',
            title: 'kopi',
            amount: 1000,
            type: TxType.expense,
            categoryId: 'cafe',
            accountId: 'a',
            frequency: Frequency.monthly,
            start: DateTime(2026, 1, 1),
            generated: 3),
      ];
      s.templates = [
        const TxTemplate(
            id: 't',
            title: 'kopi',
            amount: 1000,
            type: TxType.expense,
            categoryId: 'cafe',
            accountId: 'a'),
      ];
      s.settings.categoryBudgets = {'cafe': 100000, 'makan': 50000};
      s.settings.spendKinds['cafe'] = 'want';
      expect(s.mergeCategory('cafe', 'makan'), isNull);
      expect(s.recurring.single.categoryId, 'makan');
      expect(s.recurring.single.generated, 3);
      expect(s.templates.single.categoryId, 'makan');
      expect(s.settings.categoryBudgets, {'makan': 150000});
      expect(s.settings.spendKinds.containsKey('cafe'), false);
    });

    test('kategori utama pindah bersama sub-kategorinya', () {
      final s = withCats();
      expect(s.mergeCategory('hiburan', 'pokok'), isNull);
      expect(s.categoryById('hiburan'), isNull);
      expect(s.categoryById('cafe')!.parentId, 'pokok');
    });

    test('gabungan yang tidak masuk akal ditolak dan data tidak berubah', () {
      final s = withCats();
      expect(s.mergeCategory('cafe', 'cafe'), isNotNull);
      expect(s.mergeCategory('cafe', 'gaji'), isNotNull);
      expect(s.mergeCategory('hiburan', 'cafe'), isNotNull);
      expect(s.mergeCategory('hiburan', 'makan'), isNotNull);
      expect(s.mergeCategory('tidak-ada', 'makan'), isNotNull);
      expect(s.categories.length, 5);
      expect(s.categoryTxCounts()['cafe'], 2);
    });
  });

  group('Beranda baru (v7.0.0)', () {
    test('kartu terikat kejadian ditutup sekali, kartu lain muncul lagi besok', () {
      const closed = '2026-10-01';
      const later = '2026-10-20';
      final d = {
        for (final id in [
          'recap_2026_9',
          'proj_a1_10',
          'event_e1_80',
          'bill_r1_123',
          'inst_456',
          'cc_a2_789',
          'unusual_cafe_2026_10',
          'save_fail',
          'pend_full',
          'rates',
          'debt_d1',
          'goal_g1',
        ])
          id: closed
      };
      for (final id in [
        'recap_2026_9',
        'proj_a1_10',
        'event_e1_80',
        'bill_r1_123',
        'inst_456',
        'cc_a2_789',
        'unusual_cafe_2026_10',
      ]) {
        expect(insightHidden(d, id, later), true, reason: id);
        expect(insightHidden(d, id, closed), true, reason: id);
      }
      for (final id in ['save_fail', 'pend_full', 'rates', 'debt_d1', 'goal_g1']) {
        expect(insightHidden(d, id, later), false, reason: id);
        expect(insightHidden(d, id, closed), true, reason: id);
      }
      expect(insightHidden(<String, String>{}, 'recap_2026_9', later), false);
    });

    test('belanja tinggi punya id per kategori per bulan', () {
      expect(unusualInsightId('cafe', DateTime(2026, 10, 3)), 'unusual_cafe_2026_10');
      expect(unusualInsightId('cafe', DateTime(2026, 11, 3)), 'unusual_cafe_2026_11');
      expect(unusualInsightId('cafe', DateTime(2026, 10, 28)),
          unusualInsightId('cafe', DateTime(2026, 10, 3)));
    });

    test('catatan tutup lama dibuang, yang baru tetap', () {
      final out = pruneDismissedInsights({
        'recap_2026_7': '2026-07-01',
        'rates': '2026-10-27',
        'bill_x_1': '2026-09-10',
      }, DateTime(2026, 10, 28));
      expect(out.containsKey('recap_2026_7'), false);
      expect(out.keys.toSet(), {'rates', 'bill_x_1'});
    });

    test('dismissInsight menyimpan tutup sekali dan ikut ke JSON', () {
      final s = storeWith([acc('a', initial: 1000)]);
      s.settings.dismissedInsights = {'recap_2026_1': '2020-01-01'};
      s.dismissInsight('recap_2026_9');
      expect(s.settings.dismissedInsights.containsKey('recap_2026_9'), true);
      expect(s.settings.dismissedInsights.containsKey('recap_2026_1'), false);
      final back = AppSettings.fromJson(s.settings.toJson());
      expect(insightHidden(back.dismissedInsights, 'recap_2026_9', '2099-01-01'), true);
    });

    test('hitungan petunjuk Catat cepat: data lama terbaca, tidak ditulis saat 0', () {
      expect(AppSettings.fromJson(<String, dynamic>{}).quickHintSeen, 0);
      expect(AppSettings().toJson().containsKey('quickHintSeen'), false);
      final s = storeWith([acc('a', initial: 1000)]);
      for (var i = 0; i < 6; i++) {
        s.bumpQuickHint();
      }
      expect(s.settings.quickHintSeen, kQuickHintMax);
      expect(AppSettings.fromJson(s.settings.toJson()).quickHintSeen, kQuickHintMax);
    });

    test('catatan golongan melewati pemasukan', () {
      expect(spendKindOver(1000000, 1040000, 300000), (104, true));
      expect(spendKindOver(1000000, 1300000, 100000), (130, false));
      expect(spendKindOver(1000000, 900000, 100000), isNull);
      expect(spendKindOver(1000000, 1003000, 0), isNull);
      expect(spendKindOver(0, 500000, 0), isNull);
    });
  });

  group('Tanggal ke depan (v7.0.1)', () {
    test('batas tanggal transaksi biasa: 60 hari dari hari ini', () {
      final last = latestTxDate(DateTime(2026, 10, 31, 18, 2));
      expect(last, DateTime(2026, 12, 30));
      expect(DateTime(2026, 11, 1).isAfter(last), false);
      expect(DateTime(2027, 1, 5).isAfter(last), true);
    });

    test('pemasukan bertanggal 1 Nov: tidak masuk Oktober, masuk November, tetap menambah saldo', () {
      final now = DateTime(2026, 10, 31, 18);
      final s = storeWith([acc('a', initial: 1000000)], [
        tx('g', TxType.income, 7500000, 'a', date: DateTime(2026, 11, 1, 18)),
      ]);
      final oct = DateTimeRange(start: DateTime(2026, 10, 1), end: DateTime(2026, 11, 1));
      final nov = DateTimeRange(start: DateTime(2026, 11, 1), end: DateTime(2026, 12, 1));
      expect(s.sumIDR(TxType.income, oct), 0);
      expect(s.sumIDR(TxType.income, nov), 7500000);
      // Aturan lama tidak berubah: saldo menghitung semua transaksi.
      expect(s.balanceOf('a'), 8500000);
      // Jatah hari ini tidak tersentuh oleh transaksi esok hari.
      expect(s.safeToSpend(now).spentToday, 0);
    });
  });

  group('Pengenal app bank per segmen paket (v7.0.2)', () {
    test('app bank dan e-wallet yang dikenal tetap cocok', () {
      expect(appLabelForPackage('com.gojek.gopay'), 'GoPay');
      expect(appLabelForPackage('com.gojek.app'), 'GoPay');
      expect(appLabelForPackage('id.dana'), 'DANA');
      expect(appLabelForPackage('ovo.id'), 'OVO');
      expect(appLabelForPackage('com.shopee.id'), 'ShopeePay');
      expect(appLabelForPackage('com.bca.mybca.omni.android'), 'myBCA');
      expect(appLabelForPackage('com.bca'), 'BCA');
      expect(appLabelForPackage('com.jago.digitalBanking'), 'Jago');
      expect(appLabelForPackage('id.co.bri.brimo'), 'BRImo');
      expect(appLabelForPackage('id.bmri.livin'), 'Livin Mandiri');
      expect(appLabelForPackage('com.telkom.mwallet'), 'LinkAja');
    });

    test('nama paket yang hanya memuat kata kunci di tengah kata tidak dianggap bank', () {
      // Dulu: lenovo -> OVO, danamon -> DANA, bluetooth -> blu.
      expect(appLabelForPackage('com.lenovo.vantage'), 'vantage');
      expect(appLabelForPackage('id.co.danamon.mobile'), 'mobile');
      expect(appLabelForPackage('com.android.bluetooth'), 'bluetooth');
      expect(appLabelForPackage('com.flipboard.app'), 'app');
    });

    test('app non-bank bisa diabaikan, app bank tidak', () {
      final s = storeWith([acc('a', initial: 1000)]);
      expect(s.canIgnoreCaptureApp('com.lenovo.vantage'), true);
      expect(s.canIgnoreCaptureApp('id.co.danamon.mobile'), true);
      expect(s.canIgnoreCaptureApp('id.dana'), false);
      expect(s.canIgnoreCaptureApp('com.gojek.gopay'), false);
    });
  });

  group('Form Catat rapi (v7.1.0)', () {
    List<TxCategory> cats() => [
          TxCategory(id: 'pokok', name: 'Kebutuhan Pokok 📅', type: TxType.expense, icon: 'home', color: 0),
          TxCategory(id: 'makan', name: 'Makan dan Minum 🍲', type: TxType.expense, icon: 'food', color: 0, parentId: 'pokok'),
          TxCategory(id: 'transport', name: 'Transportasi 🚕', type: TxType.expense, icon: 'car', color: 0, parentId: 'pokok'),
          TxCategory(id: 'hiburan', name: 'Hiburan dan Gaya Hidup 🛍️', type: TxType.expense, icon: 'bag', color: 0),
          TxCategory(id: 'ent', name: 'Entertainment (Subscription Film, Spotify, Game) 🎫', type: TxType.expense, icon: 'movie', color: 0, parentId: 'hiburan'),
          TxCategory(id: 'shop', name: 'Shopping (Baju, Celana, Hobi) 🛍️', type: TxType.expense, icon: 'bag', color: 0, parentId: 'hiburan'),
          TxCategory(id: 'cafe', name: 'Cafe / Restaurant ☕', type: TxType.expense, icon: 'coffee', color: 0, parentId: 'hiburan'),
          TxCategory(id: 'cicilan', name: 'Cicilan & Utang 💳', type: TxType.expense, icon: 'card', color: 0),
          TxCategory(id: 'main_inc', name: 'Main Income', type: TxType.income, icon: 'salary', color: 0),
          TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'salary', color: 0, parentId: 'main_inc'),
        ];

    test('fitur Nominal biasa mati bawaannya; data lama tetap terbaca', () {
      expect(AppSettings().feature('nominal'), false);
      expect(AppSettings.fromJson(<String, dynamic>{}).feature('nominal'), false);
      // Data lama dengan pilihan fitur lain: tetap terbaca, nominal tetap mati.
      final old = AppSettings.fromJson({
        'features': {'cicilan': false, 'target': true}
      });
      expect(old.feature('cicilan'), false);
      expect(old.feature('target'), true);
      expect(old.feature('nominal'), false);
      // Bawaan tidak ditulis ke JSON.
      expect(AppSettings().toJson().containsKey('features'), false);
      // Dinyalakan: tersimpan dan kembali.
      final on = AppSettings()..features['nominal'] = true;
      final back = AppSettings.fromJson(on.toJson());
      expect(back.feature('nominal'), true);
      // Setiap fitur di layar Fitur punya nilai bawaan.
      for (final (id, _, _) in kFeatureList) {
        expect(kFeatureDefaults.containsKey(id), true, reason: id);
      }
    });

    test('deretan kategori: paling banyak 5, yang dipin di depan', () {
      final s = storeWith([acc('a', initial: 1000000)], [
        for (var i = 0; i < 6; i++)
          tx('m$i', TxType.expense, 20000, 'a', cat: 'makan', date: DateTime.now().subtract(Duration(days: i))),
        for (var i = 0; i < 3; i++)
          tx('t$i', TxType.expense, 10000, 'a', cat: 'transport', date: DateTime.now().subtract(Duration(days: i))),
      ]);
      s.categories = cats();
      var ids = s.frequentCategories(TxType.expense, limit: kCatStripSlots);
      expect(ids.length, kCatStripSlots);
      expect(ids.first, 'makan');
      expect(ids[1], 'transport');
      s.settings.pinnedCats = ['shop'];
      ids = s.frequentCategories(TxType.expense, limit: kCatStripSlots);
      expect(ids.first, 'shop');
      expect(ids.length, kCatStripSlots);
      expect(ids.toSet().length, ids.length);
    });

    test('panel kategori: kolom kanan memakai grup yang diketuk, lalu grup kategori terpilih', () {
      final s = storeWith([acc('a', initial: 1000)]);
      s.categories = cats();
      expect(catPanelGroup(s, TxType.expense, 'shop', null), 'hiburan');
      expect(catPanelGroup(s, TxType.expense, 'shop', 'pokok'), 'pokok');
      expect(catPanelGroup(s, TxType.expense, 'cicilan', null), 'cicilan');
      expect(catPanelGroup(s, TxType.expense, null, null), 'pokok');
      // Id grup yang tidak ada atau kategori jenis lain: kembali ke bawaan.
      expect(catPanelGroup(s, TxType.expense, 'shop', 'hilang'), 'hiburan');
      expect(catPanelGroup(s, TxType.income, 'shop', null), 'main_inc');
      expect(catPanelGroup(s, TxType.transfer, null, null), isNull);
      expect(catPanelItems(s, 'hiburan'), ['hiburan', 'ent', 'shop', 'cafe']);
      expect(catPanelItems(s, 'cicilan'), ['cicilan']);
    });

    test('isi kurung jadi keterangan kecil', () {
      expect(categoryNameDetail('Shopping (Baju, Celana, Hobi) 🛍️'), 'Baju, Celana, Hobi');
      expect(categoryNameDetail('Bills (Listrik, Air, Kuota) 💡'), 'Listrik, Air, Kuota');
      expect(categoryNameDetail('Cafe / Restaurant ☕'), isNull);
      expect(categoryNameDetail('Lain ()'), isNull);
      expect(shortCategoryName('Shopping (Baju, Celana, Hobi) 🛍️'), startsWith('Shopping'));
    });

    test('baris Detail menulis status di luar jatah supaya tidak tersembunyi', () {
      String sum({String title = '', bool outside = false, bool other = false, bool applies = true}) =>
          txDetailSummary(title: title, outside: outside, otherDetails: other, outsideApplies: applies);
      expect(sum(), 'Catatan, struk, di luar jatah');
      expect(sum(applies: false), 'Catatan atau struk');
      expect(sum(outside: true), 'Di luar jatah harian');
      expect(sum(title: 'Sepatu', outside: true), 'Sepatu · Di luar jatah harian');
      expect(sum(title: 'Sepatu'), 'Sepatu');
      expect(sum(other: true), 'Detail terisi');
      expect(sum(other: true, outside: true), 'Di luar jatah harian');
      // Pemasukan: saklar tidak berlaku, jadi tidak pernah ditulis.
      expect(sum(outside: true, applies: false), 'Catatan atau struk');
    });

    test('tinggi panel keypad tetap, chip nominal menambah 52', () {
      final base = amountPanelHeight(keyH: 48, chips: false);
      expect(base, 4 * 48 + 18 + 2 * kCatStripCellH + 6 + 8 + 20);
      expect(amountPanelHeight(keyH: 48, chips: true), base + 52);
      expect(amountPanelHeight(keyH: 42, chips: false), lessThan(base));
    });

    test('transaksi di luar jatah tetap masuk total pengeluaran', () {
      final now = DateTime.now();
      final t = Transaction(
          id: 'o',
          title: 'Sepatu',
          amount: 300000,
          type: TxType.expense,
          categoryId: 'shop',
          accountId: 'a',
          date: now,
          outside: true);
      final s = storeWith([acc('a', initial: 1000000)], [t]);
      s.categories = cats();
      final range = DateTimeRange(start: DateTime(now.year, now.month, now.day), end: DateTime(now.year, now.month, now.day + 1));
      expect(s.sumIDR(TxType.expense, range), 300000);
      expect(s.balanceOf('a'), 700000);
    });
  });

  group('Maskot dan paket gaya dihapus (v7.2.0)', () {
    test('pengaturan lama dengan maskot dan paket gaya tetap terbaca', () {
      final old = AppSettings.fromJson({
        'homeMaskot': false,
        'homeRitme': false,
        'stylePack': 'merah',
        'packMotif': false,
        'mascotSkin': 'custom',
        'packTone': false,
        'mascotCustomPath': '/data/maskot_1.jpg',
        'accentIndex': 2,
        'themeMode': 'dark',
        'iconStyle': 'mono',
      });
      // Pilihan lain tetap terbaca seperti biasa.
      expect(old.homeRitme, false);
      expect(old.accentIndex, 2);
      expect(old.themeMode, 'dark');
      expect(old.iconStyle, 'mono');
      // Kunci yang dihapus tidak ditulis lagi.
      final j = old.toJson();
      for (final k in ['homeMaskot', 'stylePack', 'packMotif', 'mascotSkin', 'packTone', 'mascotCustomPath']) {
        expect(j.containsKey(k), false, reason: k);
      }
      // Tema hanya mode dan warna utama.
      expect(themeKey(old), 'dark:2');
    });

    test('warna dasar selalu Klasik, ikut Terang/Gelap', () {
      final was = C.isDark;
      C.isDark = false;
      expect(C.bg, const Color(0xFFF8F9FA));
      C.isDark = true;
      expect(C.bg, const Color(0xFF121316));
      C.isDark = was;
    });

    test('widget selalu tampilan bersih tanpa maskot', () {
      final s = storeWith([acc('a', initial: 1000000)]);
      final w = s.widgetData();
      expect(w['w_pack'], 'classic');
      expect(w['w_skin'], 'classic');
      expect(w['w_skin_path'], '');
      expect(MascotMood.values.map((m) => m.name), contains(w['w_mood']));
    });
  });

  group('Utang, Patungan, Acara, Tunda beli dihapus (v7.3.0)', () {
    test('catatan lama tetap terbaca dan tersimpan apa adanya', () {
      final s = storeWith([acc('a', initial: 1000000)], [
        Transaction(
            id: 't1',
            title: 'Makan di Bali',
            amount: 50000,
            type: TxType.expense,
            categoryId: 'makan',
            accountId: 'a',
            date: DateTime(2026, 12, 21),
            eventId: 'bali'),
      ]);
      s.debts = [
        Debt(id: 'd', person: 'Ani', theyOwe: false, amount: 50000, date: DateTime(2026, 10, 1), due: DateTime.now().add(const Duration(days: 2))),
      ];
      s.events = [TxEvent(id: 'bali', name: 'Trip Bali', start: DateTime(2026, 12, 20), budget: 3000000)];
      s.waitItems = [WaitItem(id: 'w', name: 'Sepatu', price: 900000, createdAt: DateTime(2026, 12, 1))];
      final s2 = AppStore();
      s2.importJson(s.exportJson());
      expect(s2.debts.single.person, 'Ani');
      expect(s2.events.single.name, 'Trip Bali');
      expect(s2.waitItems.single.price, 900000);
      expect(s2.transactions.single.eventId, 'bali');
      // Uang di transaksi tetap terhitung seperti biasa.
      expect(s2.balanceOf('a'), 950000);
    });

    test('utang jatuh tempo tidak lagi mengurangi Aman dibelanjakan', () {
      final now = DateTime.now();
      final s = storeWith([acc('a', initial: 3000000)]);
      final before = s.safeToSpend(now);
      s.debts = [
        Debt(id: 'd', person: 'Ani', theyOwe: false, amount: 500000, date: now, due: now.add(const Duration(days: 1))),
      ];
      final after = s.safeToSpend(now);
      expect(after.perDay, before.perDay);
      expect(after.parts.map((p) => p.$1), isNot(contains('Utang jatuh tempo')));
      // Kartu "Perlu perhatian" juga tidak bertambah.
      expect(s.insights(now).length, storeWith([acc('a', initial: 3000000)]).insights(now).length);
    });

    test('pilihan fitur dan notifikasi lama diabaikan, tidak ditulis lagi', () {
      final old = AppSettings.fromJson({
        'features': {'utang': false, 'patungan': true, 'acara': false, 'tunda': true},
        'notifDebt': false,
      });
      final j = old.toJson();
      expect(j.containsKey('features'), false);
      expect(j.containsKey('notifDebt'), false);
      expect(kFeatureList.map((f) => f.$1).toList(), ['cicilan', 'target', 'nominal']);
    });
  });

  group('Nama Kept (v7.4.0)', () {
    test('nama tampilan bawaan jadi Kept, termasuk data lama bertulisan Infinity', () {
      expect(AppSettings().displayName, 'Kept');
      expect(kDefaultDisplayName, 'Kept');
      final j = AppSettings().toJson();
      j['displayName'] = 'Infinity';
      expect(AppSettings.fromJson(j).displayName, 'Kept');
      j['displayName'] = 'Jose';
      expect(AppSettings.fromJson(j).displayName, 'Jose');
      j['displayName'] = '  ';
      expect(AppSettings.fromJson(j).displayName, 'Kept');
      j.remove('displayName');
      expect(AppSettings.fromJson(j).displayName, 'Kept');
    });

    test('terjemahan tidak lagi menyebut Infinity, kecuali folder Download/Infinity', () {
      final re = RegExp(r'(?<!Download/)\bInfinity\b');
      for (final e in kEnStrings.entries) {
        // Satu-satunya yang boleh: jawaban Bantuan yang menjelaskan nama lama.
        if (e.key.startsWith('Infinity berganti nama jadi Kept')) continue;
        expect(re.hasMatch(e.key), isFalse, reason: e.key);
        expect(re.hasMatch(e.value), isFalse, reason: e.value);
        expect(re.hasMatch(kZhStrings[e.key]!), isFalse, reason: e.key);
      }
      // folder backup sengaja tetap, supaya backup lama tetap ditemukan
      expect(kEnStrings.keys.any((k) => k.contains('Download/Infinity')), isTrue);
    });

    test('penanda di file backup tetap sama, jadi backup lama dan baru saling terbaca', () {
      final st = AppStore()..clearAll();
      final j = jsonDecode(st.exportJson()) as Map;
      expect(j['app'], 'Infinity');
      final back = AppStore()..clearAll();
      back.importJson(st.exportJson());
      expect(back.accounts.length, st.accounts.length);
    });
  });

  group('Pratinjau web (v7.4.1)', () {
    test('contoh mengisi data hanya kalau belum ada transaksi', () {
      final s = AppStore()..clearAll();
      expect(applyWebPreview(s, const {}), isFalse);
      expect(s.transactions, isEmpty);
      expect(applyWebPreview(s, const {'contoh': ''}), isTrue);
      expect(s.transactions, isNotEmpty);
      expect(s.settings.onboarded, isTrue);
      final n = s.transactions.length;
      // data yang sudah ada tidak pernah ditimpa
      expect(applyWebPreview(s, const {'contoh': ''}), isFalse);
      expect(s.transactions.length, n);
    });

    test('tema dan bahasa dari alamat, nilai asing diabaikan', () {
      final s = AppStore()..clearAll();
      expect(applyWebPreview(s, const {'tema': 'gelap', 'bahasa': 'en'}), isTrue);
      expect(s.settings.themeMode, 'dark');
      expect(s.settings.lang, 'en');
      expect(applyWebPreview(s, const {'tema': 'ungu', 'bahasa': 'fr'}), isFalse);
      expect(s.settings.themeMode, 'dark');
      expect(s.settings.lang, 'en');
      applyWebPreview(s, const {'tema': 'terang', 'bahasa': 'zh'});
      expect(s.settings.themeMode, 'light');
      expect(s.settings.lang, 'zh');
    });

    test('penanda penulis jejak di HP tetap berbentuk p<pid>', () {
      expect(DataFile.who, startsWith('p'));
    });
  });

  group('Tulisan rapi (v7.5.0)', () {
    test('istilah seragam di semua teks (lihat docs/TULISAN.md)', () {
      final banned = <String, RegExp>{
        'pakai "jatah harian" atau "Sisa jatah"': RegExp(r'Aman dibelanjakan'),
        'pakai "aplikasi"': RegExp(r'\b[Aa]pp\b'),
        'pakai "catat cepat"': RegExp(r'\b[Tt]emplate\b'),
        'pakai "anggaran"': RegExp(r'\bbudget\b'),
        'pakai "perbarui" atau "unggah"': RegExp(r'\b([Uu]pdate|[Uu]pload)\b'),
        'pakai "ketuk"': RegExp(r'\b[Tt]ekan\b'),
        'pakai "…"': RegExp(r'\.\.\.'),
        'pakai "dihapus" atau "dipasang"': RegExp(r'di-uninstall|di-install'),
      };
      for (final k in kEnStrings.keys) {
        for (final e in banned.entries) {
          expect(e.value.hasMatch(k), isFalse, reason: '${e.key}: $k');
        }
      }
    });

    test('tidak ada teks yang dibuka dengan emoji', () {
      // 23E9 sampai 23FF memuat jam weker, yang dulu lolos dari tes ini.
      final emoji = RegExp(r'^[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B50}\u{23E9}-\u{23FF}]', unicode: true);
      for (final k in kEnStrings.keys) {
        expect(emoji.hasMatch(k), isFalse, reason: k);
      }
    });

    test('status anggaran di notifikasi tenang dan tanpa emoji', () {
      expect(BudgetStatus.safe.message, 'Masih aman');
      expect(BudgetStatus.tight.message, 'Mulai menipis');
      expect(BudgetStatus.broke.message, 'Sudah lewat batas');
      for (final b in BudgetStatus.values) {
        expect(b.message, isNot(contains('!')));
      }
    });

    test('teks yang dulu belum diterjemahkan sekarang punya terjemahan', () {
      for (final k in [
        'Mode pencatatan',
        'Cara mengaktifkan',
        'Akses notifikasi aktif',
        'Jejak penyimpanan',
        'Pengeluaran per kategori',
        'Daftar transaksi',
        'Sisa jatah · {0}',
        'Kenapa namanya sekarang Kept?',
      ]) {
        expect(kEnStrings[k], isNotNull, reason: k);
        expect(kZhStrings[k], isNotNull, reason: k);
      }
      addTearDown(() => gLang.value = AppLang.id);
      gLang.value = AppLang.en;
      expect(tr('Sisa jatah hari ini'), 'Allowance left today');
      expect(tr('Catat cepat'), 'Quick add');
      gLang.value = AppLang.zh;
      expect(tr('Sisa jatah hari ini'), '今日剩余额度');
    });

  });

  group('Tampilan rapi (v7.6.0)', () {
    Future<void> pumpUi(WidgetTester tester, Widget Function(BuildContext ctx) build) =>
        tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: SingleChildScrollView(
                    child: Builder(builder: (ctx) => build(ctx))))));

    testWidgets('transaksi dalam satu kartu: garis pemisah di antara baris, baris minimal 60', (tester) async {
      final s = storeWith([acc('a', initial: 100000)], [
        tx('t1', TxType.expense, 24000, 'a', title: 'Kopi', date: DateTime(2026, 12, 17, 9)),
        tx('t2', TxType.expense, 17000, 'a', title: 'Ojol', date: DateTime(2026, 12, 17, 8)),
        tx('t3', TxType.income, 50000, 'a', title: 'Bonus', date: DateTime(2026, 12, 16, 8)),
      ]);
      await pumpUi(tester, (ctx) => TxGroup(children: [
            for (final t in s.transactions) txTile(ctx, s, t, showDate: true),
          ]));
      expect(find.byType(Divider), findsNWidgets(2));
      for (var i = 0; i < 3; i++) {
        final h = tester.getSize(find.byType(Dismissible).at(i)).height;
        expect(h, greaterThanOrEqualTo(kTxRowMinHeight));
        expect(h, lessThan(80));
      }
    });

    testWidgets('Riwayat: satu kepala dan satu kartu per hari', (tester) async {
      final s = storeWith([acc('a', initial: 100000)], [
        tx('t1', TxType.expense, 24000, 'a', date: DateTime(2026, 12, 17, 9)),
        tx('t2', TxType.expense, 17000, 'a', date: DateTime(2026, 12, 17, 8)),
        tx('t3', TxType.expense, 5000, 'a', date: DateTime(2026, 12, 15, 8)),
      ]);
      await pumpUi(tester,
          (ctx) => Column(children: groupedTxWidgets(ctx, s, s.transactions)));
      expect(find.byType(TxDaySection), findsNWidgets(2));
      final cards =
          tester.widgetList<TxGroup>(find.byType(TxGroup)).toList();
      expect([for (final c in cards) c.children.length], [2, 1]);
      expect(find.text('-Rp 41.000'), findsOneWidget);
    });

    testWidgets('anggaran per kategori: nama panjang tidak dipotong, jumlah di baris sendiri', (tester) async {
      const cat = TxCategory(
          id: 'pokok',
          name: 'Kesehatan dan Kebersihan Rumah Tangga',
          type: TxType.expense,
          icon: 'health',
          color: 0xFFEF5350);
      await pumpUi(tester, (ctx) => const CatBudgetRow(
          cat: cat, spent: 45000, limit: 1600000, elapsed: 0.5));
      final name = tester.widget<m.Text>(find.text('Kesehatan dan Kebersihan Rumah Tangga'));
      expect(name.maxLines, isNull);
      expect(name.overflow, isNull);
      expect(find.text('${money(45000)} dari ${money(1600000)}'), findsOneWidget);
      expect(find.text('▼ Hemat'), findsOneWidget);
    });

    test('istilah baru punya terjemahan, istilah lama sudah tidak dipakai', () {
      for (final k in ['Sisa anggaran', '{0} dari {1}', 'Pilih periode']) {
        expect(kEnStrings[k], isNotNull, reason: k);
        expect(kZhStrings[k], isNotNull, reason: k);
      }
      // Tidak ditulis utuh: tool/i18n/gen.py memindai tests/ juga, jadi kunci
      // yang ditulis lengkap di sini dianggap masih dipakai dan tidak dibuang.
      expect(kEnStrings.keys.where((k) => k.endsWith(' kuota')), isEmpty);
      expect(
          kEnStrings.keys
              .where((k) => k.startsWith('Semua ') && k.endsWith(' tagihan')),
          isEmpty);
    });

    testWidgets('chip Pengeluaran/Pemasukan menyusut ke isinya dan berdampingan', (tester) async {
      await pumpUi(tester, (ctx) => ChoiceChipRow<TxType>(
            values: const [TxType.expense, TxType.income],
            selected: TxType.expense,
            labelOf: (t) => t.label,
            onChanged: (_) {},
          ));
      final a = tester.getRect(find.text('Pengeluaran'));
      final b = tester.getRect(find.text('Pemasukan'));
      expect(a.top, b.top);
      expect(b.left, greaterThan(a.right));
    });

    test('angka uang memakai digit selebar sama', () {
      expect(kTabular.length, 1);
      expect(kTabular.first.feature, 'tnum');
    });
  });

  group('Perapian lanjutan (v7.7.0)', () {
    // Menggantikan tes v6.2 "nominal pengeluaran netral": keputusan Jose
    // 21 Des 2026, nominal setiap transaksi pengeluaran merah.
    test('nominal pengeluaran merah di semua tempat yang memakai amountColor', () {
      expect(TxType.expense.amountColor, C.redDark);
      expect(TxType.income.amountColor, C.income);
      expect(TxType.transfer.amountColor, C.blueDark);
    });

    test('w800 dan w900 hanya tersisa di gambar Rekap cerita, gambar bagikan, PDF, dan logo', () {
      const boleh = {
        '51_bagikan_ringkasan.dart',
        '58_rekap_cerita.dart',
        '62_laporan_pdf.dart',
        '67_logo_gerak.dart',
      };
      final berat = RegExp(r'FontWeight\.w[89]00');
      final temuan = <String>[];
      for (final f in Directory('lib/src').listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (!name.endsWith('.dart') || boleh.contains(name)) continue;
        final lines = f.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (berat.hasMatch(lines[i])) temuan.add('$name:${i + 1}');
        }
      }
      expect(temuan, isEmpty);
    });

    testWidgets('ringkasan Riwayat: pemasukan tetap hijau walau warna aksen diganti', (tester) async {
      final before = C.accentIndex;
      addTearDown(() => C.accentIndex = before);
      C.accentIndex = 2; // Biru
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: const HistorySummaryCard(income: 7500000, expense: 693990))));
      final inc = tester.widget<m.Text>(find.text(money(7500000)));
      final exp = tester.widget<m.Text>(find.text(money(693990)));
      expect(inc.style!.color, C.income);
      expect(inc.style!.color, isNot(C.accentDark));
      expect(exp.style!.color, C.carbon);
    });
  });

  group('Riwayat ringan (v7.7.1)', () {
    testWidgets('3.000 transaksi: hanya hari yang dekat layar yang disusun', (tester) async {
      final s = storeWith([acc('a', initial: 100000)], [
        for (var i = 0; i < 3000; i++)
          tx('t$i', TxType.expense, 1000, 'a',
              date: DateTime(2026, 12, 20 - i ~/ 3, 9)),
      ]);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Builder(
                  builder: (ctx) => ListView(
                      children: groupedTxWidgets(ctx, s, s.transactions))))));
      final built = tester.widgetList(find.byType(Dismissible, skipOffstage: false)).length;
      expect(built, greaterThan(0));
      expect(built, lessThan(60));
    });
  });

  group('Halaman daftar rapi (v7.8.0)', () {
    Future<void> show(WidgetTester tester, Widget w) => tester.pumpWidget(
        MaterialApp(home: Scaffold(body: SingleChildScrollView(child: w))));

    test('nominal bertanda: minus keluar, plus masuk, transfer dan nol tanpa tanda', () {
      expect(signedAmount(TxType.expense, 54990), '-${money(54990)}');
      expect(signedAmount(TxType.income, 7500000), '+${money(7500000)}');
      expect(signedAmount(TxType.transfer, 300000), money(300000));
      expect(signedAmount(TxType.expense, 0), money(0));
    });

    testWidgets('transaksi berulang: hanya nominal yang berwarna', (tester) async {
      final r = RecurringRule(
          id: 'r',
          title: 'Langganan Musik',
          amount: 54990,
          type: TxType.expense,
          accountId: 'a',
          frequency: Frequency.monthly,
          start: DateTime(2027, 1, 15));
      await show(tester, RecurringRowText(rule: r, currency: 'IDR'));
      final amount = tester.widget<m.Text>(find.text('-${money(54990)}'));
      final freq = tester.widget<m.Text>(find.text(' · Bulanan'));
      expect(amount.style!.color, C.redDark);
      expect(freq.style!.color, C.muted);

      r.active = false;
      await show(tester, RecurringRowText(rule: r, currency: 'USD'));
      expect(find.text('Dijeda'), findsOneWidget);
    });

    testWidgets('kategori: induk dan sub dalam satu kartu, mengetuk baris membuka yang diketuk', (tester) async {
      TxCategory cat(String id, String name) => TxCategory(
          id: id,
          name: name,
          type: TxType.expense,
          icon: 'other',
          color: 0xFFFB8C00);
      final opened = <String>[];
      await show(
          tester,
          CategoryGroup(
            top: cat('pokok', 'Kebutuhan Pokok'),
            children: [cat('makan', 'Makan'), cat('kos', 'Kos')],
            counts: const {'makan': 2},
            onEdit: (c) => opened.add(c.id),
          ));
      expect(find.byType(TxGroup), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));
      expect(find.text('2 transaksi'), findsOneWidget);
      expect(find.text('Belum dipakai'), findsNWidgets(2));
      for (final row in tester.widgetList(find.byType(GroupRow))) {
        expect(tester.getSize(find.byWidget(row)).height,
            greaterThanOrEqualTo(48));
      }
      await tester.tap(find.text('Kos'));
      await tester.tap(find.text('Kebutuhan Pokok'));
      expect(opened, ['kos', 'pokok']);
    });

    testWidgets('akun: masih bisa diurutkan dengan menarik pegangan', (tester) async {
      final s = storeWith([acc('a'), acc('b'), acc('c')]);
      await tester.pumpWidget(MaterialApp(home: AccountsPage(store: s)));
      final handle = find.byIcon(Icons.drag_indicator_rounded);
      expect(handle, findsNWidgets(3));
      final g = await tester.startGesture(tester.getCenter(handle.first));
      await tester.pump(const Duration(milliseconds: 100));
      await g.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 100));
      await g.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 400));
      await g.up();
      await tester.pumpAndSettle();
      expect([for (final a in s.accounts) a.id], ['b', 'a', 'c']);
    });
  });

  group('Kunci PIN dan perbaikan audit alur (v7.8.1)', () {
    tearDown(() {
      appLock.value = null;
      gPeriodStartDay = 1;
    });

    void lock(String pin) => appLock.value =
        AppLock(pin: pin, onUnlocked: () => appLock.value = null);

    /// Halaman pertama dengan tombol ke [second].
    Widget first(Widget second) => Builder(
        builder: (ctx) => Scaffold(
            body: TextButton(
                onPressed: () => Navigator.of(ctx).push(
                    MaterialPageRoute<void>(builder: (_) => second)),
                child: const m.Text('halaman satu'))));

    test('PIN diminta lagi setelah 30 detik di latar belakang', () {
      final t = DateTime(2026, 12, 22, 8);
      bool at(int s, {String? pin = '1234'}) => lockOnResume(
          pin: pin, pausedAt: t, now: t.add(Duration(seconds: s)));
      expect(at(29), isFalse);
      expect(at(30), isTrue);
      expect(at(3600, pin: null), isFalse);
      expect(lockOnResume(pin: '1234', pausedAt: null, now: t), isFalse);
    });

    testWidgets('layar PIN menutup halaman dan dialog yang terbuka, isian form tetap ada', (tester) async {
      await tester.pumpWidget(InfinityApp(
          home: first(const Scaffold(body: TextField()))));
      await tester.tap(find.text('halaman satu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'nasi goreng');
      showDialog<void>(
          context: tester.element(find.byType(TextField)),
          builder: (_) => const AlertDialog(content: m.Text('saldo 500 ribu')));
      await tester.pumpAndSettle();
      expect(find.text('saldo 500 ribu'), findsOneWidget);

      lock('1234');
      await tester.pumpAndSettle();
      expect(find.text('Masukkan PIN'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('saldo 500 ribu'), findsNothing);

      for (final k in ['1', '2', '3', '4']) {
        await tester.tap(find.text(k));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Masukkan PIN'), findsNothing);
      expect(find.text('saldo 500 ribu'), findsOneWidget);
      expect(find.text('nasi goreng'), findsOneWidget);
    });

    testWidgets('tombol kembali saat terkunci tidak menutup halaman di bawahnya', (tester) async {
      final calls = <MethodCall>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        calls.add(c);
        return null;
      });
      addTearDown(() =>
          messenger.setMockMethodCallHandler(SystemChannels.platform, null));
      Object? handlesBack() => calls
          .lastWhere((c) => c.method == 'SystemNavigator.setFrameworkHandlesBack')
          .arguments;

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(InfinityApp(
          home: first(const Scaffold(body: m.Text('halaman kedua')))));
      await tester.tap(find.text('halaman satu'));
      await tester.pumpAndSettle();
      expect(handlesBack(), isTrue);

      lock('1234');
      await tester.pumpAndSettle();
      expect(handlesBack(), isFalse);
      calls.clear();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(calls.map((c) => c.method), contains('SystemNavigator.pop'));
      expect(find.text('Masukkan PIN'), findsOneWidget);

      appLock.value = null;
      await tester.pumpAndSettle();
      expect(handlesBack(), isTrue);
      expect(find.text('halaman kedua'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('halaman kedua'), findsNothing);
      expect(find.text('halaman satu'), findsOneWidget);
    });

    test('kartu anggaran memakai nama bulan keuangan, sama dengan judul Rencana', () {
      final now = DateTime(2026, 12, 22);
      gPeriodStartDay = 20;
      expect(budgetPeriodText(BudgetPeriod.monthly, now), 'Januari 2027');
      gPeriodStartDay = 1;
      expect(budgetPeriodText(BudgetPeriod.monthly, now), 'Desember 2026');
      expect(budgetPeriodText(BudgetPeriod.yearly, now), 'Tahun 2026');
    });

    testWidgets('saldo akun yang belum punya transaksi langsung jadi saldo awal', (tester) async {
      final s = storeWith([acc('a'), acc('b')], [tx('1', TxType.income, 1000, 'b')]);
      Future<void> setBalance(int i, String value) async {
        await tester.pumpWidget(MaterialApp(
            home: Builder(
                builder: (ctx) => Scaffold(
                    body: TextButton(
                        onPressed: () => showSheet<void>(
                            ctx,
                            AccountEditorSheet(
                                store: s, account: s.accounts[i])),
                        child: const m.Text('Edit'))))));
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).at(1), value);
        await tester.ensureVisible(find.text('Simpan akun'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simpan akun'));
        await tester.pumpAndSettle();
      }

      await setBalance(0, '500000');
      expect(find.text('Saldo berubah'), findsNothing);
      expect(s.balanceOf('a'), 500000);
      expect(s.transactions, hasLength(1));

      // Akun yang sudah punya transaksi tetap ditanya.
      await setBalance(1, '7000');
      expect(find.text('Saldo berubah'), findsOneWidget);
      expect(s.balanceOf('b'), 1000);
    });

    test('dialog hapus akun menyebut semua yang ikut terhapus', () {
      final s = storeWith([acc('a'), acc('b')]);
      expect(s.accountExtras('a'), isEmpty);
      s.recurring = [
        RecurringRule(
            id: 'r',
            title: 'Kiriman',
            amount: 1000,
            type: TxType.transfer,
            accountId: 'b',
            toAccountId: 'a',
            frequency: Frequency.monthly,
            start: DateTime(2027, 1, 15)),
      ];
      s.templates = [
        TxTemplate(
            id: 't',
            title: 'Kopi',
            amount: 24000,
            type: TxType.expense,
            accountId: 'a'),
      ];
      expect(s.accountExtras('a'), ['1 transaksi berulang', '1 catat cepat']);
      expect(s.accountExtras('b'), ['1 transaksi berulang']);
    });

    test('tombol notifikasi: nominal tidak terbaca masuk antrean, tidak dibuang', () {
      final s = storeWith([acc('a')]);
      final r = s.applyCaptureDecisions([
        {
          'decision': 'expense',
          'pkg': 'com.contoh.bank',
          'title': 'Bank Contoh',
          'text': 'Transaksi berhasil',
          'time': DateTime(2026, 12, 22, 8).millisecondsSinceEpoch,
        }
      ]);
      expect(r, (0, 0));
      expect(s.transactions, isEmpty);
      expect(s.pendingCaptures, hasLength(1));
    });

    testWidgets('pembaca layar: tombol Tutup terpisah dari baris Perlu perhatian', (tester) async {
      final handle = tester.ensureSemantics();
      final today = DateTime.now().day;
      final s = storeWith([
        acc('a'),
        Account(
            id: 'cc',
            name: 'Kartu Kredit',
            type: AccountType.credit,
            initialBalance: -504990,
            color: 0xFF000000,
            dueDay: today),
      ]);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
                  child: InsightStrip(store: s)))));
      expect(find.textContaining('Kartu Kredit'), findsWidgets);
      expect(find.bySemanticsLabel('Tutup'), findsWidgets);
      handle.dispose();
    });
  });

  group('Saldo kurang, isian dilanjutkan, tombol simpan (v7.9.0)', () {
    final now = DateTime.now();

    test('peringatan saldo: pengeluaran, transfer, dan limit kartu', () {
      final s = storeWith([
        acc('a', initial: 10000),
        acc('b'),
        Account(id: 'cc', name: 'Kartu', type: AccountType.credit, initialBalance: -900000, color: 0xFF000000, creditLimit: 1000000),
        Account(id: 'cc2', name: 'Tanpa limit', type: AccountType.credit, initialBalance: 0, color: 0xFF000000),
      ]);
      expect(s.fundsWarning(TxType.expense, 'a', 10000), isNull);
      final f = s.fundsWarning(TxType.expense, 'a', 25000)!;
      expect(f.after, -15000);
      expect(f.title(), 'Saldo A di Kept ${money(10000)}');
      expect(f.body(), contains(money(-15000)));
      expect(f.title(hide: true), isNot(contains('Rp')));
      expect(f.body(hide: true), isNot(contains('Rp')));
      expect(s.fundsWarning(TxType.transfer, 'b', 1), isNotNull);
      expect(s.fundsWarning(TxType.income, 'b', 1), isNull);
      expect(s.fundsWarning(TxType.expense, 'b', 0), isNull);
      expect(s.fundsWarning(TxType.expense, 'cc', 100000), isNull);
      final c = s.fundsWarning(TxType.expense, 'cc', 100001)!;
      expect(c.isCredit, isTrue);
      expect(c.body(), contains(money(100000)));
      expect(s.fundsWarning(TxType.expense, 'cc2', 99999999), isNull);
    });

    test('pesan simpan menyebut kategori dan akun', () {
      final s = toko([acc('gopay', initial: 100000), acc('jago')]);
      final keluar = tx('1', TxType.expense, 45000, 'gopay', cat: 'makan', date: now);
      expect(s.savedMessage(keluar, now), '${money(45000)} · Makan dan Minum · GOPAY');
      expect(s.savedMessage(tx('2', TxType.income, 5000, 'jago', cat: 'gaji'), now), '+${money(5000)} · Gaji · JAGO');
      expect(s.savedMessage(tx('3', TxType.transfer, 5000, 'jago', to: 'gopay'), now), '${money(5000)} · JAGO → GOPAY');
      expect(s.savedMessage(tx('4', TxType.expense, 5000, 'jago'), now), contains('Tanpa kategori'));
      // Catat cepat menyimpan tanpa memperingatkan dulu, jadi pesannya yang bilang.
      final f = s.fundsWarning(TxType.expense, 'gopay', 120000);
      expect(s.savedMessage(keluar, now, funds: f), endsWith('\nSaldo GOPAY jadi ${money(-20000)}.'));
    });

    test('kalimat anggaran: "tinggal" kalau masih ada, "lewat" kalau sudah habis', () {
      final s = toko([acc('a', initial: 9000000)], [tx('1', TxType.expense, 500000, 'a', cat: 'makan', date: now)]);
      expect(s.budgetNote(now), isNull);
      s.settings.globalBudget = 1000000;
      expect(s.budgetNote(now), isNull);
      s.transactions.add(tx('2', TxType.expense, 450000, 'a', cat: 'makan', date: now));
      expect(s.budgetNote(now), 'Anggaran bulan ini tinggal ${money(50000)}.');
      s.transactions.add(tx('3', TxType.expense, 70000, 'a', cat: 'makan', date: now));
      expect(s.budgetNote(now), 'Anggaran bulan ini lewat ${money(20000)}.');
      s.settings.hideBalance = true;
      expect(s.budgetNote(now), 'Anggaran bulan ini sudah lewat.');
      expect(budgetStatusText(BudgetStatus.broke, 50000), 'Hampir habis');
      expect(budgetStatusText(BudgetStatus.broke, -1), 'Sudah lewat batas');
      expect(budgetStatusText(BudgetStatus.tight, 50000), 'Mulai menipis');
    });

    testWidgets('form Catat: saldo kurang diperingatkan dulu, lalu bisa disimpan', (tester) async {
      final s = toko([acc('gopay')]);
      await open(tester, s, (c) => openTxForm(c, s));
      await ketik(tester, ['2', '5', '000']);
      final simpan = 'Simpan ${money(25000)}';
      await tester.tap(find.text(simpan));
      await tester.pumpAndSettle();
      expect(s.transactions, isEmpty);
      expect(find.byType(FundsWarningBox), findsOneWidget);
      expect(find.text('Tetap simpan'), findsOneWidget);

      // Nominal diubah: peringatannya hilang dan harus muncul lagi.
      await ketik(tester, ['0']);
      await tester.pumpAndSettle();
      expect(find.byType(FundsWarningBox), findsNothing);
      await tester.tap(find.text('Simpan ${money(250000)}'));
      await tester.pumpAndSettle();
      expect(s.transactions, isEmpty);
      await tester.tap(find.text('Tetap simpan'));
      await tester.pumpAndSettle();
      expect(s.transactions, hasLength(1));
      expect(s.balanceOf('gopay'), -250000);
      expect(find.text('${money(250000)} · Makan dan Minum · GOPAY'), findsOneWidget);
      expect(find.text('Ubah'), findsOneWidget);
    });

    testWidgets('form Catat: ditutup tanpa disimpan, isiannya bisa dilanjutkan', (tester) async {
      final s = toko([acc('gopay', initial: 100000)]);
      var saved = 0;
      await open(tester, s, (c) => openTxForm(c, s, onSaved: () => saved++));

      // Tidak ada isian: ditutup begitu saja.
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Lanjutkan'), findsNothing);

      await tester.tap(find.text('mulai'));
      await tester.pumpAndSettle();
      await ketik(tester, ['4', '5', '000']);
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(s.transactions, isEmpty);
      expect(find.text('${money(45000)} belum disimpan'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();
      expect(find.text('45.000'), findsOneWidget);
      // Ditutup lagi lewat tombol kembali: ditawarkan lagi.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan ${money(45000)}'));
      await tester.pumpAndSettle();
      expect(s.transactions.single.amount, 45000);
      expect(saved, 1);
    });

    testWidgets('membetulkan kategori ikut membetulkan judul yang terisi otomatis', (tester) async {
      final s = toko([acc('gopay', initial: 100000)]);
      s.categories.add(TxCategory(id: 'jalan', name: 'Transportasi 🚕', type: TxType.expense, icon: 'car', color: 0xFF1E88E5));
      s.transactions = [
        tx('auto', TxType.expense, 45000, 'gopay', cat: 'makan', title: 'Makan dan Minum 🍲', date: now),
        tx('ketik', TxType.expense, 9000, 'gopay', cat: 'makan', title: 'Nasi Padang', date: now),
      ];
      Future<void> ganti(String id) async {
        await open(tester, s, (c) => editTx(c, s, s.transactions.firstWhere((t) => t.id == id)));
        await tester.tap(find.text('Transportasi').last);
        await tester.pump();
        await tester.tap(find.text('Simpan perubahan'));
        await tester.pumpAndSettle();
      }

      await ganti('auto');
      final a = s.transactions.firstWhere((t) => t.id == 'auto');
      expect(a.categoryId, 'jalan');
      expect(a.title, 'Transportasi 🚕');
      await ganti('ketik');
      final b = s.transactions.firstWhere((t) => t.id == 'ketik');
      expect(b.categoryId, 'jalan');
      expect(b.title, 'Nasi Padang');
    });

    testWidgets('layar pendek: nominal tetap terlihat saat peringatan saldo muncul', (tester) async {
      final s = toko([acc('gopay')]);
      await open(tester, s, (c) => openTxForm(c, s));
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpAndSettle();
      await ketik(tester, ['2', '5', '000']);
      await tester.tap(find.text('Simpan ${money(25000)}'));
      await tester.pumpAndSettle();
      expect(find.byType(FundsWarningBox), findsOneWidget);
      // hitTestable: benar-benar di layar, tidak tertutup panel angka.
      expect(find.text('25.000').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Catat cepat: saldo kurang tetap tersimpan, pesannya menyebut saldonya', (tester) async {
      final s = toko([acc('gopay', initial: 10000)]);
      s.templates = [
        TxTemplate(id: 't', title: 'Kopi', amount: 24000, type: TxType.expense, categoryId: 'makan', accountId: 'gopay'),
      ];
      await open(tester, s, (c) => quickSaveTemplate(c, s, s.templates.first));
      expect(s.transactions, hasLength(1));
      expect(find.textContaining('Saldo GOPAY jadi ${money(-14000)}.'), findsOneWidget);
      await tester.tap(find.text('Batalkan'));
      await tester.pumpAndSettle();
      expect(s.transactions, isEmpty);
    });

    testWidgets('Anggaran: kembali tanpa menyimpan bertanya dulu, hanya kalau ada yang berubah', (tester) async {
      final s = toko([acc('a')]);
      s.settings.globalBudget = 3000000;
      void buka(BuildContext c) => Navigator.of(c)
          .push(MaterialPageRoute<void>(builder: (_) => BudgetPage(store: s)));
      await open(tester, s, buka);
      // Tombolnya terlihat tanpa menggulir.
      expect(tester.getRect(find.text('Simpan anggaran')).bottom, lessThanOrEqualTo(915));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BudgetPage), findsNothing);

      await tester.tap(find.text('mulai'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '30000000');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Simpan perubahan?'), findsOneWidget);
      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetPage), findsNothing);
      expect(s.settings.globalBudget, 3000000);

      await tester.tap(find.text('mulai'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '30000000');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.byType(BudgetPage), findsNothing);
      expect(s.settings.globalBudget, 30000000);
    });

    testWidgets('Kurs: kembali tanpa menyimpan bertanya dulu', (tester) async {
      final s = toko([acc('a')]);
      await open(
          tester,
          s,
          (c) => Navigator.of(c).push(
              MaterialPageRoute<void>(builder: (_) => CurrencyPage(store: s))));
      final before = s.rate('USD');
      await tester.enterText(find.byType(TextField).first, '19999');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Simpan perubahan?'), findsOneWidget);
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.byType(CurrencyPage), findsNothing);
      expect(s.rate(kCurrencies.firstWhere((c) => c != 'IDR')), 19999);
      expect(before, isNot(19999));
    });

    testWidgets('tombol utama tidak memotong tulisan panjang', (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Center(
                  child: SizedBox(
                      width: 180,
                      child: PrimaryButton(
                          label: 'Simpan transfer Rp 504.990', onPressed: () {}))))));
      final button = tester.getRect(find.byType(PrimaryButton));
      final text = tester.getRect(find.byType(FittedBox));
      expect(text.left, greaterThanOrEqualTo(button.left));
      expect(text.right, lessThanOrEqualTo(button.right));
      expect(tester.takeException(), isNull);
    });
  });

  group('Setiap angka punya jalan lanjut (v7.10.0)', () {
    final now = DateTime.now();
    final des = DateTimeRange(start: DateTime(2026, 12), end: DateTime(2027));

    AppStore isi(List<Transaction> txs) {
      final s = storeWith([acc('gopay', initial: 5000000), acc('usd', initial: 100, currency: 'USD')], txs);
      s.categories = [
        TxCategory(id: 'hib', name: 'Hiburan dan Gaya Hidup', type: TxType.expense, icon: 'shopping', color: 0xFFEC407A),
        TxCategory(id: 'belanja', name: 'Shopping 🛍️', type: TxType.expense, icon: 'shopping', color: 0xFFEC407A, parentId: 'hib'),
        TxCategory(id: 'film', name: 'Entertainment (Film, Game) 🎫', type: TxType.expense, icon: 'movie', color: 0xFF7E57C2, parentId: 'hib'),
        TxCategory(id: 'makan', name: 'Makan 🍲', type: TxType.expense, icon: 'food', color: 0xFFFB8C00),
        TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'salary', color: 0xFFFFA000),
      ];
      return s;
    }

    /// Struk 250.000: 70.000 Makan, sisanya Shopping.
    Transaction struk(DateTime date) => Transaction(
        id: 'struk',
        title: 'Struk mal',
        amount: 250000,
        type: TxType.expense,
        accountId: 'gopay',
        categoryId: 'belanja',
        date: date,
        splits: const [TxSplit('makan', 70000)]);

    test('transaksi per kategori: struk yang dibagi hanya dihitung bagiannya', () {
      final s = isi([
        tx('film', TxType.expense, 100000, 'gopay', cat: 'film', date: DateTime(2026, 12, 5, 9)),
        struk(DateTime(2026, 12, 20, 9)),
        tx('dolar', TxType.expense, 10, 'usd', cat: 'hib', date: DateTime(2026, 12, 21, 9)),
        tx('polos', TxType.expense, 5000, 'gopay', date: DateTime(2026, 12, 21)),
        tx('nov', TxType.expense, 9000, 'gopay', cat: 'film', date: DateTime(2026, 11, 30)),
        tx('masuk', TxType.income, 9000, 'gopay', cat: 'gaji', date: DateTime(2026, 12, 2)),
      ]);
      final hib = s.categoryTx('hib', TxType.expense, des);
      expect(hib.map((e) => e.tx.id), ['dolar', 'struk', 'film']);
      final [dolar, belanja, film] = hib;
      // Nominal tetap dalam mata uang akunnya, jumlahnya dalam rupiah.
      expect(dolar.amount, 10);
      expect(dolar.idr, 10 * s.rate('USD'));
      expect(dolar.cats, ['hib']);
      expect(belanja.amount, 180000);
      expect(belanja.cats, ['belanja']);
      expect(film.amount, 100000);
      expect(hib.fold(0.0, (v, e) => v + e.idr),
          closeTo(s.byTopCategory(TxType.expense, des)['hib']!, 0.001));
      expect(s.categoryTx('hib', TxType.expense, des, sub: 'film').single.tx.id, 'film');
      expect(s.categoryTx('hib', TxType.expense, des, sub: 'hib').single.tx.id, 'dolar');
      expect(s.categoryTx('makan', TxType.expense, des).single.amount, 70000);
      expect(s.categoryTx(kNoCategory, TxType.expense, des).single.tx.id, 'polos');
      expect(s.categoryTx('gaji', TxType.income, des).single.tx.id, 'masuk');
    });

    test('nama kategori ringkas tidak menyisakan karakter emoji', () {
      expect(shortCategoryName('Shopping 🛍️'), 'Shopping');
      expect(shortCategoryName('Entertainment (Film, Game) 🎫'), 'Entertainment');
      expect(shortCategoryName('🎁'), '🎁');
    });

    test('panah periode dan tulisannya', () {
      final d = DateTime(2026, 12, 22);
      expect(shiftPeriod(BudgetPeriod.weekly, d, -1), DateTime(2026, 12, 15));
      expect(shiftPeriod(BudgetPeriod.monthly, d, 1), DateTime(2027, 1, 1));
      expect(shiftPeriod(BudgetPeriod.yearly, d, -1), DateTime(2025, 1, 1));
      expect(periodNavText(BudgetPeriod.weekly, d), '21 Des - 27 Des 2026');
      expect(periodNavText(BudgetPeriod.monthly, d), 'Desember 2026');
      expect(periodNavText(BudgetPeriod.yearly, d), '2026');
    });

    testWidgets('halaman kategori: total, sub-kategori, dan pindah bulan', (tester) async {
      final s = isi([
        tx('film', TxType.expense, 100000, 'gopay', cat: 'film', title: 'Bioskop', date: now),
        struk(now),
      ]);
      s.settings.categoryBudgets = {'hib': 400000};
      await open(tester, s, (c) => openCategoryTx(c, s, 'hib'));
      expect(find.text('Hiburan dan Gaya Hidup'), findsOneWidget);
      expect(find.text(money(280000)), findsOneWidget);
      expect(find.text('dari ${money(400000)}'), findsOneWidget);
      expect(find.text('2 transaksi'), findsOneWidget);
      // Hanya bagian Shopping dari struknya, nominal utuhnya di bawahnya.
      expect(find.text('-${money(180000)}'), findsOneWidget);
      expect(find.text('dari ${money(250000)}'), findsOneWidget);
      expect(find.textContaining('Entertainment · GOPAY'), findsOneWidget);

      // Font tes jauh lebih lebar dari font asli, jadi chip-nya di luar layar.
      final chip = find.text('Entertainment ${money(100000)}');
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('Bioskop'), findsOneWidget);
      expect(find.text('Struk mal'), findsNothing);
      // Totalnya tetap total kategori, bukan sub yang dipilih.
      expect(find.text(money(280000)), findsOneWidget);

      await tester.tap(find.byTooltip('Sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada pengeluaran di periode ini'), findsOneWidget);
      expect(find.text('0 transaksi'), findsOneWidget);
      await tester.tap(find.byTooltip('Berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Bioskop'), findsOneWidget);
    });

    test('Perlu perhatian: tagihan kartu, tagihan rutin, dan lagi tinggi bisa ditindak', () {
      final lusa = DateTime(now.year, now.month, now.day + 2);
      final s = isi([
        for (var w = 1; w <= 8; w++)
          tx('h$w', TxType.expense, 50000, 'gopay', cat: 'film', date: now.subtract(Duration(days: 7 * w + 1))),
        tx('besar', TxType.expense, 600000, 'gopay', cat: 'film', date: now),
      ]);
      expect(s.billDueSoon(now), isFalse);
      s.recurring = [
        RecurringRule(
            id: 'net',
            title: 'Internet rumah',
            amount: 350000,
            type: TxType.expense,
            accountId: 'gopay',
            frequency: Frequency.monthly,
            start: lusa),
      ];
      expect(s.billDueSoon(now), isTrue);
      s.accounts.add(Account(
          id: 'cc', name: 'Kartu Kredit', type: AccountType.credit, initialBalance: -504990, color: 0xFF000000, dueDay: lusa.day));
      Insight cari(String awal) => s.insights(now).firstWhere((i) => i.id.startsWith(awal));
      expect(cari('cc_').action, 'Bayar');
      expect(cari('cc_').body, 'Jatuh tempo 2 hari lagi.');
      expect(cari('bill_').action, 'Lihat');
      expect(cari('bill_').body, startsWith('Tercatat otomatis 2 hari lagi ('));
      final tinggi = s.insights(now).firstWhere((i) => i.kind == InsightKind.unusual);
      expect(tinggi.action, 'Lihat');
      expect(tinggi.payload, 'hib');
      // Sudah ada di tab Tagihan, tidak diulang sebagai Saran.
      expect(kPlanInsights.contains(InsightKind.bill), isFalse);
      s.recurring = [];
      expect(s.billDueSoon(now), isTrue);
      s.transactions.add(tx('bayar', TxType.transfer, 504990, 'gopay', to: 'cc', date: now));
      expect(s.billDueSoon(now), isFalse);
    });

    testWidgets('Bayar membuka transfer yang sudah terisi kartu dan nominalnya', (tester) async {
      final s = isi(const []);
      s.accounts.add(Account(
          id: 'cc', name: 'Kartu Kredit', type: AccountType.credit, initialBalance: -504990, color: 0xFF000000, dueDay: now.day));
      phone(tester);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: InsightStrip(store: s, kinds: kHomeInsights)))));
      await tester.tap(find.text('Bayar'));
      await tester.pumpAndSettle();
      final form = tester.widget<TxFormSheet>(find.byType(TxFormSheet));
      expect(form.draft.type, TxType.transfer);
      expect(form.draft.toAccountId, 'cc');
      expect(form.draft.amount, 504990);
    });

    testWidgets('Dari Notifikasi: semuanya tampil, Abaikan semua bertanya dulu', (tester) async {
      final s = isi(const []);
      s.pendingCaptures = [
        for (var i = 1; i <= 5; i++)
          CapturedNotif(
              id: 'n$i',
              pkg: 'com.gojek.gopay',
              title: i == 1 ? 'Berhasil' : 'GoPay',
              text: 'Pembayaran Rp ${i}0.000 ke Warung berhasil.',
              time: now),
      ];
      await open(
          tester, s, (c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => CaptureQueuePage(store: s))));
      expect(find.text('Dari Notifikasi (5)'), findsOneWidget);
      expect(find.byType(CaptureRow), findsNWidgets(5));
      expect(tester.widget<CaptureRow>(find.byType(CaptureRow).first).capture.id, 'n5');
      expect(find.text('-${money(50000)}'), findsOneWidget);
      // Judul "GoPay" tidak ditulis dua kali, judul lain tetap tampil.
      expect(find.text('Pembayaran Rp 50.000 ke Warung berhasil.'), findsOneWidget);
      expect(find.text('Berhasil\nPembayaran Rp 10.000 ke Warung berhasil.'), findsOneWidget);
      await tester.tap(find.text('Abaikan').first);
      await tester.pumpAndSettle();
      expect(s.pendingCaptures.map((c) => c.id), ['n1', 'n2', 'n3', 'n4']);

      Future<void> abaikanSemua(String jawab) async {
        await tester.tap(find.byTooltip('Pilihan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Abaikan semua'));
        await tester.pumpAndSettle();
        expect(find.text('Abaikan 4 notifikasi?'), findsOneWidget);
        await tester.tap(find.text(jawab));
        await tester.pumpAndSettle();
      }

      await abaikanSemua('Batal');
      expect(s.pendingCaptures, hasLength(4));
      await abaikanSemua('Abaikan semua');
      expect(s.pendingCaptures, isEmpty);
      expect(find.text('Tidak ada yang menunggu'), findsOneWidget);
    });

    testWidgets('Rencana: tab tidak berpindah tempat, Tambah langsung membuka form', (tester) async {
      final s = isi(const []);
      s.settings.categoryBudgets = {'hib': 400000, 'makan': 900000};
      phone(tester);
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: PlanTab(store: s))));
      final y = tester.getTopLeft(find.text('Target')).dy;
      expect(find.text('Per kategori'), findsOneWidget);
      for (final t in ['Tagihan', 'Cicilan', 'Target', 'Tagihan']) {
        await tester.tap(find.text(t));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text('Target')).dy, y, reason: t);
      }
      expect(find.text('Per kategori'), findsNothing);
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();
      expect(tester.widget<TxFormSheet>(find.byType(TxFormSheet)).mode, FormMode.recurring);
    });

    testWidgets('tombol kembali: menutup pencarian Riwayat dulu, lalu ke Beranda', (tester) async {
      final s = isi([tx('1', TxType.expense, 9000, 'gopay', cat: 'makan', date: now)]);
      phone(tester);
      var tab = 1;
      late void Function(int) pindah;
      await tester.pumpWidget(MaterialApp(
          home: StatefulBuilder(builder: (context, setState) {
        pindah = (i) => setState(() => tab = i);
        return HomeTabs(store: s, tab: tab, onTab: pindah);
      })));
      await tester.pumpAndSettle();
      Future<void> kembali() async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('Cari transaksi'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Tutup pencarian'), findsOneWidget);
      await kembali();
      expect(tab, 1);
      expect(find.byTooltip('Tutup pencarian'), findsNothing);
      await kembali();
      expect(tab, 0);

      // Pencarian yang ditinggal terbuka tidak menahan tombol kembali di tab lain.
      pindah(1);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cari transaksi'));
      await tester.pumpAndSettle();
      pindah(3);
      await tester.pumpAndSettle();
      await kembali();
      expect(tab, 0);
    });
  });

  group('Layar yang belum dirapikan (v7.11.0)', () {
    tearDown(() {
      gLang.value = AppLang.id;
      appLock.value = null;
    });

    test('tanggal dan angka berkoma mengikuti kebiasaan tiap bahasa', () {
      final d = DateTime(2026, 12, 22, 9, 5);
      expect(dfmt('EEE, d MMM').format(d), 'Sel, 22 Des');
      expect(dfmt('d MMM yyyy').format(d), '22 Des 2026');
      expect(monthInitial(d), 'D');
      expect(dec1(93.46), '93,5');
      gLang.value = AppLang.en;
      expect(dfmt('d MMM yyyy').format(d), '22 Dec 2026');
      expect(dec1(93.46), '93.5');
      gLang.value = AppLang.zh;
      // Dulu "22 12月 2026".
      expect(dfmt('d MMM yyyy').format(d), '2026年12月22日');
      expect(dfmt('d MMM yyyy, HH.mm').format(d), '2026年12月22日 09:05');
      expect(dfmt('MMMM yyyy').format(d), '2026年12月');
      expect(monthInitial(d), '12');
    });

    test('nama hari, nominal singkat, dan kategori ikut bahasa', () {
      final s = toko([acc('a')], [tx('1', TxType.expense, 55000, 'a', cat: 'makan')]);
      List<String> hari() => [for (var i = 0; i < 7; i++) weekdayName(i)];
      expect(hari(), ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']);
      expect(weekdayName(6, 'EEEE'), 'Minggu');
      expect(compactMoney(55000), endsWith('rb'));
      expect(s.categoryLabel(s.transactions.single), 'Makan dan Minum 🍲');

      gLang.value = AppLang.en;
      expect(hari(), ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
      // Dulu "Week": di kamus "Minggu" berarti pekan.
      expect(weekdayName(6, 'EEEE'), 'Sunday');
      expect([for (var i = 0; i < 7; i++) weekdayInitial(i)].join(), 'MTWTFSS');
      expect(compactMoney(55000), '55K');
      expect(dayLabel(DateTime.now()), 'Today');
      expect(s.categoryLabel(s.transactions.single), 'Food & Drinks 🍲');
      // Bisa dicari dengan nama yang tampil dan nama aslinya.
      expect(s.search('food'), hasLength(1));
      expect(s.search('makan'), hasLength(1));

      gLang.value = AppLang.zh;
      expect(weekdayName(6), '周日');
      expect(compactMoney(55000), '5.5万');
    });

    test('pemilih tanggal: minggu mulai Senin, tanggal dulu baru bulan', () {
      const l = KeptMaterialLocalizations();
      final d = DateTime(2026, 12, 22);
      expect(l.formatMediumDate(d), 'Sel, 22 Des');
      expect(l.formatMonthYear(d), 'Desember 2026');
      String week() => [
            for (var i = 0; i < 7; i++)
              l.narrowWeekdays[(l.firstDayOfWeekIndex + i) % 7]
          ].join(' ');
      expect(week(), 'S S R K J S M');
      expect(l.cancelButtonLabel, 'Batal');
      expect(l.formatCompactDate(d), '22/12/2026');
      expect(l.parseCompactDate('22/12/2026'), d);
      expect(l.parseCompactDate(' 3-1-2027 '), DateTime(2027, 1, 3));
      // Salah ketik ditolak, tidak digeser jadi 3 Maret.
      expect(l.parseCompactDate('31/02/2026'), isNull);
      expect(l.parseCompactDate('12/2026'), isNull);
      expect(l.parseCompactDate('22/12/26'), isNull);
      expect(l.parseCompactDate(''), isNull);
      expect(l.parseCompactDate(null), isNull);
      expect(l.formatTimeOfDay(const TimeOfDay(hour: 19, minute: 5)), '19:05');

      gLang.value = AppLang.en;
      expect(l.datePickerHelpText, 'Select date');
      expect(l.cancelButtonLabel, 'Cancel');
      expect(week(), 'M T W T F S S');
      gLang.value = AppLang.zh;
      expect(l.formatCompactDate(d), '2026/12/22');
      expect(l.parseCompactDate('2026/12/22'), d);
      expect(l.formatMonthYear(d), '2026年12月');
    });

    testWidgets('pemilih tanggal di form Catat memakai bahasa aplikasi', (tester) async {
      final s = toko([acc('gopay', initial: 100000)]);
      phone(tester);
      await tester.pumpWidget(InfinityApp(
          home: Builder(
              builder: (c) => Scaffold(
                  body: TextButton(
                      onPressed: () => openTxForm(c, s),
                      child: const m.Text('mulai'))))));
      await tester.tap(find.text('mulai'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tanggal'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih tanggal'), findsOneWidget);
      expect(find.text(dfmt('EEE, d MMM').format(DateTime.now())), findsOneWidget);
      expect(find.text(dfmt('MMMM yyyy').format(DateTime.now())), findsWidgets);
      expect(find.text('Cancel'), findsNothing);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih tanggal'), findsNothing);
      expect(find.text('Hari ini'), findsOneWidget);
    });

    testWidgets('form Transfer: kartu yang sama, Dari dan Ke bisa ditukar', (tester) async {
      final s = toko([acc('gopay', initial: 509000), acc('jago', initial: 2000000)]);
      await open(tester, s, (c) => openTxForm(c, s, type: TxType.transfer));
      for (final t in ['Tanggal', 'Jumlah', 'Dari', 'Ke', 'Detail']) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      // Tanpa kategori dan tanpa deretan kategori di atas tombol angka.
      expect(find.text('Kategori'), findsNothing);
      expect(find.text('Semua'), findsNothing);
      expect(find.text('Diterima'), findsNothing);
      expect(find.text(money(509000)), findsOneWidget);

      await ketik(tester, ['5', '0', '000']);
      await tester.tap(find.text('Dari'));
      await tester.pumpAndSettle();
      expect(find.text('Dari akun'), findsOneWidget);
      // Yang dipilih adalah akun tujuan sekarang: keduanya bertukar.
      await tester.tap(find.text('JAGO').last);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('JAGO')).dy,
          lessThan(tester.getTopLeft(find.text('GOPAY')).dy));
      await tester.tap(find.text('Simpan ${money(50000)}'));
      await tester.pumpAndSettle();
      final t = s.transactions.single;
      expect((t.type, t.accountId, t.toAccountId, t.amount),
          (TxType.transfer, 'jago', 'gopay', 50000.0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('form Transfer beda mata uang: Diterima terisi dari kurs, bisa diubah', (tester) async {
      final s = toko([acc('jago', initial: 5000000), acc('usd', currency: 'USD')]);
      await open(tester, s, (c) => openTxForm(c, s, type: TxType.transfer));
      expect(find.text('Diterima'), findsOneWidget);
      await ketik(tester, ['5', '0', '0', '000']);
      final kolom = find.byType(TextField);
      expect(tester.widget<TextField>(kolom).controller!.text,
          amountToInput(500000 / s.rate('USD'), 'USD'));
      await tester.enterText(kolom, '29.5');
      await tester.pump();
      await tester.tap(find.text('Simpan ${money(500000)}'));
      await tester.pumpAndSettle();
      expect(s.transactions.single.toAmount, 29.5);
      expect(s.balanceOf('usd'), 29.5);
    });

    testWidgets('halaman Backup: urutannya, dan tidak ada Reset atau teks JSON', (tester) async {
      final s = toko([acc('a')], [tx('1', TxType.expense, 1000, 'a')]);
      phone(tester);
      tester.view.physicalSize = const Size(412, 2400);
      await tester.pumpWidget(MaterialApp(home: BackupPage(store: s)));
      await tester.pumpAndSettle();
      // Satu-satunya tombol hijau penuh.
      expect(tester.widget<PrimaryButton>(find.byType(PrimaryButton)).label, 'Backup sekarang');
      const urut = [
        'Otomatis tiap hari',
        'Belum terkunci kata sandi',
        'Backup sekarang',
        'Simpan ke Google Drive…',
        'Pulihkan dari file',
        'Pindah HP',
        'Ekspor ke Excel',
        'Impor dari Money Manager',
        'Salin atau tempel sebagai teks',
      ];
      double y(String t) => tester.getTopLeft(find.text(t)).dy;
      for (var i = 1; i < urut.length; i++) {
        expect(y(urut[i]), greaterThan(y(urut[i - 1])), reason: urut[i]);
      }
      expect(find.text('Reset semua data'), findsNothing);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Pindah HP'));
      await tester.pumpAndSettle();
      expect(find.byType(MoveSteps), findsOneWidget);
      expect(find.text(kMoveSteps.first), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ekspor ke Excel'));
      await tester.pumpAndSettle();
      expect(find.text('Ekspor .xlsx'), findsOneWidget);
    });

    testWidgets('backup sebagai teks: isinya dibandingkan dulu, lalu dipulihkan', (tester) async {
      final s = toko([acc('a')], [tx('1', TxType.expense, 1000, 'a')]);
      final lain = toko([acc('b', initial: 7000)]);
      // Menulis ke folder Download gagal sampai [bisaSimpan] menyala.
      var bisaSimpan = false;
      final tersimpan = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      const native = MethodChannel('infinity/native');
      messenger.setMockMethodCallHandler(native, (c) async {
        if (c.method != 'saveDownload') return null;
        if (bisaSimpan) tersimpan.add((c.arguments as Map)['name'] as String);
        return bisaSimpan;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(native, null));
      // Kata sandi backup dibaca dari penyimpanan aman, yang di tes dijawab
      // mesin Flutter asli di luar jam palsu.
      Future<void> pulihkan() async {
        await tester.tap(find.text('Pulihkan').last);
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();
      }

      phone(tester);
      // Font tes jauh lebih lebar, jadi dialog perbandingannya butuh tinggi.
      tester.view.physicalSize = const Size(412, 1800);
      await tester.pumpWidget(MaterialApp(home: BackupTextPage(store: s)));
      await tester.tap(find.text('Pulihkan'));
      await tester.pumpAndSettle();
      expect(find.text('Tempel data backup dulu.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), lain.exportJson());
      await tester.tap(find.text('Pulihkan'));
      await tester.pumpAndSettle();
      expect(find.text('Pulihkan backup?'), findsOneWidget);
      expect(find.textContaining('Data sekarang'), findsOneWidget);
      await pulihkan();
      // Data lama tidak bisa disimpan dulu: bertanya, dan Batal tidak
      // menyentuh apa pun.
      expect(find.text('Data lama belum tersimpan'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(s.accounts.single.id, 'a');
      expect(s.transactions, hasLength(1));

      bisaSimpan = true;
      await tester.tap(find.text('Pulihkan'));
      await tester.pumpAndSettle();
      await pulihkan();
      expect(tersimpan.single, startsWith('infinity-sebelum-pulih-'));
      expect(s.accounts.single.id, 'b');
      expect(s.balanceOf('b'), 7000);
      expect(s.transactions, isEmpty);
    });

    testWidgets('layar PIN: toples Kept dan jawaban Lupa PIN, tanpa jalan pintas', (tester) async {
      phone(tester);
      await tester.pumpWidget(const InfinityApp(home: Scaffold(body: m.Text('isi'))));
      appLock.value = AppLock(pin: '1234', onUnlocked: () => appLock.value = null);
      await tester.pumpAndSettle();
      expect(find.byType(KeptLogo), findsOneWidget);
      expect(find.byIcon(Icons.all_inclusive_rounded), findsNothing);
      await tester.tap(find.text('Lupa PIN?'));
      await tester.pumpAndSettle();
      expect(find.text(kForgotPin), findsOneWidget);
      expect(find.text('Masukkan PIN'), findsNothing);
      expect(appLock.value, isNotNull);
      await tester.ensureVisible(find.text('Kembali ke PIN'));
      await tester.tap(find.text('Kembali ke PIN'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan PIN'), findsOneWidget);
      await ketik(tester, ['1', '2', '3', '4']);
      await tester.pumpAndSettle();
      expect(appLock.value, isNull);
      expect(find.text('isi'), findsOneWidget);
      // Di HP pendek layarnya bisa digulir, tidak meluap.
      tester.view.physicalSize = const Size(360, 640);
      appLock.value = AppLock(pin: '1234', onUnlocked: () => appLock.value = null);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lupa PIN?'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('panduan awal: saldo diketik di tempat dan langsung jadi saldo awal', (tester) async {
      final s = storeWith([acc('gopay', type: AccountType.ewallet), acc('jago')]);
      phone(tester);
      await tester.pumpWidget(MaterialApp(home: OnboardingPage(store: s, onDone: () {})));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Isi akun & saldo'), findsOneWidget);
      expect(find.text('Total ${money(0)}'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '250000');
      await tester.pump();
      expect(find.text('250.000'), findsOneWidget);
      expect(s.balanceOf('gopay'), 250000);
      expect(s.settings.balanceSetAt.keys, ['gopay']);
      // Tombol lanjut di keyboard pindah ke kolom saldo berikutnya.
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      final jago = tester.widget<TextField>(find.byType(TextField).last);
      expect(jago.focusNode!.hasFocus, isTrue);
      await tester.enterText(find.byType(TextField).last, '2000000');
      await tester.pump();
      expect(find.text('Total ${money(2250000)}'), findsOneWidget);
      // Saldo awal, bukan transaksi: tidak masuk pemasukan bulan ini.
      expect(s.transactions, isEmpty);

      // Dikosongkan lagi: kembali nol.
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();
      expect(s.balanceOf('gopay'), 0);

      // Ketuk nama akunnya: edit akun, dan kolomnya ikut berubah.
      await tester.tap(find.text('GOPAY'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountEditorSheet), findsOneWidget);
      s.setInitialBalance('gopay', 75000);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('75.000'), findsOneWidget);
    });

    testWidgets('panduan dibuka lagi: akun yang sudah punya transaksi tidak bisa diketik saldonya', (tester) async {
      final s = storeWith([
        acc('gopay', initial: 100000),
        acc('jago'),
        acc('cc', type: AccountType.credit, initial: -40000),
      ], [
        tx('1', TxType.expense, 30000, 'gopay')
      ]);
      phone(tester);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(child: StartBalances(store: s)))));
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(money(70000)), findsOneWidget);
      expect(find.text(money(-40000)), findsOneWidget);
      expect(find.text('Total ${money(30000)}'), findsOneWidget);
    });

    test('saldo awal lewat panduan tidak membuang setelan akun lain', () {
      const a = Account(
          id: 'tab',
          name: 'Dana Darurat',
          type: AccountType.bank,
          color: 0xFF000000,
          currency: 'USD',
          excludeSafe: true,
          reserve: 50);
      final s = storeWith([a]);
      s.setInitialBalance('tab', 120.5);
      expect(s.accounts.single.toJson(), {...a.toJson(), 'initialBalance': 120.5});
      s.setInitialBalance('tidak ada', 5);
      expect(s.accounts, hasLength(1));
    });

    test('Bantuan menyebut jumlah backup yang benar, dan punya terjemahan', () {
      final k = kEnStrings.keys.firstWhere(
          (k) => k.startsWith('Setiap hari (kalau ada perubahan) Kept menyimpan backup'));
      expect(k, contains('$kKeepBackups terakhir disimpan'));
      expect(kEnStrings[k], contains('last $kKeepBackups'));
      expect(kZhStrings[k], contains('$kKeepBackups 份'));
      expect(kEnStrings[kForgotPin], isNotNull);
      for (final step in kMoveSteps) {
        expect(kEnStrings[step], isNotNull, reason: step);
      }
    });

    testWidgets('konfirmasi reset menerima kata yang tampil di layar, juga dalam English', (tester) async {
      gLang.value = AppLang.en;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (c) => Scaffold(
                  body: TextButton(
                      onPressed: () => typedConfirmDialog(c,
                          title: 'Reset semua data?', message: '', confirmLabel: 'Reset'),
                      child: const m.Text('mulai'))))));
      await tester.tap(find.text('mulai'));
      await tester.pumpAndSettle();
      expect(find.text('Type DELETE to continue:'), findsOneWidget);
      FilledButton tombol() => tester.widget<FilledButton>(find.byType(FilledButton));
      expect(tombol().onPressed, isNull);
      // Dulu yang diterima hanya "HAPUS", walau kolomnya bertuliskan DELETE.
      await tester.enterText(find.byType(TextField), 'delete');
      await tester.pump();
      expect(tombol().onPressed, isNotNull);
      await tester.enterText(find.byType(TextField), 'delet');
      await tester.pump();
      expect(tombol().onPressed, isNull);
    });
  });
}
