part of '../main.dart';

// =============================================================================
// v3.5: TAB RENCANA, ATUR BERANDA, PENGATURAN (satu pintu)
// =============================================================================

/// Kartu yang bisa dipilih untuk Beranda: id -> (judul, keterangan).
const Map<String, (String, String)> kHomeCards = {
  'week': ('Tinjauan mingguan', 'Ringkasan minggu lalu, Senin sampai Rabu'),
  'quick': ('Catat cepat', 'Tombol catat sekali ketuk'),
  'upcoming': ('Tagihan & langganan', '3 yang paling dekat'),
  'budget': ('Anggaran', 'Sisa anggaran bulan ini'),
  'credit': ('Kartu kredit', 'Tagihan dan sisa limit'),
  'goals': ('Target tabungan', 'Progres target pertama'),
  'compare': ('Dibanding bulan lalu', 'Naik/turun per kategori'),
  'recent': ('Transaksi terakhir', '5 transaksi terbaru'),
};

/// Beranda bawaan: ringkas. Sisanya ada di tab Rencana dan Statistik.
const List<String> kDefaultHomeCards = ['week', 'quick', 'recent'];

void _pushPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

// ----------------------------------------------------------------- Atur Beranda

class HomeCardsSheet extends StatefulWidget {
  const HomeCardsSheet({super.key, required this.store});
  final AppStore store;

  @override
  State<HomeCardsSheet> createState() => _HomeCardsSheetState();
}

class _HomeCardsSheetState extends State<HomeCardsSheet> {
  late List<String> _order;
  late Set<String> _on;

  @override
  void initState() {
    super.initState();
    final cur = widget.store.settings.homeCards;
    _on = {...cur};
    _order = [
      ...cur,
      for (final k in kHomeCards.keys)
        if (!cur.contains(k)) k,
    ];
  }

  void _save() {
    widget.store.updateSettings(
        (s) => s.homeCards = [for (final k in _order) if (_on.contains(k)) k]);
  }

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Atur beranda',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: tr('Tutup'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(
              'Centang kartu yang tampil, tahan dan geser untuk mengubah urutan.',
              style: TextStyle(fontSize: 12.5, color: C.muted)),
          const SizedBox(height: 8),
          Text(tr('Di kartu utama'),
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: C.muted)),
          CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            controlAffinity: ListTileControlAffinity.trailing,
            activeColor: C.accentDark,
            title: Text(tr('Ritme'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(tr('Anggaran terpakai dan hari di periode')),
            value: widget.store.settings.homeRitme,
            onChanged: (v) => setState(
                () => widget.store.updateSettings((s) => s.homeRitme = v == true)),
          ),
          const SizedBox(height: 4),
          Text(tr('Kartu di bawahnya'),
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: C.muted)),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (a, b) {
              setState(() {
                final k = _order.removeAt(a);
                _order.insert(b, k);
              });
              _save();
            },
            children: [
              for (var i = 0; i < _order.length; i++)
                ListTile(
                  key: ValueKey(_order[i]),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: ReorderableDragStartListener(
                    index: i,
                    child: Icon(Icons.drag_indicator_rounded, color: C.muted),
                  ),
                  title: Text(kHomeCards[_order[i]]!.$1,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(kHomeCards[_order[i]]!.$2),
                  trailing: Checkbox(
                    value: _on.contains(_order[i]),
                    activeColor: C.accentDark,
                    onChanged: (v) {
                      setState(() => v == true
                          ? _on.add(_order[i])
                          : _on.remove(_order[i]));
                      _save();
                    },
                  ),
                  onTap: () {
                    setState(() => _on.contains(_order[i])
                        ? _on.remove(_order[i])
                        : _on.add(_order[i]));
                    _save();
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                _order = [
                  ...kDefaultHomeCards,
                  for (final k in kHomeCards.keys)
                    if (!kDefaultHomeCards.contains(k)) k,
                ];
                _on = {...kDefaultHomeCards};
              });
              widget.store.updateSettings((s) => s.homeRitme = true);
              _save();
            },
            child: const Text('Kembalikan ke bawaan'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- Tab Rencana

enum _PlanSub { anggaran, tagihan, cicilan, target }

class PlanTab extends StatefulWidget {
  const PlanTab({super.key, required this.store});
  final AppStore store;

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  AppStore get store => widget.store;
  _PlanSub _sub = _PlanSub.anggaran;
  bool _tips = false;

  /// Dipanggil dari Beranda: baris anggaran di kartu utama membuka tab
  /// Anggaran, bukan tab yang terakhir dilihat.
  void show(_PlanSub sub) => setState(() => _sub = sub);

  /// Satu tautan di bawah tab, tanpa mengulang judul yang sudah ada di tab.
  Widget _linkRow(String action, VoidCallback onAction) => Align(
        alignment: Alignment.centerRight,
        child: TextButton(onPressed: onAction, child: Text(action)),
      );

  Widget _empty(IconData icon, String text, String button,
          VoidCallback onTap) =>
      AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: C.muted),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text,
                    style: TextStyle(fontSize: 13, color: C.muted))),
            const SizedBox(width: 12),
            Text(button,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: C.accentDark)),
          ],
        ),
      );

  /// Satu baris saran. Ketuk untuk membuka kartu saran lengkap.
  Widget _tipsRow(int count) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: () => setState(() => _tips = !_tips),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: C.amberDark, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(tr('{0} saran untuk bulan ini', [count]),
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Icon(_tips ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: C.muted),
        ],
      ),
    );
  }

  Widget _simulasi(BuildContext context) => AppCard(
        onTap: () => _pushPage(context, WhatIfPage(store: store)),
        child: Row(
          children: [
            CatIcon(icon: Icons.tune_rounded, color: C.income, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Simulasi'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(tr('Lihat efek hemat atau tabung ke target dan cicilan'),
                      style: TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: C.muted),
          ],
        ),
      );

  List<Widget> _anggaran(BuildContext context, DateTime now) {
    final tipCount = store
        .insights(now)
        .where((i) => kPlanInsights.contains(i.kind))
        .length;
    return [
      // Kartu yang sudah ada di Beranda dipakai ulang supaya tampilannya sama.
      DashboardTab(store: store, onSeeAll: () {})._budgetCard(context),
      if (tipCount > 0) ...[
        const SizedBox(height: 10),
        _tipsRow(tipCount),
        if (_tips) ...[
          const SizedBox(height: 10),
          InsightStrip(store: store, kinds: kPlanInsights, title: 'Saran'),
        ],
      ],
    ];
  }

  // "Tambah" dan "Buat" membuka form-nya langsung (v7.10.0). Dulu membuka
  // halaman kosong yang tombolnya masih harus diketuk sekali lagi.
  List<Widget> _tagihan(BuildContext context, DateTime now) {
    final home = DashboardTab(store: store, onSeeAll: () {});
    final credits =
        store.accounts.where((a) => a.type == AccountType.credit).toList();
    final end = now.add(const Duration(days: 31));
    final soon = store.recurring
        .where((x) => x.active && x.nextDate.isBefore(end))
        .toList()
      ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
    return [
      if (soon.isEmpty)
        _empty(
            Icons.event_repeat_rounded,
            'Belum ada tagihan atau langganan rutin 30 hari ke depan.',
            'Tambah',
            () => openRecurringForm(context, store))
      else
        home._upcomingCard(context, soon.take(6).toList()),
      // Judul "Kartu kredit" cukup sekali, di dalam kartunya (v7.6.0).
      if (credits.isNotEmpty) ...[
        const SizedBox(height: 12),
        home._creditCard(context, credits),
      ],
    ];
  }

  List<Widget> _cicilan(BuildContext context) => [
        if (store.installments.isNotEmpty)
          _linkRow('Semua cicilan',
              () => _pushPage(context, InstallmentsPage(store: store))),
        if (store.activeInstallments.isEmpty)
          _empty(
              Icons.credit_score_rounded,
              'Belum ada cicilan 0%. Misalnya SPayLater atau Kredivo.',
              'Tambah',
              () => showSheet<void>(
                  context, InstallmentEditorSheet(store: store)))
        else
          InstallmentSummaryCard(store: store),
        const SizedBox(height: 10),
        _simulasi(context),
      ];

  List<Widget> _target(BuildContext context) => [
        if (store.goals.isEmpty)
          _empty(
              Icons.savings_rounded,
              'Belum ada target. Misalnya dana darurat atau liburan.',
              'Buat',
              () => showSheet<void>(context, GoalEditorSheet(store: store)))
        else ...[
          _linkRow('Semua target',
              () => _pushPage(context, GoalsPage(store: store))),
          for (final g in store.goals.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GoalCard(store: store, goal: g, compact: true),
            ),
        ],
        const SizedBox(height: 10),
        _simulasi(context),
      ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final label = periodLabelOf(now);
    final daysLeft = currentPeriod(now).end.difference(dayOnly(now)).inDays;
    final span = periodSpanText(label);
    final subs = <_PlanSub>[
      _PlanSub.anggaran,
      _PlanSub.tagihan,
      if (store.feature('cicilan')) _PlanSub.cicilan,
      if (store.feature('target')) _PlanSub.target,
    ];
    final sub = subs.contains(_sub) ? _sub : _PlanSub.anggaran;
    final due = store.billDueSoon(now);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // v7.10.0: empat tab di atas dan tidak ikut bergulir. Dulu Tagihan,
          // Cicilan, dan Target ada di bawah kartu anggaran, dan deretan
          // tabnya berpindah tempat saat isinya lebih pendek.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Rencana',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                    tr('{0}{1} · {2} hari lagi', [
                      dfmt('MMMM yyyy').format(label),
                      span.isEmpty ? '' : ' ($span)',
                      daysLeft
                    ]),
                    style: TextStyle(fontSize: 12.5, color: C.muted)),
                const SizedBox(height: 8),
                UnderlineTabs<_PlanSub>(
                  values: subs,
                  selected: sub,
                  labelOf: (t) => switch (t) {
                    _PlanSub.anggaran => tr('Anggaran'),
                    _PlanSub.tagihan => tr('Tagihan'),
                    _PlanSub.cicilan => tr('Cicilan'),
                    _PlanSub.target => tr('Target'),
                  },
                  alertOf: (t) => t == _PlanSub.tagihan && due
                      ? tr('ada yang jatuh tempo')
                      : null,
                  onChanged: show,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              // Kunci per tab: tiap tab mulai dari atas.
              key: ValueKey(sub),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: switch (sub) {
                _PlanSub.anggaran => _anggaran(context, now),
                _PlanSub.tagihan => _tagihan(context, now),
                _PlanSub.cicilan => _cicilan(context),
                _PlanSub.target => _target(context),
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- Pengaturan

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.store});
  final AppStore store;

  Widget _row(BuildContext context, IconData icon, Color color, String title,
          String subtitle, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Row(
            children: [
              CatIcon(icon: icon, color: color, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(subtitle,
                        style: TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: C.muted),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        final theme = switch (s.themeMode) {
          'light' => 'Terang',
          'dark' => 'Gelap',
          _ => 'Ikut HP',
        };
        final size = s.textScale >= 1.3
            ? 'Sangat besar'
            : s.textScale >= 1.15
                ? 'Besar'
                : 'Normal';
        final at = s.ratesUpdatedAt;
        final mode = switch (s.captureMode) {
          'off' => 'Mati',
          'ask' => 'Tanya dulu',
          _ => 'Otomatis',
        };
        return Scaffold(
          appBar: pageBar('Preferensi'),
          body: ListView(
            padding: pagePad(context, 32),
            children: [
              const SmallLabel('Tampilan'),
              const SizedBox(height: 6),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(children: [
                  _row(context, Icons.palette_rounded, C.accentDark, 'Tampilan',
                      tr('{0} · huruf {1} · {2}', [tr(theme), tr(size), tr(C.accents[s.accentIndex].$1)]),
                      () => _pushPage(context, AppearancePage(store: store))),
                  _row(
                      context,
                      Icons.dashboard_customize_rounded,
                      C.blueDark,
                      'Atur beranda',
                      tr('{0} kartu tampil', [s.homeCards.length]),
                      () => showSheet<void>(
                          context, HomeCardsSheet(store: store))),
                  _row(
                      context,
                      Icons.toggle_on_rounded,
                      C.income,
                      'Fitur',
                      tr('{0} dari {1} menyala', [store.featuresOnCount, kFeatureList.length]),
                      () => _pushPage(context, FeaturesPage(store: store))),
                ]),
              ),
              const SizedBox(height: 14),
              const SmallLabel('Keuangan'),
              const SizedBox(height: 6),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(children: [
                  _row(
                      context,
                      Icons.event_repeat_rounded,
                      C.amberDark,
                      'Awal bulan keuangan',
                      s.periodStartDay == 1
                          ? 'Tanggal 1 (bulan kalender)'
                          : tr('Tanggal {0} (gajian) · {1}', [
                              s.periodStartDay,
                              periodSpanText(periodLabelOf(DateTime.now()))
                            ]),
                      () => PeriodStartTile(store: store)._pick(context)),
                  _row(
                      context,
                      Icons.currency_exchange_rounded,
                      C.income,
                      'Mata uang & kurs',
                      at == null
                          ? 'Kurs bawaan'
                          : tr('Diperbarui {0}',
                              [dfmt('d MMM yyyy').format(at)]),
                      () => _pushPage(context, CurrencyPage(store: store))),
                ]),
              ),
              const SizedBox(height: 14),
              const SmallLabel('Otomatis & pengingat'),
              const SizedBox(height: 6),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(children: [
                  _row(context, Icons.notifications_active_rounded, C.blueDark,
                      'Catat otomatis',
                      tr('Dari notifikasi bank: {0}', [tr(mode)]),
                      () => _pushPage(context, AutoCapturePage(store: store))),
                  _row(context, Icons.alarm_rounded, C.amberDark, 'Notifikasi',
                      'Pengingat harian, tagihan, ringkasan',
                      () => _pushPage(context, NotificationsPage(store: store))),
                ]),
              ),
              const SizedBox(height: 14),
              const SmallLabel('Keamanan'),
              const SizedBox(height: 6),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: _row(
                    context,
                    Icons.lock_rounded,
                    C.redDark,
                    'Keamanan',
                    s.pin == null ? 'PIN belum diatur' : 'PIN aktif',
                    () => _pushPage(context, SecurityPage(store: store))),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Tema, ukuran huruf, dan warna utama.
class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        return Scaffold(
          appBar: pageBar('Tampilan'),
          body: ListView(
            padding: pagePad(context, 32),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SmallLabel('Tema'),
                    const SizedBox(height: 8),
                    Segmented<String>(
                      values: const ['system', 'light', 'dark'],
                      selected: s.themeMode,
                      labelOf: (v) => switch (v) {
                        'light' => 'Terang',
                        'dark' => 'Gelap',
                        _ => 'Ikut HP',
                      },
                      dense: true,
                      onChanged: (v) =>
                          store.updateSettings((x) => x.themeMode = v),
                    ),
                    const SizedBox(height: 16),
                    const SmallLabel('Ukuran huruf'),
                    const SizedBox(height: 8),
                    Segmented<double>(
                      values: const [1.0, 1.15, 1.3],
                      selected: s.textScale,
                      labelOf: (v) => switch (v) {
                        1.15 => 'Besar',
                        1.3 => 'Sangat besar',
                        _ => 'Normal',
                      },
                      dense: true,
                      onChanged: (v) =>
                          store.updateSettings((x) => x.textScale = v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'Dikalikan dengan ukuran huruf HP, dibatasi supaya tampilan tetap rapi.',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                    const SizedBox(height: 16),
                    const SmallLabel('Bahasa'),
                    const SizedBox(height: 8),
                    Segmented<String>(
                      values: const ['id', 'en', 'zh'],
                      selected: s.lang,
                      labelOf: (v) => langName(langOf(v)),
                      dense: true,
                      onChanged: (v) => store.updateSettings((x) => x.lang = v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'English dan 简体中文 diterjemahkan bertahap. Yang belum diterjemahkan tetap tampil dalam bahasa Indonesia.',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                    const SizedBox(height: 16),
                    const SmallLabel('Gaya ikon kategori'),
                    const SizedBox(height: 8),
                    Segmented<String>(
                      values: const ['cartoon', 'flat', 'classic', 'mono'],
                      selected: s.iconStyle,
                      labelOf: (v) => switch (v) {
                        'classic' => 'Klasik',
                        'flat' => 'Flat',
                        'mono' => 'Mono',
                        _ => 'Kartun',
                      },
                      dense: true,
                      onChanged: (v) =>
                          store.updateSettings((x) => x.iconStyle = v),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final k in const [
                          'food',
                          'coffee',
                          'bag',
                          'pill',
                          'invest'
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CatIcon(
                                icon: iconOf(k),
                                art: k,
                                color: C.accent,
                                size: 34),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SmallLabel('Animasi pembuka'),
                    const SizedBox(height: 8),
                    Segmented<String>(
                      values: const ['once', 'always', 'off'],
                      selected: s.splashMode,
                      labelOf: (v) => switch (v) {
                        'always' => 'Tiap buka',
                        'off' => 'Mati',
                        _ => 'Sekali saja',
                      },
                      dense: true,
                      onChanged: (v) =>
                          store.updateSettings((x) => x.splashMode = v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'Sekali saja: hanya saat pertama kali dibuka. Tiap buka: versi singkat sekitar 1 detik. Otomatis dilewati kalau "Kurangi animasi" di HP menyala.',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SmallLabel('Bentuk grafik kategori'),
                    const SizedBox(height: 8),
                    Segmented<String>(
                      values: const ['donut', 'pie'],
                      selected: s.chartShape,
                      labelOf: (v) => v == 'pie' ? 'Lingkaran penuh' : 'Cincin',
                      dense: true,
                      onChanged: (v) =>
                          store.updateSettings((x) => x.chartShape = v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'Dipakai di grafik pengeluaran per kategori di Statistik.',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                onTap: () =>
                    showSheet<void>(context, AccentPickerSheet(store: store)),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                          color: C.accentDark, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Warna utama',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          Text(C.accents[s.accentIndex].$1,
                              style: TextStyle(fontSize: 12, color: C.muted)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: C.muted),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                onTap: () => showSheet<void>(context, ProfileSheet(store: store)),
                child: Row(
                  children: [
                    Avatar(path: s.avatarPath, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nama dan foto',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          Text(s.displayName,
                              style: TextStyle(fontSize: 12, color: C.muted)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: C.muted),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
