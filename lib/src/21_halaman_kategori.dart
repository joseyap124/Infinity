part of '../main.dart';

// =============================================================================
// HALAMAN: KATEGORI
// =============================================================================

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Kategori',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19)),
            backgroundColor: C.bg,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            bottom: TabBar(
              labelColor: C.accentDark,
              indicatorColor: C.accentDark,
              // Tab memakai Text bawaan Flutter, yang tidak menerjemahkan.
              tabs: [
                Tab(text: tr('Pengeluaran')),
                Tab(text: tr('Pemasukan')),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              final idx = DefaultTabController.of(context).index;
              showSheet<void>(
                  context,
                  CategoryEditorSheet(
                      store: store,
                      type: idx == 0 ? TxType.expense : TxType.income));
            },
            backgroundColor: C.accentDark,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Kategori baru'),
          ),
          body: ListenableBuilder(
            listenable: store,
            builder: (context, _) => TabBarView(
              children: [
                _list(context, TxType.expense),
                _list(context, TxType.income),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _list(BuildContext context, TxType type) {
    final tops = store.topCategories(type);
    final counts = store.categoryTxCounts();
    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 100 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        if (tops.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text('Ketuk kategori untuk mengubahnya.',
                style: TextStyle(fontSize: 13, color: C.muted)),
          ),
        for (final c in tops)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CategoryGroup(
              top: c,
              children: store.childrenOf(c.id),
              counts: counts,
              onEdit: (x) => showSheet<void>(context,
                  CategoryEditorSheet(store: store, type: x.type, category: x)),
            ),
          ),
      ],
    );
  }
}

/// Satu kartu berisi kategori utama dan sub-kategorinya (v7.8.0, dulu satu
/// kartu per baris). Mengetuk baris membuka form ubah.
class CategoryGroup extends StatelessWidget {
  const CategoryGroup({
    super.key,
    required this.top,
    required this.children,
    required this.counts,
    required this.onEdit,
  });

  final TxCategory top;
  final List<TxCategory> children;
  final Map<String, int> counts;
  final ValueChanged<TxCategory> onEdit;

  /// Sub-kategori menjorok sedikit dan ikonnya lebih kecil.
  static const double childIndent = 14;
  static const double childIcon = 32;

  Widget _row(TxCategory c, bool isChild) {
    final uses = counts[c.id] ?? 0;
    return GroupRow(
      onTap: () => onEdit(c),
      indent: isChild ? childIndent : 0,
      minHeight: isChild ? 52 : kTxRowMinHeight,
      leading: CatIcon(
          icon: c.iconData,
          art: c.art,
          color: c.colorValue,
          size: isChild ? childIcon : 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.name,
              style: TextStyle(
                  fontSize: isChild ? 14 : 15,
                  fontWeight: isChild ? FontWeight.w500 : FontWeight.w600,
                  color: C.carbon)),
          Text(
              uses == 0 ? tr('Belum dipakai') : tr('{0} transaksi', [uses]),
              style: TextStyle(fontSize: 12, color: C.muted)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TxGroup(
      dividerIndent: 16 + childIndent + childIcon + 12,
      children: [
        _row(top, false),
        for (final s in children) _row(s, true),
      ],
    );
  }
}

class CategoryEditorSheet extends StatefulWidget {
  const CategoryEditorSheet(
      {super.key, required this.store, required this.type, this.category});
  final AppStore store;
  final TxType type;
  final TxCategory? category;

  @override
  State<CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<CategoryEditorSheet> {
  AppStore get store => widget.store;
  final _nameCtrl = TextEditingController();
  late String _icon;
  late int _color;
  String? _parentId;
  String? _error;

  bool get _editing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _nameCtrl.text = c?.name ?? '';
    _icon = c?.icon ?? 'other';
    _color = c?.color ?? kPalette[3];
    _parentId = c?.parentId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama kategori wajib diisi.');
      return;
    }
    store.upsertCategory(TxCategory(
      id: widget.category?.id ?? store.newId(),
      name: name,
      type: widget.type,
      icon: _icon,
      color: _color,
      parentId: _parentId,
    ));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final c = widget.category!;
    final ok = await confirmDialog(context,
        title: 'Hapus kategori?',
        message: tr('Kategori "{0}" akan dihapus.', [c.name]),
        confirmLabel: 'Hapus',
        destructive: true);
    if (!ok || !mounted) return;
    final err = store.deleteCategory(c.id);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop();
  }

  /// Pilih kategori tujuan, konfirmasi, lalu gabungkan.
  Future<void> _merge() async {
    final from = widget.category!;
    final hasKids = store.childrenOf(from.id).isNotEmpty;
    final counts = store.categoryTxCounts();
    final options = <TxCategory>[
      for (final c in store.topCategories(from.type)) ...[
        if (c.id != from.id) c,
        if (!hasKids)
          for (final k in store.childrenOf(c.id))
            if (k.id != from.id) k,
      ],
    ];
    final to = await showSheet<TxCategory>(
        context,
        _MergeTargetSheet(
            from: from, options: options, counts: counts, store: store));
    if (to == null || !mounted) return;
    final ok = await confirmDialog(context,
        title: 'Gabungkan kategori?',
        message: tr(
            'Semua transaksi, catat cepat, dan transaksi berulang di "{0}" pindah ke '
            '"{1}", lalu "{0}" dihapus. Backup harian di HP tetap ada kalau perlu '
            'memulihkan.',
            [from.name, to.name]),
        confirmLabel: 'Gabungkan',
        destructive: true);
    if (!ok || !mounted) return;
    final err = store.mergeCategory(from.id, to.id);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    snack(context, tr('"{0}" digabung ke "{1}"', [from.name, to.name]));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final selfId = widget.category?.id;
    final hasChildren =
        selfId != null && store.childrenOf(selfId).isNotEmpty;
    final parents = store
        .topCategories(widget.type)
        .where((c) => c.id != selfId)
        .toList();
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CatIcon(icon: iconOf(_icon), art: _icon, color: Color(_color), size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    _editing
                        ? 'Edit kategori'
                        : tr('Kategori {0} baru', [tr(widget.type.label).toLowerCase()]),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: fieldDeco('Nama kategori', icon: Icons.label_rounded),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(child: SmallLabel('Induk kategori')),
              DropdownButton<String?>(
                value: _parentId,
                borderRadius: BorderRadius.circular(16),
                onChanged: hasChildren
                    ? null
                    : (v) => setState(() => _parentId = v),
                items: [
                  const DropdownMenuItem<String?>(
                      value: null, child: Text('Tidak ada (utama)')),
                  for (final p in parents)
                    DropdownMenuItem<String?>(value: p.id, child: Text(p.name)),
                ],
              ),
            ],
          ),
          if (hasChildren)
            Text('Kategori ini punya sub-kategori, jadi tetap kategori utama.',
                style: TextStyle(fontSize: 12, color: C.muted)),
          const SizedBox(height: 14),
          const SmallLabel('Ikon'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in kIcons.entries)
                Semantics(
                  button: true,
                  selected: e.key == _icon,
                  label: e.key,
                  child: GestureDetector(
                    onTap: () => setState(() => _icon = e.key),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: e.key == _icon
                            ? Color(_color).withValues(alpha: 0.18)
                            : C.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: e.key == _icon
                                ? darken(Color(_color))
                                : C.line,
                            width: e.key == _icon ? 2 : 1),
                      ),
                      child: ValueListenableBuilder<String>(
      valueListenable: gIconStyle,
      builder: (context, iconStyle, _) {
        final cartoon = iconsArt(iconStyle);
                          final bytes = cartoon ? artBytes(e.key) : null;
                          if (bytes != null) {
                            return Padding(
                              padding: const EdgeInsets.all(5),
                              child: Image.memory(bytes,
                                  fit: BoxFit.contain, gaplessPlayback: true),
                            );
                          }
                          return Icon(e.value,
                              color: e.key == _icon
                                  ? darken(Color(_color))
                                  : C.muted);
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const SmallLabel('Warna'),
          const SizedBox(height: 8),
          _ColorPicker(
              selected: _color, onSelected: (c) => setState(() => _color = c)),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBox(_error!),
          ],
          const SizedBox(height: 16),
          PrimaryButton(label: 'Simpan kategori', onPressed: _save),
          if (_editing) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _merge,
              icon: const Icon(Icons.merge_type_rounded),
              label: const Text('Gabungkan ke…'),
            ),
            TextButton.icon(
              onPressed: _delete,
              style: TextButton.styleFrom(foregroundColor: C.redDark),
              icon: const Icon(Icons.delete_rounded),
              label: const Text('Hapus kategori'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Daftar tujuan untuk menggabungkan sebuah kategori.
class _MergeTargetSheet extends StatelessWidget {
  const _MergeTargetSheet(
      {required this.from,
      required this.options,
      required this.counts,
      required this.store});
  final TxCategory from;
  final List<TxCategory> options;
  final Map<String, int> counts;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Gabungkan "{0}" ke mana?', [from.name]),
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
              tr('{0} transaksi akan pindah ke kategori yang kamu pilih.',
                  [counts[from.id] ?? 0]),
              style: TextStyle(fontSize: 12, color: C.muted)),
          const SizedBox(height: 10),
          for (final c in options)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).pop(c),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    c.parentId == null ? 4 : 28, 8, 4, 8),
                child: Row(
                  children: [
                    CatIcon(
                        icon: c.iconData,
                        art: c.art,
                        color: c.colorValue,
                        size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(c.name,
                          style: TextStyle(
                              fontWeight: c.parentId == null
                                  ? FontWeight.w600
                                  : FontWeight.w500)),
                    ),
                    Text('${counts[c.id] ?? 0}',
                        style: TextStyle(fontSize: 12, color: C.muted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
