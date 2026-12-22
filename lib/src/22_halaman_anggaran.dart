part of '../main.dart';

// =============================================================================
// HALAMAN: ANGGARAN
// =============================================================================

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key, required this.store});
  final AppStore store;

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  AppStore get store => widget.store;
  late BudgetPeriod _period;
  final _globalCtrl = TextEditingController();
  final _specialCtrl = TextEditingController();
  final Map<String, TextEditingController> _catCtrls = {};

  static String _init(double v) => v > 0 ? _plain.format(v.round()) : '';

  @override
  void initState() {
    super.initState();
    final s = store.settings;
    _period = s.budgetPeriod;
    _globalCtrl.text = _init(s.globalBudget);
    _specialCtrl.text = _init(s.specialBudget);
    for (final c in store.topCategories(TxType.expense)) {
      _catCtrls[c.id] =
          TextEditingController(text: _init(s.categoryBudgets[c.id] ?? 0));
    }
    _opened = _signature();
  }

  /// Isian saat halaman dibuka, untuk mengetahui apakah ada yang diubah.
  late final String _opened;
  String _signature() => [
        _period.name,
        for (final c in [_globalCtrl, _specialCtrl, ..._catCtrls.values])
          parseAmount(c.text),
      ].join('|');

  @override
  void dispose() {
    _globalCtrl.dispose();
    _specialCtrl.dispose();
    for (final c in _catCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _sumCats =>
      _catCtrls.values.fold(0.0, (s, c) => s + parseAmount(c.text));

  void _save() {
    final per = <String, double>{};
    _catCtrls.forEach((id, ctrl) {
      final v = parseAmount(ctrl.text);
      if (v > 0) per[id] = v;
    });
    store.setBudget(_period, parseAmount(_globalCtrl.text), per,
        special: parseAmount(_specialCtrl.text));
    Navigator.of(context).pop();
    snack(context, tr('Anggaran {0} disimpan ✅', [tr(_period.label).toLowerCase()]));
  }

  @override
  Widget build(BuildContext context) {
    final global = parseAmount(_globalCtrl.text);
    final over = global > 0 && _sumCats > global;
    return UnsavedGuard(
      dirty: _signature() != _opened,
      message: 'Anggaran yang kamu ubah belum disimpan.',
      onSave: _save,
      child: Scaffold(
        appBar: pageBar('Anggaran'),
        body: _fields(global: global, over: over),
        bottomNavigationBar:
            StickySaveBar(label: 'Simpan anggaran', onPressed: _save),
      ),
    );
  }

  Widget _fields({required double global, required bool over}) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
              'Semua batas dalam Rupiah. Transaksi mata uang lain dikonversi pakai '
              'kurs di menu Mata uang & kurs. Kosongkan kolom untuk menonaktifkan.',
              style: TextStyle(color: C.muted, fontSize: 13)),
          const SizedBox(height: 14),
          const SmallLabel('Periode anggaran'),
          const SizedBox(height: 8),
          Segmented<BudgetPeriod>(
            values: BudgetPeriod.values,
            selected: _period,
            labelOf: (p) => p.label,
            onChanged: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 10),
          PeriodStartTile(store: store, onChanged: () => setState(() {})),
          const SizedBox(height: 16),
          TextField(
            controller: _globalCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [AmountFormatter()],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: fieldDeco(
                tr('Batas total {0}', [tr(_period.label).toLowerCase()]),
                icon: Icons.account_balance_wallet_rounded, prefix: 'Rp '),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _specialCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [AmountFormatter()],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: fieldDeco('Anggaran khusus (di dalam batas total)',
                icon: Icons.auto_awesome_rounded, prefix: 'Rp '),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
                parseAmount(_specialCtrl.text) > global && global > 0
                    ? tr('Anggaran khusus tidak boleh lebih besar dari batas total, jadi akan dipotong sebesar batas total.')
                    : tr('Untuk self reward atau barang besar. Belanja yang ditandai "Di luar jatah harian" memakai ini dulu dan tidak menyentuh jatah harian. Kosongkan kalau tidak dipakai.'),
                style: TextStyle(fontSize: 12, height: 1.35, color: C.muted)),
          ),
          if (global > 0 && parseAmount(_specialCtrl.text) > 0 && parseAmount(_specialCtrl.text) <= global) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                  tr('Jatah harian dihitung dari {0}, di luar anggaran khusus.',
                      [money(global - parseAmount(_specialCtrl.text))]),
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: C.carbon)),
            ),
          ],
          const SizedBox(height: 18),
          const SmallLabel('Batas per kategori'),
          const SizedBox(height: 10),
          for (final c in store.topCategories(TxType.expense))
            if (_catCtrls[c.id] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CatIcon(icon: c.iconData, art: c.art, color: c.colorValue, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _catCtrls[c.id],
                        keyboardType: TextInputType.number,
                        inputFormatters: [AmountFormatter()],
                        onChanged: (_) => setState(() {}),
                        decoration: fieldDeco(c.name, prefix: 'Rp '),
                      ),
                    ),
                  ],
                ),
              ),
          if (over)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tr('Total per kategori ({0}) melebihi batas total ({1}). Boleh disimpan, tapi cek lagi.', [money(_sumCats), money(global)]),
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: C.amberDark),
              ),
            ),
        ],
      );
}


/// Pengaturan "Awal bulan keuangan" (tanggal gajian).
class PeriodStartTile extends StatelessWidget {
  const PeriodStartTile({super.key, required this.store, this.onChanged});
  final AppStore store;
  final VoidCallback? onChanged;

  Future<void> _pick(BuildContext context) async {
    final cur = store.settings.periodStartDay;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Bulan keuangan mulai tanggal',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                  'Pilih tanggal gajian. Anggaran, Statistik bulanan, jatah harian, dan '
                  'rekap dihitung dari tanggal ini sampai sehari sebelum tanggal yang sama '
                  'bulan berikutnya.',
                  style: TextStyle(fontSize: 12.5, color: C.muted)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var d = 1; d <= 28; d++)
                    ChoiceChip(
                      label: Text('$d'),
                      selected: d == cur,
                      onSelected: (_) => Navigator.pop(ctx, d),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                  'Gajian tanggal 29-31? Pilih 28 atau tanggal yang selalu sudah gajian.',
                  style: TextStyle(fontSize: 12, color: C.muted)),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == cur) return;
    store.updateSettings((x) => x.periodStartDay = picked);
    onChanged?.call();
    if (!context.mounted) return;
    final l = periodLabelOf(DateTime.now());
    snack(
        context,
        picked == 1
            ? 'Bulan keuangan kembali ke bulan kalender ✅'
            : tr('Bulan ini: {0} ({1}) ✅', [dfmt('MMMM').format(l), periodSpanText(l)]));
  }

  @override
  Widget build(BuildContext context) {
    final d = store.settings.periodStartDay;
    final l = periodLabelOf(DateTime.now());
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: () => _pick(context),
        leading: const Icon(Icons.event_repeat_rounded),
        title: const Text('Awal bulan keuangan',
            style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(d == 1
            ? 'Tanggal 1 (bulan kalender). Ketuk untuk pakai tanggal gajian.'
            : tr('Tanggal {0}. Bulan ini: {1}', [d, periodSpanText(l)])),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
