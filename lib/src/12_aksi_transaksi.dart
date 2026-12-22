part of '../main.dart';

// =============================================================================
// AKSI TRANSAKSI (dipakai banyak layar)
// =============================================================================

String _defaultTitle(AppStore store, TxDraft d) {
  if (d.type == TxType.transfer) {
    return 'Transfer ke ${store.accountName(d.toAccountId)}';
  }
  return store.categoryById(d.categoryId)?.name ?? d.type.label;
}

Future<FormResult?> showTxForm(
  BuildContext context,
  AppStore store, {
  required TxDraft draft,
  FormMode mode = FormMode.transaction,
  String? excludeTxId,
  bool isEditing = false,
  Frequency? frequency,
  Future<void> Function(FormResult r)? onContinue,
  UnsavedForm? resume,
  ValueChanged<UnsavedForm>? onUnsaved,
}) {
  return showSheet<FormResult>(
    context,
    TxFormSheet(
      store: store,
      draft: resume?.draft ?? draft,
      mode: mode,
      excludeTxId: excludeTxId,
      isEditing: isEditing,
      frequency: resume?.frequency ?? frequency,
      onContinue: onContinue,
      resume: resume,
      onUnsaved: onUnsaved,
    ),
  );
}

/// Konteks Navigator utama. Tetap ada walau halaman pemanggilnya sudah
/// ditutup, jadi tombol di pesan bawah (Ubah, Lanjutkan) selalu berfungsi.
BuildContext _rootContext(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).context;

/// Form ditutup (X, digeser ke bawah, atau tombol kembali) dengan isian yang
/// belum disimpan. Tidak bertanya dulu, karena biasanya memang mau batal;
/// pesannya memberi jalan kembali (v7.9.0).
void _offerResume(BuildContext root, AppStore store, UnsavedForm f,
    {required bool isEditing, required VoidCallback onResume}) {
  final d = f.draft;
  snack(
      root,
      isEditing
          ? 'Perubahan belum disimpan'
          : d.amount > 0
              ? tr('{0} belum disimpan',
                  [money(d.amount, store.currencyOf(d.accountId))])
              : 'Isian belum disimpan',
      action: SnackBarAction(label: tr('Lanjutkan'), onPressed: onResume),
      seconds: 8);
}

/// Saldo atau limit kartu kredit yang tidak cukup untuk sebuah pengeluaran
/// atau transfer (v7.9.0). Dulu form menolak menyimpan. Sekarang hanya
/// memperingatkan: saldo di Kept cuma catatan, uangnya bisa saja sudah
/// benar-benar keluar sementara isi saldonya lupa dicatat.
class FundsWarning {
  const FundsWarning(
      {required this.account, required this.balance, required this.after});
  final Account account;

  /// Saldo menurut Kept, sebelum dan sesudah transaksi ini.
  final double balance;
  final double after;

  bool get isCredit => account.type == AccountType.credit;

  /// [hide]: nominal saldo disembunyikan (ikon mata di Beranda).
  String title({bool hide = false}) => isCredit
      ? tr('Melewati limit {0}', [account.name])
      : hide
          ? tr('Saldo {0} di Kept kurang', [account.name])
          : tr('Saldo {0} di Kept {1}',
              [account.name, money(balance, account.currency)]);

  String body({bool hide = false}) {
    if (isCredit) {
      final left = math.max(0.0, account.creditLimit + balance);
      return hide
          ? tr('Kalau transaksinya memang sudah terjadi, simpan saja.')
          : tr('Sisa limitnya {0}. Kalau transaksinya memang sudah terjadi, simpan saja.',
              [money(left, account.currency)]);
    }
    return hide
        ? tr('Kalau uangnya memang sudah keluar, simpan saja. Saldonya jadi minus.')
        : tr('Kalau uangnya memang sudah keluar, simpan saja. Saldonya jadi {0}.',
            [money(after, account.currency)]);
  }

  /// Tautan di ujung peringatan, membuka form akunnya.
  String get fixLabel => isCredit ? tr('Ubah limit') : tr('Samakan saldo');

  /// Satu kalimat untuk pesan setelah Catat cepat menyimpan.
  String savedNote({bool hide = false}) => isCredit
      ? tr('Melewati limit {0}.', [account.name])
      : hide
          ? tr('Saldo {0} jadi minus.', [account.name])
          : tr('Saldo {0} jadi {1}.',
              [account.name, money(after, account.currency)]);
}

extension FundsCheck on AppStore {
  /// null = saldo atau limitnya cukup, atau tidak perlu diperiksa.
  FundsWarning? fundsWarning(TxType type, String accountId, double amount,
      {String? excludeTxId}) {
    if (type == TxType.income || amount <= 0) return null;
    final acc = accountById(accountId);
    if (acc == null) return null;
    final bal = balanceOf(accountId, excludeTxId: excludeTxId);
    final after = bal - amount;
    final short = acc.type == AccountType.credit
        ? acc.creditLimit > 0 && after < -acc.creditLimit - 0.001
        : after < -0.001;
    return short
        ? FundsWarning(account: acc, balance: bal, after: after)
        : null;
  }

  /// Kalimat anggaran setelah pengeluaran dicatat, hanya kalau sisanya di
  /// bawah 10% atau sudah lewat.
  String? budgetNote(DateTime now) {
    final s = settings;
    if (s.globalBudget <= 0) return null;
    final left =
        s.globalBudget - sumIDR(TxType.expense, s.budgetPeriod.range(now));
    if (BudgetStatus.of(left / s.globalBudget) != BudgetStatus.broke) {
      return null;
    }
    final p = tr(s.budgetPeriod.current);
    if (s.hideBalance) {
      return left < 0
          ? tr('Anggaran {0} sudah lewat.', [p])
          : tr('Anggaran {0} hampir habis.', [p]);
    }
    return left < 0
        ? tr('Anggaran {0} lewat {1}.', [p, money(-left)])
        : tr('Anggaran {0} tinggal {1}.', [p, money(left)]);
  }

  /// Pesan setelah transaksi disimpan (v7.9.0). Menyebut kategori dan akunnya,
  /// karena kategori terisi otomatis dan yang salah mudah lolos. [funds] diisi
  /// oleh Catat cepat, yang menyimpan tanpa memperingatkan dulu.
  String savedMessage(Transaction t, DateTime now, {FundsWarning? funds}) {
    final amount = money(t.amount, currencyOf(t.accountId));
    final from = accountName(t.accountId);
    final where = t.type == TxType.transfer
        ? '$from → ${accountName(t.toAccountId)}'
        : '${t.splits.length > 1 ? tr('{0} kategori', [t.splits.length]) : shortCategoryName(categoryById(t.categoryId)?.name ?? 'Tanpa kategori')} · $from';
    final note = t.type == TxType.expense ? budgetNote(now) : null;
    return [
      '${t.type == TxType.income ? '+' : ''}$amount · $where',
      if (funds != null) funds.savedNote(hide: settings.hideBalance),
      ?note,
    ].join('\n');
  }
}

/// Mengembalikan true kalau transaksi disimpan. [onSaved] juga dipanggil kalau
/// form sempat ditutup lalu disimpan lewat "Lanjutkan".
Future<bool> openTxForm(
  BuildContext context,
  AppStore store, {
  TxType type = TxType.expense,
  TxTemplate? template,
  TxDraft? prefill,
  bool keepPrefillDate = false,
  String? toAccountId,
  double? amount,
  UnsavedForm? resume,
  VoidCallback? onSaved,
}) async {
  final root = _rootContext(context);
  TxDraft draft;
  if (resume != null) {
    draft = resume.draft;
  } else if (prefill != null) {
    if (!keepPrefillDate) prefill.date = DateTime.now();
    draft = prefill;
  } else if (template != null) {
    draft = TxDraft.fromTemplate(template);
  } else {
    var from = store.defaultAccountId;
    if (toAccountId != null && from == toAccountId) {
      from = store.accounts
          .firstWhere(
              (a) => a.id != toAccountId && a.type != AccountType.credit,
              orElse: () => store.accounts.first)
          .id;
    }
    draft = TxDraft(
        type: type,
        accountId: from,
        toAccountId: toAccountId,
        amount: amount ?? 0);
  }
  UnsavedForm? unsaved;
  final r = await showTxForm(context, store,
      draft: draft,
      resume: resume,
      onUnsaved: (u) => unsaved = u,
      // Simpan & lanjut: simpan tanpa menutup form.
      onContinue: (r) async {
        if (root.mounted) _commitNewTx(root, store, r, announce: false);
      });
  if (!root.mounted) return false;
  if (r == null) {
    final u = unsaved;
    if (u != null) {
      _offerResume(root, store, u,
          isEditing: false,
          onResume: () =>
              openTxForm(root, store, resume: u, onSaved: onSaved));
    }
    return false;
  }
  _commitNewTx(root, store, r, announce: true);
  onSaved?.call();
  return true;
}

/// Menyimpan hasil form transaksi baru, termasuk template dan peringatan
/// anggaran. [announce] false kalau form masih terbuka (Simpan & lanjut).
Transaction _commitNewTx(BuildContext context, AppStore store, FormResult r,
    {required bool announce, bool undo = false, FundsWarning? funds}) {
  final before = store.budgetStatusNow();
  final t = r.draft.toTransaction(store.newId());
  store.upsertTransaction(t);
  if (r.saveAsTemplate) store.addTemplate(r.draft.toTemplate(store.newId()));

  final status = store.budgetStatusNow();
  final st = store.settings;
  if (t.type == TxType.expense &&
      st.notifEnabled &&
      st.notifBudget &&
      status != null &&
      status != BudgetStatus.safe &&
      status != before) {
    final left = st.globalBudget -
        store.sumIDR(TxType.expense, st.budgetPeriod.range(DateTime.now()));
    unawaited(Notifier.instance.showNow(
        2,
        tr('Anggaran {0}: {1}',
            [tr(st.budgetPeriod.current), tr(budgetStatusText(status, left))]),
        st.notifHideAmounts
            ? tr('Buka Kept untuk lihat sisa anggaran.')
            : left < 0
                ? tr('Lewat {0} dari {1}.',
                    [money(-left), money(st.globalBudget)])
                : tr('Sisa {0} dari {1}.',
                    [money(left), money(st.globalBudget)])));
  }
  if (!announce) return t;
  final root = _rootContext(context);
  snack(root, store.savedMessage(t, DateTime.now(), funds: funds),
      // Catat cepat langsung menyimpan, jadi yang dibutuhkan pembatalan. Dari
      // form, yang paling sering salah adalah kategorinya.
      action: undo
          ? SnackBarAction(
              label: tr('Batalkan'),
              onPressed: () => store.deleteTransaction(t.id),
            )
          : SnackBarAction(
              label: tr('Ubah'),
              onPressed: () {
                final i = store.transactions.indexWhere((x) => x.id == t.id);
                if (i < 0 || !root.mounted) return;
                editTx(root, store, store.transactions[i]);
              },
            ));
  return t;
}

/// Alasan template tidak bisa disimpan tanpa form (null = bisa langsung).
/// Cermin dari pemeriksaan di form supaya hasilnya sama.
String? _quickSaveProblem(AppStore store, TxTemplate t) {
  if (t.amount <= 0) return 'nominal kosong';
  final acc = store.accountById(t.accountId);
  if (acc == null) return 'akun hilang';
  if (t.type == TxType.transfer) {
    final to = store.accountById(t.toAccountId);
    if (to == null || to.id == acc.id) return 'akun tujuan tidak valid';
    if (to.currency != acc.currency && (t.toAmount ?? 0) <= 0) {
      return 'jumlah diterima kosong';
    }
  } else {
    if (t.categoryId == null || store.categoryById(t.categoryId) == null) {
      return 'kategori hilang';
    }
  }
  return null;
}

/// Ketuk template di Catat cepat: langsung tersimpan (tanggal = sekarang) dan
/// muncul tombol Batalkan. Kalau template belum lengkap, form dibuka seperti
/// biasa supaya bisa dilengkapi. Saldo yang kurang tidak menghalangi (v7.9.0);
/// pesannya menyebut saldonya jadi berapa. Mengembalikan true kalau ada
/// transaksi tersimpan.
Future<bool> quickSaveTemplate(
    BuildContext context, AppStore store, TxTemplate t) async {
  if (_quickSaveProblem(store, t) != null) {
    return openTxForm(context, store, template: t);
  }
  final draft = TxDraft.fromTemplate(t);
  if (draft.title.trim().isEmpty) draft.title = _defaultTitle(store, draft);
  HapticFeedback.lightImpact();
  final funds = store.fundsWarning(t.type, t.accountId, t.amount);
  _commitNewTx(context, store, FormResult(draft),
      announce: true, undo: true, funds: funds);
  return true;
}

Future<void> editTx(BuildContext context, AppStore store, Transaction t,
    {UnsavedForm? resume}) async {
  final root = _rootContext(context);
  UnsavedForm? unsaved;
  final r = await showTxForm(context, store,
      draft: TxDraft.fromTransaction(t),
      excludeTxId: t.id,
      isEditing: true,
      resume: resume,
      onUnsaved: (u) => unsaved = u);
  if (!root.mounted) return;
  if (r == null) {
    final u = unsaved;
    if (u != null) {
      _offerResume(root, store, u,
          isEditing: true, onResume: () => editTx(root, store, t, resume: u));
    }
    return;
  }
  store.upsertTransaction(
      r.draft.toTransaction(t.id, recurringId: t.recurringId));
  snack(root, 'Transaksi diperbarui ✅');
}

String _txAmountText(AppStore store, Transaction t) {
  final m = money(t.amount, store.currencyOf(t.accountId));
  return switch (t.type) {
    TxType.expense => '-$m',
    TxType.income => '+$m',
    TxType.transfer => m,
  };
}

/// Konfirmasi sebelum menghapus (geser sering tidak sengaja).
Future<bool> confirmDeleteTx(
    BuildContext context, AppStore store, Transaction t) async {
  HapticFeedback.mediumImpact();
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      icon: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
            color: C.redDark.withValues(alpha: 0.12), shape: BoxShape.circle),
        child: Icon(Icons.delete_outline_rounded, color: C.redDark, size: 28),
      ),
      title: const Text('Hapus transaksi ini?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19)),
      content: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.line),
        ),
        child: Row(
          children: [
            CatIcon(icon: store.txIcon(t), art: store.txArt(t), color: store.txColor(t), size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: C.carbon)),
                  Text(DateFormat('d MMM yyyy · HH:mm', gDateLoc).format(t.date),
                      style: TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ),
            Text(_txAmountText(store, t),
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: t.type.amountColor,
                    fontSize: 13)),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18))),
                child: const Text('Batal'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                    backgroundColor: C.redDark,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18))),
                child: const Text('Hapus',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return r ?? false;
}

void deleteWithUndo(BuildContext context, AppStore store, Transaction t) {
  final removed = store.deleteTransaction(t.id);
  if (removed == null) return;
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    duration: const Duration(seconds: 3),
    persist: false,
    behavior: SnackBarBehavior.floating,
    backgroundColor: C.toast,
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    content: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Transaksi dihapus',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              Text('${t.title} · ${_txAmountText(store, t)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
    action: SnackBarAction(
      label: 'Urungkan',
      textColor: const Color(0xFF7CFC8A),
      onPressed: () => store.restoreTransaction(removed),
    ),
  ));
}

enum _DetailAction { edit, duplicate, copy, delete }

Future<void> openTxDetail(
    BuildContext context, AppStore store, Transaction t) async {
  final action = await showSheet<_DetailAction>(
      context, TransactionDetailSheet(store: store, transaction: t));
  if (action == null || !context.mounted) return;
  switch (action) {
    case _DetailAction.edit:
      await editTx(context, store, t);
    case _DetailAction.duplicate:
      await openTxForm(context, store,
          prefill: TxDraft.fromTransaction(t)..photos = []);
    case _DetailAction.copy:
      await Clipboard.setData(ClipboardData(text: txShareText(store, t)));
      if (context.mounted) snack(context, 'Teks transaksi disalin ✅');
    case _DetailAction.delete:
      if (await confirmDeleteTx(context, store, t) && context.mounted) {
        deleteWithUndo(context, store, t);
      }
  }
}

Future<void> openRecurringForm(BuildContext context, AppStore store,
    {RecurringRule? rule, UnsavedForm? resume}) async {
  final root = _rootContext(context);
  UnsavedForm? unsaved;
  final draft = rule == null
      ? TxDraft(
          type: TxType.expense,
          accountId: store.defaultAccountId,
          date: DateTime.now())
      : TxDraft(
          type: rule.type,
          title: rule.title,
          amount: rule.amount,
          toAmount: rule.toAmount,
          categoryId: rule.categoryId,
          accountId: rule.accountId,
          toAccountId: rule.toAccountId,
          note: rule.note,
          date: rule.nextDate);
  final r = await showTxForm(context, store,
      draft: draft,
      mode: FormMode.recurring,
      frequency: rule?.frequency ?? Frequency.monthly,
      isEditing: rule != null,
      resume: resume,
      onUnsaved: (u) => unsaved = u);
  if (!root.mounted) return;
  if (r == null) {
    final u = unsaved;
    if (u != null) {
      _offerResume(root, store, u,
          isEditing: rule != null,
          onResume: () =>
              openRecurringForm(root, store, rule: rule, resume: u));
    }
    return;
  }
  final d = r.draft;
  store.upsertRecurring(RecurringRule(
    id: rule?.id ?? store.newId(),
    title: d.title,
    amount: d.amount,
    toAmount: d.type == TxType.transfer ? d.toAmount : null,
    type: d.type,
    categoryId: d.type == TxType.transfer ? null : d.categoryId,
    accountId: d.accountId,
    toAccountId: d.type == TxType.transfer ? d.toAccountId : null,
    note: d.note,
    frequency: r.frequency ?? Frequency.monthly,
    start: d.date,
    active: rule?.active ?? true,
  ));
  final created = store.processRecurring();
  snack(
      root,
      created > 0
          ? tr('Tersimpan. {0} transaksi yang sudah jatuh tempo langsung dicatat.', [created])
          : 'Transaksi berulang tersimpan ✅');
}

/// Template baru, atau edit template [existing] tanpa membuat yang baru.
Future<void> openTemplateForm(BuildContext context, AppStore store,
    {TxTemplate? existing, UnsavedForm? resume}) async {
  final root = _rootContext(context);
  UnsavedForm? unsaved;
  final r = await showTxForm(context, store,
      draft: existing != null
          ? TxDraft.fromTemplate(existing)
          : TxDraft(type: TxType.expense, accountId: store.defaultAccountId),
      mode: FormMode.template,
      isEditing: existing != null,
      resume: resume,
      onUnsaved: (u) => unsaved = u);
  if (!root.mounted) return;
  if (r == null) {
    final u = unsaved;
    if (u != null) {
      _offerResume(root, store, u,
          isEditing: existing != null,
          onResume: () =>
              openTemplateForm(root, store, existing: existing, resume: u));
    }
    return;
  }
  if (existing != null) {
    store.updateTemplate(r.draft.toTemplate(existing.id));
    snack(root, 'Catat cepat diperbarui ✅');
  } else {
    store.addTemplate(r.draft.toTemplate(store.newId()));
    snack(root, 'Catat cepat tersimpan ✅');
  }
}

/// Baris transaksi gaya Gojek + swipe kiri untuk hapus.
/// [forAccount]: tampilkan nominal dari sisi akun itu (transfer keluar
/// minus, transfer masuk plus). [balanceAfter]: saldo akun setelah transaksi.
/// [part]: hanya sebagian nominalnya (struk yang dipecah ke beberapa
/// kategori); nominal utuhnya ditulis di bawahnya. [place]: keterangan di
/// depan nama akun, mis. sub-kategorinya.
Widget txTile(BuildContext context, AppStore store, Transaction t,
    {bool showDate = false,
    String? forAccount,
    double? balanceAfter,
    double? part,
    String? place,
    TxSelection? sel}) {
  final selecting = sel?.active ?? false;
  final picked = sel?.ids.contains(t.id) ?? false;
  final cur = store.currencyOf(t.accountId);
  final partial = part != null && (part - t.amount).abs() > 0.004;
  String amountText;
  Color amountColor;
  switch (t.type) {
    case TxType.expense:
      amountText = '-${money(part ?? t.amount, cur)}';
      amountColor = C.redDark;
    case TxType.income:
      amountText = '+${money(part ?? t.amount, cur)}';
      amountColor = C.income;
    case TxType.transfer:
      amountText = money(t.amount, cur);
      amountColor = C.blueDark;
  }
  if (forAccount != null && t.type == TxType.transfer) {
    amountText = t.toAccountId == forAccount
        ? '+${money(t.receivedAmount, store.currencyOf(forAccount))}'
        : '-${money(t.amount, cur)}';
  }
  final accountText = t.type == TxType.transfer
      ? '${store.accountName(t.accountId)} → ${store.accountName(t.toAccountId)}'
      : store.accountName(t.accountId);
  final when = showDate
      ? DateFormat('d MMM · HH:mm', gDateLoc).format(t.date)
      : DateFormat('HH:mm').format(t.date);

  // v7.6.0: baris di dalam [TxGroup], bukan kartu sendiri. Pemanggil yang
  // menaruh beberapa baris dalam satu kartu dengan garis pemisah.
  return Dismissible(
    key: ValueKey('tx_${t.id}'),
    // Saat memilih banyak, geser-untuk-hapus dimatikan supaya tidak terhapus tak sengaja.
    direction:
        selecting ? DismissDirection.none : DismissDirection.endToStart,
    // Harus digeser cukup jauh, lalu tetap dikonfirmasi.
    dismissThresholds: const {DismissDirection.endToStart: 0.45},
    confirmDismiss: (_) => confirmDeleteTx(context, store, t),
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: C.redDark,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Text('Hapus',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ],
      ),
    ),
    onDismissed: (_) => deleteWithUndo(context, store, t),
    child: Material(
      color: picked ? C.accent.withValues(alpha: 0.14) : C.surface,
      child: InkWell(
        onTap: selecting
            ? () => sel!.toggle(t)
            : () => openTxDetail(context, store, t),
        onLongPress: sel == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                sel.toggle(t);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kTxRowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              children: [
                if (selecting)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: picked ? C.accentDark : Colors.transparent,
                      border: Border.all(
                          color: picked ? C.accentDark : C.line, width: 2),
                    ),
                    child: picked
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 22)
                        : null,
                  )
                else
                  CatIcon(
                      icon: store.txIcon(t),
                      art: store.txArt(t),
                      color: store.txColor(t),
                      size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: C.carbon)),
                          ),
                          if (t.recurringId != null) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.repeat_rounded,
                                size: 14, color: C.muted),
                          ],
                          if (t.outside) ...[
                            const SizedBox(width: 4),
                            Tooltip(
                              message: tr('Di luar jatah harian'),
                              child: Icon(Icons.auto_awesome_rounded,
                                  size: 14, color: C.muted),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                          [
                            if (place != null && place.isNotEmpty) place,
                            accountText,
                            when,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: C.muted)),
                      if (t.note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Text('“${t.note}”',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: C.muted)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(amountText,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            fontFeatures: kTabular,
                            color: amountColor)),
                    if (partial)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(tr('dari {0}', [money(t.amount, cur)]),
                            style: TextStyle(
                                fontSize: 12,
                                fontFeatures: kTabular,
                                color: C.muted)),
                      ),
                    if (balanceAfter != null && forAccount != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                            tr('Saldo {0}', [money(balanceAfter, store.currencyOf(forAccount))]),
                            style: TextStyle(
                                fontSize: 12,
                                fontFeatures: kTabular,
                                color: C.muted)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Nominal satu transaksi atau jadwal dengan tandanya: "-Rp 24.000" keluar,
/// "+Rp 24.000" masuk, tanpa tanda untuk transfer dan untuk nominal kosong.
String signedAmount(TxType type, double amount, [String currency = 'IDR']) {
  final m = money(amount, currency);
  if (amount == 0) return m;
  return switch (type) {
    TxType.expense => '-$m',
    TxType.income => '+$m',
    TxType.transfer => m,
  };
}

/// Kepala satu hari di daftar transaksi: label hari kiri, total kanan.
Widget txDayHeader(String label, {String? total, Color? totalColor}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: C.muted)),
        ),
        if (total != null)
          Text(total,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFeatures: kTabular,
                  color: totalColor ?? C.muted)),
      ],
    ),
  );
}

/// Daftar transaksi dikelompokkan per hari, satu [TxDaySection] per hari.
/// Barisnya baru disusun saat hari itu masuk layar (v7.7.1).
List<Widget> groupedTxWidgets(
    BuildContext context, AppStore store, List<Transaction> list,
    {TxSelection? sel}) {
  final sorted = [...list]..sort((a, b) => b.date.compareTo(a.date));
  final groups = <DateTime, List<Transaction>>{};
  for (final t in sorted) {
    groups.putIfAbsent(dayOnly(t.date), () => []).add(t);
  }
  return [
    for (final e in groups.entries)
      TxDaySection(
          key: ValueKey(e.key),
          host: context,
          store: store,
          day: e.key,
          items: e.value,
          sel: sel),
  ];
}

/// Satu hari di daftar transaksi: kepala dengan net harian (IDR) dan satu
/// kartu [TxGroup].
///
/// Baris disusun di [build], bukan saat daftar dibuat. Sliver hanya memanggil
/// build untuk hari yang mendekati layar, jadi "Semua" dan pencarian tidak
/// memformat ribuan transaksi setiap kali satu huruf diketik.
class TxDaySection extends StatelessWidget {
  const TxDaySection({
    super.key,
    required this.host,
    required this.store,
    required this.day,
    required this.items,
    this.sel,
  });

  /// Context halaman, bukan context hari ini: dialog dan "Urungkan" tetap
  /// butuh context yang hidup setelah transaksi terakhir di hari ini dihapus.
  final BuildContext host;
  final AppStore store;
  final DateTime day;
  final List<Transaction> items;
  final TxSelection? sel;

  @override
  Widget build(BuildContext context) {
    var net = 0.0;
    for (final t in items) {
      if (t.type == TxType.income) net += store.amountIDR(t);
      if (t.type == TxType.expense) net -= store.amountIDR(t);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        txDayHeader(dayLabel(day),
            total: net > 0 ? '+${money(net)}' : money(net),
            totalColor:
                net > 0 ? C.income : (net < 0 ? C.redDark : C.muted)),
        TxGroup(children: [
          for (final t in items) txTile(host, store, t, sel: sel),
        ]),
      ],
    );
  }
}

/// Hari-hari ke depan yang boleh dipilih di form Catat (v7.0.1), mis. gaji
/// yang cair tanggal 1 dicatat tanggal 31. Dibatasi supaya salah ketik tahun
/// tidak menyembunyikan transaksi jauh di masa depan.
const int kMaxFutureTxDays = 60;

/// Tanggal terakhir yang boleh dipilih untuk transaksi biasa.
DateTime latestTxDate(DateTime now) =>
    DateTime(now.year, now.month, now.day + kMaxFutureTxDays);
