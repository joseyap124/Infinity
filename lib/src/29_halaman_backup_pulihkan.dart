part of '../main.dart';

// =============================================================================
// HALAMAN: BACKUP & PULIHKAN
// =============================================================================

class BackupPage extends StatefulWidget {
  const BackupPage({super.key, required this.store, this.startDriveSave = false});
  final AppStore store;

  /// Langsung buka layar "Simpan sebagai" untuk salinan di luar HP (dari kartu Beranda).
  final bool startDriveSave;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  AppStore get store => widget.store;
  String? _error;
  late Future<List<({File file, DateTime day, BackupInfo info})>> _snaps =
      store.localSnapshots();

  Future<void> _restoreSnapshot(
      ({File file, DateTime day, BackupInfo info}) s) async {
    final label = dfmt('d MMM yyyy').format(s.day);
    final ok = await confirmDialog(context,
        title: 'Pulihkan versi ini?',
        message:
            backupCompareText(store, tr('versi {0}', [label]), s.info),
        confirmLabel: 'Pulihkan',
        destructive: true);
    if (!ok || !mounted) return;
    if (!await saveCurrentBeforeRestore(context, store)) return;
    try {
      await store.restoreLocalSnapshot(s.file);
      if (!mounted) return;
      setState(() {
        _error = null;
        _snaps = store.localSnapshots();
      });
      snack(context, 'Data berhasil dipulihkan ✅');
    } catch (e) {
      if (mounted) {
        setState(() => _error = tr('Gagal memulihkan: {0}', [e]));
      }
    }
  }

  Widget _snapshotsCard() {
    final day = dfmt('EEE, d MMM');
    final today = DateTime.now();
    return FutureBuilder<List<({File file, DateTime day, BackupInfo info})>>(
      future: _snaps,
      builder: (context, snap) {
        final list = snap.data ?? const [];
        if (list.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Versi harian di HP'),
                const SizedBox(height: 6),
                Text(
                    tr('Salinan terkunci di dalam aplikasi, sekali sehari ({0} hari terakhir). '
                       'Pakai kalau data tiba-tiba kembali ke kondisi lama. Ikut hilang kalau '
                       'aplikasi dihapus.',
                        [DataFile.kKeepSnapshots]),
                    style: TextStyle(fontSize: 12.5, color: C.muted, height: 1.35)),
                const SizedBox(height: 8),
                for (final s in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  s.day.year == today.year &&
                                          s.day.month == today.month &&
                                          s.day.day == today.day
                                      ? tr('Hari ini')
                                      : day.format(s.day),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  tr('{0} transaksi, {1} kantong',
                                      [s.info.transactions, s.info.accounts]),
                                  style:
                                      TextStyle(fontSize: 12.5, color: C.muted)),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _restoreSnapshot(s),
                          child: const Text('Pulihkan'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  bool _hasPw = false;
  bool _autoStarted = false;

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    _refresh();
  }

  void _refresh() {
    store.backupPassword().then((pw) {
      if (!mounted) return;
      setState(() => _hasPw = pw != null);
      // Dari kartu Beranda: langsung ke layar simpan, setelah status kata sandi diketahui.
      if (widget.startDriveSave && !_autoStarted) {
        _autoStarted = true;
        _saveToDrive();
      }
    });
  }

  Future<String?> _askPassword({required bool confirm, String? title}) {
    final a = TextEditingController();
    final b = TextEditingController();
    String? err;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title ?? 'Kata sandi backup',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: a,
                obscureText: true,
                autofocus: true,
                decoration: fieldDeco('Kata sandi', icon: Icons.key_rounded),
              ),
              if (confirm) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: b,
                  obscureText: true,
                  decoration:
                      fieldDeco('Ulangi kata sandi', icon: Icons.key_rounded),
                ),
                const SizedBox(height: 8),
                Text(
                    'Minimal 6 karakter. Catat di tempat aman: kalau lupa, backup tidak bisa dibuka.',
                    style: TextStyle(fontSize: 12, color: C.muted)),
              ],
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: TextStyle(color: C.redDark, fontSize: 12.5)),
              ],
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                if (confirm && a.text.length < 6) {
                  setLocal(() => err = 'Kata sandi minimal 6 karakter.');
                } else if (confirm && a.text != b.text) {
                  setLocal(() => err = 'Kedua kata sandi tidak sama.');
                } else if (a.text.isEmpty) {
                  setLocal(() => err = 'Isi kata sandinya.');
                } else {
                  Navigator.pop(ctx, a.text);
                }
              },
              style: FilledButton.styleFrom(
                  backgroundColor: C.accentDark,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18))),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setPassword() async {
    final pw = await _askPassword(confirm: true);
    if (pw == null || !mounted) return;
    await store.setBackupPassword(pw);
    if (mounted) {
      snack(context, 'Kata sandi backup disimpan. Backup berikutnya terenkripsi ✅');
    }
  }

  /// Simpan backup terenkripsi lewat layar "Simpan sebagai" Android. Google
  /// Drive muncul di sana kalau app-nya terpasang; upload dikerjakan Drive.
  Future<void> _saveToDrive() async {
    if (!_hasPw) {
      final go = await confirmDialog(context,
          title: 'Atur kata sandi dulu',
          message:
              'Backup yang dikirim ke Google Drive selalu dikunci kata sandi, supaya isinya tidak bisa dibaca siapa pun selain kamu.',
          confirmLabel: 'Atur kata sandi');
      if (!go || !mounted) return;
      final pw = await _askPassword(confirm: true);
      if (pw == null || !mounted) return;
      await store.setBackupPassword(pw);
      if (!mounted) return;
    }
    final bytes = await store.encryptedBackup();
    if (bytes == null || !mounted) return;
    final stamp = DateFormat('yyyy-MM-dd_HHmm').format(DateTime.now());
    try {
      final name = await NativeBridge.saveAs(
          'infinity-backup-$stamp.infb', bytes, 'application/octet-stream');
      if (name == null || !mounted) return;
      store.markDriveSaved();
      snack(context, tr('Tersimpan: {0} ✅', [name]));
    } catch (e) {
      if (mounted) snack(context, tr('Gagal menyimpan: {0}', [e]));
    }
  }

  Future<void> _restoreFile() async {
    final picked = await NativeBridge.pickFile();
    if (picked == null || !mounted) return;
    String? pw;
    if (SecureBackup.looksEncrypted(picked.bytes)) {
      pw = await _askPassword(
          confirm: false, title: tr('Kata sandi untuk {0}', [picked.name]));
      if (pw == null || !mounted) return;
    }
    final BackupInfo info;
    try {
      info = await store.peekFile(picked.bytes, password: pw);
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
      return;
    } catch (e) {
      if (mounted) {
        setState(() => _error = tr('Gagal membuka backup: {0}', [e]));
      }
      return;
    }
    if (!mounted) return;
    final ok = await confirmDialog(context,
        title: 'Pulihkan backup?',
        message: backupCompareText(store, picked.name, info),
        confirmLabel: 'Pulihkan',
        destructive: true);
    if (!ok || !mounted) return;
    if (!await saveCurrentBeforeRestore(context, store)) return;
    try {
      final n = await store.restoreFromFile(picked.bytes, password: pw);
      if (!mounted) return;
      setState(() => _error = null);
      snack(context,
          tr('Data berhasil dipulihkan{0} ✅', [n > 0 ? tr(' (+{0} foto struk)', [n]) : '']));
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _error = tr('Gagal memulihkan: {0}', [e]));
      }
    }
  }

  Future<void> _backupNow() async {
    final ok = await store.backupToDownloads(force: true);
    if (!mounted) return;
    snack(
        context,
        ok
            ? 'Backup tersimpan di Download/Infinity ✅'
            : 'Gagal menyimpan ke Download.');
  }

  Widget _outlined(IconData icon, String label, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20))),
      );

  Widget _link(IconData icon, String title, VoidCallback onTap,
          {String? subtitle}) =>
      GroupRow(
        onTap: onTap,
        minHeight: 56,
        leading: Icon(icon, color: C.muted),
        trailing: [
          Icon(Icons.chevron_right_rounded, color: C.muted),
          const SizedBox(width: 12),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
            if (subtitle != null)
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: C.muted)),
          ],
        ),
      );

  /// Urutannya (v7.11.0): yang dipakai rutin di atas, yang sekali seumur HP
  /// jadi baris di bawah. Dulu tombol hijau terbesar justru menyalin data
  /// sebagai teks yang tidak terkunci. "Reset semua data" cukup di Pengaturan.
  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12.5, color: C.muted);
    return Scaffold(
      appBar: pageBar('Backup & Pulihkan'),
      body: ListView(
        padding: pagePad(context, 32),
        children: [
          BackupStatusCard(store: store),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Backup'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: store.settings.autoBackup,
                  onChanged: (v) =>
                      store.updateSettings((x) => x.autoBackup = v),
                  title: const Text('Otomatis tiap hari',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(
                      tr('Ke Download/Infinity, {0} terakhir disimpan',
                          [kKeepBackups]),
                      style: muted),
                ),
                Row(
                  children: [
                    Icon(_hasPw ? Icons.lock_rounded : Icons.lock_open_rounded,
                        color: _hasPw ? C.income : C.amberDark),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              _hasPw
                                  ? 'Terkunci kata sandi'
                                  : 'Belum terkunci kata sandi',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(
                              _hasPw
                                  ? 'Foto struk ikut disimpan. Kalau kata sandinya lupa, backup tidak bisa dibuka.'
                                  : 'File bisa dibaca siapa saja yang memegangnya.',
                              style: muted),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _setPassword,
                      child: Text(_hasPw ? 'Ganti' : 'Atur'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                    label: 'Backup sekarang',
                    icon: Icons.download_rounded,
                    onPressed: _backupNow),
                const SizedBox(height: 8),
                _outlined(Icons.cloud_upload_rounded, 'Simpan ke Google Drive…',
                    _saveToDrive),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Pulihkan'),
                const SizedBox(height: 4),
                _outlined(Icons.folder_open_rounded, 'Pulihkan dari file',
                    _restoreFile),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  ErrorBox(_error!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _snapshotsCard(),
          TxGroup(
            dividerIndent: 52,
            children: [
              _link(Icons.phonelink_setup_rounded, 'Pindah HP',
                  () => showSheet<void>(context, const MoveStepsSheet()),
                  subtitle: 'Langkah demi langkah'),
              _link(Icons.table_view_rounded, 'Ekspor ke Excel',
                  () => showSheet<void>(
                      context, ExportExcelSheet(store: store))),
              _link(Icons.upload_file_rounded, 'Impor dari Money Manager',
                  () => _pushPage(context, MoneyManagerImportPage(store: store))),
              _link(Icons.notes_rounded, 'Salin atau tempel sebagai teks',
                  () => _pushPage(context, BackupTextPage(store: store)),
                  subtitle: 'Tidak terkunci'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Isi backup di samping data sekarang, supaya ketahuan kalau salah pilih file.
String backupCompareText(AppStore store, String name, BackupInfo file) {
  final now = store.currentInfo();
  final full = dfmt('d MMM yyyy, HH.mm');
  final day = dfmt('d MMM yyyy');
  final b = StringBuffer(tr('Isi {0}\n', [name]));
  final at = file.exportedAt;
  if (at != null) b.writeln(tr('Dibuat {0}', [full.format(at)]));
  b.writeln(file.counts());
  final fl = file.lastTransaction;
  if (fl != null) b.writeln(tr('Transaksi terakhir {0}', [day.format(fl)]));
  b.writeln(tr('\nData sekarang'));
  b.writeln(now.counts());
  final nl = now.lastTransaction;
  if (nl != null) b.writeln(tr('Transaksi terakhir {0}', [day.format(nl)]));
  final newer = (nl != null && fl != null && nl.isAfter(fl)) ||
      now.transactions > file.transactions ||
      now.goals > file.goals ||
      now.debts > file.debts ||
      now.installments > file.installments ||
      now.accounts > file.accounts;
  if (newer) {
    b.writeln(
        tr('\nPerhatian: data sekarang lebih baru atau lebih banyak daripada isi file ini. Pastikan ini file yang benar.'));
  }
  b.write(tr('\nSemua data sekarang akan DIGANTI, tapi disimpan dulu ke Download/Infinity. PIN dan pengaturan keamanan tetap.'));
  return b.toString();
}

/// Simpan data sekarang dulu. False kalau gagal dan kamu memilih batal.
Future<bool> saveCurrentBeforeRestore(
    BuildContext context, AppStore store) async {
  if (!store.hasData) return true;
  final name = await store.backupBeforeRestore();
  if (name != null) {
    if (context.mounted) snack(context, tr('Data lama disimpan dulu: {0}', [name]));
    return true;
  }
  if (!context.mounted) return false;
  return confirmDialog(context,
      title: 'Data lama belum tersimpan',
      message:
          'Data sekarang tidak berhasil disimpan dulu. Kalau dilanjutkan, data sekarang akan hilang. Tetap pulihkan?',
      confirmLabel: 'Tetap pulihkan',
      destructive: true);
}

/// Langkah pindah HP, isinya sama dengan di Bantuan.
class MoveStepsSheet extends StatelessWidget {
  const MoveStepsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pindah HP',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          SizedBox(height: 8),
          MoveSteps(),
        ],
      ),
    );
  }
}

/// Backup lewat clipboard. Bukan jalan utama karena teksnya tidak terkunci,
/// tapi tetap berguna kalau file tidak bisa dipindahkan.
class BackupTextPage extends StatefulWidget {
  const BackupTextPage({super.key, required this.store});
  final AppStore store;

  @override
  State<BackupTextPage> createState() => _BackupTextPageState();
}

class _BackupTextPageState extends State<BackupTextPage> {
  AppStore get store => widget.store;
  final _importCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _importCtrl.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    final json = store.exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    // Hapus dari clipboard setelah 60 detik supaya tidak terbaca app lain.
    unawaited(Future<void>.delayed(const Duration(seconds: 60), () async {
      try {
        final cur = await Clipboard.getData(Clipboard.kTextPlain);
        if (cur?.text == json) {
          await Clipboard.setData(const ClipboardData(text: ''));
        }
      } catch (_) {}
    }));
    if (!mounted) return;
    snack(context,
        tr('Backup ({0} KB, tanpa PIN) disalin. Tempel dalam 60 detik, setelah itu clipboard dikosongkan.', [dec1(json.length / 1024)]));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    setState(() => _importCtrl.text = data?.text ?? '');
  }

  Future<void> _restore() async {
    if (_importCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Tempel data backup dulu.');
      return;
    }
    final BackupInfo info;
    try {
      info = AppStore.peekJson(_importCtrl.text);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    final ok = await confirmDialog(context,
        title: 'Pulihkan backup?',
        message: backupCompareText(store, 'yang ditempel', info),
        confirmLabel: 'Pulihkan',
        destructive: true);
    if (!ok || !mounted) return;
    // Halaman bisa ditutup selama data lama disimpan. Kalau begitu, batal:
    // data sekarang tidak disentuh.
    if (!await saveCurrentBeforeRestore(context, store) || !mounted) return;
    try {
      store.importJson(_importCtrl.text);
      setState(() {
        _error = null;
        _importCtrl.clear();
      });
      snack(context, 'Data berhasil dipulihkan ✅');
    } catch (e) {
      setState(() => _error =
          tr('Gagal memulihkan: pastikan yang ditempel adalah backup Kept yang utuh. ({0})',
              [e]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
    return Scaffold(
      appBar: pageBar('Backup sebagai teks'),
      body: ListView(
        padding: pagePad(context, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Salin'),
                Text(
                    tr('{0} transaksi, {1} akun, {2} kategori. Teksnya tidak terkunci, jadi simpan hanya di tempat yang kamu percaya.', [
                      store.transactions.length,
                      store.accounts.length,
                      store.categories.length
                    ]),
                    style: TextStyle(fontSize: 13, color: C.muted)),
                const SizedBox(height: 12),
                PrimaryButton(
                    label: 'Salin backup',
                    icon: Icons.copy_rounded,
                    onPressed: _copy),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Tempel dan pulihkan'),
                const SizedBox(height: 6),
                TextField(
                  controller: _importCtrl,
                  maxLines: 6,
                  minLines: 4,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: fieldDeco('Tempel data backup di sini'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _paste,
                        icon: const Icon(Icons.content_paste_rounded),
                        label: const Text('Tempel'),
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: shape),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _restore,
                        icon: const Icon(Icons.restore_rounded),
                        label: const Text('Pulihkan'),
                        style: FilledButton.styleFrom(
                            backgroundColor: C.accentDark,
                            minimumSize: const Size.fromHeight(50),
                            shape: shape),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  ErrorBox(_error!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
