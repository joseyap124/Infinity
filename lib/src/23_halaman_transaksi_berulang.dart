part of '../main.dart';

// =============================================================================
// HALAMAN: TRANSAKSI BERULANG
// =============================================================================

class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Transaksi berulang'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openRecurringForm(context, store),
        backgroundColor: C.accentDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final rules = [...store.recurring]
            ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
          return ListView(
            padding: pagePad(context, 100),
            children: [
              Text(
                  'Gaji, langganan, cicilan, atau kiriman rutin dicatat otomatis setiap kali aplikasi dibuka dan sudah jatuh tempo.',
                  style: TextStyle(color: C.muted, fontSize: 13)),
              const SizedBox(height: 12),
              if (rules.isEmpty)
                const AppCard(
                    child: EmptyState(
                        icon: Icons.repeat_rounded,
                        title: 'Belum ada transaksi berulang'))
              else
                TxGroup(children: [
                  for (final r in rules) _row(context, r),
                ]),
            ],
          );
        },
      ),
    );
  }

  Widget _row(BuildContext context, RecurringRule r) {
    final cat = store.categoryById(r.categoryId);
    final transfer = r.type == TxType.transfer;
    return GroupRow(
      onTap: () => openRecurringForm(context, store, rule: r),
      leading: CatIcon(
          art: transfer ? 'transfer' : cat?.art,
          icon: transfer
              ? Icons.swap_horiz_rounded
              : (cat?.iconData ?? Icons.repeat_rounded),
          color: transfer ? C.blue : (cat?.colorValue ?? C.muted),
          size: 40),
      trailing: [
        Switch(
          value: r.active,
          activeTrackColor: C.accentDark,
          onChanged: (v) {
            store.toggleRecurring(r.id, v);
            if (v) {
              final n = store.processRecurring();
              if (n > 0) {
                snack(
                    context,
                    tr('{0} transaksi jatuh tempo hari ini langsung dicatat',
                        [n]));
              }
            }
          },
        ),
        EditDeleteMenu(
          onEdit: () => openRecurringForm(context, store, rule: r),
          onDelete: () async {
            final ok = await confirmDialog(context,
                title: 'Hapus transaksi berulang?',
                message:
                    'Transaksi yang sudah tercatat tetap ada. Hanya jadwal ke depan yang dihapus.',
                confirmLabel: 'Hapus',
                destructive: true);
            if (ok) store.deleteRecurring(r.id);
          },
        ),
      ],
      child: RecurringRowText(rule: r, currency: store.currencyOf(r.accountId)),
    );
  }
}

/// Teks satu jadwal: judul, nominal berwarna dengan frekuensi abu, lalu
/// tanggal berikutnya (v7.8.0, dulu seluruh baris kedua ikut merah).
class RecurringRowText extends StatelessWidget {
  const RecurringRowText(
      {super.key, required this.rule, required this.currency});
  final RecurringRule rule;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final r = rule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(r.title,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500, color: C.carbon)),
        const SizedBox(height: 1),
        // Wrap, bukan Row: nominal besar atau huruf besar turun ke baris
        // berikutnya, tidak terpotong.
        Wrap(children: [
          Text(signedAmount(r.type, r.amount, currency),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: kTabular,
                  color: r.active ? r.type.amountColor : C.muted)),
          Text(' · ${tr(r.frequency.label)}',
              style: TextStyle(fontSize: 13, color: C.muted)),
        ]),
        Text(
            r.active
                ? tr('Berikutnya {0}', [
                    DateFormat('EEE, d MMM yyyy', gDateLoc).format(r.nextDate)
                  ])
                : 'Dijeda',
            style: TextStyle(fontSize: 13, color: C.muted)),
      ],
    );
  }
}
