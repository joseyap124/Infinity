part of '../main.dart';

// Transaksi satu kategori dalam satu periode (v7.10.0). Satu halaman, tiga
// pintu: baris kategori di Statistik, "Per kategori" di Rencana, dan "... lagi
// tinggi" di Perlu perhatian. Menggantikan lembar "Rincian" di Statistik, yang
// berhenti di jumlah per sub-kategori.

/// Kunci untuk transaksi tanpa kategori di hitungan per kategori.
const String kNoCategory = '_none';

/// Bagian satu transaksi yang masuk sebuah kategori. Biasanya seluruh
/// transaksinya; struk yang dibagi ke beberapa kategori hanya sebagian.
class CategoryTx {
  const CategoryTx(
      {required this.tx,
      required this.amount,
      required this.idr,
      required this.cats});

  final Transaction tx;

  /// Nominal untuk kategori ini, dalam mata uang akunnya.
  final double amount;
  final double idr;

  /// Sub-kategori yang kena, dari yang terbesar.
  final List<String> cats;
}

extension CategoryTxQuery on AppStore {
  /// Transaksi [type] di [range] yang masuk kategori utama [top], terbaru di
  /// atas. Jumlah [CategoryTx.idr]-nya sama dengan angka di Statistik.
  /// [sub] menyaring satu sub-kategori; [top] sendiri berarti yang dicatat
  /// langsung di kategori utamanya.
  List<CategoryTx> categoryTx(String top, TxType type, DateTimeRange range,
      {String? sub}) {
    final out = <CategoryTx>[];
    for (final t in transactions) {
      if (t.type != type || !inRange(t.date, range)) continue;
      final parts = [
        for (final (cid, v) in ownCategoryParts(t))
          if ((cid == null ? kNoCategory : topCategoryId(cid)) == top &&
              (sub == null || cid == sub))
            (cid, v)
      ]..sort((a, b) => b.$2.compareTo(a.$2));
      if (parts.isEmpty) continue;
      final own = parts.fold(0.0, (v, p) => v + p.$2);
      out.add(CategoryTx(
        tx: t,
        amount: own,
        idr: toIDR(own, currencyOf(t.accountId)),
        cats: {for (final (cid, _) in parts) ?cid}.toList(),
      ));
    }
    return out..sort((a, b) => b.tx.date.compareTo(a.tx.date));
  }
}

void openCategoryTx(BuildContext context, AppStore store, String top,
        {TxType type = TxType.expense,
        BudgetPeriod mode = BudgetPeriod.monthly,
        DateTime? anchor}) =>
    _pushPage(
        context,
        CategoryTxPage(
            store: store, top: top, type: type, mode: mode, anchor: anchor));

class CategoryTxPage extends StatefulWidget {
  const CategoryTxPage({
    super.key,
    required this.store,
    required this.top,
    this.type = TxType.expense,
    this.mode = BudgetPeriod.monthly,
    this.anchor,
  });

  final AppStore store;

  /// Id kategori utama, atau [kNoCategory].
  final String top;
  final TxType type;

  /// Lebar periodenya, ikut layar asalnya supaya angkanya sama.
  final BudgetPeriod mode;

  /// Satu tanggal di periode yang pertama dibuka (bawaan: hari ini).
  final DateTime? anchor;

  @override
  State<CategoryTxPage> createState() => _CategoryTxPageState();
}

class _CategoryTxPageState extends State<CategoryTxPage> {
  AppStore get store => widget.store;
  late DateTime _anchor = widget.anchor ?? DateTime.now();

  /// Sub-kategori yang dipilih. Null = semua.
  String? _sub;

  Widget _summary({
    required double total,
    required int count,
    required double limit,
    required DateTimeRange range,
    required DateTime now,
  }) {
    final running = inRange(now, range);
    final elapsed = periodElapsed(range, now);
    final ratio = limit > 0 ? (total / limit).clamp(0.0, 1.0).toDouble() : 0.0;
    final color =
        limit > 0 ? BudgetStatus.of((limit - total) / limit).color : C.muted;
    final small =
        TextStyle(fontSize: 13, fontFeatures: kTabular, color: C.muted);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                  tooltip: tr('Sebelumnya'),
                  onPressed: () => setState(
                      () => _anchor = shiftPeriod(widget.mode, _anchor, -1)),
                  icon: const Icon(Icons.chevron_left_rounded)),
              Expanded(
                child: Text(periodNavText(widget.mode, _anchor),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15)),
              ),
              IconButton(
                  tooltip: tr('Berikutnya'),
                  onPressed: range.end.isAfter(now)
                      ? null
                      : () => setState(() =>
                          _anchor = shiftPeriod(widget.mode, _anchor, 1)),
                  icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(money(total),
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          fontFeatures: kTabular,
                          color: widget.type == TxType.income
                              ? C.income
                              : C.carbon)),
                ),
              ),
              if (limit > 0 && running) ...[
                const SizedBox(width: 8),
                PaceChip(paceTagFor(total, limit, elapsed)),
              ],
            ],
          ),
          if (limit > 0) ...[
            const SizedBox(height: 8),
            if (running)
              PaceBar(value: ratio, color: color, marker: elapsed, height: 8)
            else
              FunProgressBar(value: ratio, color: color, height: 8),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: limit > 0
                    ? Text(tr('dari {0}', [money(limit)]), style: small)
                    : Text(tr('{0} transaksi', [count]), style: small),
              ),
              if (limit > 0)
                Text(tr('{0} transaksi', [count]), style: small),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final now = DateTime.now();
        final cat = store.categoryById(widget.top);
        final range = widget.mode.range(_anchor);
        final subs = store
            .bySubCategory(widget.top, widget.type, range)
            .entries
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        // Sub yang dipilih bisa tidak ada di bulan lain.
        final sub = subs.any((e) => e.key == _sub) ? _sub : null;
        final all = store.categoryTx(widget.top, widget.type, range);
        final shown = sub == null
            ? all
            : store.categoryTx(widget.top, widget.type, range, sub: sub);
        final limit = widget.type == TxType.expense &&
                widget.mode == store.settings.budgetPeriod
            ? store.settings.categoryBudgets[widget.top] ?? 0.0
            : 0.0;

        final days = <DateTime, List<CategoryTx>>{};
        for (final e in shown) {
          days.putIfAbsent(dayOnly(e.tx.date), () => []).add(e);
        }

        return Scaffold(
          appBar: pageBar(shortCategoryName(cat?.name ?? 'Tanpa kategori')),
          body: ListView(
            padding: pagePad(context, 32),
            children: [
              _summary(
                total: all.fold(0.0, (v, e) => v + e.idr),
                count: all.length,
                limit: limit,
                range: range,
                now: now,
              ),
              if (subs.length > 1) ...[
                const SizedBox(height: 12),
                // Tanpa clip: chip bergeser sampai ke tepi layar.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: ChoiceChipRow<String?>(
                    values: [null, for (final e in subs) e.key],
                    selected: sub,
                    labelOf: (id) {
                      if (id == null) return tr('Semua');
                      final name = id == widget.top
                          ? tr('Umum')
                          : shortCategoryName(
                              store.categoryById(id)?.name ?? '-');
                      final sum = subs.firstWhere((e) => e.key == id).value;
                      return '$name ${money(sum)}';
                    },
                    onChanged: (id) => setState(() => _sub = id),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              if (shown.isEmpty)
                EmptyState(
                    icon: cat?.iconData ?? Icons.receipt_long_rounded,
                    art: cat?.art,
                    title: tr('Belum ada {0} di periode ini',
                        [tr(widget.type.label).toLowerCase()]))
              else
                for (final e in days.entries)
                  _CategoryDay(
                      key: ValueKey(e.key),
                      host: context,
                      store: store,
                      top: widget.top,
                      day: e.key,
                      items: e.value),
            ],
          ),
        );
      },
    );
  }
}

/// Satu hari di [CategoryTxPage]. Widget sendiri supaya barisnya baru disusun
/// saat harinya mendekati layar, sama seperti [TxDaySection].
class _CategoryDay extends StatelessWidget {
  const _CategoryDay(
      {super.key,
      required this.host,
      required this.store,
      required this.top,
      required this.day,
      required this.items});

  final BuildContext host;
  final AppStore store;
  final String top;
  final DateTime day;
  final List<CategoryTx> items;

  @override
  Widget build(BuildContext context) {
    final sum = items.fold(0.0, (v, e) => v + e.idr);
    final type = items.first.tx.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        txDayHeader(dayLabel(day),
            total: signedAmount(type, sum), totalColor: type.amountColor),
        TxGroup(children: [
          for (final e in items)
            txTile(
              host,
              store,
              e.tx,
              part: e.amount,
              place: [
                for (final id in e.cats)
                  if (id != top)
                    shortCategoryName(store.categoryById(id)?.name ?? '-')
              ].join(', '),
            ),
        ]),
      ],
    );
  }
}
