part of '../main.dart';

// =============================================================================
// HALAMAN: TEMPLATE
// =============================================================================

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Catat cepat'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openTemplateForm(context, store),
        backgroundColor: C.accentDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat cepat baru'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: pagePad(context, 100),
          children: [
            Text(
                'Untuk pengeluaran yang sering diulang. Ketuk salah satunya untuk '
                'mencatat (nominal, tanggal, dan jam masih bisa diubah sebelum simpan). '
                'Ketuk ⋮ untuk mengubah atau menghapusnya.',
                style: TextStyle(color: C.muted, fontSize: 13)),
            const SizedBox(height: 12),
            if (store.templates.isEmpty)
              const AppCard(
                  child: EmptyState(
                      icon: Icons.bolt_rounded, title: 'Belum ada catat cepat'))
            else
              TxGroup(children: [
                for (final t in store.templates) _row(context, t),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, TxTemplate t) {
    final cat = store.categoryById(t.categoryId);
    final transfer = t.type == TxType.transfer;
    return GroupRow(
      onTap: () => openTxForm(context, store, template: t),
      leading: CatIcon(
          art: transfer ? 'transfer' : cat?.art,
          icon: transfer
              ? Icons.swap_horiz_rounded
              : (cat?.iconData ?? Icons.bolt_rounded),
          color: transfer ? C.blue : (cat?.colorValue ?? C.muted),
          size: 40),
      trailing: [
        const SizedBox(width: 8),
        Text(signedAmount(t.type, t.amount, store.currencyOf(t.accountId)),
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFeatures: kTabular,
                color: t.type.amountColor)),
        EditDeleteMenu(
          onEdit: () => openTemplateForm(context, store, existing: t),
          onDelete: () async {
            final ok = await confirmDialog(context,
                title: 'Hapus catat cepat ini?',
                message: tr(
                    'Catat cepat "{0}" akan dihapus. Transaksi yang sudah dicatat tidak ikut terhapus.',
                    [t.title]),
                confirmLabel: 'Hapus',
                destructive: true);
            if (ok) store.deleteTemplate(t.id);
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: C.carbon)),
          Text('${tr(t.type.label)} · ${store.accountName(t.accountId)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: C.muted)),
        ],
      ),
    );
  }
}
