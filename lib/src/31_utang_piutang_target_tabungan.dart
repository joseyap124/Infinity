part of '../main.dart';

// =============================================================================
// TARGET TABUNGAN (v1.5)
// Utang-piutang dihapus di v7.3.0 (bersama Patungan). Model [Debt] tetap ada
// supaya catatan lama di file tetap terbaca dan tersimpan apa adanya, tapi
// tidak ditampilkan dan tidak dihitung di mana pun.
// =============================================================================

/// Id akun "Talangan Patungan" yang dulu dibuat otomatis oleh Patungan
/// (dihapus di v7.3.0). Akunnya, kalau ada, tetap akun biasa; id ini dipakai
/// supaya akun itu tetap dikecualikan dari "Aman dibelanjakan" dan pengecekan.
const String kTalanganId = 'talangan';

class DebtPayment {
  const DebtPayment({required this.date, required this.amount});
  final DateTime date;
  final double amount;

  Map<String, dynamic> toJson() =>
      {'date': date.toIso8601String(), 'amount': amount};

  factory DebtPayment.fromJson(Map<String, dynamic> j) => DebtPayment(
        date: DateTime.tryParse(_s(j['date']) ?? '') ?? DateTime.now(),
        amount: _d(j['amount']),
      );
}

class Debt {
  Debt({
    required this.id,
    required this.person,
    required this.theyOwe,
    required this.amount,
    required this.date,
    this.due,
    this.note = '',
    this.holdAccountId,
    List<DebtPayment>? payments,
  }) : payments = payments ?? [];

  /// Akun penampung talangan (patungan). Kalau ada, pembayaran dari teman
  /// dipindah dari akun ini ke akun penerima supaya saldo tetap benar.
  final String? holdAccountId;

  final String id;
  String person;

  /// true = piutang (orang lain berutang ke kamu), false = utang kamu.
  bool theyOwe;
  double amount;
  DateTime date;
  DateTime? due;
  String note;
  final List<DebtPayment> payments;

  double get paid => payments.fold(0.0, (s, p) => s + p.amount);
  double get remaining => math.max(0, amount - paid);
  bool get settled => remaining < 0.0005;

  bool overdue(DateTime now) {
    final d = due;
    return !settled && d != null && dayOnly(d).isBefore(dayOnly(now));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'person': person,
        'theyOwe': theyOwe,
        'amount': amount,
        'date': date.toIso8601String(),
        'due': due?.toIso8601String(),
        'note': note,
        if (holdAccountId != null) 'holdAccountId': holdAccountId,
        'payments': payments.map((p) => p.toJson()).toList(),
      };

  factory Debt.fromJson(Map<String, dynamic> j) => Debt(
        id: j['id'] as String,
        person: _s(j['person']) ?? '',
        theyOwe: j['theyOwe'] == true,
        amount: _d(j['amount']),
        date: DateTime.tryParse(_s(j['date']) ?? '') ?? DateTime.now(),
        due: DateTime.tryParse(_s(j['due']) ?? ''),
        note: _s(j['note']) ?? '',
        holdAccountId: _s(j['holdAccountId']),
        payments: _list(j['payments']).map(DebtPayment.fromJson).toList(),
      );
}

class Goal {
  Goal({
    required this.id,
    required this.name,
    required this.target,
    this.accountId,
    this.saved = 0,
    this.deadline,
    this.monthly,
    required this.color,
  });

  final String id;
  String name;
  double target;

  /// Kalau diisi, progres = saldo akun ini (mis. akun "Tabungan").
  String? accountId;

  /// Progres manual kalau tidak terhubung ke akun.
  double saved;
  DateTime? deadline;

  /// Rencana setoran tetap per bulan. Kalau diisi, tenggat tidak dipakai:
  /// kapan tercapai dihitung dari setoran ini (lihat [goalEta]).
  double? monthly;
  int color;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'target': target,
        'accountId': accountId,
        'saved': saved,
        'deadline': deadline?.toIso8601String(),
        if (monthly != null) 'monthly': monthly,
        'color': color,
      };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        name: _s(j['name']) ?? 'Target',
        target: _d(j['target']),
        accountId: _s(j['accountId']),
        saved: _d(j['saved']),
        deadline: DateTime.tryParse(_s(j['deadline']) ?? ''),
        monthly: _d(j['monthly']) > 0 ? _d(j['monthly']) : null,
        color: _i(j['color'], kPalette.first),
      );
}

extension DebtsGoalsStore on AppStore {
  double goalProgress(Goal g) {
    final a = g.accountId;
    if (a != null && accountById(a) != null) {
      return math.max(0, toIDR(balanceOf(a), currencyOf(a)));
    }
    return math.max(0, g.saved);
  }

  /// Jumlah bulan dari [now] sampai bulan [d] (minimal 1: tenggat di bulan ini
  /// berarti semuanya harus masuk bulan ini).
  static int monthsUntil(DateTime d, DateTime now) =>
      math.max(1, (d.year - now.year) * 12 + d.month - now.month);

  /// Setoran per bulan. Rencana setoran tetap dipakai apa adanya; kalau tidak
  /// ada, dihitung dari sisa target dibagi bulan sampai tenggat. Null kalau
  /// tidak ada rencana atau sudah tercapai.
  double? goalPerMonth(Goal g, DateTime now) {
    final left = g.target - goalProgress(g);
    if (left <= 0) return null;
    final m = g.monthly;
    if (m != null && m > 0) return math.min(m, left);
    final d = g.deadline;
    if (d == null) return null;
    return left / monthsUntil(d, now);
  }

  /// Bulan target tercapai: tenggat yang dipilih, atau perkiraan dari
  /// rencana setoran tetap. Null kalau tidak ada rencana atau sudah tercapai.
  DateTime? goalEta(Goal g, DateTime now) {
    final left = g.target - goalProgress(g);
    if (left <= 0) return null;
    final m = g.monthly;
    if (m != null && m > 0) {
      return DateTime(now.year, now.month + (left / m).ceil());
    }
    return g.deadline;
  }

  /// Jumlah bulan sampai [goalEta].
  int? goalMonthsLeft(Goal g, DateTime now) {
    final e = goalEta(g, now);
    return e == null ? null : monthsUntil(e, now);
  }

  void upsertGoal(Goal g) {
    final i = goals.indexWhere((x) => x.id == g.id);
    if (i >= 0) {
      goals[i] = g;
    } else {
      goals.add(g);
    }
    _commit();
  }

  void deleteGoal(String id) {
    goals.removeWhere((g) => g.id == id);
    _commit();
  }

  void addToGoal(Goal g, double delta) {
    g.saved = math.max(0, g.saved + delta);
    _commit();
  }
}

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: pageBar('Target tabungan'),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () =>
              showSheet<void>(context, GoalEditorSheet(store: store)),
          backgroundColor: C.accentDark,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Target baru'),
        ),
        body: ListView(
          padding: pagePad(context, 100),
          children: [
            if (store.goals.isEmpty)
              const AppCard(
                child: EmptyState(
                  icon: Icons.savings_rounded,
                  title: 'Belum ada target',
                  subtitle:
                      'Misalnya "Dana darurat Rp10 juta". Progres bisa ikut saldo akun tabungan atau diisi manual.',
                ),
              ),
            for (final g in store.goals)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GoalCard(store: store, goal: g),
              ),
          ],
        ),
      ),
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.store, required this.goal, this.compact = false});
  final AppStore store;
  final Goal goal;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = store.goalProgress(goal);
    final ratio = goal.target <= 0 ? 0.0 : (p / goal.target).clamp(0.0, 1.0);
    final done = ratio >= 1;
    final now = DateTime.now();
    final per = store.goalPerMonth(goal, now);
    final eta = store.goalEta(goal, now);
    final nLeft = store.goalMonthsLeft(goal, now);
    final byMonthly = goal.monthly != null && goal.monthly! > 0;
    final color = Color(goal.color);
    final acc = goal.accountId == null ? null : store.accountById(goal.accountId!);
    return AppCard(
      onTap: () => showSheet<void>(context, GoalEditorSheet(store: store, goal: goal)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CatIcon(
                  art: done ? 'piala' : 'saving',
                  icon: done ? Icons.emoji_events_rounded : Icons.savings_rounded,
                  color: color,
                  size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                        acc != null
                            ? tr('Ikut saldo {0}', [acc.name])
                            : 'Diisi manual',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
              Text('${(ratio * 100).floor()}%',
                  style: TextStyle(
                      fontWeight: FontWeight.w900, color: darken(color))),
            ],
          ),
          const SizedBox(height: 10),
          FunProgressBar(value: ratio, color: color, height: 10),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(tr('{0} dari {1}', [money(p), money(goal.target)]),
                    style: TextStyle(fontSize: 12.5, color: C.carbon)),
              ),
              if (eta != null && !done)
                Text(DateFormat('MMM yyyy', gDateLoc).format(eta),
                    style: TextStyle(fontSize: 12, color: C.muted)),
            ],
          ),
          if (per != null && eta != null && nLeft != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: compact
                  ? Text(tr('{0} / bulan', [money(per)]),
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800, color: darken(color)))
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('{0} / bulan', [money(per)]),
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: darken(color))),
                          const SizedBox(height: 1),
                          Text(
                              byMonthly
                                  ? tr('Estimasi tercapai {0} · {1} bulan lagi', [
                                      DateFormat('MMM yyyy', gDateLoc).format(eta),
                                      '$nLeft'
                                    ])
                                  : tr('Sampai {0} · {1} bulan lagi', [
                                      DateFormat('MMM yyyy', gDateLoc).format(eta),
                                      '$nLeft'
                                    ]),
                              style: TextStyle(fontSize: 12, color: C.carbon)),
                        ],
                      ),
                    ),
            ),
          if (done)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Tercapai! 🎉',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: C.income)),
            ),
          if (!compact && acc == null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _adjust(context, -1),
                    icon: const Icon(Icons.remove_rounded),
                    label: const Text('Ambil'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _adjust(context, 1),
                    style: FilledButton.styleFrom(backgroundColor: C.accentDark),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Setor'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _adjust(BuildContext context, int sign) async {
    final ctrl = TextEditingController();
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(sign > 0 ? tr('Setor ke {0}', [goal.name]) : tr('Ambil dari {0}', [goal.name]),
            style: const TextStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [AmountFormatter(decimals: false)],
          decoration: fieldDeco('Jumlah', prefix: 'Rp '),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, parseAmount(ctrl.text)),
            style: FilledButton.styleFrom(backgroundColor: C.accentDark),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (v == null || v <= 0) return;
    store.addToGoal(goal, sign * v);
  }
}

class GoalEditorSheet extends StatefulWidget {
  const GoalEditorSheet({super.key, required this.store, this.goal});
  final AppStore store;
  final Goal? goal;

  @override
  State<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<GoalEditorSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _monthly = TextEditingController();
  String? _accountId;
  DateTime? _deadline;
  // 'deadline' = tentukan tenggat, hitung setoran; 'monthly' = tentukan setoran, hitung kapan tercapai.
  String _plan = 'deadline';
  late int _color;
  String? _error;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _name.text = g?.name ?? '';
    if (g != null) _target.text = amountToInput(g.target, 'IDR');
    _accountId = g?.accountId;
    _deadline = g?.deadline;
    if (g?.monthly != null) {
      _plan = 'monthly';
      _monthly.text = amountToInput(g!.monthly!, 'IDR');
    }
    _color = g?.color ?? kPalette[widget.store.goals.length % kPalette.length];
    // Kartu hasil ikut berubah saat angka diketik.
    _target.addListener(_refresh);
    _monthly.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _monthly.dispose();
    super.dispose();
  }

  /// Target sementara dari isian saat ini, untuk pratinjau hasil hitungan.
  Goal _draft() => Goal(
        id: widget.goal?.id ?? 'draft',
        name: _name.text,
        target: parseAmount(_target.text),
        accountId: _accountId,
        saved: widget.goal?.saved ?? 0,
        deadline: _plan == 'deadline' ? _deadline : null,
        monthly: _plan == 'monthly' && parseAmount(_monthly.text) > 0
            ? parseAmount(_monthly.text)
            : null,
        color: _color,
      );

  void _save() {
    final name = _name.text.trim();
    final target = parseAmount(_target.text);
    if (name.isEmpty) {
      setState(() => _error = 'Isi nama targetnya.');
      return;
    }
    if (target <= 0) {
      setState(() => _error = 'Target harus lebih dari 0.');
      return;
    }
    final monthly = parseAmount(_monthly.text);
    if (_plan == 'monthly' && monthly <= 0) {
      setState(() => _error = 'Isi setoran per bulan, atau pilih Tentukan tenggat.');
      return;
    }
    final old = widget.goal;
    widget.store.upsertGoal(Goal(
      id: old?.id ?? widget.store.newId(),
      name: name,
      target: target,
      accountId: _accountId,
      saved: old?.saved ?? 0,
      // Dua mode saling menggantikan: yang tidak dipakai dikosongkan.
      deadline: _plan == 'deadline' ? _deadline : null,
      monthly: _plan == 'monthly' ? monthly : null,
      color: _color,
    ));
    Navigator.pop(context);
  }

  /// Kartu hasil hitungan dua arah, ikut berubah saat isian berubah.
  Widget _planResult() {
    final store = widget.store;
    final g = _draft();
    final now = DateTime.now();
    final color = darken(Color(_color));
    Widget box(List<Widget> kids) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Color(_color).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids),
        );
    if (g.target <= 0) {
      return box([
        Text('Isi target dulu, hasil hitungan muncul di sini.',
            style: TextStyle(fontSize: 12.5, color: C.muted)),
      ]);
    }
    final have = store.goalProgress(g);
    final left = g.target - have;
    if (left <= 0) {
      return box([
        Text('Tercapai! 🎉',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
      ]);
    }
    final per = store.goalPerMonth(g, now);
    final eta = store.goalEta(g, now);
    final n = store.goalMonthsLeft(g, now);
    final String big;
    final String sub;
    if (per == null || eta == null || n == null) {
      big = '-';
      sub = _plan == 'monthly'
          ? 'Isi setoran per bulan untuk melihat kapan tercapai.'
          : 'Pilih tenggat untuk melihat setoran per bulan.';
    } else if (_plan == 'monthly') {
      big = tr('Tercapai {0}', [DateFormat('MMM yyyy', gDateLoc).format(eta)]);
      sub = tr('Dengan {0} per bulan, {1} bulan lagi.', [money(per), '$n']);
    } else {
      big = tr('Perlu {0} per bulan', [money(per)]);
      sub = tr('{0} bulan sampai {1}', [
        '$n',
        DateFormat('MMM yyyy', gDateLoc).format(eta),
      ]);
    }
    return box([
      Text(big, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
      const SizedBox(height: 2),
      Text(sub, style: TextStyle(fontSize: 12.5, color: C.carbon)),
      const SizedBox(height: 8),
      Text(tr('Terkumpul {0} · kurang {1}', [money(have), money(left)]),
          style: TextStyle(fontSize: 12, color: C.muted)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.goal == null ? 'Target baru' : 'Edit target',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              IconButton(
                tooltip: tr('Tutup'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: fieldDeco('Nama target', icon: Icons.flag_rounded)
                .copyWith(hintText: tr('mis. Dana darurat')),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _target,
            keyboardType: TextInputType.number,
            inputFormatters: [AmountFormatter(decimals: false)],
            decoration: fieldDeco('Target', icon: Icons.savings_rounded, prefix: 'Rp '),
          ),
          const SizedBox(height: 14),
          const SmallLabel('Rencana menabung'),
          const SizedBox(height: 8),
          Segmented<String>(
            values: const ['deadline', 'monthly'],
            selected: _plan,
            labelOf: (v) => v == 'monthly' ? 'Tentukan setoran' : 'Tentukan tenggat',
            iconOf: (v) => v == 'monthly' ? Icons.payments_rounded : Icons.event_rounded,
            dense: true,
            onChanged: (v) => setState(() => _plan = v),
          ),
          const SizedBox(height: 10),
          if (_plan == 'deadline') ...[
            FormRow(
              label: 'Tenggat',
              accent: C.accentDark,
              onTap: () async {
                final v = await showDatePicker(
                    context: context,
                    initialDate:
                        _deadline ?? DateTime.now().add(const Duration(days: 180)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100));
                if (v != null) setState(() => _deadline = v);
              },
              child: Row(
                children: [
                  Expanded(
                    child: FormValue(
                        _deadline == null
                            ? null
                            : DateFormat('d MMM yyyy', gDateLoc).format(_deadline!),
                        placeholder: 'Opsional'),
                  ),
                  if (_deadline != null)
                    IconButton(
                      tooltip: tr('Hapus tenggat'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _deadline = null),
                      icon: Icon(Icons.close_rounded, size: 18, color: C.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final m in const [6, 12, 24])
                  ActionChip(
                    label: Text(m == 12
                        ? '1 tahun'
                        : m == 24
                            ? '2 tahun'
                            : '$m bulan'),
                    onPressed: () {
                      final n = DateTime.now();
                      setState(() => _deadline = DateTime(n.year, n.month + m, n.day));
                    },
                  ),
              ],
            ),
          ] else
            TextField(
              controller: _monthly,
              keyboardType: TextInputType.number,
              inputFormatters: [AmountFormatter(decimals: false)],
              decoration:
                  fieldDeco('Setoran per bulan', icon: Icons.payments_rounded, prefix: 'Rp '),
            ),
          const SizedBox(height: 10),
          _planResult(),
          const SizedBox(height: 12),
          const SmallLabel('Progres dihitung dari'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Isi manual'),
                selected: _accountId == null,
                onSelected: (_) => setState(() => _accountId = null),
              ),
              for (final a in store.accounts)
                ChoiceChip(
                  label: Text(tr('Saldo {0}', [a.name])),
                  selected: _accountId == a.id,
                  onSelected: (_) => setState(() => _accountId = a.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const SmallLabel('Warna'),
          const SizedBox(height: 8),
          _ColorPicker(
              selected: _color, onSelected: (c) => setState(() => _color = c)),
          if (_error != null) ...[
            const SizedBox(height: 8),
            ErrorBox(_error!),
          ],
          const SizedBox(height: 14),
          PrimaryButton(label: 'Simpan', onPressed: _save),
          if (widget.goal != null)
            TextButton.icon(
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: 'Hapus target?',
                    message: tr('Target "{0}" akan dihapus. Saldo akun tidak berubah.', [widget.goal!.name]),
                    confirmLabel: 'Hapus',
                    destructive: true);
                if (!ok || !context.mounted) return;
                store.deleteGoal(widget.goal!.id);
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: C.redDark),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus target'),
            ),
        ],
      ),
    );
  }
}
