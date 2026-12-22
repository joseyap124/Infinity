part of '../main.dart';

// Antrean "Dari Notifikasi": semua notifikasi yang menunggu dicek dalam satu
// halaman (v7.10.0). Dulu Beranda hanya memuat 3 terbaru dan sisanya tidak
// bisa dilihat, walau antreannya sampai [kMaxPendingCaptures].

/// Hapus semua yang menunggu, setelah ditanya. Dipakai "Abaikan semua" di sini
/// dan "Kosongkan antrean" di Catat otomatis.
Future<void> confirmClearCaptures(BuildContext context, AppStore store) async {
  final n = store.pendingCaptures.length;
  if (n == 0) return;
  final ok = await confirmDialog(
    context,
    title: tr('Abaikan {0} notifikasi?', [n]),
    message:
        'Semua yang menunggu dihapus dan tidak bisa dikembalikan. Transaksi yang sudah tercatat tidak berubah.',
    confirmLabel: 'Abaikan semua',
    destructive: true,
  );
  if (ok) store.clearCaptures();
}

/// Satu notifikasi yang menunggu: isi, nominal, lalu Abaikan atau Catat. Sama
/// di Beranda dan di [CaptureQueuePage].
class CaptureRow extends StatelessWidget {
  const CaptureRow(
      {super.key,
      required this.store,
      required this.capture,
      this.maxLines = 2});

  final AppStore store;
  final CapturedNotif capture;
  final int maxLines;

  void _ignoreApp(BuildContext context) {
    final pkg = capture.pkg;
    store.ignoreCaptureApp(pkg);
    snack(
        context,
        tr('Notifikasi dari {0} tidak ditangkap lagi.',
            [appLabelForPackage(pkg)]),
        action: SnackBarAction(
            label: tr('Urungkan'),
            onPressed: () => store.allowCaptureApp(pkg)));
  }

  @override
  Widget build(BuildContext context) {
    final c = capture;
    final p = parseReceipt(c.fullText, store);
    final type =
        p.type == TxType.income ? TxType.income : TxType.expense;
    final acc = store.accountById(store.accountForPackage(c.pkg) ?? '');
    final app = appLabelForPackage(c.pkg);
    // Judul notifikasi sering hanya nama aplikasinya, yang sudah ada di atas.
    final text = c.title.trim().toLowerCase() == app.toLowerCase()
        ? c.text
        : c.fullText;
    final compact = TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CatIcon(
                  icon: acc?.type.icon ?? Icons.notifications_active_rounded,
                  art: acc?.type.art,
                  color: acc?.colorValue ?? C.amber,
                  size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        '$app · ${DateFormat('d MMM HH:mm', gDateLoc).format(c.time)}',
                        style: TextStyle(
                            fontSize: 12,
                            color: C.muted,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    // Kalimat dari aplikasi lain, bukan teks Kept.
                    m.Text(text,
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, height: 1.35, color: C.carbon)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(signedAmount(type, p.amount ?? 0),
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      fontFeatures: kTabular,
                      color: type.amountColor)),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              if (store.canIgnoreCaptureApp(c.pkg))
                TextButton(
                  onPressed: () => _ignoreApp(context),
                  style: compact,
                  child: const Text('Jangan tangkap aplikasi ini'),
                ),
              TextButton(
                onPressed: () => store.dismissCapture(c.id),
                style: compact,
                child: const Text('Abaikan'),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                    backgroundColor: C.accent.withValues(alpha: 0.18),
                    foregroundColor: C.accentDark),
                onPressed: () => openTxForm(context, store,
                    prefill: store.draftFromCapture(c),
                    keepPrefillDate: true,
                    onSaved: () => store.dismissCapture(c.id)),
                child: const Text('Catat'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CaptureQueuePage extends StatelessWidget {
  const CaptureQueuePage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.pendingCaptures.reversed.toList();
        return Scaffold(
          appBar: pageBar(
              items.isEmpty
                  ? tr('Dari Notifikasi')
                  : tr('Dari Notifikasi ({0})', [items.length]),
              actions: [
                IconButton(
                  tooltip: tr('Catat otomatis'),
                  onPressed: () =>
                      _pushPage(context, AutoCapturePage(store: store)),
                  icon: const Icon(Icons.settings_rounded),
                ),
                if (items.isNotEmpty)
                  PopupMenuButton<String>(
                    tooltip: tr('Pilihan'),
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (_) => confirmClearCaptures(context, store),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: 'semua',
                          child: Text('Abaikan semua',
                              style: TextStyle(color: C.redDark))),
                    ],
                  ),
              ]),
          body: items.isEmpty
              ? ListView(padding: pagePad(context, 32), children: const [
                  EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'Tidak ada yang menunggu',
                      subtitle:
                          'Notifikasi bank dan e-wallet yang belum dicatat muncul di sini.'),
                ])
              : ListView.builder(
                  padding: pagePad(context, 32),
                  itemCount: items.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        child: Text(
                            'Terbaru di atas. Catat membuka form dulu, jadi kategori dan akunnya bisa diperiksa.',
                            style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: C.muted)),
                      );
                    }
                    // Satu kartu panjang, tapi barisnya disusun satu per satu:
                    // membaca nominal ratusan notifikasi sekaligus terasa.
                    final n = i - 1;
                    const r = Radius.circular(24);
                    return Material(
                      key: ValueKey(items[n].id),
                      color: C.surface,
                      borderRadius: BorderRadius.vertical(
                          top: n == 0 ? r : Radius.zero,
                          bottom: n == items.length - 1 ? r : Radius.zero),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            if (n > 0) Divider(height: 1, color: C.line),
                            CaptureRow(
                                store: store,
                                capture: items[n],
                                maxLines: 6),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
