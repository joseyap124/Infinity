part of '../main.dart';

// =============================================================================
// SHARED UI
// =============================================================================

/// [seconds] null: 3 detik, atau 5 kalau ada tombolnya.
void snack(BuildContext context, String message,
    {SnackBarAction? action, int? seconds}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(message),
    action: action,
    // Snackbar bertombol tetap hilang sendiri (tidak menetap).
    persist: false,
    duration: Duration(seconds: seconds ?? (action == null ? 3 : 5)),
  ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  bool destructive = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: destructive ? C.redDark : C.accentDark,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20))),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Konfirmasi berbahaya: tombol baru aktif setelah user mengetik [word], atau
/// terjemahannya, yaitu kata yang tampil di layar.
Future<bool> typedConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String word = 'HAPUS',
  String confirmLabel = 'Hapus',
}) async {
  final ctrl = TextEditingController();
  final shown = tr(word);
  // Dipecah di {0} supaya katanya bisa berwarna di ketiga bahasa.
  final ask = tr('Ketik {0} untuk melanjutkan:').split('{0}');
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final typed = ctrl.text.trim().toUpperCase();
        final ok = typed == word || typed == shown.toUpperCase();
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 14),
              Text.rich(TextSpan(children: [
                TextSpan(text: ask.first),
                TextSpan(
                    text: shown,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: C.redDark)),
                TextSpan(text: ask.last),
              ])),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) => setLocal(() {}),
                decoration: fieldDeco(word, accent: C.redDark),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: C.redDark,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20))),
              onPressed: ok ? () => Navigator.pop(ctx, true) : null,
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    ),
  );
  // ctrl tidak di-dispose di sini: dialog masih beranimasi keluar.
  return r ?? false;
}

/// Reset total, dari Pengaturan.
Future<void> confirmResetAll(BuildContext context, AppStore store) async {
  final ok = await typedConfirmDialog(context,
      title: 'Reset semua data?',
      message:
          'Semua transaksi, akun tambahan, catat cepat, anggaran, dan transaksi '
          'berulang akan dihapus permanen. Akun dasar dibuat ulang dengan saldo 0. '
          'PIN dan pengaturan keamanan tetap.\n\nBuat backup dulu kalau masih perlu.',
      confirmLabel: 'Reset');
  if (!ok || !context.mounted) return;
  store.clearAll();
  snack(context, 'Semua data dihapus. Mulai dari nol.');
}

/// Padding isi halaman. Android 15+ menggambar app sampai ke balik tombol
/// navigasi sistem (edge-to-edge), jadi bawahnya ditambah tinggi bar itu.
EdgeInsets pagePad(BuildContext context, double bottom) => EdgeInsets.fromLTRB(
    16, 4, 16, bottom + MediaQuery.viewPaddingOf(context).bottom);

PreferredSizeWidget pageBar(String title, {List<Widget>? actions}) => AppBar(
      title: Text(title,
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 19, color: C.carbon)),
      backgroundColor: C.bg,
      foregroundColor: C.carbon,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: actions,
    );

InputDecoration fieldDeco(String label,
    {IconData? icon, String? prefix, String? helper, Color? accent}) {
  return InputDecoration(
    labelText: tr(label),
    helperText: helper == null ? null : tr(helper),
    helperMaxLines: 3,
    prefixIcon: icon == null ? null : Icon(icon),
    prefixText: prefix == null ? null : tr(prefix),
    filled: true,
    fillColor: C.bg,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: C.line)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: accent ?? C.accentDark, width: 2)),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? C.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class CatIcon extends StatelessWidget {
  const CatIcon(
      {super.key,
      required this.icon,
      required this.color,
      this.size = 44,
      this.art});

  final IconData icon;
  final Color color;
  final double size;

  /// Kunci ikon kartun (lihat [kArtKeys]). Kalau kosong, dicari dari ikon
  /// Material-nya lewat [kFnArt]; ikon yang tidak ada di sana tetap Material.
  final String? art;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: gIconStyle,
      builder: (context, iconStyle, _) {
        final cartoon = iconsArt(iconStyle);
        final bytes =
            cartoon ? artBytes(art ?? kFnArt[icon.codePoint]) : null;
        if (bytes != null) {
          return Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(size * 0.08),
            decoration: BoxDecoration(
              // Gambar kartun punya warna sendiri: di mode gelap diberi
              // alas terang supaya tetap jelas.
              color: C.isDark
                  ? const Color(0xFFF1F3F6)
                  : color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Image.memory(bytes,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium),
          );
        }
        final mono = iconStyle == 'mono';
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: mono
                ? (C.isDark ? const Color(0xFF2A2F36) : const Color(0xFFEEF0F3))
                : color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              color: mono
                  ? (C.isDark ? const Color(0xFFD0D4DA) : const Color(0xFF2F3440))
                  : darken(color),
              size: size * 0.5),
        );
      },
    );
  }
}

/// Ikon tanpa lingkaran: gambar kartun kalau gaya Kartun aktif, kalau tidak
/// ikon Material biasa. Kunci gambar dicari dari [art] atau [kFnArt].
class ArtIcon extends StatelessWidget {
  const ArtIcon(this.icon, {super.key, required this.color, this.size = 24, this.art});
  final IconData icon;
  final Color color;
  final double size;
  final String? art;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: gIconStyle,
      builder: (context, iconStyle, _) {
        final cartoon = iconsArt(iconStyle);
        final bytes = cartoon ? artBytes(art ?? kFnArt[icon.codePoint]) : null;
        if (bytes == null) {
          return Icon(icon,
              color: iconStyle == 'mono'
                  ? (C.isDark ? const Color(0xFFD0D4DA) : const Color(0xFF2F3440))
                  : color,
              size: size);
        }
        return Image.memory(bytes,
            width: size * 1.3,
            height: size * 1.3,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium);
      },
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Row(
        children: [
          Expanded(child: Text(text, style: kSectionStyle)),
          ?trailing,
        ],
      ),
    );
  }
}

class SmallLabel extends StatelessWidget {
  const SmallLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600, color: C.carbon));
  }
}

class FunProgressBar extends StatelessWidget {
  const FunProgressBar(
      {super.key, required this.value, required this.color, this.height = 14});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final target = (value.isNaN || value.isInfinite) ? 0.0 : value.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: C.line,
        borderRadius: BorderRadius.circular(height),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height),
                gradient:
                    LinearGradient(colors: [color.withValues(alpha: 0.7), color]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control serbaguna dengan warna per item.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.colorOf,
    this.iconOf,
    this.dense = false,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final Color Function(T)? colorOf;
  final IconData Function(T)? iconOf;
  final bool dense;

  Widget _item(T v) {
    final isSel = v == selected;
    final fg = isSel ? Colors.white : C.muted;
    final bg = isSel ? (colorOf?.call(v) ?? C.accentDark) : Colors.transparent;
    final icon = iconOf?.call(v);
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(v);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(vertical: dense ? 9 : 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: fg),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(labelOf(v),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: dense ? 12 : 12.5,
                          fontWeight: FontWeight.w600,
                          color: fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.line),
      ),
      child: Row(children: values.map(_item).toList()),
    );
  }
}

/// Wadah bottom sheet bersudut membulat yang aman dari keyboard.
/// Lapisan tembus pandang di dalam wadah berwarna (v7.8.1). Efek sentuh
/// digambar di Material terdekat; tanpa lapisan ini Material itu ada di bawah
/// warna wadahnya, jadi mengetuk baris tidak memberi tanda apa pun.
class TapLayer extends StatelessWidget {
  const TapLayer({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(type: MaterialType.transparency, child: child);
}

class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Container(
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(bottom: bottomInset),
          child: TapLayer(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: C.line,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => child,
  );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: C.redDark, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: TextStyle(
                    color: C.redDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.color,
      this.icon});

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 54,
      decoration: BoxDecoration(
        color: onPressed == null ? C.muted : (color ?? C.accentDark),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onPressed,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                ],
                // Mengecil kalau tidak muat (nominal panjang, huruf besar).
                // Dulu ujungnya terpotong, mis. "Simpan transfer Rp 504.9".
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label,
                          maxLines: 1,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol simpan yang menempel di bawah halaman (v7.9.0). Dipasang sebagai
/// `Scaffold.bottomNavigationBar`, jadi pesan singkat muncul di atasnya, dan
/// naik sendiri di atas keyboard.
class StickySaveBar extends StatelessWidget {
  const StickySaveBar(
      {super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      decoration: BoxDecoration(
        color: C.surface,
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: PrimaryButton(label: label, onPressed: onPressed),
        ),
      ),
    );
  }
}

/// Menahan halaman yang isinya sudah diubah tapi belum disimpan (v7.9.0):
/// tombol kembali bertanya dulu. Kalau tidak ada yang berubah, halaman langsung
/// tertutup seperti biasa.
class UnsavedGuard extends StatelessWidget {
  const UnsavedGuard(
      {super.key,
      required this.dirty,
      required this.message,
      required this.onSave,
      required this.child});
  final bool dirty;
  final String message;

  /// Menyimpan dan menutup halaman.
  final VoidCallback onSave;
  final Widget child;

  Future<void> _ask(BuildContext context) async {
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Simpan perubahan?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: TextButton.styleFrom(foregroundColor: C.redDark),
              child: const Text('Buang')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: C.accentDark,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18))),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (save == null || !context.mounted) return;
    if (save) {
      onSave();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: !dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _ask(context);
        },
        child: child,
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      this.art,
      this.action});

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? art;

  /// Tombol ajakan di bawah teks (mis. "Catat transaksi pertama").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          CatIcon(icon: icon, art: art, color: C.accent, size: 72),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: C.carbon)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(color: C.muted, fontSize: 13)),
          ],
          if (action != null) ...[
            const SizedBox(height: 14),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Pemilih akun horizontal (bisa banyak akun).
class AccountPicker extends StatelessWidget {
  const AccountPicker({
    super.key,
    required this.store,
    required this.selectedId,
    required this.onSelected,
    required this.accent,
    this.disabledId,
    this.excludeTxId,
  });

  final AppStore store;
  final String selectedId;
  final String? disabledId;
  final String? excludeTxId;
  final Color accent;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: store.accounts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final a = store.accounts[i];
          final sel = a.id == selectedId;
          final disabled = a.id == disabledId;
          final bal = store.balanceOf(a.id, excludeTxId: excludeTxId);
          return Opacity(
            opacity: disabled ? 0.35 : 1,
            child: GestureDetector(
              onTap: disabled ? null : () => onSelected(a.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 128,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: sel ? accent.withValues(alpha: 0.1) : C.bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? accent : C.line, width: sel ? 2 : 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(a.type.icon, color: darken(a.colorValue), size: 18),
                        const Spacer(),
                        if (sel)
                          Icon(Icons.check_circle_rounded,
                              color: accent, size: 16),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(a.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: C.carbon)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(money(bal, a.currency),
                          style: TextStyle(
                              fontSize: 11,
                              color: bal < 0 ? C.redDark : C.muted)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class DonutChartPainter extends CustomPainter {
  DonutChartPainter(
      {required this.values,
      required this.colors,
      required this.progress,
      this.pie = false});

  final List<double> values;
  final List<Color> colors;
  final double progress;

  /// Lingkaran penuh (tanpa lubang) alih-alih cincin.
  final bool pie;

  void _paintPie(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) {
      canvas.drawCircle(center, radius, Paint()..color = C.line);
      return;
    }
    var start = -math.pi / 2;
    final full = 2 * math.pi * progress;
    for (var i = 0; i < values.length; i++) {
      final sweep = full * (values[i] / total);
      if (sweep > 0) {
        canvas.drawArc(rect, start, sweep, true, Paint()..color = colors[i]);
        if (values.length > 1) {
          canvas.drawArc(
              rect,
              start,
              sweep,
              true,
              Paint()
                ..color = C.surface
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..strokeJoin = StrokeJoin.round);
        }
      }
      start += sweep;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (pie) {
      _paintPie(canvas, size);
      return;
    }
    const stroke = 22.0;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = C.line
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke);

    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return;

    const gap = 0.03;
    final useGap = values.length > 1;
    var start = -math.pi / 2;
    final full = 2 * math.pi * progress;
    for (var i = 0; i < values.length; i++) {
      final sweep = full * (values[i] / total);
      final draw = useGap ? math.max(0.0, sweep - gap) : sweep;
      if (draw > 0) {
        canvas.drawArc(
            rect,
            start,
            draw,
            false,
            Paint()
              ..color = colors[i]
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..strokeCap = StrokeCap.butt);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter old) {
    if (old.progress != progress ||
        old.pie != pie ||
        old.values.length != values.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (old.values[i] != values[i] || old.colors[i] != colors[i]) return true;
    }
    return false;
  }
}

class TrendBucket {
  const TrendBucket(this.label, this.income, this.expense);
  final String label;
  final double income;
  final double expense;
}

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.buckets, this.height = 150});
  final List<TrendBucket> buckets;
  final double height;

  Widget _bar(double v, double maxV, Color c, double width) {
    final target = maxV <= 0 ? 0.0 : v / maxV;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, f, _) => Container(
        width: width,
        height: math.max(f * height, v > 0 ? 3.0 : 0.0),
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(width / 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxV = buckets.fold(
        0.0, (m, b) => math.max(m, math.max(b.income, b.expense)));
    final barW = buckets.length > 8 ? 7.0 : 11.0;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final b in buckets)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(b.income, maxV, C.green, barW),
                      const SizedBox(width: 2),
                      _bar(b.expense, maxV, C.red, barW),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final b in buckets)
              Expanded(
                child: Text(b.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(fontSize: 10, color: C.muted)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: C.green, label: 'Pemasukan'),
            SizedBox(width: 16),
            _LegendDot(color: C.red, label: 'Pengeluaran'),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: C.muted)),
      ],
    );
  }
}

// =============================================================================
// v7.6.0: daftar transaksi berkelompok, tab bergaris bawah, chip pilihan, dan
// tombol periode. Dipakai Beranda, Riwayat, Rencana, dan Statistik.
// =============================================================================

/// Tinggi minimum satu baris transaksi. Di atas batas sentuh 48dp, lebih rapat
/// dari kartu terpisah lama (sekitar 71dp ditambah jarak 10dp).
const double kTxRowMinHeight = 60;

/// Jarak kiri garis pemisah: padding 16 + ikon 40 + jarak 12, jadi garis
/// mulai sejajar dengan teks, bukan dengan ikon.
const double kTxDividerIndent = 68;

/// Satu kartu berisi beberapa baris transaksi dengan garis pemisah tipis.
class TxGroup extends StatelessWidget {
  const TxGroup(
      {super.key,
      required this.children,
      this.dividerIndent = kTxDividerIndent});
  final List<Widget> children;

  /// Jarak kiri garis pemisah, supaya mulai sejajar dengan teks barisnya.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Material(
      color: C.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  thickness: 1,
                  indent: dividerIndent,
                  endIndent: 16,
                  color: C.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Satu baris di dalam [TxGroup] untuk halaman daftar: Transaksi berulang,
/// Catat cepat, Kategori, dan Akun (v7.8.0). Mengetuk baris menjalankan
/// [onTap]; tombol di [trailing] punya area sentuh sendiri.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.leading,
    required this.child,
    this.trailing = const [],
    this.onTap,
    this.indent = 0,
    this.minHeight = kTxRowMinHeight,
  });

  final Widget leading;
  final Widget child;
  final List<Widget> trailing;
  final VoidCallback? onTap;

  /// Tambahan jarak kiri, mis. untuk sub-kategori.
  final double indent;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16 + indent, 8, trailing.isEmpty ? 16 : 4, 8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(child: child),
              ...trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Menu titik tiga berisi Edit dan Hapus, sama di Transaksi berulang dan
/// Catat cepat (v7.8.0).
class EditDeleteMenu extends StatelessWidget {
  const EditDeleteMenu(
      {super.key, required this.onEdit, required this.onDelete});
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: tr('Pilihan'),
      icon: Icon(Icons.more_vert_rounded, color: C.muted),
      onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
      itemBuilder: (_) => [
        const PopupMenuItem(
            value: 'edit',
            child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.edit_outlined),
                title: Text('Edit'))),
        PopupMenuItem(
            value: 'hapus',
            child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    Icon(Icons.delete_outline_rounded, color: C.redDark),
                title: Text('Hapus', style: TextStyle(color: C.redDark)))),
      ],
    );
  }
}

/// Tab bergaris bawah untuk pindah isi halaman (mis. Kategori/Tren di
/// Statistik). Bentuknya beda dari [Segmented] supaya tingkatnya terbaca.
class UnderlineTabs<T> extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.alertOf,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  /// Titik merah di samping nama tab kalau hasilnya bukan null; isinya
  /// dibacakan TalkBack (mis. "ada yang jatuh tempo").
  final String? Function(T)? alertOf;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.line))),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == selected,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(v);
                  },
                  child: SizedBox(
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Mengecil kalau tidak muat (mis. "Installments"
                        // di layar 360), bukan terpotong.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(labelOf(v),
                                  maxLines: 1,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: v == selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: v == selected
                                          ? C.accentDark
                                          : C.muted)),
                              if (alertOf?.call(v) case final alert?)
                                Semantics(
                                  label: alert,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    margin: const EdgeInsets.only(left: 5),
                                    decoration: BoxDecoration(
                                        color: C.redDark,
                                        shape: BoxShape.circle),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (v == selected)
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 0,
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: C.accentDark,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Deretan chip kecil untuk menyaring isi satu kartu (mis. Pengeluaran atau
/// Pemasukan). Chip terpilih memakai warna [colorOf] dengan latar tipis.
class ChoiceChipRow<T> extends StatelessWidget {
  const ChoiceChipRow({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.colorOf,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final Color Function(T)? colorOf;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          Builder(builder: (context) {
            final on = v == selected;
            final c = colorOf?.call(v) ?? C.accentDark;
            return Semantics(
              button: true,
              selected: on,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(v);
                  // Di deretan yang bisa digeser, chip yang terpotong di tepi
                  // ikut ditarik ke tengah.
                  final box = context.findRenderObject();
                  if (box != null) {
                    Scrollable.maybeOf(context, axis: Axis.horizontal)
                        ?.position
                        .ensureVisible(box,
                            alignment: 0.5,
                            duration: const Duration(milliseconds: 200));
                  }
                },
                // Tanpa `alignment`: Container beralignment melebar memenuhi
                // baris, jadi chip harus menyusut ke isinya.
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: on ? c.withValues(alpha: 0.14) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: on ? Colors.transparent : C.line),
                  ),
                  child: Text(labelOf(v),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                          color: on ? c : C.muted)),
                ),
              ),
            );
          }),
      ],
    );
  }
}

/// Tombol "Bulanan ▾" di samping judul Statistik. Ketuk untuk memilih
/// Mingguan, Bulanan, atau Tahunan.
class PeriodMenuButton extends StatelessWidget {
  const PeriodMenuButton(
      {super.key, required this.selected, required this.onChanged});
  final BudgetPeriod selected;
  final ValueChanged<BudgetPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    // Tanpa initialValue: sorotan bawaannya abu-abu. Pilihan yang aktif
    // ditandai sendiri dengan latar aksen tipis dan huruf semibold (v7.7.0).
    return PopupMenuButton<BudgetPeriod>(
      tooltip: tr('Pilih periode'),
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        for (final p in BudgetPeriod.values)
          PopupMenuItem(
            value: p,
            padding: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              color: p == selected ? C.accent.withValues(alpha: 0.14) : null,
              child: Text(p.label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          p == selected ? FontWeight.w600 : FontWeight.w400,
                      color: C.carbon)),
            ),
          ),
      ],
      child: Container(
        height: 40,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(left: 14, right: 6),
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected.label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: C.carbon)),
            Icon(Icons.arrow_drop_down_rounded, color: C.carbon),
          ],
        ),
      ),
    );
  }
}
